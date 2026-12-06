//! The whole world as one number, and as a list of every number in it.
//!
//! `World.fingerprint` sums a chosen few fields. That catches two machines parting, but it does
//! not prove two worlds equal. This walks every field of the world by its type, in the order the
//! fields are written, and after it the two things that shape a step from outside the world: the
//! bench's table and the try-out's switch and tally (docs/engine.md, "The language", rows 1 and
//! 14). Padding is left out, and so is the part of a list that lies past its own count and was
//! never set, so the mark is a function of what the world holds and nothing else.
//!
//! It is what the move to another language is judged by: two builds are the same when this mark
//! is the same after every step. When it is not, `each` lists every number by name, to find which.
//!
//! No platform here.
const std = @import("std");
const maths = @import("../maths.zig");
const world_mod = @import("../world/world.zig");
const World = world_mod.World;
const pools = @import("../world/pools.zig");
const feel = @import("../feel.zig");

/// The lists whose tail is never set: only as many as their count are read.
fn counted(comptime T: type, comptime name: []const u8) ?[]const u8 {
    if (T == World and std.mem.eql(u8, name, "pools")) return "pool_count";
    if (T == pools.Pool and (std.mem.eql(u8, name, "mote_x") or std.mem.eql(u8, name, "mote_z"))) return "motes";
    return null;
}

/// Where the walk is, as words, for a sink that wants names.
const Path = struct {
    text: [240]u8 = undefined,
    len: usize = 0,

    fn get(self: *const Path) []const u8 {
        return self.text[0..self.len];
    }

    /// Add a part, and say how long the path was before, to come back to.
    fn add(self: *Path, part: []const u8) usize {
        const was = self.len;
        const n = maths.min(part.len, self.text.len - self.len);
        @memcpy(self.text[self.len..][0..n], part[0..n]);
        self.len += n;
        return was;
    }

    fn addIndex(self: *Path, i: usize) usize {
        var buf: [24]u8 = undefined;
        const part = std.fmt.bufPrint(&buf, "[{d}]", .{i}) catch "[?]";
        return self.add(part);
    }
};

fn bitsOfInt(x: anytype) u64 {
    return switch (@typeInfo(@TypeOf(x)).int.signedness) {
        .unsigned => @as(u64, x),
        .signed => @bitCast(@as(i64, x)),
    };
}

/// Every number under `v`, in the order it is written, handed to `sink.leaf(path, bits, wide)`.
fn walk(comptime T: type, v: *const T, path: *Path, sink: anytype) void {
    const named = comptime @TypeOf(sink.*).named;
    switch (@typeInfo(T)) {
        .void => {},
        .bool => sink.leaf(path.get(), @intFromBool(v.*), 1),
        .int => |info| sink.leaf(path.get(), bitsOfInt(v.*), info.bits),
        .float => |info| sink.leaf(path.get(), switch (info.bits) {
            32 => @as(u32, @bitCast(v.*)),
            64 => @as(u64, @bitCast(v.*)),
            else => @compileError("a float of a width the mark does not read: " ++ @typeName(T)),
        }, info.bits),
        .@"enum" => |info| sink.leaf(path.get(), bitsOfInt(@intFromEnum(v.*)), @bitSizeOf(info.tag_type)),
        .array => |info| {
            for (v, 0..) |*item, i| {
                const was = if (named) path.addIndex(i) else 0;
                walk(info.child, item, path, sink);
                if (named) path.len = was;
            }
        },
        .vector => |info| {
            const flat: [info.len]info.child = v.*;
            walk([info.len]info.child, &flat, path, sink);
        },
        .optional => |info| {
            if (v.*) |inside| {
                sink.leaf(path.get(), 1, 1);
                walk(info.child, &inside, path, sink);
            } else sink.leaf(path.get(), 0, 1);
        },
        .@"union" => |info| {
            if (info.tag_type == null) @compileError("a union with no tag in the world: " ++ @typeName(T));
            sink.leaf(path.get(), bitsOfInt(@intFromEnum(std.meta.activeTag(v.*))), 16);
            switch (v.*) {
                inline else => |inside| walk(@TypeOf(inside), &inside, path, sink),
            }
        },
        .@"struct" => |info| {
            if (info.layout == .@"packed") {
                const Backing = info.backing_integer.?;
                sink.leaf(path.get(), bitsOfInt(@as(Backing, @bitCast(v.*))), @bitSizeOf(Backing));
                return;
            }
            inline for (info.field_names, info.field_types, info.field_attrs) |name, Field, attrs| {
                if (attrs.@"comptime") continue;
                const was = if (named) path.add("." ++ name) else 0;
                if (comptime counted(T, name)) |count_name| {
                    const items = &@field(v.*, name);
                    const set: usize = maths.min(@as(usize, @intCast(@field(v.*, count_name))), items.len);
                    for (items[0..set], 0..) |*item, i| {
                        const before = if (named) path.addIndex(i) else 0;
                        walk(@TypeOf(item.*), item, path, sink);
                        if (named) path.len = before;
                    }
                } else walk(Field, &@field(v.*, name), path, sink);
                if (named) path.len = was;
            }
        },
        else => @compileError("the mark does not know how to read " ++ @typeName(T)),
    }
}

