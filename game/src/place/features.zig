//! Place-agnostic harmonic feature primitives (ROADMAP 1.12–1.15, 1.24, 2.2; docs/engine.md).
//!
//! Every interactive musical feature in a land is authored purely as data from five reusable
//! primitives:
//!   1. `LeafPlate`   — chord-reactive floating or tiered leaf platform (rises on Lift);
//!   2. `LeanStrip`   — directional ribbon of tall reactive blades/strings aligned with Lean;
//!   3. `StonePillar` — firm/soft stepping stone, Full-Close sliding bridge, or Deceptive-Turn perch;
//!   4. `ResonantPad` — sure-footed Home landing drum coupled to a tall structure (e.g. Great Aster);
//!   5. `Cavity`      — walk-in hollow Helmholtz resonator tuned as a ratio of the land's tonic
//!                      (the Garden's Clay Pot w12 now; the Porch's Guitar & Rain Steps' Cistern later).
//!
//! Shared identically by physics (`footing.zig`), camera eye clearance (`eye.zig`), rendering
//! (`garden_lines.zig`, `dark.zig`), and Pause ARENA warps so visuals and footing can never drift.
//! No platform and no allocation.
const std = @import("std");
const maths = @import("../maths.zig");
const form = @import("../form/shape.zig");
const react = @import("../law/react.zig");
const ground = @import("../world/ground.zig");
const land = @import("../world/land.zig");
const covers = @import("../world/covers.zig");
const feel = @import("../feel.zig");

/// A floating or tiered chord-reactive leaf platform (`cell == 255` means untagged/always firm).
pub const LeafPlate = struct {
    x: f32,
    z: f32,
    base_y: f32,
    len: f32,
    wide: f32,
    turn: f32,
    cell: u8,
    rise: u4 = feel.leaf_rises,
    on_water: bool = false,
};

/// A directional strip of tall reactive blades/reeds/strings lining a runway.
pub const LeanStrip = struct {
    x0: f32,
    z0: f32,
    x1: f32,
    z1: f32,
    width: f32,
    count: u16,
    cell_a: u8,
    cell_b: u8,
};

pub const StoneMode = enum(u8) {
    /// Fixed position; firms when its `cell` is awake, yields softly when resting (`cell == 255` always firm).
    static = 0,
    /// Slides smoothly by `(dx, dz) * react.close` on Full Close (e.g. cantilevered closing bridge).
    close_slide = 1,
    /// Rises smoothly by `lift_h * react.turn` in sun-print blue on Deceptive Turn (G -> Am).
    turn_rise = 2,
};

/// A stepping pillar, terrace, cantilevered bridge half, or deceptive turn perch.
pub const StonePillar = struct {
    x: f32,
    z: f32,
    r: f32,
    h: f32,
    cell: u8 = react.no_note,
    mode: StoneMode = .static,
    dx: f32 = 0.0,
    dz: f32 = 0.0,
    lift_h: f32 = 0.0,
};

/// A landing drum that rings a tall tower when Hum lands heavily on it in Home.
pub const ResonantPad = struct {
    x: f32,
    z: f32,
    r: f32,
    tower: u16,
    min_fall: f32 = 10.5,
};

/// A walk-in hollow Helmholtz cavity lying on its side (open mouth faces `(dir_x, dir_z)`).
/// `ratio` is relative to the land's own tonic (`4/3` = F4 in the Garden), so every land & comma
/// shift retunes the cavity automatically.
pub const Cavity = struct {
    /// Center of the closed back wall on the ground.
    x: f32,
    z: f32,
    /// Unit horizontal vector from closed back toward open mouth.
    dir_x: f32,
    dir_z: f32,
    len: f32,
    r: f32,
    ratio: f32,
    cell: u8,
};

pub const Set = struct {
    leaves: []const LeafPlate,
    strips: []const LeanStrip,
    stones: []const StonePillar,
    pads: []const ResonantPad,
    cavities: []const Cavity,
};

