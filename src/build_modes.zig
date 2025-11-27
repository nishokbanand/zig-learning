const std = @import("std");
const List = @import("memoryallocator.zig").List;
pub fn build_modes() !void {
    //-Doptimize -> by default zig build is in debug mode and then there are releaseSafe, releaseFast, releaseSmall.
    //Runtime safety is only in debug and releaseSafe.
    //releaseSafe and releaseFast => optimizes in speed and releaseSmall optimizes in size.(used for wasm)
    std.debug.print("From build_modes\n", .{});
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    // the deallocation of gpa generally frees all metadata, some internal strctures that the allocator uses to keep track of memory etc.
    defer std.debug.print("{}\n", .{gpa.deinit()});
    var loggingalloc = std.heap.loggingAllocator(gpa.allocator());
    const allocator = loggingalloc.allocator();
    var list = try List(usize).init(allocator, 42);
    defer list.deinit();
    try list.append(10);
    try list.append(20);
    std.log.info("log.info {?}", .{list.lookup(20)});
    std.debug.print("debug.print {?}\n", .{list.lookup(10)});
}
