const std = @import("std");

//errorsets are like enums
const Inputerror = error{
    EmptyInput,
};

const NumError = error{
    InvalidCharacter,
    Overflow,
};

//u can create a new error set by union.
const ParseError = Inputerror || NumError;

//std.fmt.ParseInt returns ParseIntError!u8. See the fn to know why we used specific errors.
fn parse(str: []const u8) ParseError!u8 {
    if (str.len == 0) return error.EmptyInput;
    return std.fmt.parseInt(u8, str, 10);
}

//when !T is mentioned, it is inferred as anyerror.
pub fn errors() anyerror!void {
    std.debug.print("From Errors\n", .{});
    const input = "123";
    // u can catch a error and return a value;
    const result = parse(input) catch 42;
    std.debug.print("Value {} Type : {}\n", .{ result, @TypeOf(result) });
    // u can also catch an error and assign it to constant an error;
    const empty_input = "";
    const new_result: ParseError!u8 = parse(empty_input) catch |err| err;
    //{!} used to print error unions explicitly.
    const invalid_input = "abc";
    std.debug.print("{!} Type :{}\n", .{ new_result, @TypeOf(new_result) });
    // u can also use a switch statement with a catch;
    const new_result_2 = parse(invalid_input) catch |err| switch (err) {
        error.EmptyInput => blk: {
            std.debug.print("Empty Input \n", .{});
            break :blk 123;
        },
        else => err,
    };
    std.debug.print("{!} Type:{}\n", .{ new_result_2, @TypeOf(new_result_2) });
    // u can also catch an error and return it to the caller. This will return it to main.!!
    // const new_result_3 = parse(invalid_input) catch |err| return err;
    //this can be replaced by.
    // const new_result_3_ver2 = try parse(invalid_input);

    //loops can also handle errors.
    if (parse(input)) |num| {
        std.debug.print("{}\n", .{num});
    } else |err| {
        std.debug.print("{!}", .{err});
    }
    while (count()) |num| {
        std.debug.print("{}\n", .{num});
    } else |err| {
        std.debug.print("{!}", .{err});
    }
}
var countdown: usize = 3;
fn count() !usize {
    return if (countdown == 0) error.ReachedZero else blk: {
        countdown -= 1;
        break :blk countdown;
    };
}
