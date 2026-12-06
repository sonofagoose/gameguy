//! The square root, by the processor's own instruction.
//!
//! A square root is one of the few things every processor works to the last bit, so the Zig's
//! `@sqrt` and this give the same answer by definition, on every machine. Where a number has no
//! root the answer is that processor's own not-a-number, as it is for the Zig there.
//!
//! A crate without the standard library has no square root, and Rust will not let a processor's
//! instruction be called without `unsafe`, even one that every processor of the kind has. So the
//! rest of the core forbids `unsafe` and this crate holds the two places it is needed, each with
//! its reason. Nothing else belongs here.
#![no_std]

#[cfg(not(any(
    all(target_arch = "x86_64", target_feature = "sse2"),
    all(target_arch = "aarch64", target_feature = "neon")
)))]
compile_error!("gg-sqrt knows the square-root instruction of x86_64 and of aarch64 only");

/// The square root of an f32.
#[inline]
pub fn sqrt_f32(x: f32) -> f32 {
    #[cfg(all(target_arch = "x86_64", target_feature = "sse2"))]
    {
        use core::arch::x86_64::{_mm_cvtss_f32, _mm_set_ss, _mm_sqrt_ss};
        // SAFETY: these three need SSE, and this is compiled only where SSE2 is switched on (the
        // `cfg` above), which every x86_64 processor has. They take and give plain numbers.
        unsafe { _mm_cvtss_f32(_mm_sqrt_ss(_mm_set_ss(x))) }
    }
    #[cfg(all(target_arch = "aarch64", target_feature = "neon"))]
    {
        use core::arch::aarch64::{vdup_n_f32, vget_lane_f32, vsqrt_f32};
        // SAFETY: these three need NEON, and this is compiled only where NEON is switched on (the
        // `cfg` above), which every aarch64 processor the game runs on has. They take and give
        // plain numbers.
        unsafe { vget_lane_f32::<0>(vsqrt_f32(vdup_n_f32(x))) }
    }
}

/// The square root of a double.
#[inline]
pub fn sqrt_f64(x: f64) -> f64 {
    #[cfg(all(target_arch = "x86_64", target_feature = "sse2"))]
    {
        use core::arch::x86_64::{_mm_cvtsd_f64, _mm_set_sd, _mm_sqrt_pd};
        // SAFETY: as above: SSE2 is switched on wherever this is compiled.
        unsafe { _mm_cvtsd_f64(_mm_sqrt_pd(_mm_set_sd(x))) }
    }
    #[cfg(all(target_arch = "aarch64", target_feature = "neon"))]
    {
        use core::arch::aarch64::{vdup_n_f64, vget_lane_f64, vsqrt_f64};
        // SAFETY: as above: NEON is switched on wherever this is compiled.
        unsafe { vget_lane_f64::<0>(vsqrt_f64(vdup_n_f64(x))) }
    }
}
