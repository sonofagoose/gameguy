//! The exponential: e to the `x`.
//!
//! Carried from game/src/maths/from_zig/exp.zig (`exp_f32`, which Zig ported from musl's expf.c),
//! branch for branch. The sums are written in the Zig's order, one operation at a time, because
//! a float sum done in another order is another number.
//!
//! This is the routine the move began with: for a ring of a quarter of a second the game asks for
//! exp(-0.15333334), the correctly rounded answer is 0x3f5b9ba5, and this routine gives 0x3f5b9ba6
//! (game/results/whole/first-run-2026-12-06.txt). The Rust has to be wrong in the same way.

use crate::cast::{f32_from_i32, i32_from_f32};
use crate::ldexp::ldexp_f32;

pub fn exp_f32(x_: f32) -> f32 {
    const HALF: [f32; 2] = [0.5, -0.5];
    const LN2HI: f32 = 6.9314575195e-1;
    const LN2LO: f32 = 1.4286067653e-6;
    const INVLN2: f32 = 1.4426950216e+0;
    const P1: f32 = 1.6666625440e-1;
    const P2: f32 = -2.7667332906e-3;
    /// Two to the 127.
    const TWO_127: f32 = f32::from_bits(0x7f00_0000);

    let mut x = x_;
    let mut hx = x.to_bits();
    let negative = hx >> 31 != 0;
    let sign: i32 = if negative { 1 } else { 0 };
    hx &= 0x7FFF_FFFF;

    if x.is_nan() {
        return x;
    }

    // |x| >= 87.33655, or not a number
    if hx >= 0x42AE_AC50 {
        if hx > 0x7F80_0000 {
            return x;
        }
        // x >= 88.722839: too great
        if hx >= 0x42b1_7218 && !negative {
            return x * TWO_127;
        }
        // x <= -103.972084: nought
        if negative && hx >= 0x42CF_F1B5 {
            return 0.0;
        }
    }

    let k: i32;
    let hi: f32;
    let lo: f32;

    if hx > 0x3EB1_7218 {
        // |x| > half of ln 2
        if hx > 0x3F85_1592 {
            // |x| > one and a half of ln 2
            k = i32_from_f32(INVLN2 * x + HALF[if negative { 1 } else { 0 }]);
        } else {
            k = 1 - sign - sign;
        }
        let fk = f32_from_i32(k);
        hi = x - fk * LN2HI;
        lo = fk * LN2LO;
        x = hi - lo;
    } else if hx > 0x3900_0000 {
        // |x| > two to the minus 14
        k = 0;
        hi = x;
        lo = 0.0;
    } else {
        return 1.0 + x;
    }

    let xx = x * x;
    let c = x - xx * (P1 + xx * P2);
    let y = 1.0 + (x * c / (2.0 - c) - lo + hi);

    if k == 0 { y } else { ldexp_f32(y, k) }
}