/// The Garden's four holistic, sightline-chained musical zones (ROADMAP 1.12–1.15 + Wonder w12):
///   Zone 1 (1.12): First Puddle Cove (Mirror Pool N shore) & Bridge Puddle East Shore teal F leaves;
///   Zone 2 (1.13): Downhill Hose Lean Run aligned 1.6 deg with Mirror-Pool lean -> 12.8m launch over hose;
///   Zone 3 (1.14): Great Aster 3-tier chord stair (F -> C -> 7.6m perch) & Home Resonant Foot Pad;
///   Zone 4 (1.6 / w12): Voice-Leading Arch (C/E/A trio, G/D Full-Close bridge, Am Turn perch) & Clay Pot.
pub const garden = Set{
    .leaves = &.{
        // Zone 1A — Mirror Pool North Cove (shore at z=29.4; edge-to-edge gap 8.8m > 8.16m C jump, < 11m F Lift!)
        .{ .x = 36.0, .z = 40.5, .base_y = 0.08, .len = 4.6, .wide = 2.6, .turn = 0.0, .cell = 11, .rise = 12, .on_water = true },
        .{ .x = 36.0, .z = 48.8, .base_y = 0.08, .len = 4.6, .wide = 2.6, .turn = 0.0, .cell = 0, .rise = 12, .on_water = true },
        // Zone 1B — Bridge Puddle East Shore (east shore at x=-90.16; edge-to-edge gap 8.9m)
        .{ .x = -101.6, .z = -80.0, .base_y = 0.08, .len = 4.8, .wide = 2.7, .turn = std.math.pi * 0.5, .cell = 11, .rise = 12, .on_water = true },
        .{ .x = -110.8, .z = -80.0, .base_y = 0.08, .len = 4.8, .wide = 2.7, .turn = std.math.pi * 0.5, .cell = 0, .rise = 12, .on_water = true },
        // Zone 3 — Great Aster 3-Tier Chord Stair (west flank of Great Aster (0,-150), clear of walker & fallen bell)
        .{ .x = -10.0, .z = -141.0, .base_y = 0.25, .len = 4.2, .wide = 2.3, .turn = -0.6, .cell = 11, .rise = 12, .on_water = false },
        .{ .x = -14.5, .z = -145.5, .base_y = 2.40, .len = 4.2, .wide = 2.4, .turn = 0.4, .cell = 0, .rise = 12, .on_water = false },
        .{ .x = -11.5, .z = -151.5, .base_y = 7.60, .len = 4.8, .wide = 2.8, .turn = -0.2, .cell = 0, .rise = 8, .on_water = false },
    },
    .strips = &.{
        // Zone 2 — Downhill Hose Lean Run: SSW (145,-20) -> (116,17), within 1.6 deg of Mirror-Pool lean vector!
        .{ .x0 = 145.0, .z0 = -20.0, .x1 = 116.0, .z1 = 17.0, .width = 8.0, .count = 36, .cell_a = 1, .cell_b = 2 },
    },
    .stones = &.{
        // Zone 2 — Takeoff & Landing Stone Terraces spanning 12.8m edge-to-edge right across the green hose!
        .{ .x = 114.5, .z = 18.5, .r = 3.2, .h = 0.70, .cell = react.no_note, .mode = .static },
        .{ .x = 102.0, .z = 33.8, .r = 3.8, .h = 0.85, .cell = react.no_note, .mode = .static },
        // Zone 4A — Voice-Leading Arch Common-Tone Trio (C green, E red, A orange): C<->Am keeps C & E rock-firm!
        .{ .x = -47.0, .z = -40.0, .r = 2.4, .h = 1.85, .cell = 0, .mode = .static },
        .{ .x = -52.0, .z = -44.5, .r = 2.4, .h = 1.85, .cell = 4, .mode = .static },
        .{ .x = -57.0, .z = -49.0, .r = 2.4, .h = 1.85, .cell = 3, .mode = .static },
        // Zone 4B — G/D Cantilever Full-Close Bridge (locks level & together on react.close toward Bridge Puddle!)
        .{ .x = -64.0, .z = -52.0, .r = 2.3, .h = 2.10, .cell = 1, .mode = .close_slide, .dx = -1.65, .dz = -0.82 },
        .{ .x = -72.0, .z = -56.0, .r = 2.3, .h = 2.10, .cell = 2, .mode = .close_slide, .dx = 1.65, .dz = 0.82 },
        // Zone 4C — Deceptive Turn Perch (rises +3.2m in sun-print blue on G -> Am react.turn!)
        .{ .x = -42.0, .z = -53.0, .r = 2.5, .h = 0.45, .cell = 3, .mode = .turn_rise, .lift_h = 3.20 },
    },
    .pads = &.{
        // Zone 3 — Resonant Foot Ring right below Great Aster high perch: C HOME heavy landing rings Great Aster!
        .{ .x = -4.5, .z = -147.0, .r = 4.6, .tower = 0, .min_fall = 10.5 },
    },
    .cavities = &.{
        // Zone 4D — Wonder w12: Giant Walk-In Clay Flowerpot lying past Hose Run landing terrace (mouth faces NE)
        .{ .x = 89.0, .z = 51.0, .dir_x = 0.6247, .dir_z = -0.7809, .len = 14.0, .r = 3.4, .ratio = 4.0 / 3.0, .cell = 11 },
    },
};

