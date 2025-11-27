const std = @import("std");

//enums are declared oustide the function because:
// 1)Compiler process the enums sequentially inside the function.
// 2)And when a enum has a function that has a type that refers to itself, it wont be available as enum is not processed fully.
// 3)When declared outside, compiler makes sure the enum is declared before it is used.
const color = enum(u8) {
    //values are autoincremented
    // green and blue will be 21 and 22 respectively.
    red = 20,
    green,
    blue,
    //enums can also have methods
    //idk how to give type
    fn isRed(self: color) bool {
        return self == .red;
    }
};

//u can only have a integer tagged enum. if u wanna use float, use the function

//unions are an effective way to allocate memory when you know the value is gonna be one of the type.
//unions are useful when the value is of multiple different types.
//here the uni occupies 8 bytes (the biggest value).
//incase if the value is only an int, the extra space is wasted and it is a tradeoff!!.
//unions can also have functions.
const uni = union { int: u8, float: u32, c: u16 };
//if we use structs instead of unions
//for memory alignment see notes or end of the page.
const uni2 = extern struct { int: u8, float: u32, c: u16 };

//tagged unions are useful in case of a switch statement.
//if no type is specified, it becomes void}
//tagged unions takes advant of both unions and enums. (switch and if statements)
const taggedunion = union(enum) { hi: i8, hello, bonjour };
pub fn enumsAndUnions() void {
    std.debug.print("size of union: {}\n", .{@sizeOf(uni)});
    std.debug.print("size of struct: {}\n", .{@sizeOf(uni2)});
    std.debug.print("alignment of union {}\n", .{@alignOf(uni)});
    std.debug.print("alignment of struct {}\n", .{@alignOf(uni2)});
    std.debug.print("From Enums and Unions\n", .{});
    //enums can also be given types
    //if the type is infered you can omit the enum(color.red)
    const red: color = .red;
    std.debug.print("{}", .{color.isRed(red)});
    // const first: uni = uni{ .int = 100 };
    // std.debug.print("{}\n", .{first});
    // const second = uni2{
    //     .int = 100,
    //     .float = 0.54,
    // };
    // std.debug.print("{}\n", .{second});
    //switch becomes so good with tagged unions!!
    const greetings: taggedunion = .{ .hi = 5 };
    switch (greetings) {
        //can capture value if it is there too
        .hi => |d| std.debug.print("hi: {}", .{d}),
        .hello => std.debug.print("hello", .{}),
        .bonjour => std.debug.print("bonjour", .{}),
    }
    if (greetings.hi == 5) {
        std.debug.print("true\n", .{});
    }
}

// Processor reads one word at a time.
//
//
//
// Memory alignment:
//
// A byte can occupy anywhere in the memory.
// 2 bytes can only occupy at multiples of 2 : 0,2,4,6,8
// 4 bytes can only occupy at multiples of 4 : 0,4,8,12
// 8 bytes can only occupy at multiples of 8
//
// At the end padding is again added to the multiple of the size of max field.
//
//
//
// Zig:
// 	a extern struct behaves like C. The order matters
//
// Eg:
// 	const str = extern struct { a: u8, b: u32, c: u16 };
// 	Here a occupies  0,b occupies offset 4-7 and c occupies 8-9
//
// 	Here padding is added after a (3 bytes) so that b can occupy 4
//
//
// And then 2 bytes is added at last to make it 12 so that its a multiple of 4 which is the size of the biggest field u32.
//
//
// However, in a normal struct, zig compiler changes the order of the fields to make it take less space.
//
// 	const str = struct { a: u8, b: u32, c: u16 };
// 	here c takes 0-1, a takes 2, 1 padding is added and b takes 4-7.
// So a total of 8 bytes.
