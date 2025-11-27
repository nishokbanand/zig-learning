const std = @import("std");

//convention if u put a struct a file level, name of the file should be the const value u assign(capital).
const pt = @import("Point.zig");

const Point = struct {
    x: f32,
    y: f32 = 0,
    //name spaced function means it doesn't have a reference to  self in parameter.
    fn new(x: f32, y: f32) Point {
        //can also have anonymous struct
        // return .{ .x = x, .y = y };
        //return .Point{.x = x, .y = y};
        //can also use @This
        return @This(){ .x = x, .y = y };
    }
    //
    fn dist(self: Point, other: Point) f32 {
        const diffx = self.x - other.x;
        const diffy = self.y - other.y;
        return @sqrt(diffx * diffx + diffy * diffy);
    }
};

pub fn stringsAndStructs() void {
    std.debug.print("From Strings..\n", .{});

    //strings are bytes of u8;
    //they are a pointer to a sentinel(null) terminated array .
    //if u do wanna change the string, this works as this deferences the string and makes a copy of the value.
    var hello = "hello world".*;
    std.debug.print("{s} Type Of : {} \n", .{ hello, @TypeOf(hello) });

    //when dealing with strings, you use a []const u8 (slice of u8s) as we define functions for a general string rather than a specified length.
    modify(&hello);
    std.debug.print("{s} Type Of : {} \n", .{ hello, @TypeOf(hello) });

    //u can also add utf-8 characters and ascii ones.
    std.debug.print("h\x55ll\u{e9}\n", .{});
    //u also have \t \r \n

    const multi_line_string =
        \\this is a multi_line_string
        \\hi
        \\how are you
    ;
    std.debug.print("{s}\n", .{multi_line_string});
    //There are no characters in Zig. A unicode point literal is specified within single quotes.
    //if it is an ascii u can give {c} else give {u} for unicode.
    //if the value is string (double quotes) and {u} expects a unicode multi-byte,here ¶ value is 0xC2 and 0xB6. It thinks those are two values and gives out { Â, ¶ }.!!!
    //const zig = "¶";
    const zig = '¶';
    std.debug.print("{u}\n", .{zig});
    //std unicode and ascii have some inbuilt methods
    //std.ascii.toUpper()
    //std.unicode.utf8ValidateSlice(input: []const u8)

    //structs
    var a_point = Point.new(0, 5);
    std.debug.print("{} Type: {}\n", .{ a_point, @TypeOf(a_point) });
    const b_point: Point = .{ .x = 1, .y = 2 };
    // changeYOnX(&a_point.x, 10);
    std.debug.print("{} Type:{} \n", .{ b_point, @TypeOf(b_point) });
    changeY(&a_point);
    std.debug.print("{} Type: {}\n", .{ a_point, @TypeOf(a_point) });
    //can directly fields in  pointer to struct without having to specify *.
    const c_pointer = &a_point;
    std.debug.print("{} Type: {}\n", .{ c_pointer.x, @TypeOf(c_pointer) });

    const new_point: pt = .{ .x = 10, .y = 1 };
    const val = pt.returnX(new_point);
    std.debug.print("{}\n", .{val});
}

fn changeY(point: *Point) void {
    point.x = 5;
}
// fn changeYOnX(x: *f32, y: f32) void {
//     std.debug.print("Type :{} val:{}", .{ @TypeOf(x), x.* });
//     //dont know how to do this.
//     const pt: Point = @fieldParentPtr("x", x);
//     pt.y = y;
//     std.debug.print("{any}", .{pt});
// }

fn modify(str: []u8) void {
    str[0] = 'w';
}