/// Current live world-space center `(x, z)` and top height `h` of a `StonePillar` under `rs`.
pub fn stoneNow(st: StonePillar, rs: *const react.State) [3]f32 {
    return switch (st.mode) {
        .static => .{ st.x, st.h, st.z },
        .close_slide => .{ st.x + st.dx * rs.close, st.h, st.z + st.dz * rs.close },
        .turn_rise => .{ st.x, st.h + st.lift_h * rs.turn, st.z },
    };
}

/// Current live vertical elevation of a `LeafPlate` under `rs` (matches GPU `react_glsl` identically!).
pub fn leafElevation(lf: LeafPlate, rs: *const react.State) f32 {
    if (lf.cell >= 12) return lf.base_y;
    const awake = rs.awake[lf.cell];
    const dy = feel.rise_unit * @as(f32, @floatFromInt(lf.rise)) * rs.rise * awake;
    return lf.base_y + dy;
}

/// Eight-point oval outline of a `LeafPlate` at `y_local` above ground (shared by solids & drawing).
pub fn leafOutline(lf: LeafPlate, y_local: f32) [8]form.V3 {
    const ax = maths.cos(lf.turn);
    const az = maths.sin(lf.turn);
    const along = form.V3{ ax, 0.0, az };
    const across = form.V3{ -az, 0.0, ax };
    const c = form.V3{ lf.x, y_local, lf.z };
    const half = form.scale(along, lf.len * 0.5);
    const side = form.scale(across, lf.wide * 0.8);
    return .{
        form.sub(c, form.scale(along, lf.len)),
        form.add(form.sub(c, half), side),
        form.add(c, form.scale(across, lf.wide)),
        form.add(form.add(c, half), side),
        form.add(c, form.scale(along, lf.len)),
        form.sub(form.add(c, half), side),
        form.sub(c, form.scale(across, lf.wide)),
        form.sub(form.sub(c, half), side),
    };
}

/// Emit the flat standable plate shape for `LeafPlate` at its live height under `rs`.
pub fn leafShape(lf: LeafPlate, rs: *const react.State, sink: *form.Sink) void {
    const pts = leafOutline(lf, leafElevation(lf, rs));
    sink.plate(&pts, covers.leaf_thick);
}

/// Emit the standable drum shape for a `StonePillar` at its live position/height under `rs`.
pub fn stoneShape(st: StonePillar, rs: *const react.State, sink: *form.Sink) void {
    const p = stoneNow(st, rs);
    sink.stalk(.{ p[0], 0.0, p[2] }, .{ p[0], p[1], p[2] }, st.r, st.r);
}

/// Emit the hollow curved wall staves & closed back end-cap of a walk-in `Cavity` (mouth stays open!).
pub fn cavityShapes(cv: Cavity, sink: *form.Sink) void {
    const nx = -cv.dir_z;
    const nz = cv.dir_x;
    const wall_r: f32 = 0.52;
    const ring_r: f32 = cv.r + wall_r * 0.65;
    // 5 staves arcing around sides and roof (angles 18..162 deg) so the ground floor stays open to walk in!
    const angles = [5]f32{ 0.30, 0.92, 1.5707963, 2.22, 2.84 };
    for (angles) |a| {
        const off = maths.cos(a) * ring_r;
        const h = maths.sin(a) * ring_r + 0.55;
        const ax = cv.x + nx * off;
        const az = cv.z + nz * off;
        const bx = ax + cv.dir_x * cv.len;
        const bz = az + cv.dir_z * cv.len;
        sink.stalk(.{ ax, h, az }, .{ bx, h, bz }, wall_r, wall_r);
    }
    // Closed far end-cap wall so Hum cannot walk out through the back of the pot
    sink.stalk(.{ cv.x - cv.dir_x * 0.6, 0.0, cv.z - cv.dir_z * 0.6 }, .{ cv.x - cv.dir_x * 0.6, cv.r * 1.8, cv.z - cv.dir_z * 0.6 }, cv.r * 0.92, cv.r * 0.78);
}

