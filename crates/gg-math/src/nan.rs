//! Not-a-number, made the way the Zig makes it.

/// `x - x`. For infinity or not-a-number that is not-a-number, with whatever sign and payload this
/// machine's own subtraction gives it. The Zig writes it so, and its bits are what is compared.
#[allow(clippy::eq_op)]
#[inline]
pub(crate) fn minus_itself(x: f32) -> f32 {
    x - x
}
