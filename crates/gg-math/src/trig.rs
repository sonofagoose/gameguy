//! Sine, cosine and tangent of an f32.
//!
//! Carried from game/src/maths/from_zig/sin.zig, cos.zig, tan.zig and trig.zig (Zig's ports of
//! musl's sinf.c, cosf.c, tanf.c, __sindf.c, __cosdf.c and __tandf.c), branch for branch. The f32
//! is worked as a double throughout and rounded to an f32 once, at the end.

use crate::cast::f32_from_f64;
use crate::nan::minus_itself;
use crate::rem_pio2::rem_pio2f;

// |sin(x)/x - s(x)| < 2**-37.5
const S1: f64 = f64::from_bits(0xbfc5_5555_54cb_ac77); // -0x15555554cbac77.0p-55
const S2: f64 = f64::from_bits(0x3f81_1110_896e_fbb2); // 0x111110896efbb2.0p-59
const S3: f64 = f64::from_bits(0xbf2a_00f9_e2ca_e774); // -0x1a00f9e2cae774.0p-65
const S4: f64 = f64::from_bits(0x3ec6_cd87_8c3b_46a7); // 0x16cd878c3b46a7.0p-71

fn sindf(x: f64) -> f32 {
    let z = x * x;
    let w = z * z;
    let r = S3 + z * S4;
    let s = z * x;
    f32_from_f64((x + s * (S1 + z * S2)) + s * w * r)
}

// |cos(x) - c(x)| < 2**-34.1
const C0: f64 = f64::from_bits(0xbfdf_ffff_fd0c_5e81); // -0x1ffffffd0c5e81.0p-54
const C1: f64 = f64::from_bits(0x3fa5_5553_e105_3a42); // 0x155553e1053a42.0p-57
const C2: f64 = f64::from_bits(0xbf56_c087_e80f_1e27); // -0x16c087e80f1e27.0p-62
const C3: f64 = f64::from_bits(0x3ef9_9342_e0ee_5069); // 0x199342e0ee5069.0p-68

fn cosdf(x: f64) -> f32 {
    let z = x * x;
    let w = z * z;
    let r = C2 + z * C3;
    f32_from_f64(((1.0 + z * C0) + w * C1) + (w * z) * r)
}

// |tan(x)/x - t(x)| < 2**-25.5
const T: [f64; 6] = [
    f64::from_bits(0x3fd5_554d_3418_c99f), // 0x15554d3418c99f.0p-54
    f64::from_bits(0x3fc1_12fd_3899_9f72), // 0x1112fd38999f72.0p-55
    f64::from_bits(0x3fab_54c9_1d86_5afe), // 0x1b54c91d865afe.0p-57
    f64::from_bits(0x3f99_1df3_908c_33ce), // 0x191df3908c33ce.0p-58
    f64::from_bits(0x3f68_5dad_fcec_f44e), // 0x185dadfcecf44e.0p-61
    f64::from_bits(0x3f83_62b9_bf97_1bcd), // 0x1362b9bf971bcd.0p-59
];

fn tandf(x: f64, odd: bool) -> f32 {
    let z = x * x;
    let r = T[4] + z * T[5];
    let t = T[2] + z * T[3];
    let w = z * z;
    let s = z * x;
    let u = T[0] + z * T[1];
    let r0 = (x + s * u) + (s * w) * (t + w * r);
    f32_from_f64(if odd { -1.0 / r0 } else { r0 })
}

// Small multiples of pi/2, rounded to a double.
const PIO2_X1: f64 = f64::from_bits(0x3FF9_21FB_5444_2D18);
const PIO2_X2: f64 = f64::from_bits(0x4009_21FB_5444_2D18);
const PIO2_X3: f64 = f64::from_bits(0x4012_D97C_7F33_21D2);
const PIO2_X4: f64 = f64::from_bits(0x4019_21FB_5444_2D18);

