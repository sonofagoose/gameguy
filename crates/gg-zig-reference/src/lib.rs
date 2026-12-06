//! The Zig game's own functions, for the Rust build's tests to be compared with.
//!
//! The move to Rust is proved a function at a time: the Rust and the Zig are handed the same
//! numbers and must hand back the same bits (docs/engine.md, "The language"). This crate is how a
//! Rust test reaches the Zig. Its build script builds game/tools/reference_abi.zig with the pinned
//! compiler. It is a dev-dependency only: nothing in the game links it.
//!
//! Each function here takes numbers and gives a number back, with no memory shared, so each is
//! declared safe to call.

unsafe extern "C" {
    safe fn ggz_exp_f32(x: f32) -> f32;
    safe fn ggz_ldexp_f32(x: f32, n: i32) -> f32;
    safe fn ggz_sin_f32(x: f32) -> f32;
    safe fn ggz_cos_f32(x: f32) -> f32;
    safe fn ggz_tan_f32(x: f32) -> f32;
    safe fn ggz_ldexp_f64(x: f64, n: i32) -> f64;
    safe fn ggz_floor_f64(x: f64) -> f64;
    safe fn ggz_log_f32(x: f32) -> f32;
    safe fn ggz_log2_f32(x: f32) -> f32;
    safe fn ggz_log10_f32(x: f32) -> f32;
    safe fn ggz_sqrt_f32(x: f32) -> f32;
    safe fn ggz_sqrt_f64(x: f64) -> f64;
    safe fn ggz_trunc_f32(x: f32) -> f32;
    safe fn ggz_trunc_f64(x: f64) -> f64;
    safe fn ggz_pow_f32(x: f32, y: f32) -> f32;
}

/// The Zig game's exponential (game/src/maths.zig, `exp`).
pub fn exp_f32(x: f32) -> f32 {
    ggz_exp_f32(x)
}

/// Zig's own scaling by a power of two (`std.math.scalbn`), which its exponential ends with.
pub fn ldexp_f32(x: f32, n: i32) -> f32 {
    ggz_ldexp_f32(x, n)
}

/// The Zig game's sine (game/src/maths.zig, `sin`).
pub fn sin_f32(x: f32) -> f32 {
    ggz_sin_f32(x)
}

/// The Zig game's cosine.
pub fn cos_f32(x: f32) -> f32 {
    ggz_cos_f32(x)
}

/// The Zig game's tangent.
pub fn tan_f32(x: f32) -> f32 {
    ggz_tan_f32(x)
}

/// Zig's own scaling of a double by a power of two.
pub fn ldexp_f64(x: f64, n: i32) -> f64 {
    ggz_ldexp_f64(x, n)
}

/// Zig's `@floor` of a double.
pub fn floor_f64(x: f64) -> f64 {
    ggz_floor_f64(x)
}

/// The Zig game's natural logarithm.
pub fn log_f32(x: f32) -> f32 {
    ggz_log_f32(x)
}

/// The Zig game's logarithm to the base two.
pub fn log2_f32(x: f32) -> f32 {
    ggz_log2_f32(x)
}

/// The Zig game's logarithm to the base ten.
pub fn log10_f32(x: f32) -> f32 {
    ggz_log10_f32(x)
}

/// Zig's `@sqrt` of an f32: the processor's own.
pub fn sqrt_f32(x: f32) -> f32 {
    ggz_sqrt_f32(x)
}

/// Zig's `@sqrt` of a double.
pub fn sqrt_f64(x: f64) -> f64 {
    ggz_sqrt_f64(x)
}

/// Zig's `@trunc` of an f32.
pub fn trunc_f32(x: f32) -> f32 {
    ggz_trunc_f32(x)
}

/// Zig's `@trunc` of a double.
pub fn trunc_f64(x: f64) -> f64 {
    ggz_trunc_f64(x)
}

/// The Zig game's power (game/src/maths.zig, `pow`).
pub fn pow_f32(x: f32, y: f32) -> f32 {
    ggz_pow_f32(x, y)
}
