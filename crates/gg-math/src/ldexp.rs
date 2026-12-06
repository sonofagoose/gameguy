//! `x` times two to the `n`: exact where it can be, rounded once where it cannot.
//!
//! Carried from Zig 0.17.1, lib/std/math/ldexp.zig (the same routine is its `scalbn`), branch for
//! branch, for an f32. It works on the number's bits and does no float arithmetic at all.

use crate::cast::{i32_from_u32, shift_u32, u32_from_i32};

const EXPONENT_BITS: i32 = 8;
const MANTISSA_BITS: u32 = 23;
const FRACTIONAL_BITS: u32 = 23;
/// Twice the greatest exponent: the greatest exponent as it is kept in the bits.
const MAX_BIASED_EXPONENT: i32 = 2 * 127;
const MANTISSA_MASK: u32 = (1 << MANTISSA_BITS) - 1;

pub fn ldexp_f32(x: f32, n: i32) -> f32 {
    let repr = x.to_bits();
    let sign_bit = repr & (1 << 31);

    if x.is_nan() || !x.is_finite() {
        return x;
    }

    let mut exponent = i32_from_u32((repr << 1) >> (MANTISSA_BITS + 1));
    if exponent == 0 {
        exponent += EXPONENT_BITS - i32_from_u32((repr << 1).leading_zeros());
    }

    if n >= 0 {
        if n > MAX_BIASED_EXPONENT - exponent {
            // too great: plus or minus infinity
            return f32::from_bits(f32::INFINITY.to_bits() | sign_bit);
        } else if exponent + n <= 0 {
            // still below the least ordinary number
            return f32::from_bits((repr << shift_u32(n)) | sign_bit);
        } else if exponent <= 0 {
            // ordinary now, but it was not: its bits have to move
            let mut result = u32_from_i32(n + exponent) << MANTISSA_BITS;
            result |= (repr << shift_u32(1 - exponent)) & MANTISSA_MASK;
            return f32::from_bits(result | sign_bit);
        }
        // nothing moves but the exponent
        f32::from_bits(repr + (u32_from_i32(n) << MANTISSA_BITS))
    } else {
        if n <= -exponent {
            if n < -(i32_from_u32(MANTISSA_BITS) + exponent) {
                // far too small: plus or minus nought
                return f32::from_bits(sign_bit);
            }
            // below the least ordinary number: shift, and round
            let shift = shift_u32(core::cmp::min(-n, -(exponent + n) + 1));
            let exact_tie = repr.trailing_zeros() == shift - 1;
            let mut result = repr & MANTISSA_MASK;
            // with the bit that an ordinary number leaves unwritten
            result |= u32::from(exponent > 0) << FRACTIONAL_BITS;
            result >>= shift - 1;
            // round, and to the even one where it is exactly between
            result = ((result + 1) >> 1) & !u32::from(exact_tie);
            return f32::from_bits(result | sign_bit);
        }
        // exact: nothing moves but the exponent
        f32::from_bits(repr - (u32_from_i32(-n) << MANTISSA_BITS))
    }
}
