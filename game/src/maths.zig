//! The game's maths: sine, cosine, tangent, the exponential and the logarithms.
//!
//! Each is a plain function whose source is in this tree (maths/from_zig, the pinned compiler's own
//! library, carried unchanged by game/tools/carry_maths.py). So the game works out what its source
//! says, the same on every machine.
//!
//! Until 2026-12-06 the game used the builtins (`@sin` and the rest). A builtin hands the question
//! to the compiler, which may join a sine to a cosine, or, where it can see the number at build
//! time, work the answer out itself by another routine. The two routines can differ in the last
//! place, and the compiler does not see the same numbers on every machine: one exponential in
//! law/mix.zig came out a unit apart on the laptop and the handheld
//! (game/results/whole/first-run-2026-12-06.txt; docs/engine.md, "The language", row 6).
//!
//! Use these and never the builtins or the standard library's: `maths.sin(x)`, not `@sin(x)`;
//! `maths.pow`, `maths.atan2` and `maths.asin`, not `std.math`'s; `maths.max`, `maths.min` and
//! `maths.clamp`, not `@max`, `@min` or `std.math.clamp` (see "the greater and the lesser" below).
//! The build refuses the others. Square roots, rounding and `@abs` are exact by their definition
//! and stay builtins. A number written out in the source (a `comptime_float`) is still worked by
//! the compiler, at its full width, once: that is the same on every machine, because it is the same
//! compiler.
//!
//! The move to another language carries exactly these functions across (ROADMAP.md, 0.14).
const z_sin = @import("maths/from_zig/sin.zig");
const z_cos = @import("maths/from_zig/cos.zig");
const z_tan = @import("maths/from_zig/tan.zig");
const z_exp = @import("maths/from_zig/exp.zig");
const z_log = @import("maths/from_zig/log.zig");
const z_log2 = @import("maths/from_zig/log2.zig");
const z_log10 = @import("maths/from_zig/log10.zig");
const z_pow = @import("maths/from_zig/pow.zig");
const z_atan2 = @import("maths/from_zig/atan2.zig");
const z_atan = @import("maths/from_zig/atan.zig");
const z_asin = @import("maths/from_zig/asin.zig");

fn refuse(comptime what: []const u8, comptime T: type) noreturn {
    @compileError("maths." ++ what ++ " takes an f32, an f64 or several abreast, and was given " ++ @typeName(T));
}

/// Several numbers abreast: each lane by the plain function, in order.
inline fn lanes(comptime one32: fn (f32) f32, comptime one64: fn (f64) f64, comptime what: []const u8, x: anytype) @TypeOf(x) {
    const T = @TypeOf(x);
    if (@typeInfo(T) != .vector) refuse(what, T);
    const info = @typeInfo(T).vector;
    const in: [info.len]info.child = x;
    var out: [info.len]info.child = undefined;
    inline for (0..info.len) |i| out[i] = switch (info.child) {
        f32 => one32(in[i]),
        f64 => one64(in[i]),
        else => refuse(what, T),
    };
    return out;
}

pub inline fn sin(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_sin.sin_f32(x),
        f64 => z_sin.sin_f64(x),
        comptime_float => @sin(x),
        else => lanes(z_sin.sin_f32, z_sin.sin_f64, "sin", x),
    };
}

pub inline fn cos(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_cos.cos_f32(x),
        f64 => z_cos.cos_f64(x),
        comptime_float => @cos(x),
        else => lanes(z_cos.cos_f32, z_cos.cos_f64, "cos", x),
    };
}

pub inline fn tan(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_tan.tan_f32(x),
        f64 => z_tan.tan_f64(x),
        comptime_float => @tan(x),
        else => lanes(z_tan.tan_f32, z_tan.tan_f64, "tan", x),
    };
}

pub inline fn exp(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_exp.exp_f32(x),
        f64 => z_exp.exp_f64(x),
        comptime_float => @exp(x),
        else => lanes(z_exp.exp_f32, z_exp.exp_f64, "exp", x),
    };
}

