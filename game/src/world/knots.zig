//! Knots (SPEC.md 10; design/the-wheel.md, "The first knot: stand where they meet";
//! spec/promises/fights.md, fight.kinds).
//!
//! A knot is fear: two strands tangled, each singing a note and pulsing at its note slowed down, so
//! they stumble against each other and against Hum. The first knots' strands sing C and A, the
//! third and fifth overtones of the F below, and that F is their root: in one cycle of it, slowed,
//! one strand pulses three times and the other five. Rhythm is pitch slowed down (spec/laws.md,
//! "Sound and light"), so everything here is a sum from the world's one beat clock and home's note:
//! a knot's cycle lasts one of Hum's bars stretched by home's pitch against the root, folded into
//! the octave round a bar. With home on the root the cycle is Hum's bar exactly, and both strands
//! land on Hum's one, three and five to a bar: they were never stumbling, they were dancing over a
//! one nobody was singing. Anywhere else the cycle is another length and they fall between Hum's
//! beats.
//!
//! A strike always drains a knot a little; more when one strand pulses with it, most on a meeting,
//! when both do (DECISIONS.md: every hit works wherever home is). Drained to grey it leans, and a
//! cadence landed with home on its root or beside it brings it home: it springs open into a loop,
//! still, and keeps the mood home was in.
//!
//! No platform: only sums every machine agrees on.
const std = @import("std");
const maths = @import("../maths.zig");

pub const max_knots = 8;

/// How a fight with a knot ended (design/the-wheel.md, "Four doors"): by where home stood against
/// its root when a cadence landed on the downbeat. One to its left, the full close: it rings open
/// and comes home, and whatever has its root on the wedge home landed on goes grey and leans in
/// turn. One to its right, the amen: it settles and sleeps, Gentle's comfort. Two to its right, the
/// turn: for one phrase it is kin and fights beside Hum, then comes home. At the far end of either
/// string, five fifths away, the slide: it comes home by a half step, quietly. Anywhere else, home
/// on its root among them, a plain ending: still grey, and calmer a while.
pub const Fate = enum(u8) { none, full_close, amen, turn, slide };

pub fn doorOf(off: i32) Fate {
    return switch (off) {
        -1 => .full_close,
        1 => .amen,
        2 => .turn,
        5, -5 => .slide,
        else => .none,
    };
}

/// The turn: kin for a phrase of four bars. A plain ending: no lunges for two bars.
pub const kin_bars: u64 = 4;
pub const calm_bars: u64 = 2;
/// How hard a kin knot's pulse lands on a knot still coloured, against a strike's.
pub const kin_part: f32 = 0.35;
/// A strand: its note, and which overtone of the knot's root it is.
pub const Strand = struct { hz: f32, over: u8 };

/// How near a strand's pulse must fall to a strike to meet it, in steps of the world's beat.
pub const meet_window: f64 = 8.0;
/// How much colour a strike takes: a little alone, more with one strand, most on a meeting.
pub const drain_alone: f32 = 0.08;
pub const drain_strand: f32 = 0.16;
pub const drain_meeting: f32 = 0.34;
/// How near Hum a knot must be to be struck, and to come home on a cadence.
pub const strike_reach: f32 = 9.0;
pub const home_reach: f32 = 60.0;
/// How near a knot comes to Hum, and how fast it moves, metres a second.
pub const keeps_off: f32 = 6.0;
pub const speed: f32 = 3.0;
pub const notices_within: f32 = 180.0;

