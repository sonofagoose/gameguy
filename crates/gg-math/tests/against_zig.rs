//! Each function against the Zig game's own: the same numbers in, the same bits out.
//!
//! The tests that are always run take a few million numbers each: every special one, and a spread
//! over all the rest. The ones marked `ignore` take every f32 there is, and are the proof
//! (ROADMAP.md, 0.14):
//!
//!   cargo test -p gg-math --release -- --ignored

use gg_zig_reference as zig;

/// Numbers worth trying by name, as bits.
const SPECIAL: [u32; 24] = [
    0x0000_0000, 0x8000_0000, 0x0000_0001, 0x8000_0001, 0x007f_ffff, 0x0080_0000, 0x3f80_0000, 0xbf80_0000,
    0x7f7f_ffff, 0xff7f_ffff, 0x7f80_0000, 0xff80_0000, 0x7fc0_0000, 0xffc0_0000, 0x7f80_0001, 0x7fa1_2345,
    0xbe1d_036a, 0x42ae_ac50, 0x42b1_7218, 0xc2cf_f1b5, 0x3eb1_7218, 0x3f85_1592, 0x3900_0000, 0x3f31_7218,
];

/// A spread over every f32: one in every 1,021 patterns, which is prime, so no bit stands still.
fn spread() -> impl Iterator<Item = u32> {
    SPECIAL.into_iter().chain((0..=u32::MAX).step_by(1021))
}

/// Run `one` over `numbers` and say how many answers differ, showing the first few.
fn differing(name: &str, numbers: impl Iterator<Item = u32>, one: impl Fn(u32) -> (u32, u32)) -> u64 {
    let mut wrong = 0u64;
    for bits in numbers {
        let (rust, zig) = one(bits);
        if rust != zig {
            if wrong < 8 {
                eprintln!("   {name}({bits:#010x}): rust {rust:#010x}, zig {zig:#010x}");
            }
            wrong += 1;
        }
    }
    wrong
}

fn exp_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::exp_f32(x).to_bits(), zig::exp_f32(x).to_bits())
}

#[test]
fn exp_f32_the_one_the_two_machines_disagreed_on() {
    // law/mix.zig, for a ring of a quarter of a second: a unit above the correctly rounded answer
    assert_eq!(gg_math::exp_f32(f32::from_bits(0xbe1d_036a)).to_bits(), 0x3f5b_9ba6);
}

#[test]
fn exp_f32_a_spread() {
    assert_eq!(differing("exp_f32", spread(), exp_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn exp_f32_every_one() {
    assert_eq!(differing("exp_f32", 0..=u32::MAX, exp_f32_both), 0);
}

#[test]
fn ldexp_f32_a_spread() {
    // every special number and a spread of the rest, by every power from far too small to far too great
    let mut wrong = 0u64;
    for bits in SPECIAL.into_iter().chain((0..=u32::MAX).step_by(104_729)) {
        let x = f32::from_bits(bits);
        for n in -330..=330 {
            let (rust, zig) = (gg_math::ldexp_f32(x, n).to_bits(), zig::ldexp_f32(x, n).to_bits());
            if rust != zig {
                if wrong < 8 {
                    eprintln!("   ldexp_f32({bits:#010x}, {n}): rust {rust:#010x}, zig {zig:#010x}");
                }
                wrong += 1;
            }
        }
    }
    assert_eq!(wrong, 0);
}
