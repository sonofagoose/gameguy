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
//! `maths.pow`, `maths.atan2` and `maths.asin`, not `std.math`'s. Square roots, rounding, `@abs`,
//! `@min` and `@max` are exact by their definition and stay builtins. A number written out in the
//! source (a `comptime_float`) is still worked by the compiler, at its full width, once: that is
//! the same on every machine, because it is the same compiler.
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