pub const Knot = struct {
    x: f32 = 0.0,
    z: f32 = 0.0,
    root_hz: f32 = 0.0,
    strands: [2]Strand = .{ .{ .hz = 0.0, .over = 1 }, .{ .hz = 0.0, .over = 1 } },
    /// Its colour, drained by strikes to nought: grey.
    colour: f32 = 1.0,
    /// Brought home: a loop, still, keeping the mood it was brought home in; and by which door.
    home: bool = false,
    fate: Fate = .none,
    /// The turn: until when, in steps of the world's beat, it is kin and fights beside Hum. A plain
    /// ending: until when it is calmer and does not lunge.
    kin_until: u64 = 0,
    calm_until: u64 = 0,
    gift: u8 = 0,
    /// Where on the circle round Hum it keeps.
    around: f32 = 0.0,
    /// The world's thing for each strand, so each shines as loud as it sounds.
    thing: [2]u32 = .{ 0, 0 },
    /// When each strand last pulsed, in steps of the world's beat (for the drawing's jerk).
    pulsed: [2]u64 = .{ 0, 0 },
    /// A lunge: the step of the world's beat it began, so that it arrives on the knot's one.
    lunge_from: u64 = never_lunged,
    /// Its arrival has landed once; a slow clock may hold the same integer for several frames.
    lunge_landed: bool = false,
    /// Where its cycle starts, in steps of the world's beat: nought, until a clap sets it to then.
    phase_from: u64 = 0,
    /// It has heard Hum's call, and comes to where it came from.
    heard: bool = false,
    /// How far round it has turned: once for each beat between its cycle and Hum's bar, so on its
    /// own root, in step, it stands still (law 3; the figure between Hum and Drip that stopped).
    spin: f32 = 0.0,
};

/// Once the place has stood, a knot that hears Hum's call comes to it: this fast while far, at its
/// own pace within this much of Hum.
pub const come_speed: f32 = 8.0;
pub const come_near: f32 = 60.0;

pub const never_lunged: u64 = std.math.maxInt(u64);
/// A lunge lasts this many steps of the world's beat and arrives halfway, on the knot's one; it
/// closes this part of the way to Hum.
pub const lunge_steps: u64 = 24;
pub const lunge_reach: f32 = 0.8;
/// A dodge this near a lunge's arrival, in steps of the world's beat, opens the pocket: time
/// thickens to this pace for this many steps, and a strike in it takes this much more.
pub const dodge_window: u64 = 8;
pub const pocket: f32 = 0.4;
pub const pocket_steps: u64 = 100;
pub const pocket_drain: f32 = 0.15;
/// A lunge that lands knocks Hum back this far, and dims it.
pub const knock_back: f32 = 1.6;
/// The afterimage: up to four layers, each a bar's strikes landing again from beside Hum, at this
/// part of a strike's drain; the clap spends them, each layer taking this much from every knot near,
/// and sets every knot within this reach to the start of its cycle (law 3).
pub const layers_most = 4;
pub const strikes_in_a_bar = 8;
pub const ghost_part: f32 = 0.5;
pub const clap_per_layer: f32 = 0.12;
pub const clap_reach: f32 = 18.0;
/// A looper's feedback: each bar out of the pocket every layer lands this much softer, and a layer
/// softer than the least is gone. While you stay in the pocket they hold.
pub const layer_fades: f32 = 0.5;
pub const layer_least: f32 = 0.2;

/// The next step of the world's beat at which both a knot's strands pulse together: its one.
pub fn nextOne(clock: u64, cycle: f64) u64 {
    const c = @as(f64, @floatFromInt(clock));
    return @intFromFloat(@ceil(c / cycle) * cycle);
}

/// A knot's cycle, in steps of the world's beat: a bar stretched by home's pitch against its root,
/// folded by octaves into the range round a bar.
pub fn cycleSteps(bar_steps: f64, home_hz: f32, root_hz: f32) f64 {
    var ratio = @as(f64, home_hz) / @as(f64, root_hz);
    while (ratio >= std.math.sqrt2) ratio *= 0.5;
    while (ratio < 1.0 / std.math.sqrt2) ratio *= 2.0;
    return bar_steps * ratio;
}

/// How far a moment of the world's beat is from the nearest pulse of a strand, in steps.
pub fn fromPulse(clock: f64, cycle: f64, over: u8) f64 {
    const period = cycle / @as(f64, @floatFromInt(over));
    // whole pulses taken away: a float remainder is only ever taken by a power of two
    // (spec/engine.md), and a pulse is not one
    const into = clock - @floor(clock / period) * period;
    return maths.min(into, period - into);
}

