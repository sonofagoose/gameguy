//! One kind of number made another, stopping where the Zig game stops.
//!
//! The Zig is built to stop the program when a number does not fit where it is put
//! (`@intFromFloat`, `@intCast`). Rust's `as` never stops: it pins, wraps or drops bits. So `as` is
//! written only in this file, behind a check, and the lint refuses it everywhere else.
#![allow(clippy::as_conversions)]

/// A float made a whole number, toward nought (Zig's `@intFromFloat` to an `i32`).
#[inline]
pub(crate) fn i32_from_f32(x: f32) -> i32 {
    assert!((-2_147_483_648.0_f32..2_147_483_648.0_f32).contains(&x), "a float that is no i32");
    x as i32
}

/// A whole number made a float, to the nearest (Zig's `@floatFromInt`).
#[inline]
pub(crate) fn f32_from_i32(k: i32) -> f32 {
    k as f32
}

/// Zig's `@intCast` from a `u32` to an `i32`.
#[inline]
pub(crate) fn i32_from_u32(v: u32) -> i32 {
    i32::try_from(v).expect("a u32 that is no i32")
}

/// Zig's `@intCast` from an `i32` to a `u32`.
#[inline]
pub(crate) fn u32_from_i32(v: i32) -> u32 {
    u32::try_from(v).expect("an i32 that is no u32")
}

/// How far to shift a `u32`: Zig's `@intCast` to a `u5`, which stops at 32 and over.
#[inline]
pub(crate) fn shift_u32(v: i32) -> u32 {
    let s = u32_from_i32(v);
    assert!(s < 32, "a shift of a u32 by 32 or more");
    s
}
