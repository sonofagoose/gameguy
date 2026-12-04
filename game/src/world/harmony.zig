//! The harmony the world stands in, and the world answering it (docs/engine.md, "The harmony" and
//! "One step, in order"; True 24-Cell Concentric Circle of Fifths).
//!
//! This is the single bridge where the world's day and 2D Circle-of-Fifths coordinate
//! `(home_k, home_minor)` become exact rational music (`music/`), voice-led pure major/minor
//! triads or open fifths, standings for all twelve colours, and chord labels shared by the live
//! Circle Compass, 3D R1 Wheel, Pause Workbench, and logs.
//!
//! No platform.
const std = @import("std");
const world_mod = @import("world.zig");
const World = world_mod.World;
const music = @import("../music/music.zig");
const standing = @import("../law/standing.zig");
const react = @import("../law/react.zig");
const feel = @import("../feel.zig");
const land = world_mod.land;

/// How Hum voices chords (cycled with D-pad Left / Right).
pub const VoicingMode = enum(u8) {
    open_5th = 0,
    triad = 1,
    low_bass = 2,

    pub fn fromU8(v: u8) VoicingMode {
        return switch (v) {
            0 => .open_5th,
            2 => .low_bass,
            else => .triad,
        };
    }

    pub fn label(self: VoicingMode) []const u8 {
        return switch (self) {
            .open_5th => "5TH",
            .triad => "TRIAD",
            .low_bass => "BASS",
        };
    }
};

/// The day. Until a morning can be chosen on the island it is always the Garden's own (C).
pub fn day(w: *const World) music.Day {
    _ = w;
    return .{};
}

/// The active cell on the true 24-cell concentric Circle of Fifths.
pub fn cell(w: *const World) music.wheel.Cell {
    return w.homeCell();
}

/// How far Hum's chord voicing opens: bare fifths in `open_5th`, pure just triad in `triad`/`low_bass`.
pub fn voice(w: *const World) music.Voice {
    return if (VoicingMode.fromU8(w.voicing) == .open_5th) music.Voice.open_fifths else music.Voice.warm;
}

/// The exact just-intoned major or minor chord at `(home_k, home_minor)`.
pub fn chord(w: *const World) music.Chord {
    return day(w).chordOn(cell(w));
}

/// The notes of the active chord that are sounding.
pub fn members(w: *const World) music.chord.Members {
    return chord(w).plain(voice(w));
}

/// Where things lean toward: the middle of the Garden, which is its Mirror Pool.
pub fn home(w: *const World) [2]f32 {
    _ = w;
    return .{ land.pool[0], land.pool[1] };
}

/// Pure frequency of any of the 24 Circle-of-Fifths cells folded into `[day_hz, 2 * day_hz)` so
/// Hum's call, hum, and fork remain in the clear speaker-friendly register.
pub fn cellHz(day_hz: f32, c: music.wheel.Cell) f32 {
    const ch = (music.Day{}).chordOn(c);
    var hz: f32 = @floatCast(ch.root.hz(day_hz));
    while (hz < day_hz * 0.999) hz *= 2.0;
    while (hz >= day_hz * 1.999) hz *= 0.5;
    return hz;
}

/// Pure ASCII chord letter for any of the 24 cells (`"C"`, `"Am"`, `"F#"`, `"D#m"`, ...).
pub fn cellShort(c: music.wheel.Cell) []const u8 {
    return c.name();
}

/// ASCII face label for a cell on the given day (today's sunlit 6 faces vs outside/far).
pub fn cellFace(d: music.Day, c: music.wheel.Cell) []const u8 {
    return switch (d.face(c)) {
        .home => "HOME",
        .floats => "LIFT",
        .leans => "LEAN",
        .runs => "RUNS",
        .remembers => "REMEMBERS",
        .aches => "ACHES",
        .asleep => blk: {
            const dist = music.wheel.steps(d.land(), c.at);
            break :blk if (dist == 6 or dist == -6) "FAR" else "OUTSIDE";
        },
    };
}