pub fn sin_f32(x: f32) -> f32 {
    let mut ix = x.to_bits();
    let sign = ix >> 31 != 0;
    ix &= 0x7fff_ffff;
    let xd = f64::from(x);

    if ix <= 0x3f49_0fda {
        // |x| ~<= pi/4
        if ix < 0x3980_0000 {
            // |x| < 2**-12
            return x;
        }
        return sindf(xd);
    }
    if ix <= 0x407b_53d1 {
        // |x| ~<= 5*pi/4
        if ix <= 0x4016_cbe3 {
            // |x| ~<= 3pi/4
            return if sign { -cosdf(xd + PIO2_X1) } else { cosdf(xd - PIO2_X1) };
        }
        return sindf(if sign { -(xd + PIO2_X2) } else { -(xd - PIO2_X2) });
    }
    if ix <= 0x40e2_31d5 {
        // |x| ~<= 9*pi/4
        if ix <= 0x40af_eddf {
            // |x| ~<= 7*pi/4
            return if sign { cosdf(xd + PIO2_X3) } else { -cosdf(xd - PIO2_X3) };
        }
        return sindf(if sign { xd + PIO2_X4 } else { xd - PIO2_X4 });
    }

    // sin(Inf or NaN) is NaN
    if ix >= 0x7f80_0000 {
        return minus_itself(x);
    }

    let (n, y) = rem_pio2f(x);
    match n & 3 {
        0 => sindf(y),
        1 => cosdf(y),
        2 => sindf(-y),
        _ => -cosdf(y),
    }
}

pub fn cos_f32(x: f32) -> f32 {
    let mut ix = x.to_bits();
    let sign = ix >> 31 != 0;
    ix &= 0x7fff_ffff;
    let xd = f64::from(x);

    if ix <= 0x3f49_0fda {
        // |x| ~<= pi/4
        if ix < 0x3980_0000 {
            // |x| < 2**-12
            return 1.0;
        }
        return cosdf(xd);
    }
    if ix <= 0x407b_53d1 {
        // |x| ~<= 5*pi/4
        if ix > 0x4016_cbe3 {
            // |x|  ~> 3*pi/4
            return -cosdf(if sign { xd + PIO2_X2 } else { xd - PIO2_X2 });
        }
        return if sign { sindf(xd + PIO2_X1) } else { sindf(PIO2_X1 - xd) };
    }
    if ix <= 0x40e2_31d5 {
        // |x| ~<= 9*pi/4
        if ix > 0x40af_eddf {
            // |x| ~> 7*pi/4
            return cosdf(if sign { xd + PIO2_X4 } else { xd - PIO2_X4 });
        }
        return if sign { sindf(-xd - PIO2_X3) } else { sindf(xd - PIO2_X3) };
    }

    // cos(Inf or NaN) is NaN
    if ix >= 0x7f80_0000 {
        return minus_itself(x);
    }

    let (n, y) = rem_pio2f(x);
    match n & 3 {
        0 => cosdf(y),
        1 => sindf(-y),
        2 => -cosdf(y),
        _ => sindf(y),
    }
}

pub fn tan_f32(x: f32) -> f32 {
    let mut ix = x.to_bits();
    let sign = ix >> 31 != 0;
    ix &= 0x7fff_ffff;
    let xd = f64::from(x);

    if ix <= 0x3f49_0fda {
        // |x| ~<= pi/4
        if ix < 0x3980_0000 {
            // |x| < 2**-12
            return x;
        }
        return tandf(xd, false);
    }
    if ix <= 0x407b_53d1 {
        // |x| ~<= 5*pi/4
        if ix <= 0x4016_cbe3 {
            // |x| ~<= 3pi/4
            return tandf(if sign { xd + PIO2_X1 } else { xd - PIO2_X1 }, true);
        }
        return tandf(if sign { xd + PIO2_X2 } else { xd - PIO2_X2 }, false);
    }
    if ix <= 0x40e2_31d5 {
        // |x| ~<= 9*pi/4
        if ix <= 0x40af_eddf {
            // |x| ~<= 7*pi/4
            return tandf(if sign { xd + PIO2_X3 } else { xd - PIO2_X3 }, true);
        }
        return tandf(if sign { xd + PIO2_X4 } else { xd - PIO2_X4 }, false);
    }

    // tan(Inf or NaN) is NaN
    if ix >= 0x7f80_0000 {
        return minus_itself(x);
    }

    let (n, y) = rem_pio2f(x);
    tandf(y, n & 1 != 0)
}
