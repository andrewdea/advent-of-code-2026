const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();

    // TODO read the id_list from a file
    const id_list = [_]i32{ 2, 2, 3, 3, 3, 1, 4, 4, 4, 4 };

    // const id_list = [_]i32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };

    var counts = std.AutoHashMap(i32, i32).init(allocator);
    defer counts.deinit();

    for (id_list) |id| {
        const count = try counts.getOrPut(id);
        if (!count.found_existing) count.value_ptr.* = 0;
        count.value_ptr.* += 1;

        std.debug.print("count.value_ptr.*: {d}\n", .{count.value_ptr.*});
    }
    const Pair = struct { count: i32 = 0, id: i32 = 0 };
    // TODO is there a better way to initialize an array of default structs?
    var top = [_]Pair{
        .{ .count = 0, .id = 0 },
        .{ .count = 0, .id = 0 },
        .{ .count = 0, .id = 0 },
    };

    var iterator = counts.iterator();
    // const first = iterator.next().?;
    // top[0] = .{ .count = first.value_ptr.*, .id = first.key_ptr.* };
    // std.debug.print("top[0].id: {d}, top[0].count: {d}\n", .{ top[0].id, top[0].count });
    while (iterator.next()) |entry| {
        const this: Pair = .{ .count = entry.value_ptr.*, .id = entry.key_ptr.* };

        var iter: usize = 0;
        if (this.count > top[iter].count) {
            top[iter] = this;
        }
        iter += 1;
        while (iter < top.len and this.count > top[iter].count) {
            const temp = top[iter];
            top[iter] = this;
            top[iter - 1] = temp;
            iter += 1;
        }
        std.debug.print("id: {d}, count: {d}\n", .{ entry.key_ptr.*, entry.value_ptr.* });

        // if (this.count > top[2].count) {
        //     top[2] = this;
        //     if (this.count > top[1].count) {
        //         top[2] = top[1];
        //         top[1] = this;
        //     }
        //     if (this.count > top[0].count) {
        //         top[1] = top[0];
        //         top[0] = this;
        //     }
        // }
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
