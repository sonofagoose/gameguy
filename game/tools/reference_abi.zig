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
