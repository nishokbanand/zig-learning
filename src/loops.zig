const std = @import("std");

pub fn loops() void {
    std.debug.print("from loops\n", .{});
    const byte: ?u8 = 5;
    //if statement takes in an optional type and you can retrieve the payload via pipe.
    //can use _ to avoid payload
    if (byte) |b| {
        std.debug.print("{}\n", .{b});
    } else {
        std.debug.print("nothing", .{});
    }
    //only optionals can be compared to null.
    //if statements can also be used as expression.
    //if statement always needs a () when it is used as an expression {} not allowed.
    //To handle optional values in Zig, you must use the |b| syntax to unwrap the value.
    //This ensures that the optional value is correctly handled, and an alternative value is provided if the optional value is not present
    //good
    var new_byte = if (byte) |b| b else 20;
    new_byte = if (byte) |b|
        b
    else
        50;
    //bad
    // new_byte = if (byte)
    //     100
    // else
    //     50;
    std.debug.print("{}\n", .{new_byte});

    //blocks
    // {
    //     const x: u8 = 100;
    //     std.debug.print("{}", .{x});
    // }
    //can't use since it is block scoped.
    // std.debug.print("{}\n", .{x});

    //blocks can also be used as expression
    //break statements are used to return values;
    //breaks can only be used in loops so you make the block named and that works!
    const val = blk: {
        const y = 100;
        const z = 100;
        break :blk y + z;
    };
    std.debug.print("{}\n", .{val});

    //switch cases:
    //needs to be exhaustive.
    const x = 10;
    switch (x) {
        //Range is inclusive of both start and end value.
        0...10 => std.debug.print("less than 10:\n", .{}),
        // can unwrap value.
        11...20 => |n| std.debug.print("between 10 and 20: {}\n", .{n}),
        //use blocks for complex expression
        blk: {
            const y = 100;
            const z = 100;
            break :blk y + z;
        } => |value| std.debug.print("{}\n", .{value}),
        //blocks are also used for complex prongs.
        55 => {
            const z = 10;
            const zz = 20;
            std.debug.print("{}\n", .{z + zz});
        },
        //default
        else => std.debug.print("None of the above", .{}),
    }
    //switch can also be used as expression
    const swtich_val = switch (x) {
        10 => 100,
        else => 200,
    };
    std.debug.print("{}\n", .{swtich_val});

    //for loops
    const items: [3][]const u8 = .{ "apple", "mango", "oragen" };
    std.debug.print("Type of {}\n", .{@TypeOf(items)});
    for (items, 0..3) |item, index| {
        std.debug.print("{c} {}\n", .{ item, index });
    }

    for (0..2) |index| {
        std.debug.print("{c} {}\n", .{ items[index], index });
    }
    //break and continue.
    var sum: u8 = 0;
    // var result = 0;
    for (0..10) |_| {
        std.debug.print("{}\n", .{sum});
        sum += 2;
        if (sum == 4) continue;
        if (sum == 6) break;
    }
    //u can also u blocks
    outer: for (0..10) |_| {
        for (0..2) |_| {
            sum -= 2;
            if (sum == 4) break :outer;
        }
    }
    std.debug.print("{}\n", .{sum});
    //u can also use it as expressions when combined with else (as the break statement maynot be hit).
    const new_val = for (0..10) |_| {
        sum *= 2;
        if (sum == 8) break sum;
    } else 100;
    std.debug.print("{}\n", .{new_val});
    // u can iterate through a multiple arrays (if they are all of same size) !!!.
    var yellow: usize = 0;
    for (0..2, 0..2, 0..2) |a, b, c| {
        //a,b,c are all usize.
        std.debug.print("Type :{}\n", .{@TypeOf(a)});
        yellow = a + b + c;
    }
    std.debug.print("{}\n", .{yellow});
    var num_array: [4]u8 = [_]u8{ 1, 2, 3, 4 };
    //while iterating through a fixed array, u would use &num_array as it is a reference to the whole array,
    //while iterating through a slice, you would pass the num_array iteself as &num_array will be a reference to the slice. as slice is just a fat pointer.
    // for (&num_array) |vali| {
    //     //here vali is a constant and a copy/slice of the original array !!!.
    //     vali *= 2;
    //     std.debug.print("{}", .{vali});
    //     // vali.* *= 2;
    // }
    for (&num_array) |*vali| {
        //here vali is a pointer and can be modified.
        vali.* *= 2;
        std.debug.print("{}", .{vali.*});
    }
    std.debug.print("{any}", .{num_array});

    //an expression
    const null_array = [_]?u8{ 1, 2, 3, null, null };
    const justnums = for (null_array, 0..null_array.len) |value, index| {
        if (value == null) break null_array[0..index];
    } else null_array[0..null_array.len];
    std.debug.print("{any}\n", .{justnums});

    //while loop:
    //basic
    var i: u8 = 0;
    while (i < 4) {
        i += 1;
    }
    std.debug.print("{}\n", .{i});
    //with continue expression.
    i = 0;
    while (i < 4) : (i += 1) {
        std.debug.print("{}\n", .{i});
    }
    //continue expression can also be a block.
    i = 0;
    var j: u8 = 0;
    while (i < 100) : ({
        i += 10;
        j += 20;
    }) {
        std.debug.print("{},{}; ", .{ i, j });
    }
    std.debug.print("\n", .{});
    //similar to for while can also be used with blocks and as expressions.
    //block
    i = 0;
    j = 0;
    outer: while (i < 100) : (i += 10) {
        while (j < 100) : (j += 20) {
            if (j == 40) break :outer;
        }
    }
    //expressions
    i = 0;
    j = 0;
    const while_exp = while (i < 10) : (i += 5) {
        if (i == 5) break i;
    } else 100;
    std.debug.print("{}\n", .{while_exp});
}
