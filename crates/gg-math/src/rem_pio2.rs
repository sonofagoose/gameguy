//! An angle brought down to within a quarter turn of nought: which quarter, and what is left.
//!
//! Carried from game/src/maths/from_zig/rem_pio2f.zig and rem_pio2_large.zig (Zig's ports of
//! musl's __rem_pio2f.c and __rem_pio2_large.c), branch for branch and sum for sum.

use crate::cast::{f64_from_i32, i32_from_f64, i32_from_u32, index, shift_u32};
use crate::floor::floor_f64;
use crate::ldexp::ldexp_f64;
use crate::nan::minus_itself;
use crate::rem_pio2_table::{IPIO2, PIO2};

/// The first count of pieces for each precision asked for.
const INIT_JK: [i32; 4] = [3, 4, 4, 6];
const TWO_M24: f64 = f64::from_bits(0x3E70_0000_0000_0000);
const TWO_24: f64 = f64::from_bits(0x4170_0000_0000_0000);

/// `x` is the angle in pieces of 24 bits, scaled by two to the `e0`. What is left goes into `y`.
/// The return is the quarter, in its last three bits.
pub(crate) fn rem_pio2_large(x: &[f64], y: &mut [f64], e0: i32, nx: i32, prec: usize) -> i32 {
    let mut iq = [0i32; 20];
    let mut f = [0.0f64; 20];
    let mut fq = [0.0f64; 20];
    let mut q = [0.0f64; 20];
    let mut i: i32;
    let mut j: i32;
    let mut k: i32;
    let mut n: i32;
    let mut ih: i32;
    let mut carry: i32;
    let mut z: f64;
    let mut fw: f64;

    // initialise jk
    let jk = INIT_JK[prec];
    let jp = jk;

    // determine jx, jv, q0: note that 3 > q0
    let jx = nx - 1;
    let mut jv = (e0 - 3).div_euclid(24);
    if jv < 0 {
        jv = 0;
    }
    let mut q0 = e0 - 24 * (jv + 1);

    // set up f[0] to f[jx+jk], where f[jx+jk] = ipio2[jv+jk]
    j = jv - jx;
    let m = jx + jk;
    i = 0;
    while i <= m {
        f[index(i)] = if j < 0 { 0.0 } else { f64_from_i32(IPIO2[index(j)]) };
        i += 1;
        j += 1;
    }

    // compute q[0], q[1], ... q[jk]
    i = 0;
    while i <= jk {
        j = 0;
        fw = 0.0;
        while j <= jx {
            fw += x[index(j)] * f[index(jx + i - j)];
            j += 1;
        }
        q[index(i)] = fw;
        i += 1;
    }

    let mut jz = jk;

    loop {
        // distill q[] into iq[] reversingly
        i = 0;
        j = jz;
        z = q[index(jz)];
        while j > 0 {
            fw = f64_from_i32(i32_from_f64(TWO_M24 * z));
            iq[index(i)] = i32_from_f64(z - TWO_24 * fw);
            z = q[index(j - 1)] + fw;
            i += 1;
            j -= 1;
        }

        // compute n
        z = ldexp_f64(z, q0); // actual value of z
        z -= 8.0 * floor_f64(z * 0.125); // trim off integer >= 8
        n = i32_from_f64(z);
        z -= f64_from_i32(n);
        ih = 0;
        if q0 > 0 {
            // need iq[jz-1] to determine n
            i = iq[index(jz - 1)] >> shift_u32(24 - q0);
            n += i;
            iq[index(jz - 1)] -= i << shift_u32(24 - q0);
            ih = iq[index(jz - 1)] >> shift_u32(23 - q0);
        } else if q0 == 0 {
            ih = iq[index(jz - 1)] >> 23;
        } else if z >= 0.5 {
            ih = 2;
        }

        if ih > 0 {
            // q > 0.5
            n += 1;
            carry = 0;
            i = 0;
            while i < jz {
                // compute 1-q
                j = iq[index(i)];
                if carry == 0 {
                    if j != 0 {
                        carry = 1;
                        iq[index(i)] = 0x100_0000 - j;
                    }
                } else {
                    iq[index(i)] = 0xff_ffff - j;
                }
                i += 1;
            }
            if q0 > 0 {
                // rare case: chance is 1 in 12
                match q0 {
                    1 => iq[index(jz - 1)] &= 0x7f_ffff,
                    2 => iq[index(jz - 1)] &= 0x3f_ffff,
                    _ => unreachable!("q0 is below three"),
                }
            }
            if ih == 2 {
                z = 1.0 - z;
                if carry != 0 {
                    z -= ldexp_f64(1.0, q0);
                }
            }
        }

        // check if recomputation is needed
        if z == 0.0 {
            j = 0;
            i = jz - 1;
            while i >= jk {
                j |= iq[index(i)];
                i -= 1;
            }
            if j == 0 {
                // need recomputation
                k = 1;
                while iq[index(jk - k)] == 0 {
                    k += 1; // k = no. of terms needed
                }
                i = jz + 1;
                while i <= jz + k {
                    // add q[jz+1] to q[jz+k]
                    f[index(jx + i)] = f64_from_i32(IPIO2[index(jv + i)]);
                    j = 0;
                    fw = 0.0;
                    while j <= jx {
                        fw += x[index(j)] * f[index(jx + i - j)];
                        j += 1;
                    }
                    q[index(i)] = fw;
                    i += 1;
                }
                jz += k;
                continue;
            }
        }

        // chop off zero terms
        if z == 0.0 {
            jz -= 1;
            q0 -= 24;
            while iq[index(jz)] == 0 {
                jz -= 1;
                q0 -= 24;
            }
        } else {
            // break z into 24-bit if necessary
            z = ldexp_f64(z, -q0);
            if z >= TWO_24 {
                fw = f64_from_i32(i32_from_f64(TWO_M24 * z));
                iq[index(jz)] = i32_from_f64(z - TWO_24 * fw);
                jz += 1;
                q0 += 24;
                iq[index(jz)] = i32_from_f64(fw);
            } else {
                iq[index(jz)] = i32_from_f64(z);
            }
        }

        // convert integer "bit" chunk to floating-point value
        fw = ldexp_f64(1.0, q0);
        i = jz;
        while i >= 0 {
            q[index(i)] = fw * f64_from_i32(iq[index(i)]);
            fw *= TWO_M24;
            i -= 1;
        }

        // compute PIo2[0,...,jp]*q[jz,...,0]
        i = jz;
        while i >= 0 {
            fw = 0.0;
            k = 0;
            while k <= jp && k <= jz - i {
                fw += PIO2[index(k)] * q[index(i + k)];
                k += 1;
            }
            fq[index(jz - i)] = fw;
            i -= 1;
        }

        // compress fq[] into y[]
        match prec {
            0 => {
                fw = 0.0;
                i = jz;
                while i >= 0 {
                    fw += fq[index(i)];
                    i -= 1;
                }
                y[0] = if ih == 0 { fw } else { -fw };
            }
            1 | 2 => {
                fw = 0.0;
                i = jz;
                while i >= 0 {
                    fw += fq[index(i)];
                    i -= 1;
                }
                y[0] = if ih == 0 { fw } else { -fw };
                fw = fq[0] - fw;
                i = 1;
                while i <= jz {
                    fw += fq[index(i)];
                    i += 1;
                }
                y[1] = if ih == 0 { fw } else { -fw };
            }
            // the third precision is for numbers wider than a double: nothing here asks for it
            _ => unreachable!("a precision the game does not use"),
        }
        return n & 7;
    }
}

