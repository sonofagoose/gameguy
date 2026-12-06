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

fn sin_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::sin_f32(x).to_bits(), zig::sin_f32(x).to_bits())
}

fn cos_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::cos_f32(x).to_bits(), zig::cos_f32(x).to_bits())
}

fn tan_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::tan_f32(x).to_bits(), zig::tan_f32(x).to_bits())
}

#[test]
fn sin_f32_a_spread() {
    assert_eq!(differing("sin_f32", spread(), sin_f32_both), 0);
}

#[test]
fn cos_f32_a_spread() {
    assert_eq!(differing("cos_f32", spread(), cos_f32_both), 0);
}

#[test]
fn tan_f32_a_spread() {
    assert_eq!(differing("tan_f32", spread(), tan_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: some minutes"]
fn sin_f32_every_one() {
    assert_eq!(differing("sin_f32", 0..=u32::MAX, sin_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: some minutes"]
fn cos_f32_every_one() {
    assert_eq!(differing("cos_f32", 0..=u32::MAX, cos_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: some minutes"]
fn tan_f32_every_one() {
    assert_eq!(differing("tan_f32", 0..=u32::MAX, tan_f32_both), 0);
}

/// A spread of doubles: the special ones, and one in every great many of all the patterns.
fn spread_f64() -> impl Iterator<Item = u64> {
    let special: [u64; 25] = [
        0u64, 1 << 63, 1, 0x000f_ffff_ffff_ffff, 0x0010_0000_0000_0000, 0x3ff0_0000_0000_0000, 0xbff0_0000_0000_0000,
        0x3fe0_0000_0000_0000, 0xbfe0_0000_0000_0000, 0x3fef_ffff_ffff_ffff, 0xbfef_ffff_ffff_ffff, 0x4330_0000_0000_0000,
        0xc330_0000_0000_0000, 0x432f_ffff_ffff_ffff, 0xc32f_ffff_ffff_ffff, 0x7fef_ffff_ffff_ffff, 0x7ff0_0000_0000_0000,
        0xfff0_0000_0000_0000, 0x7ff8_0000_0000_0000, 0x4008_0000_0000_0001, 0xc008_0000_0000_0001,
        0x7ff0_0000_0000_0001, 0xfff0_0000_0000_0001, 0x7ff4_0000_1234_5678, 0xfff8_0000_0000_0000,
    ];
    special.into_iter().chain((0..=u64::MAX).step_by(4_611_686_018_427_389))
}

#[test]
fn floor_f64_is_exact() {
    let mut wrong = 0u64;
    // the spread, and a walk of small steps either side of nought where the fractions are
    let near = (-200_000..=200_000).map(|k| (f64::from(k) * 0.000_731).to_bits());
    for bits in spread_f64().chain(near) {
        let x = f64::from_bits(bits);
        let (rust, zig) = (gg_math::floor_f64(x).to_bits(), zig::floor_f64(x).to_bits());
        if rust != zig {
            if wrong < 8 {
                eprintln!("   floor_f64({bits:#018x}): rust {rust:#018x}, zig {zig:#018x}");
            }
            wrong += 1;
        }
    }
    assert_eq!(wrong, 0);
}

#[test]
fn ldexp_f64_a_spread() {
    let mut wrong = 0u64;
    for bits in spread_f64() {
        let x = f64::from_bits(bits);
        for n in -2200..=2200 {
            let (rust, zig) = (gg_math::ldexp_f64(x, n).to_bits(), zig::ldexp_f64(x, n).to_bits());
            if rust != zig {
                if wrong < 8 {
                    eprintln!("   ldexp_f64({bits:#018x}, {n}): rust {rust:#018x}, zig {zig:#018x}");
                }
                wrong += 1;
            }
        }
    }
    assert_eq!(wrong, 0);
}

#[test]
fn the_reduction_table_is_the_zig_file_s() {
    // crates/gg-math/src/rem_pio2_table.rs was written by program from the Zig file; this reads both
    let here = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    if !here.join("src").is_dir() {
        // on a handheld the tests run without the repository beside them: nothing to read
        return;
    }
    let zig_file = std::fs::read_to_string(here.join("../../game/src/maths/from_zig/rem_pio2_large.zig")).unwrap();
    let rust_file = std::fs::read_to_string(here.join("src/rem_pio2_table.rs")).unwrap();
    let pieces = |text: &str, from: &str| -> Vec<u32> {
        let at = text.find(from).unwrap();
        let end = at + text[at..].find("};").or_else(|| text[at..].find("];")).unwrap();
        text[at..end]
            .split(|c: char| !c.is_ascii_alphanumeric())
            .filter_map(|word| word.strip_prefix("0x"))
            .map(|hex| u32::from_str_radix(hex, 16).unwrap())
            .collect()
    };
    let zig_table = pieces(&zig_file, "const ipio2 = ");
    let rust_table = pieces(&rust_file, "const IPIO2: ");
    assert_eq!(zig_table.len(), 690);
    assert_eq!(zig_table, rust_table);
}

fn log_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::log_f32(x).to_bits(), zig::log_f32(x).to_bits())
}

#[test]
fn log_f32_a_spread() {
    assert_eq!(differing("log_f32", spread(), log_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn log_f32_every_one() {
    assert_eq!(differing("log_f32", 0..=u32::MAX, log_f32_both), 0);
}

fn log2_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::log2_f32(x).to_bits(), zig::log2_f32(x).to_bits())
}

#[test]
fn log2_f32_a_spread() {
    assert_eq!(differing("log2_f32", spread(), log2_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn log2_f32_every_one() {
    assert_eq!(differing("log2_f32", 0..=u32::MAX, log2_f32_both), 0);
}

fn log10_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::log10_f32(x).to_bits(), zig::log10_f32(x).to_bits())
}

#[test]
fn log10_f32_a_spread() {
    assert_eq!(differing("log10_f32", spread(), log10_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn log10_f32_every_one() {
    assert_eq!(differing("log10_f32", 0..=u32::MAX, log10_f32_both), 0);
}

fn sqrt_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::sqrt_f32(x).to_bits(), zig::sqrt_f32(x).to_bits())
}

#[test]
fn sqrt_f32_a_spread() {
    assert_eq!(differing("sqrt_f32", spread(), sqrt_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn sqrt_f32_every_one() {
    assert_eq!(differing("sqrt_f32", 0..=u32::MAX, sqrt_f32_both), 0);
}

#[test]
fn sqrt_f64_a_spread() {
    let mut wrong = 0u64;
    let near = (-200_000..=200_000).map(|k| (f64::from(k) * 0.000_731).to_bits());
    for bits in spread_f64().chain(near) {
        let x = f64::from_bits(bits);
        let (rust, zig) = (gg_math::sqrt_f64(x).to_bits(), zig::sqrt_f64(x).to_bits());
        if rust != zig {
            if wrong < 8 {
                eprintln!("   sqrt_f64({bits:#018x}): rust {rust:#018x}, zig {zig:#018x}");
            }
            wrong += 1;
        }
    }
    assert_eq!(wrong, 0);
}

fn trunc_f32_both(bits: u32) -> (u32, u32) {
    let x = f32::from_bits(bits);
    (gg_math::trunc_f32(x).to_bits(), zig::trunc_f32(x).to_bits())
}

#[test]
fn trunc_f32_a_spread() {
    assert_eq!(differing("trunc_f32", spread(), trunc_f32_both), 0);
}

#[test]
#[ignore = "every f32 there is: about a minute"]
fn trunc_f32_every_one() {
    assert_eq!(differing("trunc_f32", 0..=u32::MAX, trunc_f32_both), 0);
}

#[test]
fn trunc_f64_a_spread() {
    let mut wrong = 0u64;
    let near = (-200_000..=200_000).map(|k| (f64::from(k) * 0.000_731).to_bits());
    for bits in spread_f64().chain(near) {
        let x = f64::from_bits(bits);
        let (rust, zig) = (gg_math::trunc_f64(x).to_bits(), zig::trunc_f64(x).to_bits());
        if rust != zig {
            if wrong < 8 {
                eprintln!("   trunc_f64({bits:#018x}): rust {rust:#018x}, zig {zig:#018x}");
            }
            wrong += 1;
        }
    }
    assert_eq!(wrong, 0);
}

/// Pairs of f32 for a function of two numbers: every special one against every special one, then
/// `count` pairs of each of three kinds: any two patterns at all; a base and a power of a sensible
/// size, as the game asks; and a base below nought with a whole power.
fn pairs(count: u64) -> impl Iterator<Item = (u32, u32)> {
    const POWERS: [f32; 16] =
        [0.0, -0.0, 0.5, -0.5, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0, 1.5, 2.2, 1.0e9, -1.0e9, 4.0e9, 0.25];
    let special = SPECIAL.into_iter().chain(POWERS.into_iter().map(f32::to_bits));
    let grid = special.clone().flat_map(move |a| special.clone().map(move |b| (a, b)));
    let mut seed: u64 = 0x9e37_79b9_7f4a_7c15;
    let mut next = move || {
        seed ^= seed >> 12;
        seed ^= seed << 25;
        seed ^= seed >> 27;
        seed.wrapping_mul(0x2545_f491_4f6c_dd1d)
    };
    let random = (0..count * 3).map(move |n| {
        let r = next();
        let (a, b) = (u32::try_from(r >> 32).unwrap(), u32::try_from(r & 0xffff_ffff).unwrap());
        // a fraction in [0, 1) from each half
        let (fa, fb) = (f64::from(a) / 4_294_967_296.0, f64::from(b) / 4_294_967_296.0);
        match n % 3 {
            0 => (a, b),
            1 => (narrow(fa * 16.0).to_bits(), narrow(fb * 32.0 - 16.0).to_bits()),
            _ => (narrow(-fa * 16.0).to_bits(), narrow((fb * 64.0 - 32.0).trunc()).to_bits()),
        }
    });
    grid.chain(random)
}

/// A double to the nearest f32, for making test numbers.
fn narrow(x: f64) -> f32 {
    #[allow(clippy::as_conversions)]
    let y = x as f32;
    y
}

fn pow_f32_differing(count: u64) -> u64 {
    let mut wrong = 0u64;
    for (a, b) in pairs(count) {
        let (x, y) = (f32::from_bits(a), f32::from_bits(b));
        let (rust, zig) = (gg_math::pow_f32(x, y).to_bits(), zig::pow_f32(x, y).to_bits());
        if rust != zig {
            if wrong < 8 {
                eprintln!("   pow_f32({a:#010x}, {b:#010x}): rust {rust:#010x}, zig {zig:#010x}");
            }
            wrong += 1;
        }
    }
    wrong
}

#[test]
fn pow_f32_a_spread() {
    // 1,600 special pairs and six million others
    assert_eq!(pow_f32_differing(2_000_000), 0);
}

#[test]
#[ignore = "ten thousand million pairs: a long while"]
fn pow_f32_ten_thousand_million() {
    assert_eq!(pow_f32_differing(3_333_333_334), 0);
}
