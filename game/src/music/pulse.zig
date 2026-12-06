//! The pulse: a beat is a note slowed down (design/the-pulse.md, "A beat is a note, slowed down").
//!
//! A note of so many beats a second, halved eight times, is a pulse of so many beats a minute. So a
//! chord's pulse stands to the day's exactly as its root stands to the day's note, and every tempo
//! in the game is a ratio of 2, 3, 5 and 7 against one number: the Garden's note. Pure arithmetic,
//! like the rest of the music. It knows no world, no thing and no platform.
const std = @import("std");
const maths = @import("../maths.zig");
const note_mod = @import("note.zig");
const Note = note_mod.Note;

/// How many octaves lie between a note and its pulse.
pub const octaves_down = 8;
/// Two to that many: a tick sped up this many times is its note.
pub const slowed: f64 = 256.0;

/// A pulse has registers, as a note does: twice as fast and half as fast are the same pulse. This
/// is the register a thing ticks in when nothing chooses otherwise, in beats a minute.
pub const band_low: f64 = 60.0;
pub const band_high: f64 = 120.0;

/// A note's pulse in beats a minute, given the Garden's C in hertz, in the register it falls in.
pub fn aMinute(n: Note, c_hz: f64) f64 {
    return c_hz * n.value() / slowed * 60.0;
}

/// The same pulse moved by octaves into the band. A float divided or multiplied by two is exact.
pub fn folded(per_minute: f64) f64 {
    var p = per_minute;
    while (p >= band_high) p *= 0.5;
    while (p < band_low) p *= 2.0;
    return p;
}

/// A note's pulse in beats a minute, in the band.
pub fn of(n: Note, c_hz: f64) f64 {
    return folded(aMinute(n, c_hz));
}

/// How long one beat of a pulse lasts, in seconds.
pub fn beatSeconds(per_minute: f64) f64 {
    return 60.0 / per_minute;
}

/// How two pulses stand: `a` ticks `num` times while `b` ticks `den`, in lowest terms, with both
/// taken in the band. Null if the two notes' ratio is too far up the lattice to hold.
pub fn against(a: Note, b: Note) ?struct { num: u64, den: u64 } {
    var between = a.minus(b);
    // bring the ratio into one octave either side of together, as folding the pulses would
    while (between.value() >= 2.0) between.octaves -= 1;
    while (between.value() < 1.0) between.octaves += 1;
    const f = between.frac();
    return .{ .num = f.num, .den = f.den };
}

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const approx = std.testing.expectApproxEqAbs;

test "a tick sped up 256 times is its note" {
    const c_hz: f64 = 261.63;
    const per_second = aMinute(Note.c, c_hz) / 60.0;
    try approx(c_hz, per_second * slowed, 1e-9);
    try expectEqual(@as(f64, 256.0), maths.pow(f64, 2.0, octaves_down));
}

test "folding keeps a pulse and changes only its register" {
    try approx(@as(f64, 61.0), folded(122.0), 1e-12);
    try approx(@as(f64, 61.0), folded(30.5), 1e-12);
    try approx(@as(f64, 61.0), folded(61.0), 1e-12);
    try expect(folded(119.999) < band_high and folded(120.0) == 60.0);
}

test "two pulses stand as their notes do" {
    const lean = against(Note.fifth, Note.c).?;
    try expectEqual(@as(u64, 3), lean.num);
    try expectEqual(@as(u64, 2), lean.den);
    const lift = against(Note.fourth, Note.c).?;
    try expectEqual(@as(u64, 4), lift.num);
    try expectEqual(@as(u64, 3), lift.den);
    // the lift a fifth below home is the same pulse as the lift a fourth above it
    const under = against(Note.r(2, 3), Note.c).?;
    try expectEqual(lift.num, under.num);
    try expectEqual(lift.den, under.den);
}
