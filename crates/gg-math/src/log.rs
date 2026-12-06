//! The logarithms of an f32: natural, to the base two, and to the base ten.
//!
//! Carried from game/src/maths/from_zig/log.zig, log2.zig and log10.zig (Zig's ports of musl's
//! logf.c, log2f.c and log10f.c), branch for branch, with every sum in the Zig's order.

use crate::cast::{f32_from_i32, i32_from_u32};
use crate::nan::minus_itself;

const LG1: f32 = f32::from_bits(0x3f2a_aaaa); // 0xaaaaaa.0p-24
const LG2: f32 = f32::from_bits(0x3ecc_ce13); // 0xccce13.0p-25
const LG3: f32 = f32::from_bits(0x3e91_e9ee); // 0x91e9ee.0p-25
const LG4: f32 = f32::from_bits(0x3e78_9e26); // 0xf89e26.0p-26
/// Two to the 25.
const TWO_25: f32 = 33_554_432.0;

/// What the three share: the answers that need no sum, or else the number brought into
/// [sqrt(2)/2, sqrt(2)] with the power of two that was taken out of it.
enum Start {
    Answer(f32),
    Reduced { x: f32, k: i32 },
}

fn start(x_: f32) -> Start {
    let mut x = x_;
    let mut ix = x.to_bits();
    let mut k: i32 = 0;

    // x < 2^(-126)
    if ix < 0x0080_0000 || ix >> 31 != 0 {
        // log(+-0) = -inf
        if ix << 1 == 0 {
            return Start::Answer(-1.0 / (x * x));
        }
        // log(-#) = nan
        if ix >> 31 != 0 {
            return Start::Answer(minus_itself(x) / 0.0);
        }
        // subnormal, scale x
        k -= 25;
        x *= TWO_25;
        ix = x.to_bits();
    } else if ix >= 0x7F80_0000 {
        return Start::Answer(x);
    } else if ix == 0x3F80_0000 {
        return Start::Answer(0.0);
    }

    // x into [sqrt(2) / 2, sqrt(2)]
    ix += 0x3F80_0000 - 0x3F35_04F3;
    k += i32_from_u32(ix >> 23) - 0x7F;
    ix = (ix & 0x007F_FFFF) + 0x3F35_04F3;
    Start::Reduced { x: f32::from_bits(ix), k }
}

/// The natural logarithm.
pub fn log_f32(x_: f32) -> f32 {
    const LN2_HI: f32 = 6.9313812256e-01;
    const LN2_LO: f32 = 9.0580006145e-06;

    let (x, k) = match start(x_) {
        Start::Answer(a) => return a,
        Start::Reduced { x, k } => (x, k),
    };

    let f = x - 1.0;
    let s = f / (2.0 + f);
    let z = s * s;
    let w = z * z;
    let t1 = w * (LG2 + w * LG4);
    let t2 = z * (LG1 + w * LG3);
    let r = t2 + t1;
    let hfsq = 0.5 * f * f;
    let dk = f32_from_i32(k);

    s * (hfsq + r) + dk * LN2_LO - hfsq + f + dk * LN2_HI
}

/// The logarithm to the base two.
pub fn log2_f32(x_: f32) -> f32 {
    const IVLN2HI: f32 = 1.4428710938e+00;
    const IVLN2LO: f32 = -1.7605285393e-04;

    let (x, k) = match start(x_) {
        Start::Answer(a) => return a,
        Start::Reduced { x, k } => (x, k),
    };

    let f = x - 1.0;
    let s = f / (2.0 + f);
    let z = s * s;
    let w = z * z;
    let t1 = w * (LG2 + w * LG4);
    let t2 = z * (LG1 + w * LG3);
    let r = t2 + t1;
    let hfsq = 0.5 * f * f;

    let hi = f32::from_bits((f - hfsq).to_bits() & 0xFFFF_F000);
    let lo = f - hi - hfsq + s * (hfsq + r);
    (lo + hi) * IVLN2LO + lo * IVLN2HI + hi * IVLN2HI + f32_from_i32(k)
}

/// The logarithm to the base ten.
pub fn log10_f32(x_: f32) -> f32 {
    const IVLN10HI: f32 = 4.3432617188e-01;
    const IVLN10LO: f32 = -3.1689971365e-05;
    const LOG10_2HI: f32 = 3.0102920532e-01;
    const LOG10_2LO: f32 = 7.9034151668e-07;

    let (x, k) = match start(x_) {
        Start::Answer(a) => return a,
        Start::Reduced { x, k } => (x, k),
    };

    let f = x - 1.0;
    let s = f / (2.0 + f);
    let z = s * s;
    let w = z * z;
    let t1 = w * (LG2 + w * LG4);
    let t2 = z * (LG1 + w * LG3);
    let r = t2 + t1;
    let hfsq = 0.5 * f * f;

    let hi = f32::from_bits((f - hfsq).to_bits() & 0xFFFF_F000);
    let lo = f - hi - hfsq + s * (hfsq + r);
    let dk = f32_from_i32(k);

    dk * LOG10_2LO + (lo + hi) * IVLN10LO + lo * IVLN10HI + hi * IVLN10HI + dk * LOG10_2HI
}
