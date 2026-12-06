//! The game's maths: plain functions that give the same bits on every machine.
//!
//! Each function here is the Zig game's own (game/src/maths.zig, over the routines in
//! game/src/maths/from_zig), carried across branch for branch. The test of each is not that it is
//! close: it is that it gives the Zig's answer in every bit, for every f32 there is
//! (tests/against_zig.rs; ROADMAP.md, 0.14).
//!
//! The crate has no standard library, so it has no clock, no file and no system sine to reach for,
//! and it forbids `unsafe`. Nothing here fuses a multiply and an add unless the Zig does, and where
//! the Zig does, this says so.
//!
//! Conversions between kinds of number go through `cast`, which stops the program where the
//! Zig's stop it. `as` is not written anywhere else.
//!
//! The square root is the processor's own instruction, which cannot be asked for without `unsafe`:
//! it lives in the small crate `gg-sqrt` and is handed on from here.
#![no_std]
#![forbid(unsafe_code)]
// The written numbers are the Zig's, digit for digit, so that the two can be read side by side.
#![allow(clippy::excessive_precision)]
// Comparisons are written the way the Zig writes them, for the same reason.
#![allow(clippy::manual_range_contains)]

mod cast;
pub mod exp;
pub mod floor;
pub mod ldexp;
pub mod log;
mod nan;
pub mod pow;
mod rem_pio2;
mod rem_pio2_table;
pub mod trig;
pub mod trunc;

pub use exp::exp_f32;
pub use floor::floor_f64;
pub use ldexp::{ldexp_f32, ldexp_f64};
pub use log::{log2_f32, log10_f32, log_f32};
pub use pow::pow_f32;
pub use gg_sqrt::{sqrt_f32, sqrt_f64};
pub use trig::{cos_f32, sin_f32, tan_f32};
pub use trunc::{trunc_f32, trunc_f64};