const full_names_c = [2][12][]const u8{
    .{
        "C  HOME",
        "G  LEAN",
        "D  OUTSIDE",
        "A  OUTSIDE",
        "E  OUTSIDE",
        "B  OUTSIDE",
        "F#  FAR",
        "Db  OUTSIDE",
        "Ab  OUTSIDE",
        "Eb  OUTSIDE",
        "Bb  OUTSIDE",
        "F  LIFT",
    },
    .{
        "Am  REMEMBERS",
        "Em  ACHES",
        "Bm  OUTSIDE",
        "F#m  OUTSIDE",
        "C#m  OUTSIDE",
        "G#m  OUTSIDE",
        "D#m  FAR",
        "Bbm  OUTSIDE",
        "Fm  OUTSIDE",
        "Cm  OUTSIDE",
        "Gm  OUTSIDE",
        "Dm  RUNS",
    },
};

/// ASCII full label for any of the 24 cells on Day C (HUD, Pause Menu, Arena, logs).
pub fn cellName(c: music.wheel.Cell) []const u8 {
    return full_names_c[@intFromEnum(c.ring)][c.at];
}

/// Voice-led pure major/minor chord voicing (open fifths, pure just triad, or low-bass triad).
/// Notes whose pitch colour stayed from the previous cell are marked `kept` so they continue
/// floating undisturbed rather than hard-restriking; moved notes land in the clear speaker octave.
pub const Voicing = struct {
    /// Optional bass/ground anchor underneath (0 when omitted so outside keys stay pure).
    ground_hz: f32 = 0.0,
    notes: [3]f32 = .{ 0.0, 0.0, 0.0 },
    kept: [3]bool = .{ false, false, false },
    roles: [3]music.chord.Role = .{ .root, .fifth, .third },
    n: u8 = 0,
};

/// Fold chord tones into the clear speaker-friendly mid octave `[E4 .. E5]` (`[1.25, 2.55] * day_hz`)
/// so adjacent steps around the Circle AND vertical Major <-> Relative Minor drops keep shared
/// common tones at the exact same pitch in hertz.
fn foldChordTone(day_hz: f32, hz0: f32) f32 {
    var hz = hz0;
    const lo = day_hz * 1.25;
    const hi = day_hz * 2.55;
    while (hz < lo) hz *= 2.0;
    while (hz > hi) hz *= 0.5;
    return hz;
}

pub fn chordVoicing(day_hz: f32, from: music.wheel.Cell, to: music.wheel.Cell, mode: VoicingMode) Voicing {
    const d = music.Day{};
    const v_voice = if (mode == .open_5th) music.Voice.open_fifths else music.Voice.warm;
    const prev_ch = d.chordOn(from);
    const next_ch = d.chordOn(to);
    const prev = prev_ch.plain(v_voice);
    const next = next_ch.plain(v_voice);
    const chg = music.change.between(prev, next);

    var out = Voicing{ .n = next.n };
    if (mode == .low_bass) {
        // Low-bass voicing anchors the chord's own root an octave underneath
        out.ground_hz = cellHz(day_hz, to) * 0.5;
    } else if (d.face(to).awake() and next.n > 0 and next.notes[0].cell() != d.land()) {
        // Inside today's 6 sunlit cells, keep a soft Garden ground anchor underneath non-C chords
        out.ground_hz = day_hz * 0.5;
    }

    const same_cell = from.ring == to.ring and from.at == to.at;
    for (0..next.n) |i| {
        const note = next.notes[i];
        const stayed = !same_cell and (chg.shared & music.wheel.colour(note.cell())) != 0;
        out.kept[i] = stayed;
        out.roles[i] = next.roles[i];
        var hz: f32 = @floatCast(note.hz(day_hz));
        for (chg.slice()) |mv| {
            if (mv.to.cell() == note.cell()) {
                hz = @floatCast(mv.to.hz(day_hz));
                break;
            }
        }
        out.notes[i] = foldChordTone(day_hz, hz);
    }
    return out;
}

/// Classify a transition between any two cells on the 24-cell Circle of Fifths (day-agnostic).
pub fn changeWay(d: music.Day, from: music.wheel.Cell, to: music.wheel.Cell) music.change.Way {
    if (from.ring == to.ring and from.at == to.at) return .none;
    const df = music.wheel.steps(d.land(), from.at);
    const dt_step = music.wheel.steps(d.land(), to.at);
    // Deceptive Turn: stepping from home's lean (G) into home's relative minor (Am), or direct ring flip
    if (from.ring == .outer and df == 1 and to.ring == .inner and dt_step == 0) return .turn;
    if (from.at == to.at and from.ring != to.ring) return .turn;
    if (from.ring == to.ring) {
        if (df == 1 and dt_step == 0) return .full_close;
        if (df == -1 and dt_step == 0) return .amen;
        if (music.wheel.steps(to.at, from.at) == 1) return .long_way;
    } else if (music.wheel.steps(to.at, from.at) == 1) {
        // Cross-ring falling fifths (e.g. Em -> Am -> Dm -> G -> C, or D -> G)
        return .long_way;
    }
    return .none;
}