/// Every number in the world, then the bench's table, then the try-out's switch and tally.
/// `sink` has `pub const named: bool` (does it want the names?) and
/// `pub fn leaf(self, path: []const u8, bits: u64, wide: u16) void`.
pub fn each(w: *const World, sink: anytype) void {
    var path = Path{};
    _ = path.add("world");
    walk(World, w, &path, sink);
    path.len = 0;
    _ = path.add("bench");
    walk(feel.Table, &feel.now, &path, sink);
    path.len = 0;
    _ = path.add("tryout");
    walk(world_mod.Tryout, &world_mod.tryout, &path, sink);
    path.len = 0;
    _ = path.add("chords_tryout");
    walk(bool, &world_mod.chords_tryout, &path, sink);
}

const Sum = struct {
    pub const named = false;
    h: u64 = 0xcbf29ce484222325,
    count: u64 = 0,

    pub fn leaf(self: *Sum, _: []const u8, bits: u64, _: u16) void {
        self.h = (self.h ^ bits) *% 0x100000001b3;
        self.count += 1;
    }
};

/// One number for all of it. Two worlds with the same mark hold the same numbers.
pub fn mark(w: *const World) u64 {
    var sum = Sum{};
    each(w, &sum);
    return sum.h;
}

/// How many numbers the mark is made of.
pub fn count(w: *const World) u64 {
    var sum = Sum{};
    each(w, &sum);
    return sum.count;
}

var test_world: World = undefined;

test "the whole mark: a number changed anywhere changes it, and what was never set does not" {
    feel.reset();
    defer feel.reset();
    const w = &test_world;
    w.* = World.init();
    const before = mark(w);
    try std.testing.expectEqual(before, mark(w));

    // a number the old print reads, and one it does not
    const x = w.hum_x;
    w.hum_x = x + 1.0;
    try std.testing.expect(mark(w) != before);
    w.hum_x = x;
    const last = w.things.len - 1;
    const hz = w.things[last].hz;
    w.things[last].hz = hz + 1.0;
    try std.testing.expect(mark(w) != before);
    w.things[last].hz = hz;
    try std.testing.expectEqual(before, mark(w));

    // the sign of nought is a different number
    const z = w.hum_z;
    w.hum_z = 0.0;
    const plus = mark(w);
    w.hum_z = -0.0;
    try std.testing.expect(mark(w) != plus);
    w.hum_z = z;

    // what shapes a step from outside the world
    feel.now.jump_height += 0.5;
    try std.testing.expect(mark(w) != before);
    feel.reset();
    world_mod.tryout.steps += 1;
    try std.testing.expect(mark(w) != before);
    world_mod.tryout.steps -= 1;
    world_mod.chords_tryout = !world_mod.chords_tryout;
    try std.testing.expect(mark(w) != before);
    world_mod.chords_tryout = !world_mod.chords_tryout;
    try std.testing.expectEqual(before, mark(w));

    // a pool past the count was never set: whatever lies there is not the world
    if (w.pool_count < w.pools.len) {
        @memset(std.mem.asBytes(&w.pools[w.pool_count]), 0x5a);
        try std.testing.expectEqual(before, mark(w));
    }
    try std.testing.expect(count(w) > 1000);
}

test "the whole mark: the same hands make the same world, step for step" {
    feel.reset();
    defer feel.reset();
    const w = &test_world;
    var marks: [240]u64 = undefined;
    for (0..2) |pass| {
        w.* = World.init();
        var cues: [world_mod.max_cues]@import("../sound/sound.zig").Cue = undefined;
        for (0..marks.len) |i| {
            var hands = world_mod.Hands{ .lx = 60 };
            if (i % 60 < 4) hands.buttons |= world_mod.Hands.call;
            _ = w.stepOnce(hands, &cues);
            if (pass == 0) marks[i] = mark(w) else try std.testing.expectEqual(marks[i], mark(w));
        }
    }
}
