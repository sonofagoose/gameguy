//! A number with what is after its point taken off, toward nought.
//!
//! Zig's `@trunc` is exact, so any routine that is right gives its bits. This one works on the
//! number's bits, because a crate without the standard library has no rounding of its own.

/// An f32 toward nought. Nought keeps its sign, and so does a number smaller than one.
pub fn trunc_f32(x: f32) -> f32 {
    let bits = x.to_bits();
    let exponent = (bits >> 23) & 0xff;
    if exponent == 0xff {
        // infinity is its own answer. So is not-a-number, but the processor's own rounding hands a
        // signalling one back quiet, and adding it to itself does exactly that
        return x + x;
    }
    if exponent >= 127 + 23 {
        // no fraction left to take off
        return x;
    }
    if exponent < 127 {
        // smaller than one: nought, with the number's own sign
        return f32::from_bits(bits & 0x8000_0000);
    }
    // the bits below the point are the lowest 23 less the exponent
    let below_the_point = 0x007f_ffff_u32 >> (exponent - 127);
    f32::from_bits(bits & !below_the_point)
}

/// A double toward nought.
pub fn trunc_f64(x: f64) -> f64 {
    let bits = x.to_bits();
    let exponent = (bits >> 52) & 0x7ff;
    if exponent == 0x7ff {
        return x + x;
    }
    if exponent >= 1023 + 52 {
        return x;
    }
    if exponent < 1023 {
        return f64::from_bits(bits & 0x8000_0000_0000_0000);
    }
    let below_the_point = 0x000f_ffff_ffff_ffff_u64 >> (exponent - 1023);
    f64::from_bits(bits & !below_the_point)
}