/// Whether `from -> to` is a sharpward secondary dominant resolution (design/the-game.md:
/// D -> G, A -> Dm, E -> Am, B -> Em — any sharpward major cell leaning on the sunlit chord
/// one fifth flatward of it). Day-key agnostic across all 12 lands.
pub fn isSecondaryDominant(d: music.Day, from: music.wheel.Cell, to: music.wheel.Cell) bool {
    if (from.ring != .outer) return false;
    const df = music.wheel.steps(d.land(), from.at);
    if (df < 2 or df > 5) return false; // D (+2), A (+3), E (+4), B (+5) on Day C
    if (!d.face(to).awake()) return false;
    // Target's root cell must sit one fifth flatward of `from.at`!
    // Outer cells have root at `to.at`; inner minor cells have root at `(to.at + 3) % 12`.
    const to_root_cell: u4 = if (to.ring == .outer) to.at else @intCast((@as(u8, to.at) + 3) % 12);
    return music.wheel.steps(to_root_cell, from.at) == 1;
}

/// Whether `from -> to` is a tritone-substitution slide home (design/the-game.md:
/// D♭ -> C, sharing the restless B/F pair with G7). Day-key agnostic.
pub fn isTritoneSub(d: music.Day, from: music.wheel.Cell, to: music.wheel.Cell) bool {
    if (d.face(to) != .home) return false;
    if (from.ring != .outer) return false;
    const df = music.wheel.steps(d.land(), from.at);
    // D♭ sits 5 fifths flatward (-5) of C (and F#/G♭ sits at ±6 tritone from C)
    return df == -5 or df == 6 or df == -6;
}

/// Borrowed flatward weather atmosphere (design/the-game.md, "Outside the key"):
/// B♭ (-2), E♭ (-3), A♭ (-4), D♭ (-5) bring subtle tinted weather shimmer (`r, g, b, strength`).
pub fn borrowedWeather(d: music.Day, cur: music.wheel.Cell) [4]f32 {
    if (cur.ring != .outer) return .{ 0.0, 0.0, 0.0, 0.0 };
    const dist = music.wheel.steps(d.land(), cur.at);
    return switch (dist) {
        -2 => .{ 0.28, 0.72, 0.85, 0.35 }, // B♭: cool cyan mist
        -3 => .{ 0.25, 0.56, 0.92, 0.45 }, // E♭: azure rain air
        -4 => .{ 0.32, 0.44, 0.90, 0.52 }, // A♭: deep blue dusk
        -5 => .{ 0.54, 0.38, 0.88, 0.58 }, // D♭: twilight violet
        else => .{ 0.0, 0.0, 0.0, 0.0 },
    };
}

/// Physical movement/body scale for the active chord, supporting both canonical models on Pause BENCH
/// (ROADMAP 1.20): Six Bodies + Square Axes (`elevator == false`) vs Harmonic Elevator (`true`).
pub const BodyFeel = struct {
    lift_pull: f32 = 1.0,
    speed_mul: f32 = 1.0,
    slide_drag: f32 = 1.0,
    strike_mul: f32 = 1.0,
};

