//! How many overtones can one core render in half a sound buffer?
//!
//! The twin of game/bench/modes.zig, sum for sum: every overtone is one two-pole filter,
//! y = a1*y1 + a2*y2 + g*x, rendered one at a time and four abreast. It prints the same lines, and
//! the mark of the sound at the end of each line must be the Zig's on the same machine: then the
//! Rust renders the very same samples, and the only thing left to compare is the time.
//!
//! Here the four abreast are a plain array of four, left to the compiler to turn into the
//! processor's own four-wide instructions. Whether it does is what this measures.

use std::time::Instant;

const RATE: f32 = 48000.0;
const FRAMES: usize = 128;
const MAX_GROUPS: usize = 2048; // 8,192 overtones
/// Two pi, as an f32.
const TWO_PI: f32 = f32::from_bits(0x40c9_0fdb);

type V = [f32; 4];

struct Bank {
    a1: Vec<V>,
    a2: Vec<V>,
    gain: Vec<V>,
    y1: Vec<V>,
    y2: Vec<V>,
    s_a1: Vec<f32>,
    s_a2: Vec<f32>,
    s_gain: Vec<f32>,
    s_y1: Vec<f32>,
    s_y2: Vec<f32>,
}

struct Noise {
    s: u32,
}

impl Noise {
    fn next(&mut self) -> f32 {
        self.s ^= self.s << 13;
        self.s ^= self.s >> 17;
        self.s ^= self.s << 5;
        // the top 24 bits as a whole number with a sign, over two to the 23
        let top = i32::from_ne_bytes(self.s.to_ne_bytes()) >> 8;
        whole(top) * (1.0 / 8_388_608.0)
    }
}

/// A whole number of 24 bits or fewer as an f32: exact.
fn whole(k: i32) -> f32 {
    #[allow(clippy::as_conversions)]
    let f = k as f32;
    f
}

fn count(k: usize) -> f32 {
    whole(i32::try_from(k).unwrap())
}

fn set_up() -> Bank {
    let n = MAX_GROUPS * 4;
    let mut b = Bank {
        a1: vec![[0.0; 4]; MAX_GROUPS],
        a2: vec![[0.0; 4]; MAX_GROUPS],
        gain: vec![[0.0; 4]; MAX_GROUPS],
        y1: vec![[0.0; 4]; MAX_GROUPS],
        y2: vec![[0.0; 4]; MAX_GROUPS],
        s_a1: vec![0.0; n],
        s_a2: vec![0.0; n],
        s_gain: vec![0.0; n],
        s_y1: vec![0.0; n],
        s_y2: vec![0.0; n],
    };
    for i in 0..n {
        let t = count(i % 257) / 256.0;
        let hz = 80.0 * gg_math::pow_f32(112.5, t);
        let ring = 0.25 + 1.75 * count((i * 7) % 64) / 63.0;
        let r = gg_math::exp_f32(-1.0 / (ring * RATE / 6.91));
        let theta = TWO_PI * hz / RATE;
        b.s_a1[i] = 2.0 * r * gg_math::cos_f32(theta);
        b.s_a2[i] = -(r * r);
        b.s_gain[i] = (1.0 - r) * 0.05;
    }
    for g in 0..MAX_GROUPS {
        for lane in 0..4 {
            b.a1[g][lane] = b.s_a1[g * 4 + lane];
            b.a2[g][lane] = b.s_a2[g * 4 + lane];
            b.gain[g][lane] = b.s_gain[g * 4 + lane];
        }
    }
    b
}

