const std = @import("std");

//global values live in static memory.
const value = 123;

// a function lives on a stack frame. When u return a pointer defined in the function to the caller. It becomes a dangling pointer as the function stack is removed after
// the completion of function. So, we place the values in a heap.

fn locals() u8 {
    const a: u8 = 10;
    const b: u8 = 15;
    const result: u8 = a + b;
    return result; //result is copied.
    //this works as it is a primitive type and primitive types can be easily "copied".
}

fn badIdeas() *u8 {
    // var x: u8 = 10;
    //return &u8 //results in dangling pointer.
    var arr: [5]u8 = .{ 'H', 'e', 'l', 'l', 'o' };
    var slice = arr[0..4];
    return &slice; //bad as slice is also a pointer and the array is destroyed after the function exits.
}

//std.mem.Allocator is a struct that can be referenced by any allocator.
//caller must free the returned bytes.!!!
fn goodFunc1(allocator: std.mem.Allocator) std.mem.Allocator.Error![]u8 {
    // const arr: [5]u8 = .{ 'H', 'e', 'l', 'l', 'o' };
    const arr: [5]u8 = .{ 1, 2, 3, 4, 5 };
    const allo = try allocator.alloc(u8, arr.len);
    @memcpy(allo, &arr);
    //here the value will be copied to heap.
    return allo;
}

test "test goodFunc1" {
    const allocator = std.testing.allocator;
    // const arr: [5]u8 = .{ 'H', 'e', 'l', 'l', 'o' };
    const arr: [5]u8 = .{ 1, 2, 3, 4, 5 };
    const result = try goodFunc1(allocator);
    defer allocator.free(result);
    std.log.warn("Type :{}", .{@TypeOf(arr)});
    //expectEqualSlices needs a  type of the slice.
    try std.testing.expectEqualSlices(u8, &arr, result);
}

//common conventions
fn catOutVarLen(a: []const u8, b: []const u8, out: []u8) usize {
    //check if we have enough len
    std.debug.assert(out.len >= a.len + b.len);
    std.log.warn("here {any}", .{out});
    std.mem.copyForwards(u8, out, a);
    std.mem.copyForwards(u8, out[a.len..], b);
    std.log.warn("here {any}", .{out});
    return a.len + b.len;
}
test "test catOutVarLen" {
    var buffer: [128]u8 = undefined;
    const a: [4]u8 = [_]u8{ 1, 2, 3, 4 };
    const b: [2]u8 = [_]u8{ 5, 6 };
    const result = catOutVarLen(&a, &b, &buffer);
    try std.testing.expect(result == a.len + b.len);
}

const Foo = struct {
    s: []u8,
    fn init(allocator: std.mem.Allocator, arr: []u8) !*Foo {
        //create allocates space  on the heap for a single value and returns the pointer.
        const fooPtr = try allocator.create(Foo);
        errdefer allocator.destroy(fooPtr);
        fooPtr.s = try allocator.alloc(u8, arr.len);
        @memcpy(fooPtr.s, arr);
        return fooPtr;
    }
    fn deinit(self: *Foo, allocator: std.mem.Allocator) void {
        //free and destroy.
        allocator.free(self.s);
        allocator.destroy(self);
    }
};

test "Foo" {
    const allocator = std.testing.allocator;
    // const arr: [5]u8 = .{ 'H', 'e', 'l', 'l', 'o' };
    var a: [4]u8 = [_]u8{ 1, 2, 3, 4 };
    var fooptr: *Foo = try Foo.init(allocator, &a);
    std.log.warn("{any}\n", .{fooptr.s});
    fooptr.deinit(allocator);
}

test "fixedBufferAllocator" {
    //fixedBufferAllocator isn't a heap Allocator. It manages the memory given to it (via a buffer) which is gonna be a stack allocated array.
    //So, it just manages this temporary memory.
    //it is used only when the space you need is known at compile time.
    var buffer: [128]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    //fba doesnt have a deinit as it uses the stack memory ,it is cleaned up automatically.
    //this gives us the allocator to use
    const allocator = fba.allocator();
    const new_res = try allocator.alloc(u8, buffer.len);
    std.debug.print("{}\n", .{new_res.len});
    for (new_res) |*val| {
        val.* = 10;
    }
    //here we wont get any memory leaks even though we haven't freed anything as this is a stack memory.
}

fn sliceOfAlloc(allocator: std.mem.Allocator, item: anytype, n: usize) ![]@TypeOf(item) {
    const slice = try allocator.alloc(@TypeOf(item), n);
    for (slice) |*val| val.* = item;
    return slice;
}