pub fn bodyScale(d: music.Day, cur: music.wheel.Cell, elevator: bool) BodyFeel {
    const f = feel.now;
    if (elevator) {
        // Harmonic Elevator (the-wormhole.md Part 2): flatward lifts floor-by-floor; sharpward pulls
        const dist = music.wheel.steps(d.land(), cur.at);
        if (dist < 0) {
            // Flatward: progressively lighter (F=-1 .. Db=-5)
            const k: f32 = @floatFromInt(-dist);
            const pull = std.math.clamp(1.0 - (1.0 - f.lift_pull) * (0.72 + 0.14 * k), 0.32, 1.0);
            return .{ .lift_pull = pull, .speed_mul = 1.0 + 0.03 * k, .slide_drag = if (cur.ring == .inner) 0.65 else 1.0, .strike_mul = 1.0 };
        } else if (dist > 0) {
            // Sharpward: progressively faster / more pulling (G=+1 .. F#=+6)
            const k: f32 = @floatFromInt(@min(dist, 5));
            const sp = 1.0 + (f.lean_speed - 1.0) * (0.78 + 0.12 * k);
            return .{ .lift_pull = 1.0 + 0.04 * k, .speed_mul = sp, .slide_drag = 1.0, .strike_mul = 1.0 + 0.08 * k };
        }
        return .{ .strike_mul = if (cur.ring == .inner) 1.05 else 1.0 };
    }
    // Six Bodies + Square Axes (design/the-game.md & the-wormhole.md Part 2)
    return switch (d.face(cur)) {
        .floats => .{ .lift_pull = f.lift_pull },
        .home => .{},
        .leans => .{ .speed_mul = f.lean_speed },
        .runs => .{ .lift_pull = 0.85, .speed_mul = 1.12, .slide_drag = 0.45 }, // Dm: slides smoothly
        .remembers => .{ .speed_mul = 0.94 }, // Am: small and close
        .aches => .{ .speed_mul = 1.06, .strike_mul = 1.35 }, // Em: hits hard
        .asleep => switch (d.axis(cur)) {
            .lift => .{ .lift_pull = @min(0.82, f.lift_pull + 0.18) },
            .lean => .{ .speed_mul = 1.0 + (f.lean_speed - 1.0) * 0.72, .strike_mul = 1.15 },
            .hold => .{},
        },
    };
}

/// Preview brightness array for the live Garden while holding R1 over `hover` (ROADMAP 1.21):
/// shared overlapping tones shine 1.0 (solid bridge footing!), newly entering tones shimmer 0.55,
/// and departing tones dim to 0.15.
pub fn wormholePreview(w: *const World, hover: music.wheel.Cell) [12]f32 {
    const d = day(w);
    const v = voice(w);
    const cur_cols = d.chordOn(cell(w)).plain(v).colours();
    const hov_cols = d.chordOn(hover).plain(v).colours();
    var out: [12]f32 = @splat(0.0);
    for (0..12) |i| {
        const bit = music.wheel.colour(@intCast(i));
        const in_cur = (cur_cols & bit) != 0;
        const in_hov = (hov_cols & bit) != 0;
        out[i] = if (in_cur and in_hov) 1.0 else if (in_hov) 0.55 else if (in_cur) 0.15 else 0.0;
    }
    return out;
}

/// Stateless voice-led melodic fork pitch chooser (ROADMAP 1.16: "The fork is the tune").
/// Shared identically between `world.strike()` and `dark.zig`'s audio-thread pre-strike.
pub const ForkStep = struct { hz: f32, dir: i8 };

