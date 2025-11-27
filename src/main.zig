const std = @import("std");
const loops = @import("loops.zig");
const enums = @import("enumsAndUnions.zig");
const pointers = @import("pointers.zig");
const statements = @import("statements.zig");
const functions = @import("functions.zig");
const errors = @import("errors.zig");
const strings = @import("strings.zig");
const cmptime = @import("comptime.zig");
const duckTyping = @import("anytype.zig");
const tests = @import("test.zig");
const memoryAllocator = @import("memoryallocator.zig");
const build_modes = @import("build_modes.zig");

pub fn main() !void {
    // statements.statements();
    // loops.loops();
    // enums.enumsAndUnions();
    //dont know how to handle errors.
    // pointers.pointers();
    // functions.functions();
    // errors.errors() catch unreachable;
    // strings.stringsAndStructs();
    // cmptime.compileTime();
    duckTyping.duckTyping();
    // tests.learnTests();
    // try memoryAllocator.memoryAllocator();
    // try build_modes.build_modes();
}
