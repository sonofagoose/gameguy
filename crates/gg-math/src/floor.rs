//! The whole number at or below `x`.
//!
//! Zig's `@floor` is exact, so any routine that is right gives its bits. This one is written here
//! because a crate without the standard library has none.

use crate::cast::trunc_small_f64;

pub fn floor_f64(x: f64) -> f64 {
    // nought (of either sign), not a number, infinity, and anything too big to have a fraction
    // (two to the 52 and over) are their own floor
    if !x.is_finite() {
        // infinity is its own floor; a signalling not-a-number comes back quiet, as the processor's does
        return x + x;
    }
    if x == 0.0 || x.abs() >= 4_503_599_627_370_496.0 {
        return x;
    }
    let toward_nought = trunc_small_f64(x);
    if toward_nought > x {
        toward_nought - 1.0
    } else if toward_nought == 0.0 && x < 0.0 {
        // cannot happen (a negative with nought toward nought has minus one below it), but the
        // sign of nought is never left to chance
        -0.0
    } else {
        toward_nought
    }
}