pub fn nextForkHz(
    day_hz: f32,
    cur: music.wheel.Cell,
    mode: VoicingMode,
    last_hz: f32,
    last_cell: music.wheel.Cell,
    last_dir: i8,
    hum_vy: f32,
    motion_mode: bool,
) ForkStep {
    const d = music.Day{};
    const v = if (mode == .open_5th) music.Voice.open_fifths else music.Voice.warm;
    const mem = d.chordOn(cur).plain(v);
    const lo = day_hz * 1.5;
    const hi = day_hz * 4.1;

    // Collect every rational chord tone in the clear mono-speaker fork register `[lo, hi]`, sorted ascending.
    var cands: [16]f32 = undefined;
    var n: usize = 0;
    for (0..mem.n) |i| {
        var f: f32 = @floatCast(mem.notes[i].hz(day_hz));
        while (f < lo) f *= 2.0;
        while (f > hi) f *= 0.5;
        while (f * 0.5 >= lo) f *= 0.5;
        while (f <= hi and n < cands.len) : (f *= 2.0) {
            if (f >= lo) {
                // avoid exact duplicates
                var dup = false;
                for (cands[0..n]) |ex| {
                    if (@abs(ex - f) < 0.5) dup = true;
                }
                if (!dup) {
                    cands[n] = f;
                    n += 1;
                }
            }
        }
    }
    if (n == 0) return .{ .hz = day_hz * 2.0, .dir = 1 };
    // insertion sort ascending
    for (1..n) |i| {
        const key = cands[i];
        var j = i;
        while (j > 0 and cands[j - 1] > key) : (j -= 1) cands[j] = cands[j - 1];
        cands[j] = key;
    }

    // First strike ever: anchor cleanly on the chord's own tonic in `[1.75, 3.5] * day_hz` (523.25 Hz on C).
    if (last_hz <= 1.0) {
        var root = cellHz(day_hz, cur) * 2.0;
        while (root < day_hz * 1.75) root *= 2.0;
        while (root > day_hz * 3.55) root *= 0.5;
        return .{ .hz = root, .dir = 1 };
    }

    // Motion candidate (BENCH A/B): rising Hum steps strictly up; falling Hum steps strictly down.
    if (motion_mode and @abs(hum_vy) > 0.5) {
        if (hum_vy > 0.5) {
            for (cands[0..n]) |f| {
                if (f > last_hz * 1.015) return .{ .hz = f, .dir = 1 };
            }
            return .{ .hz = cands[n - 1], .dir = -1 };
        } else {
            var idx: usize = n;
            while (idx > 0) {
                idx -= 1;
                if (cands[idx] < last_hz / 1.015) return .{ .hz = cands[idx], .dir = -1 };
            }
            return .{ .hz = cands[0], .dir = 1 };
        }
    }

    const same_cell = cur.ring == last_cell.ring and cur.at == last_cell.at;
    const dir: i8 = if (last_dir < 0) -1 else 1;
    if (same_cell) {
        // Same chord: glide cleanly to the next adjacent chord tone along `dir`, turning at bounds.
        if (dir > 0) {
            for (cands[0..n]) |f| {
                if (f > last_hz * 1.015) return .{ .hz = f, .dir = 1 };
            }
            // Hit ceiling: turn back downward
            var idx: usize = n;
            while (idx > 0) {
                idx -= 1;
                if (cands[idx] < last_hz / 1.015) return .{ .hz = cands[idx], .dir = -1 };
            }
            return .{ .hz = cands[0], .dir = 1 };
        } else {
            var idx: usize = n;
            while (idx > 0) {
                idx -= 1;
                if (cands[idx] < last_hz / 1.015) return .{ .hz = cands[idx], .dir = -1 };
            }
            // Hit floor: turn back upward
            for (cands[0..n]) |f| {
                if (f > last_hz * 1.015) return .{ .hz = f, .dir = 1 };
            }
            return .{ .hz = cands[n - 1], .dir = -1 };
        }
    }

    // Chord changed: pick the nearest distinct chord tone in log-pitch (`|cents| >= 15`)!
    var best_hz = cands[0];
    var best_dist: f32 = std.math.floatMax(f32);
    for (cands[0..n]) |f| {
        const cents = @abs(1200.0 * @log2(f / last_hz));
        if (cents < 15.0) continue; // skip exact unison so every strike moves melodically
        if (cents < best_dist) {
            best_dist = cents;
            best_hz = f;
        }
    }
    if (best_dist == std.math.floatMax(f32)) best_hz = cands[0];
    const next_dir: i8 = if (best_hz >= last_hz) 1 else -1;
    return .{ .hz = best_hz, .dir = next_dir };
}

/// What every colour is to the active chord now. `was` is the previous cell if it just changed.
pub fn standings(w: *const World, was: ?music.wheel.Cell) [12]standing.Standing {
    const d = day(w);
    const cur = cell(w);
    const v = voice(w);
    const before: ?music.chord.Members = if (was) |prev| d.chordOn(prev).plain(v) else null;
    const is_home = cur.ring == .outer and cur.at == d.land();
    return standing.all(d, d.chordOn(cur).plain(v), d.chordOn(cur).root, before, is_home);
}

/// One step of the world answering the chord: what is in it wakes, what lifts rises,
/// what leans tilts and winds, and a step home lands or settles it.
pub fn step(w: *World) void {
    const d = day(w);
    const cur = cell(w);
    const prev = music.wheel.Cell{
        .ring = if (w.react_minor) .inner else .outer,
        .at = @intCast(@mod(@as(i32, w.react_k), 12)),
    };
    const changed = w.react_k != w.home_k or w.react_minor != w.home_minor;
    var way = if (changed) changeWay(d, prev, cur) else .none;
    if (changed and (isSecondaryDominant(d, prev, cur) or isTritoneSub(d, prev, cur))) way = .full_close;
    const all = standings(w, if (changed) prev else null);
    react.step(&w.react, &all, d.axis(cur), way);
    w.react_k = w.home_k;
    w.react_minor = w.home_minor;
}

