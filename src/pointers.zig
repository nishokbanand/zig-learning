const std = @import("std");
pub fn pointers() void {
    std.debug.print("From Pointers\n", .{});
    //single item pointers.
    //pointer size is always usize. Typically 8 bytes in a 64 bit arch.
    const a: u8 = 100;
    const a_ptr: *const u8 = &a;
    // a_ptr.* += 1;
    std.debug.print("{}\n", .{a_ptr});
    //there is a difference in const pointer and pointer to a const.
    //if the pointer is pointing to a const, you can't change the underlying value.
    //Also if the pointer itself is a constant, you can't reassign it anything.
    //use a variable pointer if you wanna reassign the pointer to point to something else further down.
    var b: u8 = 10;
    const b_ptr: *u8 = &b;
    std.debug.print("{}\n", .{b_ptr.*});
    //can do this since this is a variable pointer.
    //also a *const u8 can point to a *u8 but not vice versa as zig allows more restriction than lesser.
    var c_ptr = a_ptr;
    std.debug.print("{} \n", .{@TypeOf(c_ptr)});
    c_ptr = b_ptr;
    std.debug.print("{}\n", .{@TypeOf(c_ptr)});

    //multi item pointers.
    //Generally used when the length of the item is not known at COMPILE TIME!!!.
    //u can use index operator to access elements.
    var array = [_]u8{ 1, 2, 3, 4 };
    var mlt_ptr: [*]u8 = &array;
    std.debug.print("Multi :{} ,  Type: {}\n", .{ mlt_ptr[0], @TypeOf(mlt_ptr) });
    //u can do pointer arithmetics.
    mlt_ptr += 1;
    std.debug.print("{}", .{mlt_ptr[0]});

    //pointer to an array used when the length of sequence is fixed and know at COMPILE TIME.
    const arr_ptr: *[4]u8 = &array;
    std.debug.print("Array_ptr :{any} ,  Type: {}\n", .{ arr_ptr[0], @TypeOf(arr_ptr) });
    //you can't do any pointer arithmentics
    // arr_ptr += 1;
    std.debug.print("Array_ptr :{} ,  Type: {}\n", .{ arr_ptr[0], arr_ptr.len });

    //sentinel pointers.
    //its just a multi item pointer that has sentinel value at last.
    const sen_array: [3:0]u8 = [3:0]u8{ 1, 2, 3 };
    std.debug.print("{}", .{sen_array[3]});
    std.debug.print("Sen array :{any} ,  Type: {}\n", .{ sen_array, @TypeOf(sen_array) });
    //pointer that moves till it encounters the sentinel value
    const sen_pointer: [*:0]const u8 = &sen_array;
    //has length and stuff ,use which is needed.
    // const sen_pointer: *const [3:0]u8 = &sen_array;
    std.debug.print("Sen pointer :{any} ,  Type: {}\n", .{ sen_pointer[3], @TypeOf(sen_pointer) });

    //u can use std functions like
    const ptr: *u8 = @ptrFromInt(b);
    std.debug.print("Pointer {*}\n", .{ptr});
    const val = @intFromPtr(ptr);
    std.debug.print("Value {}\n", .{val});
    //

    //null pointers can only be used if the type is Optional.
    //size of an optinal pointer is the same as normal pointer !!!.
    const null_ptr: ?*u8 = b_ptr;
    std.debug.print("Null pointer :{}\n", .{null_ptr.?.*});

    //slices are called fat pointers because they contain a pointer and length.
    //slices unlike go, u cannot change the length of a slice by append.
    //slices here are just a view into the memory. Here you need ArrayList to achieve the same.
    //slices are a struct {ptr , len}
    //ptr has the address and u can have the array at the variable itself
    const slice: []u8 = &array;
    std.debug.print("{any} Type {} Length :{} \n", .{ slice.ptr, @TypeOf(slice), slice.len });
    //u can force a slice by specifying the type or using runtime vars. (since we know that variables are known at runtime)
    var start: u8 = 0;
    start = 1;
    const run_slice = array[start..];
    std.debug.print("Run SLice: {any} Type {} Length :{} \n", .{ run_slice.ptr, @TypeOf(run_slice), run_slice.len });
    //double slicing : slices twice
    const new_slice = array[start..][2..];
    std.debug.print("new SLice: {any} Type {} Length :{} \n", .{ new_slice, @TypeOf(new_slice), new_slice.len });
}
