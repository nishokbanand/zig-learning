const std = @import("std");
pub fn compileTime() void {
    std.debug.print("comptime exists in a sort of pure realm where I/O doesn't exist.\n", .{});
    const pt = Point(u32);
    const a_point = pt.new(10, 20);
    std.debug.print("{} {}\n", .{ a_point.x, a_point.y });
    std.debug.print("Type :{}\n", .{@TypeOf(a_point)});
    const b_point = Point(u32).new(5, 10);
    std.debug.print("{} {}\n", .{ b_point.x, b_point.y });
    std.debug.print("Type :{}\n", .{@TypeOf(b_point)});
    const val = Point(u32).dist(a_point, b_point);
    std.debug.print("Result:{}\n", .{val});
    //if u have an inline for, it means that the "loop part of the loop" happens at compileTime however, the loop body depends on whether the statements
    //can be determined at compileTime or not.
}

//by using comptime we can use types as first class values.
fn Point(comptime T: type) type {
    return struct {
        x: T,
        y: T = 0,

        //use self instead of Point to avoid conflicts
        const Self = @This();
        pub fn new(x: T, y: T) Self {
            return .{ .x = x, .y = y };
        }
        pub fn dist(point: Self, other_point: Self) f64 {
            // const distx = point.x - other_point.x;
            // const disty = point.y - other_point.y;
            // @sqrt takes only floats or vectors of float.
            // return @sqrt(distx * distx + disty * disty);
            const result: f64 = switch (@typeInfo(T)) {
                .Int => @floatFromInt(point.x - other_point.x),
                .Float => point.x - other_point.x,
                else => @compileError("must be int or float"),
            };
            return result;
        }
    };
}