/// How far a point of a thing has been moved by the chord (law/react.zig).
pub fn moved(w: *const World, col_cell: u8, reacts: react.Reacts, up: f32, x: f32, z: f32) [3]f32 {
    return react.moved(&w.react, col_cell, reacts, up, x, z, home(w));
}

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const approx = std.testing.expectApproxEqAbs;

test "24-cell Circle of Fifths: pure tuning, triad voice-leading (C<->Am keeps 2 tones), and voicing modes" {
    const c_hz: f32 = 261.63;
    const c_maj = music.wheel.Cell{ .ring = .outer, .at = 0 };
    const g_maj = music.wheel.Cell{ .ring = .outer, .at = 1 };
    const f_maj = music.wheel.Cell{ .ring = .outer, .at = 11 };
    const a_min = music.wheel.Cell{ .ring = .inner, .at = 0 };
    const d_min = music.wheel.Cell{ .ring = .inner, .at = 11 };
    const e_min = music.wheel.Cell{ .ring = .inner, .at = 1 };
    const a_maj = music.wheel.Cell{ .ring = .outer, .at = 3 };
    const fs_maj = music.wheel.Cell{ .ring = .outer, .at = 6 };

    // A major (3 o'clock outer) and A minor (12 o'clock inner) are distinct cells with the same root colour
    try expect(a_maj.index() != a_min.index());
    try expectEqual(music.wheel.Ring.outer, a_maj.ring);
    try expectEqual(music.wheel.Ring.inner, a_min.ring);

    // Pure tuning of sunlit six
    try approx(c_hz, cellHz(c_hz, c_maj), 0.01);
    try approx(c_hz * 4.0 / 3.0, cellHz(c_hz, f_maj), 0.01);
    try approx(c_hz * 3.0 / 2.0, cellHz(c_hz, g_maj), 0.01);
    try approx(c_hz * 10.0 / 9.0, cellHz(c_hz, d_min), 0.01);
    try approx(c_hz * 5.0 / 3.0, cellHz(c_hz, a_min), 0.01);
    try approx(c_hz * 5.0 / 4.0, cellHz(c_hz, e_min), 0.01);

    // C -> Am in pure triad mode shares TWO common tones (C and E) and moves only ONE voice (G -> A)!
    const v_rel = chordVoicing(c_hz, c_maj, a_min, .triad);
    try expectEqual(@as(u8, 3), v_rel.n);
    const kept_rel: u8 = @as(u8, @intFromBool(v_rel.kept[0])) + @as(u8, @intFromBool(v_rel.kept[1])) + @as(u8, @intFromBool(v_rel.kept[2]));
    try expectEqual(@as(u8, 2), kept_rel);
    try expect(!v_rel.kept[0]); // A is new
    try expect(v_rel.kept[1]); // E stayed!
    try expect(v_rel.kept[2]); // C stayed!

    // C -> G and C -> F in triad mode each keep 1 common tone (G and C respectively)
    const v_g = chordVoicing(c_hz, c_maj, g_maj, .triad);
    try expectEqual(@as(u8, 1), @as(u8, @intFromBool(v_g.kept[0])) + @as(u8, @intFromBool(v_g.kept[1])) + @as(u8, @intFromBool(v_g.kept[2])));
    const v_f = chordVoicing(c_hz, c_maj, f_maj, .triad);
    try expectEqual(@as(u8, 1), @as(u8, @intFromBool(v_f.kept[0])) + @as(u8, @intFromBool(v_f.kept[1])) + @as(u8, @intFromBool(v_f.kept[2])));

    // Open-fifth mode has 2 tones; Low-bass mode adds chord's own sub-octave root even outside the key
    const v_open = chordVoicing(c_hz, c_maj, g_maj, .open_5th);
    try expectEqual(@as(u8, 2), v_open.n);
    const v_far = chordVoicing(c_hz, c_maj, fs_maj, .triad);
    try expectEqual(@as(f32, 0.0), v_far.ground_hz); // no clashing C ground under F#
    const v_far_bass = chordVoicing(c_hz, c_maj, fs_maj, .low_bass);
    try approx(cellHz(c_hz, fs_maj) * 0.5, v_far_bass.ground_hz, 0.01);

    // Every one of all 24 cells has valid pitch, label, and voicing
    for (0..24) |idx| {
        const c = music.wheel.Cell.fromIndex(@intCast(idx));
        const hz = cellHz(c_hz, c);
        try expect(hz >= c_hz * 0.99 and hz <= c_hz * 2.01);
        try expect(cellName(c).len >= 5);
        const v = chordVoicing(c_hz, c_maj, c, .triad);
        try expectEqual(@as(u8, 3), v.n);
    }
}

