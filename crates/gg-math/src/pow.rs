//! `x` to the power `y`.
//!
//! Carried from game/src/maths/from_zig/pow.zig (Zig's port of Go's math/pow.go), branch for
//! branch, for an f32. Where the Zig asks for an exponential and a logarithm it asks the game's
//! own, and so does this.

use crate::cast::{i32_from_f32, i32_from_u32, i64_from_f64};
use crate::exp::exp_f32;
use crate::ldexp::ldexp_f32;
use crate::log::log_f32;
use crate::trunc::{trunc_f32, trunc_f64};
use gg_sqrt::sqrt_f32;

/// Zig's `math.nan(f32)`: one written-down not-a-number, the same on every machine.
const NAN: f32 = f32::from_bits(0x7fc0_0000);

/// A number as a fraction in [1/2, 1) and a power of two (Zig's `math.frexp`, for an f32).
/// Nought and infinity come back as they are with a power of nought.
pub(crate) fn frexp_f32(x: f32) -> (f32, i32) {
    const MANT_BITS: u32 = 23;
    const EXP_MIN: i32 = -126;
    const UNREAL_EXPONENT: u32 = 0xff;
    const BIAS: i32 = 126;
    const EXP_MASK: u32 = UNREAL_EXPONENT << MANT_BITS;
    const ZERO_EXPONENT: u32 = 126 << MANT_BITS;
    const SIGN_MASK: u32 = 1 << 31;
    const MANT_MASK: u32 = (1 << MANT_BITS) - 1;

    let mut v = x.to_bits();
    let m = v & MANT_MASK;
    let e = (v >> MANT_BITS) & 0xff;
    let exponent: i32;

    if e == 0 {
        if m != 0 {
            // below the least ordinary number: how many noughts lead its 23 bits
            let offset = m.leading_zeros() - (32 - MANT_BITS);
            let shift = offset + 1;
            v &= SIGN_MASK;
            v |= ZERO_EXPONENT;
            v |= (m << shift) & MANT_MASK;
            exponent = EXP_MIN - i32_from_u32(offset);
        } else {
            // +-0 = (+-0, 0)
            exponent = 0;
        }
    } else if e == UNREAL_EXPONENT {
        // infinity gives (infinity, 0); for not-a-number the Zig leaves the power unsaid
        exponent = 0;
    } else {
        v &= !EXP_MASK;
        v |= ZERO_EXPONENT;
        exponent = i32_from_u32(e) - BIAS;
    }
    (f32::from_bits(v), exponent)
}

fn is_odd_integer(x: f64) -> bool {
    // two to the 53 is the greatest whole number a double counts by ones to: past it every number
    // is even
    if x.abs() >= 9_007_199_254_740_992.0 {
        return false;
    }
    let ipart = trunc_f64(x);
    let fpart = x - ipart;
    fpart == 0.0 && i64_from_f64(ipart) & 1 == 1
}

pub fn pow_f32(x: f32, y: f32) -> f32 {
    // pow(x, +-0) = 1 for any x; pow(1, y) = 1 for any y
    if y == 0.0 || x == 1.0 {
        return 1.0;
    }
    // pow(nan, y) = nan for any y != 0; pow(x, nan) = nan for any x != 1
    if x.is_nan() || y.is_nan() {
        return NAN;
    }
    // pow(x, 1) = x for any x
    if y == 1.0 {
        return x;
    }

    if x == 0.0 {
        return if y < 0.0 {
            // pow(+-0, y) = +-inf for y an odd integer, +inf for y an even integer
            if is_odd_integer(f64::from(y)) { f32::INFINITY.copysign(x) } else { f32::INFINITY }
        } else if is_odd_integer(f64::from(y)) {
            x
        } else {
            0.0
        };
    }

    if y.is_infinite() {
        // pow(-1, inf) = 1
        return if x == -1.0 {
            1.0
        } else if (x.abs() < 1.0) == (y == f32::INFINITY) {
            // pow(x, +inf) = +0 for |x| < 1; pow(x, -inf) = +0 for |x| > 1
            0.0
        } else {
            // pow(x, -inf) = +inf for |x| < 1; pow(x, +inf) = +inf for |x| > 1
            f32::INFINITY
        };
    }

    if x.is_infinite() {
        if x == f32::NEG_INFINITY {
            return pow_f32(1.0 / x, -y);
        } else if y < 0.0 {
            return 0.0;
        } else if y > 0.0 {
            return f32::INFINITY;
        }
    }

    // special case sqrt
    if y == 0.5 {
        return sqrt_f32(x);
    }
    if y == -0.5 {
        return 1.0 / sqrt_f32(x);
    }

    let ay = y.abs();
    let mut yi = trunc_f32(ay);
    let mut yf = ay - yi;

    if yf != 0.0 && x < 0.0 {
        return NAN;
    }
    if yi >= 2_147_483_648.0 {
        // yi is a large even int, so the result is always positive and the sign of x doesn't matter
        return exp_f32(y * log_f32(x.abs()));
    }

    // a = a1 * 2^ae
    let mut a1: f32 = 1.0;
    let mut ae: i32 = 0;

    // a *= x^yf
    if yf != 0.0 {
        if yf > 0.5 {
            yf -= 1.0;
            yi += 1.0;
        }
        a1 = exp_f32(yf * log_f32(x));
    }

    // a *= x^yi
    let (mut x1, mut xe) = frexp_f32(x);
    let mut i = i32_from_f32(yi);
    while i != 0 {
        // one more than the bits of an f32's exponent
        const OVERFLOW_SHIFT: u32 = 8 + 1;
        if xe < -(1 << OVERFLOW_SHIFT) || (1 << OVERFLOW_SHIFT) < xe {
            // catch xe before it overflows the left shift below: the last scaling will go to
            // nought or to infinity
            ae += xe;
            break;
        }
        if i & 1 == 1 {
            a1 *= x1;
            ae += xe;
        }
        x1 *= x1;
        xe <<= 1;
        if x1 < 0.5 {
            x1 += x1;
            xe -= 1;
        }
        i >>= 1;
    }

    // a *= a1 * 2^ae
    if y < 0.0 {
        a1 = 1.0 / a1;
        ae = -ae;
    }

    ldexp_f32(a1, ae)
}
