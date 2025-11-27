const std = @import("std");

const A = struct {
    fn toString(_: A) []const u8 {
        return "A";
    }
};

const B = struct {
    fn toString(s: []const u8) []const u8 {
        return s;
    }
};

const C = struct {
    const toString: []const u8 = "C";
};

const D = enum {
    a,
    b,
    fn toString(self: D) []const u8 {
        return @tagName(self);
    }
};

fn print(x: anytype) void {
    const T = @TypeOf(x);
    std.debug.print("Type:{}\n", .{T});
    //does it have a declaration "toString"
    if (!@hasDecl(T, "toString")) return;
    //Is it a function
    const decl_type = @TypeOf(@field(T, "toString"));
    if (@typeInfo(decl_type) != .Fn) return;
    //get the arguments
    const args = std.meta.ArgsTuple(decl_type);
    // Examples:
    // - `ArgsTuple(fn () void)` ⇒ `tuple { }`
    // - `ArgsTuple(fn (a: u32) u32)` ⇒ `tuple { u32 }`
    // - `ArgsTuple(fn (a: u32, b: f16) noreturn)` ⇒ `tuple { u32, f16 }`
    inline for (std.meta.fields(args), 0..) |arg, i| {
        std.debug.print("Type:{}\n", .{arg});
        //has a .type
        if (i == 0 and arg.type == T) {
            std.debug.print("toString:{s}\n", .{x.toString()});
        }
    }
}

pub fn duckTyping() void {
    std.debug.print("If it looks like a duck and quacks like a duck,it is a duck\n", .{});
    const a = A{};
    const b = B{};
    const c = C{};
    const d = D.b;
    print(a);
    print(b);
    print(c);
    print(d);
}