/// The strand pulse in `(clock, clock + advance]`, if one falls there. Using the real advance
/// keeps pulses intact above 72 BPM and while the clock is thickening.
pub fn pulseAt(clock: f64, cycle: f64, over: u8, advance: f64) ?f64 {
    const period = cycle / @as(f64, @floatFromInt(over));
    if (period <= 0.0 or advance <= 0.0) return null;
    const at = (@floor(clock / period) + 1.0) * period;
    return if (at <= clock + advance) at else null;
}

/// What a strike at a moment of the beat takes from a knot: alone, with one strand, or a meeting.
pub fn drainAt(k: *const Knot, clock: f64, cycle: f64, window: f64) f32 {
    var met: u32 = 0;
    for (k.strands) |s| {
        if (fromPulse(clock, cycle, s.over) <= window) met += 1;
    }
    return switch (met) {
        0 => drain_alone,
        1 => drain_strand,
        else => drain_meeting,
    };
}

test "strand pulses survive every skipped integer clock at 108 BPM" {
    const cycle: f64 = 200.0;
    var threes: u32 = 0;
    var fives: u32 = 0;
    var pos: f64 = 0.0;
    // 108 / 72 = 1.5: the integer sequence is 0, 1, 3, 4, 6, ... . Across two
    // cycles each strand must still pulse exactly three/five times per cycle, once only.
    while (pos < 400.0) : (pos += 1.5) {
        if (pulseAt(pos, cycle, 3, 1.5) != null) threes += 1;
        if (pulseAt(pos, cycle, 5, 1.5) != null) fives += 1;
    }
    try std.testing.expectEqual(@as(u32, 6), threes);
    try std.testing.expectEqual(@as(u32, 10), fives);
}

test "a knot dances on Hum's one with home on its root, and stumbles anywhere else" {
    const c: f32 = 261.63;
    const f = c * 2.0 / 3.0; // the F below, as the root
    const bar: f64 = 200.0;
    // with home on the root, the cycle is Hum's bar, and both strands pulse on the one
    const at_root = cycleSteps(bar, f, f);
    try std.testing.expectEqual(bar, at_root);
    var k = Knot{ .root_hz = f, .strands = .{ .{ .hz = c, .over = 3 }, .{ .hz = c * 5.0 / 3.0, .over = 5 } } };
    try std.testing.expectEqual(drain_meeting, drainAt(&k, 400.0, at_root, meet_window));
    // on Hum's other beats only... nothing meets: three and five fall between them
    try std.testing.expectEqual(drain_alone, drainAt(&k, 450.0, at_root, meet_window));
    // with home on C the cycle is three quarters of a bar: C meets every beat, A only some
    const at_c = cycleSteps(bar, c, f);
    try std.testing.expect(@abs(at_c - 150.0) < 0.01);
    try std.testing.expectEqual(drain_strand, drainAt(&k, 50.0, at_c, meet_window));
    // and the downbeat is no meeting: the dance's one is not Hum's
    try std.testing.expect(drainAt(&k, 200.0, at_c, meet_window) < drain_meeting);
}

test "the four doors stand where home is against the root" {
    try std.testing.expectEqual(Fate.full_close, doorOf(-1));
    try std.testing.expectEqual(Fate.amen, doorOf(1));
    try std.testing.expectEqual(Fate.turn, doorOf(2));
    try std.testing.expectEqual(Fate.slide, doorOf(5));
    try std.testing.expectEqual(Fate.slide, doorOf(-5));
    // on its root, or anywhere else, a plain ending
    try std.testing.expectEqual(Fate.none, doorOf(0));
    try std.testing.expectEqual(Fate.none, doorOf(3));
    try std.testing.expectEqual(Fate.none, doorOf(-2));
}
