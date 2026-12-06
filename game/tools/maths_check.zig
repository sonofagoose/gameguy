//! Is each of the game's plain maths functions (src/maths.zig) the compiler's own builtin, for every
//! f32 there is, and for a great many f64?
//!
//! The game stopped calling the builtins on 2026-12-06, because the compiler may answer one its own
//! way at build time. Here every number is made at run time, where a builtin can only call the
//! compiler's own library, so the two must agree in every bit. They are the same source: this
//! proves the carrying did not change it, and that taking the builtins out moved nothing but what
//! the compiler had second-guessed.
//!
//!   zig build-exe -O ReleaseSafe --dep rules -Mroot=tools/maths_check.zig -Mrules=src/rules.zig -lc
//!   maths-check sin      every one of the 4,294,967,296 f32 patterns through sin, both ways
//!   maths-check sin64    2,147,483,648 f64 patterns, spread over all of them, through sin
//!   (and cos, tan, exp, log, log2, log10)
//!   maths-check minmax   this machine's own @max and @min against the written rule
const std = @import("std");
const rules = @import("rules");
const maths = rules.maths;

const Which = enum { sin, cos, tan, exp, log, log2, log10 };

fn plain(comptime w: Which, x: anytype) @TypeOf(x) {
    return switch (w) {
        .sin => maths.sin(x),
        .cos => maths.cos(x),
        .tan => maths.tan(x),
        .exp => maths.exp(x),
        .log => maths.log(x),
        .log2 => maths.log2(x),
        .log10 => maths.log10(x),
    };
}

fn builtin(comptime w: Which, x: anytype) @TypeOf(x) {
    return switch (w) {
        .sin => @sin(x),
        .cos => @cos(x),
        .tan => @tan(x),
        .exp => @exp(x),
        .log => @log(x),
        .log2 => @log2(x),
        .log10 => @log10(x),
    };
}

fn every32(comptime w: Which) u64 {
    var wrong: u64 = 0;
    var bits: u32 = 0;
    while (true) {
        const x: f32 = @bitCast(bits);
        const a: u32 = @bitCast(plain(w, x));
        const b: u32 = @bitCast(builtin(w, x));
        if (a != b) {
            if (wrong < 8) std.debug.print("   {s}({x:0>8}): plain {x:0>8}, builtin {x:0>8}\n", .{ @tagName(w), bits, a, b });
            wrong += 1;
        }
        if (bits == 0xffff_ffff) break;
        bits += 1;
    }
    return wrong;
}

fn many64(comptime w: Which) u64 {
    var wrong: u64 = 0;
    var s: u64 = 0x9e37_79b9_7f4a_7c15;
    var n: u64 = 0;
    while (n < 1 << 31) : (n += 1) {
        s ^= s >> 12;
        s ^= s << 25;
        s ^= s >> 27;
        const bits = s *% 0x2545_f491_4f6c_dd1d;
        const x: f64 = @bitCast(bits);
        const a: u64 = @bitCast(plain(w, x));
        const b: u64 = @bitCast(builtin(w, x));
        if (a != b) {
            if (wrong < 8) std.debug.print("   {s}({x:0>16}): plain {x:0>16}, builtin {x:0>16}\n", .{ @tagName(w), bits, a, b });
            wrong += 1;
        }
    }
    return wrong;
}

/// Does this machine's own `@max` and `@min` keep the written rule (src/maths.zig, "the greater and
/// the lesser")? On the handhelds' processor they are used as they are, so there the answer must be
/// yes. Elsewhere the rule is spelled out, and this says what the builtin would have done.
fn signalling(x: f32) bool {
    const bits: u32 = @bitCast(x);
    return bits & 0x7f80_0000 == 0x7f80_0000 and bits & 0x007f_ffff != 0 and bits & 0x0040_0000 == 0;
}

var left_out: u64 = 0;

fn minmax() u64 {
    const specials = [_]f32{ 0.0, -0.0, 1.0, -1.0, std.math.inf(f32), -std.math.inf(f32), std.math.nan(f32), std.math.floatMin(f32), -std.math.floatMin(f32), std.math.floatMax(f32), 1.0e-45, -1.0e-45 };
    var wrong: u64 = 0;
    var s: u64 = 0x9e37_79b9_7f4a_7c15;
    var n: u64 = 0;
    const tries: u64 = (1 << 28) + specials.len * specials.len;
    while (n < tries) : (n += 1) {
        var a: f32 = undefined;
        var b: f32 = undefined;
        if (n < specials.len * specials.len) {
            a = specials[n / specials.len];
            b = specials[n % specials.len];
        } else {
            s ^= s >> 12;
            s ^= s << 25;
            s ^= s >> 27;
            const bits = s *% 0x2545_f491_4f6c_dd1d;
            a = @bitCast(@as(u32, @truncate(bits)));
            b = @bitCast(@as(u32, @truncate(bits >> 32)));
        }
        // A signalling not-a-number is left out. No sum makes one: they come only from bits put
        // there by hand. The handhelds' instruction answers one with a quiet not-a-number, where
        // the rule lets the number win, and the game never meets the case.
        if (signalling(a) or signalling(b)) {
            left_out += 1;
            continue;
        }
        std.mem.doNotOptimizeAway(&a);
        std.mem.doNotOptimizeAway(&b);
        const pairs = [2][2]f32{ .{ @max(a, b), maths.greater(f32, a, b) }, .{ @min(a, b), maths.lesser(f32, a, b) } };
        for (pairs, 0..) |pair, which| {
            const both_not_numbers = pair[0] != pair[0] and pair[1] != pair[1];
            if (!both_not_numbers and @as(u32, @bitCast(pair[0])) != @as(u32, @bitCast(pair[1]))) {
                if (wrong < 8) std.debug.print("   {s}({x:0>8}, {x:0>8}): the machine {x:0>8}, the rule {x:0>8}\n", .{ if (which == 0) "max" else "min", @as(u32, @bitCast(a)), @as(u32, @bitCast(b)), @as(u32, @bitCast(pair[0])), @as(u32, @bitCast(pair[1])) });
                wrong += 1;
            }
        }
    }
    return wrong;
}

pub export fn main(argc: c_int, argv: [*][*:0]u8) c_int {
    if (argc > 1 and std.mem.eql(u8, std.mem.span(argv[1]), "minmax")) {
        const wrong = minmax();
        std.debug.print("minmax: {d} pairs of f32 ({d} more with a signalling not-a-number left out), {d} where this machine's own @max or @min is not the rule's\n", .{ (1 << 28) + 144 - left_out, left_out, wrong });
        return if (wrong == 0) 0 else 1;
    }
    if (argc < 2) {
        std.debug.print("maths-check sin|cos|tan|exp|log|log2|log10, or the same with 64 after it\n", .{});
        return 2;
    }
    const word = std.mem.span(argv[1]);
    inline for (comptime std.enums.values(Which)) |w| {
        if (std.mem.eql(u8, word, @tagName(w))) {
            const wrong = every32(w);
            std.debug.print("{s}: every f32, {d} differ\n", .{ @tagName(w), wrong });
            return if (wrong == 0) 0 else 1;
        }
        if (std.mem.eql(u8, word, @tagName(w) ++ "64")) {
            const wrong = many64(w);
            std.debug.print("{s}64: 2147483648 f64, {d} differ\n", .{ @tagName(w), wrong });
            return if (wrong == 0) 0 else 1;
        }
    }
    std.debug.print("maths-check: no such function: {s}\n", .{word});
    return 2;
}
