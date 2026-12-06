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

/// A double made a whole number, toward nought (Zig's `@intFromFloat` to an `i32`).
#[inline]
pub(crate) fn i32_from_f64(x: f64) -> i32 {
    assert!(x > -2_147_483_649.0_f64 && x < 2_147_483_648.0_f64, "a double that is no i32");
    x as i32
}

/// A whole number made a double: exact.
#[inline]
pub(crate) fn f64_from_i32(k: i32) -> f64 {
    f64::from(k)
}

/// A double made a float, to the nearest (Zig's `@floatCast`).
#[inline]
pub(crate) fn f32_from_f64(x: f64) -> f32 {
    x as f32
}

/// A double with nothing after its point, toward nought, for a number smaller than two to the 63.
#[inline]
pub(crate) fn trunc_small_f64(x: f64) -> f64 {
    debug_assert!(x.abs() < 9_223_372_036_854_775_808.0_f64);
    (x as i64) as f64
}

/// Zig's `@intCast` from an `i32` to a place in a list.
#[inline]
pub(crate) fn index(v: i32) -> usize {
    usize::try_from(v).expect("a place in a list that is below nought")
}

/// Zig's `@intCast` from a `u64` to an `i32`.
#[inline]
pub(crate) fn i32_from_u64(v: u64) -> i32 {
    i32::try_from(v).expect("a u64 that is no i32")
}

/// Zig's `@intCast` from an `i32` to a `u64`.
#[inline]
pub(crate) fn u64_from_i32(v: i32) -> u64 {
    u64::try_from(v).expect("an i32 that is no u64")
}

/// How far to shift a `u64`: Zig's `@intCast` to a `u6`, which stops at 64 and over.
#[inline]
pub(crate) fn shift_u64(v: i32) -> u32 {
    let s = u32_from_i32(v);
    assert!(s < 64, "a shift of a u64 by 64 or more");
    s
}

/// A double made a whole number, toward nought (Zig's `@intFromFloat` to an `i64`).
#[inline]
pub(crate) fn i64_from_f64(x: f64) -> i64 {
    assert!((-9_223_372_036_854_775_808.0_f64..9_223_372_036_854_775_808.0_f64).contains(&x), "a double that is no i64");
    x as i64
}