/// The natural logarithm.
pub inline fn log(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_log.log_f32(x),
        f64 => z_log.log_f64(x),
        comptime_float => @log(x),
        else => lanes(z_log.log_f32, z_log.log_f64, "log", x),
    };
}

pub inline fn log2(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_log2.log2_f32(x),
        f64 => z_log2.log2_f64(x),
        comptime_float => @log2(x),
        else => lanes(z_log2.log2_f32, z_log2.log2_f64, "log2", x),
    };
}

pub inline fn log10(x: anytype) @TypeOf(x) {
    return switch (@TypeOf(x)) {
        f32 => z_log10.log10_f32(x),
        f64 => z_log10.log10_f64(x),
        comptime_float => @log10(x),
        else => lanes(z_log10.log10_f32, z_log10.log10_f64, "log10", x),
    };
}

/// `x` to the power `y`, for f32 and f64. (The compiler's own asks for an exponential and a logarithm
/// by the builtins inside itself; the carried one asks this file.)
pub inline fn pow(comptime T: type, x: T, y: T) T {
    return z_pow.pow(T, x, y);
}

/// The angle whose tangent is `y / x`, in the right quarter.
pub inline fn atan2(y: anytype, x: anytype) @TypeOf(x, y) {
    return z_atan2.atan2(y, x);
}

pub inline fn atan(x: anytype) @TypeOf(x) {
    return z_atan.atan(x);
}

pub inline fn asin(x: anytype) @TypeOf(x) {
    return z_asin.asin(x);
}

// ---------------------------------------------------------------- the greater and the lesser
//
// For whole numbers `@max` and `@min` are exact and are passed straight through. For floats the
// builtins leave two things to the machine: which of nought and minus nought is the greater, and
// so what a clamp at nought gives. One rule is written here instead, the standard's own (IEEE
// 754-2019, maximumNumber and minimumNumber): something that is not a number loses to a number,
// and plain nought is greater than minus nought. The handhelds' processor does exactly that in one
// instruction, so there the builtin is used; anywhere else the rule is spelled out. (One case is
// outside the rule: a signalling not-a-number, which no sum makes and the game never holds. The
// handhelds' instruction answers it with a quiet not-a-number; game/tools/maths_check.zig, minmax.)
// (docs/engine.md, "The language", row 9.)

const one_instruction = switch (@import("builtin").cpu.arch) {
    .aarch64, .aarch64_be => true,
    else => false,
};

/// The rule for the greater of two floats, spelled out.
pub fn greater(comptime T: type, a: T, b: T) T {
    if (a != a) return b;
    if (b != b) return a;
    if (a > b) return a;
    if (b > a) return b;
    // the same number, or the two noughts: plain nought is the greater
    return if (std.math.signbit(a)) b else a;
}

/// The rule for the lesser of two floats, spelled out.
pub fn lesser(comptime T: type, a: T, b: T) T {
    if (a != a) return b;
    if (b != b) return a;
    if (a < b) return a;
    if (b < a) return b;
    return if (std.math.signbit(a)) a else b;
}

inline fn abreast(comptime T: type, comptime rule: anytype, a: T, b: T) T {
    const info = @typeInfo(T).vector;
    const x: [info.len]info.child = a;
    const y: [info.len]info.child = b;
    var out: [info.len]info.child = undefined;
    inline for (0..info.len) |i| out[i] = rule(info.child, x[i], y[i]);
    return out;
}

fn spelledOut(comptime T: type) bool {
    if (one_instruction) return false;
    return switch (@typeInfo(T)) {
        .float => true,
        .vector => |v| @typeInfo(v.child) == .float,
        else => false,
    };
}

/// The greater of two numbers. Use this and never `@max`.
pub inline fn max(a: anytype, b: anytype) @TypeOf(@max(a, b)) {
    const T = @TypeOf(@max(a, b));
    if (comptime !spelledOut(T)) return @max(a, b);
    if (@typeInfo(T) == .vector) return abreast(T, greater, a, b);
    return greater(T, a, b);
}