test "FixedBufferAllocator Advanced" {
    const Bar = struct {
        a: u8 = 10,
        b: []const u8 = "hello world",
    };
    const n = 2;
    //an empty intializer as there are default values.
    const bar = Bar{};
    var buffer: [n * @sizeOf(Bar)]u8 = undefined;

    var fba = std.heap.FixedBufferAllocator.init(&buffer);
    const allocator = fba.allocator();
    const result = try sliceOfAlloc(allocator, bar, n);
    defer allocator.free(result);
    try std.testing.expectEqualSlices(Bar, &[_]Bar{ bar, bar }, result);
}

pub fn List(comptime T: type) type {
    return struct {
        const Node = struct {
            allocator: std.mem.Allocator,
            data: T,
            next: ?*Node,

            fn init(allocator: std.mem.Allocator, data: T) !*Node {
                const ptr = try allocator.create(Node);
                ptr.allocator = allocator;
                ptr.data = data;
                ptr.next = null;
                return ptr;
            }
            fn deinit(self: *Node) void {
                if (self.next) |ptr| ptr.deinit();
                self.allocator.destroy(self);
            }
        };
        const Self = @This();
        allocator: std.mem.Allocator,
        head: *Node,
        pub fn init(allocator: std.mem.Allocator, data: T) !Self {
            return .{
                .allocator = allocator,
                .head = try Node.init(allocator, data),
            };
        }
        pub fn deinit(self: *Self) void {
            self.head.deinit();
        }
        pub fn append(self: *Self, data: T) !void {
            var tail: *Node = self.head;
            while (tail.next) |ptr| tail = ptr;
            tail.next = try Node.init(self.allocator, data);
        }
        pub fn lookup(self: Self, data: T) bool {
            var current: ?*Node = self.head;
            return while (current) |node_ptr| {
                if (node_ptr.data == data) break true;
                current = current.?.next;
            } else false;
        }
    };
}

pub fn ListWithArena(comptime T: type) type {
    return struct {
        const Node = struct {
            allocator: std.mem.Allocator,
            data: T,
            next: ?*Node,

            fn init(allocator: std.mem.Allocator, data: T) !*Node {
                const ptr = try allocator.create(Node);
                ptr.data = data;
                ptr.next = null;
                return ptr;
            }
        };
        const Self = @This();
        allocator: std.heap.ArenaAllocator,
        head: *Node,
        pub fn init(allocator: std.mem.Allocator, data: T) !Self {
            var list = Self{ .allocator = std.heap.ArenaAllocator.init(allocator), .head = undefined };
            list.head = try Node.init(list.allocator.allocator(), data);
            return list;
        }
        pub fn deinit(self: *Self) void {
            self.allocator.deinit();
        }
        pub fn append(self: *Self, data: T) !void {
            var tail: *Node = self.head;
            while (tail.next) |ptr| tail = ptr;
            //any time allocator() is called on the instance of allocator, it gives us back the same allocator.
            tail.next = try Node.init(self.allocator.allocator(), data);
        }
        pub fn lookup(self: Self, data: T) bool {
            var current: ?*Node = self.head;
            return while (current) |node_ptr| {
                if (node_ptr.data == data) break true;
                current = current.?.next;
            } else false;
        }
    };
}
pub fn memoryAllocator() !void {
    std.debug.print("From memory Allocator \n", .{});
    // we pass a .{} (empty struct) to say that we use the default values
    // {} at the end is because since it is Pascal Case we know it returns a Type and used to create an instance.
    //
    // gpa uses page Allocator as its backing allocator (u can see it in the function)
    // we need a backing allocator as we need raw memory to manage.
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    // we use page allocator as the backing allocator for arena allocator.
    defer _ = gpa.deinit();

    // const allocator = gpa.allocator();
    const allocator = std.heap.page_allocator;
    //arena allocator is blazingly fast!

    const iterations = 100;
    const items_count = 1_000;

    var timer = try std.time.Timer.start();

    for (0..iterations) |_| {
        var list = try ListWithArena(usize).init(allocator, 14);
        errdefer list.deinit();
        for (0..items_count) |i| try list.append(i);
        list.deinit();
    }

    var totalTime: f64 = @floatFromInt(timer.read());
    //convert it to millisecond from nanosecond.
    totalTime /= std.time.ns_per_ms;
    std.debug.print("took:{d:2} ms", .{totalTime});
}