test "Step 1.16 melodic fork voice-leads smoothly across chords, respects 5TH/TRIAD, and supports MOTION mode" {
    const c_hz: f32 = 261.63;
    const c_maj = music.wheel.Cell{ .ring = .outer, .at = 0 };
    const f_maj = music.wheel.Cell{ .ring = .outer, .at = 11 };
    const g_maj = music.wheel.Cell{ .ring = .outer, .at = 1 };
    const a_min = music.wheel.Cell{ .ring = .inner, .at = 0 };
    const d_min = music.wheel.Cell{ .ring = .inner, .at = 11 };
    const e_min = music.wheel.Cell{ .ring = .inner, .at = 1 };

    // 1. Open-5th mode emits ONLY roots and fifths (never the third E5 = 654 Hz on C)
    const s = nextForkHz(c_hz, c_maj, .open_5th, 0.0, c_maj, 1, 0.0, false);
    try approx(c_hz * 2.0, s.hz, 0.1); // C5 = 523.25 Hz
    const s2 = nextForkHz(c_hz, c_maj, .open_5th, s.hz, c_maj, s.dir, 0.0, false);
    try approx(c_hz * 3.0, s2.hz, 0.1); // G5 = 784.89 Hz (skipped E5!)

    // 2. Triad mode includes the pure major third (E5 = 654.08 Hz) and voice-leads smoothly across chords
    var cur_hz: f32 = 0.0;
    var cur_dir: i8 = 1;
    var prev_cell = c_maj;
    const prog = [_]music.wheel.Cell{ c_maj, c_maj, f_maj, g_maj, a_min, d_min, e_min, c_maj };
    for (prog, 0..) |target, idx| {
        const fk = nextForkHz(c_hz, target, .triad, cur_hz, prev_cell, cur_dir, 0.0, false);
        if (idx > 0) {
            const leap_cents = @abs(1200.0 * @log2(fk.hz / cur_hz));
            try expect(leap_cents >= 15.0 and leap_cents <= 420.0);
        }
        cur_hz = fk.hz;
        cur_dir = fk.dir;
        prev_cell = target;
    }

    // 3. MOTION mode steps strictly upward while rising and strictly downward while falling
    const up1 = nextForkHz(c_hz, c_maj, .triad, 523.25, c_maj, 1, 4.0, true);
    try expect(up1.hz > 523.25 * 1.15);
    const dn1 = nextForkHz(c_hz, c_maj, .triad, up1.hz, c_maj, up1.dir, -4.0, true);
    try expect(dn1.hz < up1.hz / 1.15);

    // 4. Master harmony classifiers & body models are day-key agnostic
    const d_c = music.Day{};
    const d_maj = music.wheel.Cell{ .ring = .outer, .at = 2 };
    const e_maj = music.wheel.Cell{ .ring = .outer, .at = 4 };
    const db_maj = music.wheel.Cell{ .ring = .outer, .at = 7 };
    try expect(isSecondaryDominant(d_c, d_maj, g_maj));
    try expect(isSecondaryDominant(d_c, e_maj, a_min));
    try expect(!isSecondaryDominant(d_c, g_maj, c_maj));
    try expect(isTritoneSub(d_c, db_maj, c_maj));
    try expectEqual(music.change.Way.turn, changeWay(d_c, g_maj, a_min));

    const elev_f = bodyScale(d_c, f_maj, true);
    const elev_bb = bodyScale(d_c, .{ .ring = .outer, .at = 10 }, true);
    try expect(elev_bb.lift_pull < elev_f.lift_pull); // further flatward is lighter on Elevator
}