/// The lesser of two numbers. Use this and never `@min`.
pub inline fn min(a: anytype, b: anytype) @TypeOf(@min(a, b)) {
    const T = @TypeOf(@min(a, b));
    if (comptime !spelledOut(T)) return @min(a, b);
    if (@typeInfo(T) == .vector) return abreast(T, lesser, a, b);
    return lesser(T, a, b);
}

/// `v`, kept between `lo` and `hi`. Use this and never the standard library's.
pub inline fn clamp(v: anytype, lo: anytype, hi: anytype) @TypeOf(v, lo, hi) {
    const T = @TypeOf(v, lo, hi);
    if (@typeInfo(T) != .float) return std.math.clamp(v, lo, hi);
    const l: T = lo;
    const h: T = hi;
    std.debug.assert(l <= h);
    return max(l, min(@as(T, v), h));
}

const std = @import("std");

test "maths: the plain functions give what the builtins give when the builtins are not second-guessed" {
    // numbers the compiler cannot see at build time, so each builtin is a call into its own library
    var seed: u32 = 0x9e3779b9;
    for (0..200_000) |_| {
        seed ^= seed << 13;
        seed ^= seed >> 17;
        seed ^= seed << 5;
        var x: f32 = @bitCast(seed);
        std.mem.doNotOptimizeAway(&x);
        if (x != x) continue; // not a number: its bits are its own business
        try std.testing.expectEqual(@as(u32, @bitCast(@sin(x))), @as(u32, @bitCast(sin(x))));
        try std.testing.expectEqual(@as(u32, @bitCast(@cos(x))), @as(u32, @bitCast(cos(x))));
        try std.testing.expectEqual(@as(u32, @bitCast(@exp(x))), @as(u32, @bitCast(exp(x))));
        const p = @abs(x);
        try std.testing.expectEqual(@as(u32, @bitCast(@log(p))), @as(u32, @bitCast(log(p))));
        try std.testing.expectEqual(@as(u32, @bitCast(@log2(p))), @as(u32, @bitCast(log2(p))));
        var d: f64 = @as(f64, x) * 1.0000001;
        std.mem.doNotOptimizeAway(&d);
        try std.testing.expectEqual(@as(u64, @bitCast(@sin(d))), @as(u64, @bitCast(sin(d))));
        try std.testing.expectEqual(@as(u64, @bitCast(@cos(d))), @as(u64, @bitCast(cos(d))));
        try std.testing.expectEqual(@as(u64, @bitCast(@exp(d))), @as(u64, @bitCast(exp(d))));
    }
}

test "maths: the exponential the two machines disagreed on" {
    // law/mix.zig, for a ring of a quarter of a second. Worked at run time by the game's own
    // routine it is 0x3f5b9ba6, on every machine. (The correctly rounded answer is 0x3f5b9ba5,
    // which is what the compiler put in the laptop's build, by its own routine, at build time.)
    var ring: f32 = 0.25;
    std.mem.doNotOptimizeAway(&ring);
    const decay = exp(-(1.0 / 60.0) * 2.3 / ring);
    try std.testing.expectEqual(@as(u32, 0x3f5b9ba6), @as(u32, @bitCast(decay)));
    const seen_at_build_time = exp(@as(f32, -(1.0 / 60.0) * 2.3 / 0.25));
    try std.testing.expectEqual(@as(u32, 0x3f5b9ba6), @as(u32, @bitCast(seen_at_build_time)));
}

