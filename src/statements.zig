const std = @import("std");
//const can have a type or by default it will be comptime
const global_var = 1;
//variables need to assigned a type or comptime as the compiler needs to know how much to allocate
var var_var: u8 = 5;
pub fn statements() void {
    std.debug.print("From Statements\n", .{});
    //print statements take in a tuple.
    std.debug.print("Hello", .{});
    // const hello: u8 = 5;
    // u8,u16,u32,u64,usize
    comptime var world = 10;
    world = 15;
    std.debug.print("{}\n", .{world});
    // std.debug.print("{}\n", .{std.math.inf(f64)});

    // f16,f32,f64,f80,f128
    // float also have a comptime type
    const float_var: f16 = 1.34563;
    std.debug.print("{d:.6}\n", .{float_var});
    //0x 0b 0o

    //in case of overflows we have two ways to handle it. This happens both ways incase of signed (it will stop at 0)
    const val: u8 = 250;
    std.debug.print("{}\n", .{val *% 2}); //saturation.
    std.debug.print("{}\n", .{val *| 2}); // stops after the limit is reached. //wrapping

    //type coerce
    const small_int: u8 = 25;
    const int: u16 = 255;
    const res: u32 = small_int + int;
    std.debug.print("{}\n", .{res});

    //type Cast
    // all builtin functions are denoted by @
    // the parameter to the intCast should also be in range of the original type.
    const new_val: u32 = @intCast(val);
    std.debug.print("{}\n", .{new_val});

    //type Conversion
    const pi: f64 = 3.141516;
    const int_from_float: u16 = @intFromFloat(pi);
    std.debug.print("{d}{}\n", .{ pi, int_from_float });
    //similar @floatFromInt()
    //

    //Arrays
    //Their length must be known at compile time as length is also a part of type
    //use any to print arrays
    const arr: [5]u8 = [_]u8{ 1, 2, 3, 4, 5 };
    //to create a tuple u need to use dot
    std.debug.print("{any} with length {}\n", .{ arr, arr.len });

    //Specifying the inner array dimension [2]u8 is necessary for Zig to understand the structure and memory layout of the multi-dimensional array.
    //The outer array size can be inferred from the number of elements provided, making the code more concise and readable.
    const matrix: [2][2]u8 = [_][2]u8{ .{ 1, 2 }, .{ 3, 4 } };
    std.debug.print("{any}\n", .{matrix});

    //sentinels are used to specify the end of an tuple
    //[N:V]T => N is the length and V is the value of sentinel. Mostly used as 0 for interacting with C APIs where the length of the tuple is unknown.
    const sentinel: [4:0]u8 = .{ 1, 2, 3, 4 };
    std.debug.print("{any}", .{sentinel});
    std.debug.print("{}\n", .{sentinel[4]});

    // ++ and ** are operations that can be done in arrays.
    // Empty arrays
    _ = [0]u8;
    _ = [_]u8{};

    //booleans
    const true_val: bool = true;
    std.debug.print("{}\n", .{@intFromBool(true_val)});

    std.debug.print("Optionals\n", .{});
    //optionals
    //only optional type in zig can be null
    var not_null: ?u8 = null;
    //you can also use a orelse and provide a default value.
    std.debug.print("{any}\n", .{not_null orelse 8});
    not_null = 5;
    std.debug.print("{any}\n", .{not_null});
    //assert that the value is not null
    std.debug.print("{}\n", .{not_null.?});
}
