//! The Zig game's own functions, with C names, for the Rust build's tests to call.
//!
//! The move to Rust (docs/engine.md, "The language"; ROADMAP.md, 0.14 on) is proved a function at a
//! time: the Rust and the Zig are given the same numbers and must give back the same bits. This
//! file is how the Rust tests reach the Zig. It is built into a library by the build script of
//! crates/gg-zig-reference and linked into tests only. Nothing in either game calls it.
//!
//! Every name starts `ggz_`. A function is added here when its Rust twin is written.
const rules = @import("rules");
const maths = rules.maths;
const std = @import("std");

export fn ggz_exp_f32(x: f32) f32 {
    return maths.exp(x);
}

/// The standard library's scaling by a power of two, which the exponential ends with.
export fn ggz_ldexp_f32(x: f32, n: i32) f32 {
    return std.math.scalbn(x, n);
}

export fn ggz_sin_f32(x: f32) f32 {
    return maths.sin(x);
}

export fn ggz_cos_f32(x: f32) f32 {
    return maths.cos(x);
}

export fn ggz_tan_f32(x: f32) f32 {
    return maths.tan(x);
}

export fn ggz_ldexp_f64(x: f64, n: i32) f64 {
    return std.math.scalbn(x, n);
}

/// The builtin: exact by its definition, and here so the Rust's own floor can be held to it.
export fn ggz_floor_f64(x: f64) f64 {
    return @floor(x);
}

export fn ggz_log_f32(x: f32) f32 {
    return maths.log(x);
}

export fn ggz_log2_f32(x: f32) f32 {
    return maths.log2(x);
}

export fn ggz_log10_f32(x: f32) f32 {
    return maths.log10(x);
}

/// The builtins that are exact by their definition: the Rust's own are held to them.
export fn ggz_sqrt_f32(x: f32) f32 {
    return @sqrt(x);
}

export fn ggz_sqrt_f64(x: f64) f64 {
    return @sqrt(x);
}

export fn ggz_trunc_f32(x: f32) f32 {
    return @trunc(x);
}

export fn ggz_trunc_f64(x: f64) f64 {
    return @trunc(x);
}

export fn ggz_pow_f32(x: f32, y: f32) f32 {
    return maths.pow(f32, x, y);
}
