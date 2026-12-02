// THOUGHTS AND LESSONS LEARNED:
//
// On Zig:
// Documentation for the new Io interface seemed a bit confusing and
// hard to come by up-to-date information. Bit frustrating that
// something as simple as 'reading a file line by line' turned out so
// hard to implement.
// I appreciate the amount of low-level control that the language
// allows.
// It is sometimes hard to figure out the most idiomatic + optimal way
// to do simple things, like initializing an array of default structs
// (given that I've defined the default values for each field, I
// should be able to simply initialize an array by specifying its
// size?)
//
// On the problem/algorithm:
// BIG O: O(n), where n is the size of the input id_list
// steps:
// iterate through input id_list
//      map each id to its count
//              (if new to map, set count to 1;
//              if already in map, increment count)
// initialize an array of 3 id-count pairs (with _minimal_ value)
// iterate through map
//      if id has _higher_ count than the bottom 3rd pair in the
//      array,
//              put this new pair at the bottom of the array
//              while this bottom pair has higher count than the one
//              right above it,
//                      swap the bottom and the one above it
//                      move up the array
// result = multiply each id in the array of pairs

const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();

    // TODO read the id_list from a file
    // const id_list = [_]i32{ 2, 2, 3, 3, 3, 1, 4, 4, 4, 4 };

    // reading from file
    const filename = "day1_input.txt";
    const io = init.io;
    const file = try Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);
    // TODO it should actually be possible to get the size of the file
    // and use to determine the size of the buffer and the array
    var read_buf: [4096]u8 = undefined;
    var file_reader = file.reader(io, &read_buf);
    const reader = &file_reader.interface;
    var line_no: usize = 1;
    var id_list: std.ArrayList(i32) = .empty;
    while (try reader.takeDelimiter('\n')) |line| {
        // std.debug.print("{d}: '{s}'. Type of line: {}\n", .{ line_no, line, @TypeOf(line) });
        line_no += 1;
        const integer = try std.fmt.parseInt(i32, line, 10);
        try id_list.append(allocator, integer);
    }

    // const id_list = [_]i32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };

    var counts = std.AutoHashMap(i32, i32).init(allocator);
    defer counts.deinit();

    for (id_list.items) |id| {
        const count = try counts.getOrPut(id);
        if (!count.found_existing) count.value_ptr.* = 0;
        count.value_ptr.* += 1;

        // std.debug.print("count.value_ptr.*: {d}\n", .{count.value_ptr.*});
    }
    const Pair = struct { count: i32 = 0, id: i32 = 0 };
    // TODO is there a better way to initialize an array of default structs?
    var top = [_]Pair{
        .{ .count = std.math.maxInt(i32), .id = 0 },
        .{ .count = std.math.maxInt(i32), .id = 0 },
        .{ .count = std.math.maxInt(i32), .id = 0 },
    };

    // iterate through the hash map
    var iterator = counts.iterator();
    while (iterator.next()) |entry| {

        // for every entry:
        // if its count is larger than the counts we have in our top
        // array, insert this entry at the proper spot in the array
        const this: Pair = .{ .count = entry.value_ptr.*, .id = entry.key_ptr.* };
        // special case: the bottom of the array can be fully removed
        var iter: usize = 0;
        if (this.count < top[iter].count) {
            top[iter] = this;
        }
        iter += 1;
        // for the rest of the array, we swap the existing pair and
        // the new pair
        while (iter < top.len and this.count < top[iter].count) {
            const temp = top[iter];
            top[iter] = this;
            top[iter - 1] = temp;
            iter += 1;
        }
        // std.debug.print("id: {d}, count: {d}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    }

    std.debug.print("\n\ntop 3:\n", .{});
    for (top) |pair| {
        std.debug.print("id: {d}, count: {d}\n", .{ pair.id, pair.count });
    }

    const result = top[0].id * top[1].id * top[2].id;
    std.debug.print("\n\nresult: {d}\n", .{result});

    // scribbled notes:

    // single-pass approach:
    // initiate a HashMap
    // iterate through the id_list once
    // for each integer, check if it's already in the HashMap
    // if yes, increment its value (count)
    // if not, add it to the HashMap with a value (count) of 1
    // after having iterated through the whole list, iterate through the
    // map once to find the three integers with the highest count
    // (can also iterate three times, with a single counter each time)

    // memory-saving approach:
    // iterate through the list multiple times.
    // each time, you start at the first index,
    // remove the value at the first index and any other value that
    // matches it. Separately, keep track of the top 3 value-count
    // pairs.
    // keep going until the length of the top 3rd most frequent value
    // is more than the length of the remaining list.

}