/// Whether `(x, z)` lies inside the walkable interior volume of `cv` (between back wall and open mouth).
pub fn insideCavity(cv: Cavity, x: f32, z: f32) bool {
    const rx = x - cv.x;
    const rz = z - cv.z;
    const along = rx * cv.dir_x + rz * cv.dir_z;
    if (along < 0.8 or along > cv.len + 0.5) return false;
    const across = @abs(-rx * cv.dir_z + rz * cv.dir_x);
    return across <= cv.r * 0.92;
}

/// Deterministic blade placement for index `i` in a `LeanStrip` (shared by drawing & tests).
pub const StripBlade = struct { x: f32, z: f32, tall: f32, lean: f32, cell: u8 };
pub fn stripBlade(st: LeanStrip, i: usize) StripBlade {
    const f = (@as(f32, @floatFromInt(i)) + 0.5) / @as(f32, @floatFromInt(maths.max(st.count, 1)));
    const dx = st.x1 - st.x0;
    const dz = st.z1 - st.z0;
    const len = maths.max(@sqrt(dx * dx + dz * dz), 0.001);
    const nx = -dz / len;
    const nz = dx / len;
    const s = ground.hash32(@intCast(i), @intFromFloat(st.x0), 917);
    const side = (ground.unit01(s) - 0.5) * st.width;
    const jitter = (ground.unit01(s *% 2654435761) - 0.5) * 1.4;
    const x = st.x0 + dx * f + nx * side + (dx / len) * jitter;
    const z = st.z0 + dz * f + nz * side + (dz / len) * jitter;
    return .{
        .x = x,
        .z = z,
        .tall = 4.8 + 2.8 * ground.unit01(s *% 40503),
        .lean = (ground.unit01(s *% 69069) - 0.5) * 0.25,
        .cell = if (i % 2 == 0) st.cell_a else st.cell_b,
    };
}

test "Garden feature geometry satisfies jump-distance math, Mirror-Pool alignment, and dry-shore bounds" {
    // 1. Zone 1A Cove Teal Leaf sits over the Mirror Pool with edge-to-edge gap > 8.16m (plain C jump)
    const cove_f = garden.leaves[0];
    try std.testing.expect(ground.wet(cove_f.x, cove_f.z));
    const shore_z = land.pool[1] - @sqrt(land.pool[2] * land.pool[2] - cove_f.x * cove_f.x);
    const cove_gap = (cove_f.z - cove_f.wide) - shore_z;
    try std.testing.expect(cove_gap > 8.2 and cove_gap < 10.5);

    // 2. Zone 2 Hose Lean Run is aligned within 3 degrees of the Mirror-Pool grass lean vector
    const strip = garden.strips[0];
    const rdx = strip.x1 - strip.x0;
    const rdz = strip.z1 - strip.z0;
    const rlen = @sqrt(rdx * rdx + rdz * rdz);
    const mid_x = (strip.x0 + strip.x1) * 0.5;
    const mid_z = (strip.z0 + strip.z1) * 0.5;
    const mdx = land.pool[0] - mid_x;
    const mdz = land.pool[1] - mid_z;
    const mlen = @sqrt(mdx * mdx + mdz * mdz);
    const cos_a = (rdx * mdx + rdz * mdz) / (rlen * mlen);
    try std.testing.expect(cos_a > 0.9985); // < 3.1 degrees!

    // 3. Zone 2 takeoff -> landing gap is > 11.2m (past F Lift) and < 15.0m (cleared by G->C Full Close)
    const take = garden.stones[0];
    const land_s = garden.stones[1];
    const dist = @sqrt((land_s.x - take.x) * (land_s.x - take.x) + (land_s.z - take.z) * (land_s.z - take.z));
    const edge_gap = dist - take.r - land_s.r;
    try std.testing.expect(edge_gap > 11.5 and edge_gap < 14.5);

    // 4. Giant Clay Pot (w12) stands on dry shore past the Hose Run landing terrace
    const pot = garden.cavities[0];
    try std.testing.expect(!ground.wet(pot.x, pot.z));
    try std.testing.expect(insideCavity(pot, pot.x + pot.dir_x * 6.0, pot.z + pot.dir_z * 6.0));
}