const TOINT: f64 = f64::from_bits(0x4338_0000_0000_0000); // one and a half, over the smallest step at one
const PIO4: f64 = f64::from_bits(0x3FE9_21FB_6000_0000); // 0x1.921fb6p-1
const INVPIO2: f64 = f64::from_bits(0x3FE4_5F30_6DC9_C883); // 6.36619772367581382433e-01
const PIO2_1: f64 = f64::from_bits(0x3FF9_21FB_5000_0000); // 1.57079631090164184570e+00
const PIO2_1T: f64 = f64::from_bits(0x3E51_10B4_611A_6263); // 1.58932547735281966916e-08

/// The quarter an f32 angle lies in, and what is left of it as a double.
pub(crate) fn rem_pio2f(x: f32) -> (i32, f64) {
    let ui = x.to_bits();
    let ix = ui & 0x7fff_ffff;
    let xd = f64::from(x);

    // 25+53 bit pi is good enough for medium size
    if ix < 0x4dc9_0fdb {
        // |x| ~< 2^28*(pi/2), medium size
        let mut fnn = xd * INVPIO2 + TOINT - TOINT;
        let mut n = i32_from_f64(fnn);
        let mut y = xd - fnn * PIO2_1 - fnn * PIO2_1T;
        // matters with directed rounding
        if y < -PIO4 {
            n -= 1;
            fnn -= 1.0;
            y = xd - fnn * PIO2_1 - fnn * PIO2_1T;
        } else if y > PIO4 {
            n += 1;
            fnn += 1.0;
            y = xd - fnn * PIO2_1 - fnn * PIO2_1T;
        }
        return (n, y);
    }
    if ix >= 0x7f80_0000 {
        // x is inf or NaN
        return (0, f64::from(minus_itself(x)));
    }
    // scale x into [2^23, 2^24-1]
    let negative = ui >> 31 != 0;
    let e0 = (ix >> 23) - (0x7f + 23); // e0 = ilogb(|x|)-23, positive
    let scaled = ix - (e0 << 23);
    let tx = [f64::from(f32::from_bits(scaled))];
    let mut ty = [0.0f64];
    let n = rem_pio2_large(&tx, &mut ty, i32_from_u32(e0), 1, 0);
    if negative { (-n, -ty[0]) } else { (n, ty[0]) }
}
