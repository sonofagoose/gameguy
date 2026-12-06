//! How many modes can Sonido's own modal bank render in half a sound buffer, on one core?
//!
//! The same question game/bench/modes.zig asks of the game's bank, asked of
//! `sonido_synth::modal::ModalBank` as it stands in ../sonido, through its own doors
//! (`set_partials`, `process_add`). The modes are spread as the game's bench spreads them. The
//! mark at the end of each line is of every sample rendered: where it is the same on two machines,
//! Sonido's bank gives the same sound on both.

use sonido_synth::modal::ModalBank;
use std::time::Instant;

const RATE: f32 = 48000.0;
const FRAMES: usize = 128;
const BLOCKS: usize = 3000;

struct Noise {
    s: u32,
}

impl Noise {
    fn next(&mut self) -> f32 {
        self.s ^= self.s << 13;
        self.s ^= self.s >> 17;
        self.s ^= self.s << 5;
        (i32::from_ne_bytes(self.s.to_ne_bytes()) >> 8) as f32 * (1.0 / 8_388_608.0)
    }
}

fn run<const G: usize>(modes: usize) {
    let mut bank: Box<ModalBank<G>> = Box::new(ModalBank::new(RATE));
    let partials: Vec<(f32, f32, f32)> = (0..modes)
        .map(|i| {
            let t = (i % 257) as f32 / 256.0;
            let hz = 80.0 * libm_free_pow(112.5, t);
            let ring = 0.25 + 1.75 * ((i * 7) % 64) as f32 / 63.0;
            (hz, 0.05, ring)
        })
        .collect();
    bank.set_partials(&partials);
    let live = bank.modes();

    let mut noise = Noise { s: 0x1234_5678 };
    let mut x = [0.0f32; FRAMES];
    let mut out = [0.0f32; FRAMES];
    let mut h: u64 = 0xcbf2_9ce4_8422_2325;
    let mut loudest = 0.0f32;
    let mut times = Vec::with_capacity(BLOCKS);
    for block in 0..BLOCKS + 200 {
        for (n, v) in x.iter_mut().enumerate() {
            *v = if n < 24 { noise.next() } else { 0.0 };
        }
        out.fill(0.0);
        let t0 = Instant::now();
        bank.process_add(&x, &mut out, 1.0);
        let us = t0.elapsed().as_secs_f64() * 1e6;
        if block >= 200 {
            times.push(us);
        }
        for v in &out {
            h ^= u64::from(v.to_bits());
            h = h.wrapping_mul(0x100_0000_01b3);
            loudest = loudest.max(v.abs());
        }
    }
    times.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let mean = times.iter().sum::<f64>() / BLOCKS as f64;
    let p99 = times[BLOCKS * 99 / 100];
    let worst = times[BLOCKS - 1];
    let ns_per = mean * 1000.0 / (live * FRAMES) as f64;
    let fit = live as f64 * (2667.0 * 0.5) / p99;
    println!(
        "sonido ModalBank {live:>5} modes: mean {mean:>7.1} us, 99% {p99:>7.1}, worst {worst:>7.1}; {ns_per:.2} ns each; {fit:>5.0} fit in half a buffer; loudest {loudest:.3}; sound {h:016x}"
    );
}

/// A power for spreading the test's pitches. Worked by repeated square roots of the base so that
/// it is the same bits on every machine without any maths library: `t` is a whole number of 256ths.
fn libm_free_pow(base: f32, t: f32) -> f32 {
    let steps = (t * 256.0) as u32; // 0..=256
    // base^(steps/256) = product of base^(1/2^k) for the set bits of steps, with base^(1/256) from eight roots
    let mut root = base as f64;
    let mut roots = [0.0f64; 9]; // roots[k] = base^(1/2^k)
    for r in roots.iter_mut() {
        *r = root;
        root = root.sqrt();
    }
    let mut out = 1.0f64;
    for k in 0..=8 {
        if steps & (1 << (8 - k)) != 0 {
            out *= roots[k];
        }
    }
    out as f32
}

fn main() {
    println!("Sonido's modal bank, {FRAMES} frames a buffer at {RATE:.0} Hz, {BLOCKS} buffers timed each");
    run::<64>(256);
    run::<256>(1024);
    run::<512>(2048);
    run::<1024>(4096);
}
