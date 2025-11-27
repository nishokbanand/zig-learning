const std = @import("std");
const testing = std.testing;

fn add(a: u32, b: u32) u32 {
    return a + b;
}

//a test can be placed inside any container (struct,enums,unions)
test "basic add" {
    try testing.expect(add(5, 6) == 11);
}

const Foo = struct {
    a: bool,
    b: u8,
    c: []const usize,
    d: []const u8,

    fn new(flag: bool) Foo {
        return if (flag) .{
            .a = true,
            .b = 5,
            .c = &[_]usize{ 1, 2, 3 },
            .d = "Hello",
        } else .{
            .a = false,
            .b = 10,
            .c = &[_]usize{ 2, 3, 4 },
            .d = "Bye",
        };
    }

    test "alwaysrun" {
        try testing.expect(true);
    }
};

test "foo test" {
    const foo = Foo.new(true);
    try testing.expect(foo.a);
    try testing.expectEqual(@as(u8, 5), foo.b);
    try testing.expectEqualSlices(usize, &[_]usize{ 1, 2, 3 }, foo.c);
    try testing.expectEqualStrings("Hello", foo.d);
}

const errorSet = error{NumError};

fn harmful() errorSet!u64 {
    return errorSet.NumError;
}

test "test harmful" {
    try testing.expectError(errorSet.NumError, harmful());
}

pub fn learnTests() void {
    std.debug.print("From tests...\n", .{});
}