test "maths: the carried power, arc tangent and arc sine give what the compiler's library gives" {
    var seed: u32 = 0x1234_5678;
    for (0..200_000) |_| {
        seed ^= seed << 13;
        seed ^= seed >> 17;
        seed ^= seed << 5;
        var a: f32 = @bitCast(seed);
        seed ^= seed << 13;
        seed ^= seed >> 17;
        seed ^= seed << 5;
        var b: f32 = @bitCast(seed);
        std.mem.doNotOptimizeAway(&a);
        std.mem.doNotOptimizeAway(&b);
        if (a != a or b != b) continue;
        try std.testing.expectEqual(@as(u32, @bitCast(std.math.atan2(a, b))), @as(u32, @bitCast(atan2(a, b))));
        try std.testing.expectEqual(@as(u32, @bitCast(std.math.atan(a))), @as(u32, @bitCast(atan(a))));
        // a power is asked of numbers of a sensible size, as the game asks: a stick's push, a ratio
        const x = @abs(a) / (1.0 + @abs(a)) * 4.0;
        const y = b / (1.0 + @abs(b)) * 8.0;
        try std.testing.expectEqual(@as(u32, @bitCast(std.math.pow(f32, x, y))), @as(u32, @bitCast(pow(f32, x, y))));
        const s = a / (1.0 + @abs(a));
        try std.testing.expectEqual(@as(u32, @bitCast(std.math.asin(s))), @as(u32, @bitCast(asin(s))));
        const d: f64 = @as(f64, x) * 1.0000001;
        try std.testing.expectEqual(@as(u64, @bitCast(std.math.pow(f64, d, y))), @as(u64, @bitCast(pow(f64, d, y))));
        try std.testing.expectEqual(@as(u64, @bitCast(std.math.atan2(d, @as(f64, y)))), @as(u64, @bitCast(atan2(d, @as(f64, y)))));
    }
}

test "maths: the greater and the lesser, by the rule" {
    const nan = std.math.nan(f32);
    const cases = [_][2]f32{ .{ 0.0, -0.0 }, .{ -0.0, 0.0 }, .{ 1.0, 2.0 }, .{ -1.0, -2.0 }, .{ nan, 3.0 }, .{ 3.0, nan }, .{ std.math.inf(f32), 1.0 }, .{ -std.math.inf(f32), 1.0 } };
    const want_max = [_]f32{ 0.0, 0.0, 2.0, -1.0, 3.0, 3.0, std.math.inf(f32), 1.0 };
    const want_min = [_]f32{ -0.0, -0.0, 1.0, -2.0, 3.0, 3.0, 1.0, -std.math.inf(f32) };
    for (cases, want_max, want_min) |c, hi, lo| {
        var a = c[0];
        var b = c[1];
        std.mem.doNotOptimizeAway(&a);
        std.mem.doNotOptimizeAway(&b);
        try std.testing.expectEqual(@as(u32, @bitCast(hi)), @as(u32, @bitCast(max(a, b))));
        try std.testing.expectEqual(@as(u32, @bitCast(lo)), @as(u32, @bitCast(min(a, b))));
        try std.testing.expectEqual(@as(u32, @bitCast(hi)), @as(u32, @bitCast(greater(f32, a, b))));
        try std.testing.expectEqual(@as(u32, @bitCast(lo)), @as(u32, @bitCast(lesser(f32, a, b))));
    }
    // a clamp at nought gives plain nought, whichever nought came in
    var z: f32 = -0.0;
    std.mem.doNotOptimizeAway(&z);
    try std.testing.expectEqual(@as(u32, 0), @as(u32, @bitCast(clamp(z, 0.0, 1.0))));
    // whole numbers pass straight through, with the builtin's own narrowing
    var n: u32 = 300;
    std.mem.doNotOptimizeAway(&n);
    try std.testing.expectEqual(u8, @TypeOf(min(n, 255)));
    try std.testing.expectEqual(@as(u8, 255), min(n, 255));
    // four abreast
    const V = @Vector(4, f32);
    var v: V = .{ -0.0, 1.0, -2.0, nan };
    std.mem.doNotOptimizeAway(&v);
    const got: [4]f32 = max(v, @as(V, @splat(0.0)));
    try std.testing.expectEqual([4]u32{ 0, @bitCast(@as(f32, 1.0)), 0, 0 }, @as([4]u32, @bitCast(got)));
}
