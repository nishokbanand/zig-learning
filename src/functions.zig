const std = @import("std");

//noreturn
fn nevereturn() noreturn {
    @panic("no return");
}

//if a function is never called, it is not evaluated.
fn notused() void {
    @compileError("not used");
}

//an extern function is linked in from an external object file.
// to link the c file to the zig code:
//1)Compile the C Code:
//  gcc -c example.c -o example.o
//2)Compile and Link the Zig Code:
//  zig build-exe main.zig example.o
//3)Run the Executable:
//  ./main
//  extern "c" means that the function follows c convention
extern "c" fn atan2(a: f64, b: f64) f64;

//export functions are made to use in the generated object file.
export fn mul(a: u8, b: u8) u32 {
    return a * b;
}

//function parameters are constant in nature. If u wanna change it, pass it as pointer.
fn add(num: *u8) void {
    num.* += 1;
}

//you can also "inline"/substitute a function (not necessary).
inline fn getnum() u8 {
    return 48;
}

//a 'pub' function can be imported into other namespace.
//namespace is a logical grouping/container to hold things.
pub fn functions() void {
    std.debug.print("From Functions...\n", .{});
    const result = atan2(5, 6);
    std.debug.print("{}\n", .{result});
    // nevereturn();
    var num: u8 = 10;
    add(&num);
    std.debug.print("{}\n", .{num});
    std.debug.print("{}\n", .{@TypeOf(getnum)});
}