#[inline(never)]
fn render_vec(b: &mut Bank, groups: usize, x: &[f32; FRAMES], out: &mut [f32; FRAMES]) {
    let mut acc = [[0.0f32; 4]; FRAMES];
    for g in 0..groups {
        let ca1 = b.a1[g];
        let ca2 = b.a2[g];
        let cg = b.gain[g];
        let mut p1 = b.y1[g];
        let mut p2 = b.y2[g];
        for (a, &xin) in acc.iter_mut().zip(x.iter()) {
            let mut y0 = [0.0f32; 4];
            for lane in 0..4 {
                y0[lane] = ca1[lane] * p1[lane] + ca2[lane] * p2[lane] + cg[lane] * xin;
                a[lane] += y0[lane];
            }
            p2 = p1;
            p1 = y0;
        }
        b.y1[g] = p1;
        b.y2[g] = p2;
    }
    for (o, a) in out.iter_mut().zip(acc.iter()) {
        *o = (a[0] + a[1]) + (a[2] + a[3]);
    }
}

#[inline(never)]
fn render_scalar(b: &mut Bank, modes: usize, x: &[f32; FRAMES], out: &mut [f32; FRAMES]) {
    out.fill(0.0);
    for m in 0..modes {
        let ca1 = b.s_a1[m];
        let ca2 = b.s_a2[m];
        let cg = b.s_gain[m];
        let mut p1 = b.s_y1[m];
        let mut p2 = b.s_y2[m];
        for (o, &xin) in out.iter_mut().zip(x.iter()) {
            let y0 = ca1 * p1 + ca2 * p2 + cg * xin;
            *o += y0;
            p2 = p1;
            p1 = y0;
        }
        b.s_y1[m] = p1;
        b.s_y2[m] = p2;
    }
}

fn hash(h: u64, out: &[f32; FRAMES]) -> u64 {
    let mut x = h;
    for v in out {
        x ^= u64::from(v.to_bits());
        x = x.wrapping_mul(0x100_0000_01b3);
    }
    x
}

const BLOCKS: usize = 3000;

fn run(vec: bool, modes: usize) {
    let mut b = set_up();
    let mut noise = Noise { s: 0x1234_5678 };
    let mut x = [0.0f32; FRAMES];
    let mut out = [0.0f32; FRAMES];
    let mut h: u64 = 0xcbf2_9ce4_8422_2325;
    let mut loudest: f32 = 0.0;
    let mut times: Vec<f64> = Vec::with_capacity(BLOCKS);
    for block in 0..BLOCKS + 200 {
        for (n, v) in x.iter_mut().enumerate() {
            *v = if n < 24 { noise.next() } else { 0.0 };
        }
        let t0 = Instant::now();
        if vec {
            render_vec(&mut b, modes / 4, &x, &mut out);
        } else {
            render_scalar(&mut b, modes, &x, &mut out);
        }
        let us = t0.elapsed().as_secs_f64() * 1e6;
        if block >= 200 {
            times.push(us);
        }
        h = hash(h, &out);
        for v in &out {
            if v.abs() > loudest {
                loudest = v.abs();
            }
        }
    }
    times.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let mean = times.iter().sum::<f64>() / f64::from(u32::try_from(BLOCKS).unwrap());
    let p99 = times[BLOCKS * 99 / 100];
    let worst = times[BLOCKS - 1];
    let each = f64::from(u32::try_from(modes * FRAMES).unwrap());
    let ns_per = mean * 1000.0 / each;
    let fit = f64::from(u32::try_from(modes).unwrap()) * (2667.0 * 0.5) / p99;
    println!(
        "{} {:>5} overtones: mean {:>7.1} us, 99% {:>7.1}, worst {:>7.1}; {:.2} ns each; {:>5.0} fit in half a buffer; loudest {:.3}; sound {:016x}",
        if vec { "four abreast" } else { "one at a time" },
        modes,
        mean,
        p99,
        worst,
        ns_per,
        fit,
        loudest,
        h
    );
}

fn main() {
    println!("overtone bank (Rust), {FRAMES} frames a buffer at {RATE:.0} Hz, {BLOCKS} buffers timed each");
    for m in [256, 1024, 2048, 4096] {
        run(false, m);
    }
    for m in [256, 1024, 2048, 4096, 8192] {
        run(true, m);
    }
}
