//! The Garden's own things as lines of light (scores/garden.txt; spec/world.md 1; SPEC.md 6.1), made
//! once and picked by how far the eye is, as the asters are: the hose, a green tube a door's height
//! across, from the spigot down across the garden to its coiled end in the reeds; the spigot, ten
//! metres of brass on the rise at the back; the reeds round the Mirror Pool, as tall as towers; and
//! the pool's still edge.
//!
//! What stands near Hum takes the body of the sixteen-metre square of ground it stands in, so a
//! call's ring that crosses the ground shows it too: in the dark, the first call shows reeds and a
//! coiled hose. Farther off, it shines with the day.
const std = @import("std");
const maths = @import("../maths.zig");
const lines = @import("lines.zig");
const aster_lines = @import("aster_lines.zig");
const world_mod = @import("../world/world.zig");
const feel = @import("../feel.zig");
const colour = @import("colour.zig");
const black = @import("black.zig");
const land = world_mod.land;
const hose = world_mod.hose;
const spigot = world_mod.spigot;
const form = world_mod.form;
const react = world_mod.react_mod;
const features = world_mod.features;
const Inst = lines.Inst;
const V = [3]f32;

pub const near_within: f32 = 230.0;
pub const mid_within: f32 = 750.0;

const max_models = 96;
const near_cap = 900;
const mid_cap = 260;
const far_cap = 80;
/// The points of a model's black shapes, three to a triangle.
const occ_cap = 1300;

const Model = struct {
    x: f32 = 0.0,
    z: f32 = 0.0,
    near: [near_cap]Inst = undefined,
    near_n: usize = 0,
    mid: [mid_cap]Inst = undefined,
    mid_n: usize = 0,
    far: [far_cap]Inst = undefined,
    far_n: usize = 0,
    /// Its black shapes, drawn while it is near: made from the same shapes that stop Hum.
    occ: [occ_cap]V = undefined,
    occ_tags: [occ_cap]lines.OccTag = @splat(lines.no_tag),
    occ_n: usize = 0,
    cell: u8 = lines.no_note,
    reacts: u8 = 0,
    body: f32 = aster_lines.day_body,

    fn of(self: *Model, cell: u8, reacts: u8) void {
        self.cell = cell;
        self.reacts = reacts;
    }

    /// Give the model the black shapes of what it is made of.
    fn hide(self: *Model, shapes: []const form.Shape) void {
        var tris = black.Tris{ .out = &self.occ, .n = self.occ_n, .tags = &self.occ_tags, .cell = self.cell, .reacts = self.reacts };
        black.ofAll(shapes, &tris);
        self.occ_n = tris.n;
        lost_black += tris.lost;
    }

    fn add(list: []Inst, n: *usize, a: V, b: V, half: f32, body: f32, col: [4]u8, cell: u8, reacts: u8) void {
        if (n.* >= list.len) return;
        list[n.*] = .{ .a = a, .b = b, .half_width = half, .body = body, .col = col };
        list[n.*].tag(cell, reacts);
        n.* += 1;
    }
    fn nearLine(self: *Model, a: V, b: V, half: f32, col: [4]u8) void {
        add(&self.near, &self.near_n, a, b, half, self.body, col, self.cell, self.reacts);
    }
    fn midLine(self: *Model, a: V, b: V, half: f32, col: [4]u8) void {
        add(&self.mid, &self.mid_n, a, b, half, self.body, col, self.cell, self.reacts);
    }
    fn farLine(self: *Model, a: V, b: V, half: f32, col: [4]u8) void {
        add(&self.far, &self.far_n, a, b, half, self.body, col, self.cell, self.reacts);
    }
};

var models: [max_models]Model = undefined;
var model_n: usize = 0;
/// Black triangles that found no room in their model. Always nought (see the test).
pub var lost_black: usize = 0;

const col8 = colour.col8;

const green = [3]f32{ 0.30, 0.80, 0.42 };
const brass = [3]f32{ 0.92, 0.72, 0.30 };
const straw = [3]f32{ 0.72, 0.76, 0.50 };
const plume = [3]f32{ 0.84, 0.70, 0.50 };
const still = [3]f32{ 0.36, 0.52, 0.72 };

fn hash(a: u32, b: u32) u32 {
    var h = a *% 0x9e37_79b9 +% b *% 0x85eb_ca6b;
    h ^= h >> 16;
    h *%= 0x7feb_352d;
    h ^= h >> 15;
    return h;
}

fn unit(s: u32) f32 {
    return @as(f32, @floatFromInt(s >> 8)) * (1.0 / 16777216.0);
}

fn newModel(x: f32, z: f32) *Model {
    const m = &models[model_n];
    m.* = .{ .x = x, .z = z };
    model_n += 1;
    return m;
}

/// The hose: a tube along its curve, a side at either hand and its top, ribbed every few metres
/// near; its top and one side farther off; its top far away. In pieces of twenty-four points.
fn buildHose() void {
    const rb = land.hose_bore * 0.5;
    const piece = 24;
    var start: usize = 0;
    while (start + 1 < hose.count) : (start += piece) {
        const end = maths.min(start + piece, hose.count - 1);
        const mid_i = (start + end) / 2;
        const m = newModel(hose.path[mid_i][0], hose.path[mid_i][1]);
        var i = start;
        while (i < end) : (i += 1) {
            const p = hose.path[i];
            const q = hose.path[i + 1];
            const tx = q[0] - p[0];
            const tz = q[1] - p[1];
            const tl = maths.max(@sqrt(tx * tx + tz * tz), 0.001);
            const nx = -tz / tl * rb;
            const nz = tx / tl * rb;
            const top_a = V{ p[0], 2.0 * rb, p[1] };
            const top_b = V{ q[0], 2.0 * rb, q[1] };
            m.nearLine(top_a, top_b, 1.3, col8(green, 0.7));
            m.nearLine(.{ p[0] + nx, rb, p[1] + nz }, .{ q[0] + nx, rb, q[1] + nz }, 1.1, col8(green, 0.45));
            m.nearLine(.{ p[0] - nx, rb, p[1] - nz }, .{ q[0] - nx, rb, q[1] - nz }, 1.1, col8(green, 0.45));
            if (i % 4 == 0) {
                // a rib over the top, side to side
                var k: usize = 0;
                while (k < 5) : (k += 1) {
                    const a0 = @as(f32, @floatFromInt(k)) * (std.math.pi / 5.0);
                    const a1 = @as(f32, @floatFromInt(k + 1)) * (std.math.pi / 5.0);
                    m.nearLine(.{ p[0] + nx * maths.cos(a0), rb + rb * maths.sin(a0), p[1] + nz * maths.cos(a0) }, .{ p[0] + nx * maths.cos(a1), rb + rb * maths.sin(a1), p[1] + nz * maths.cos(a1) }, 1.0, col8(green, 0.45));
                }
            }
            m.midLine(top_a, top_b, 1.2, col8(green, 0.5));
            m.midLine(.{ p[0] + nx, rb, p[1] + nz }, .{ q[0] + nx, rb, q[1] + nz }, 1.0, col8(green, 0.3));
            if (i % 3 == 0 or i + 1 == end) {
                const r = maths.min(i + 3, end);
                m.farLine(top_a, .{ hose.path[r][0], 2.0 * rb, hose.path[r][1] }, 1.3, col8(green, 0.45));
            }
        }
        var room: [64]form.Shape = undefined;
        var sink = form.Sink{ .out = &room };
        hose.shapes(start, end, &sink);
        m.hide(sink.slice());
    }
}

/// The spigot: a riser of brass from the ground, its body, a handle like a wheel on top, and a spout
/// bent down to where the hose is screwed on.
fn buildSpigot() void {
    const x = spigot.x;
    const z = spigot.z;
    const tall = spigot.tall;
    const m = newModel(x, z);
    const rr: f32 = spigot.riser;
    const sides = 8;
    // the riser, a pipe
    for (0..sides) |k| {
        const a0 = @as(f32, @floatFromInt(k)) * (2.0 * std.math.pi / @as(f32, sides));
        const a1 = @as(f32, @floatFromInt(k + 1)) * (2.0 * std.math.pi / @as(f32, sides));
        const p = V{ x + rr * maths.cos(a0), 0.0, z + rr * maths.sin(a0) };
        m.nearLine(p, .{ p[0], tall * spigot.riser_to, p[2] }, 1.2, col8(brass, 0.7));
        for ([_]f32{ 0.0, tall * spigot.riser_to * 0.5, tall * spigot.riser_to }) |y| m.nearLine(.{ x + rr * maths.cos(a0), y, z + rr * maths.sin(a0) }, .{ x + rr * maths.cos(a1), y, z + rr * maths.sin(a1) }, 1.0, col8(brass, 0.55));
    }
    // the body, wider
    const rb2: f32 = spigot.body;
    for (0..sides) |k| {
        const a0 = @as(f32, @floatFromInt(k)) * (2.0 * std.math.pi / @as(f32, sides));
        const a1 = @as(f32, @floatFromInt(k + 1)) * (2.0 * std.math.pi / @as(f32, sides));
        for ([_]f32{ tall * spigot.riser_to, tall * spigot.body_to }) |y| m.nearLine(.{ x + rb2 * maths.cos(a0), y, z + rb2 * maths.sin(a0) }, .{ x + rb2 * maths.cos(a1), y, z + rb2 * maths.sin(a1) }, 1.3, col8(brass, 0.85));
        m.nearLine(.{ x + rb2 * maths.cos(a0), tall * spigot.riser_to, z + rb2 * maths.sin(a0) }, .{ x + rb2 * maths.cos(a0), tall * spigot.body_to, z + rb2 * maths.sin(a0) }, 1.1, col8(brass, 0.7));
    }
    // the handle: a wheel with four spokes, on a stem
    m.nearLine(.{ x, tall * spigot.body_to, z }, .{ x, tall * spigot.stem_to, z }, 1.3, col8(brass, 0.9));
    const rh: f32 = spigot.wheel;
    for (0..12) |k| {
        const a0 = @as(f32, @floatFromInt(k)) * (2.0 * std.math.pi / 12.0);
        const a1 = @as(f32, @floatFromInt(k + 1)) * (2.0 * std.math.pi / 12.0);
        m.nearLine(.{ x + rh * maths.cos(a0), tall, z + rh * maths.sin(a0) }, .{ x + rh * maths.cos(a1), tall, z + rh * maths.sin(a1) }, 1.4, col8(brass, 0.95));
        if (k % 3 == 0) m.nearLine(.{ x, tall * spigot.stem_to, z }, .{ x + rh * maths.cos(a0), tall, z + rh * maths.sin(a0) }, 1.1, col8(brass, 0.75));
    }
    // the spout: out toward the hose's first stretch, then down to where the hose begins
    const spout_end = spigot.spoutEnd();
    const sx = spout_end[0];
    const sz = spout_end[1];
    m.nearLine(.{ x, tall * spigot.spout_at, z }, .{ sx, tall * spigot.spout_at, sz }, 1.5, col8(brass, 0.9));
    m.nearLine(.{ sx, tall * spigot.spout_at, sz }, .{ sx, tall * spigot.spout_down, sz }, 1.5, col8(brass, 0.9));
    // the hose from the spout down to the ground
    m.nearLine(.{ sx, tall * spigot.spout_down, sz }, .{ hose.path[2][0], land.hose_bore, hose.path[2][1] }, 1.4, col8(green, 0.85));
    // farther off: the riser, the body and the wheel as a few strokes
    m.midLine(.{ x, 0.0, z }, .{ x, tall, z }, 1.8, col8(brass, 0.9));
    m.midLine(.{ x - rh, tall, z }, .{ x + rh, tall, z }, 1.6, col8(brass, 0.9));
    m.midLine(.{ x, tall * spigot.spout_at, z }, .{ sx, tall * spigot.spout_down, sz }, 1.6, col8(brass, 0.85));
    m.farLine(.{ x, 0.0, z }, .{ x, tall, z }, 2.0, col8(brass, 0.9));
    var room: [8]form.Shape = undefined;
    var sink = form.Sink{ .out = &room };
    spigot.shapes(&sink);
    m.hide(sink.slice());
}

/// The reeds round the Mirror Pool, as tall as towers: each a stalk leaning a little, with its
/// plume of seed at the top and, near, two long leaves from its foot. Grouped by where round the
/// pool they stand.
fn buildReeds() void {
    const px = land.pool[0];
    const pz = land.pool[1];
    const r0 = land.pool[2];
    const band = land.pool[3];
    const groups = world_mod.reeds.groups;
    const each = world_mod.reeds.each;
    const reed_reacts = (react.Reacts{ .tilt = feel.reed_tilts }).byte();
    for (0..groups) |g| {
        const ga = (@as(f32, @floatFromInt(g)) + 0.5) * (2.0 * std.math.pi / @as(f32, groups));
        const m = newModel(px + (r0 + band * 0.5) * maths.cos(ga), pz + (r0 + band * 0.5) * maths.sin(ga));
        for (0..each) |k| {
            // where it stands and how it is made is the world's (world/reeds.zig): the stem the
            // world feels is the stem drawn
            const reed = world_mod.reeds.at(g, k) orelse continue;
            const hz = world_mod.reeds.note(reed.tall, world_mod.garden_hz);
            m.of(@intCast(colour.fifthsFrom(world_mod.garden_hz, hz)), reed_reacts);
            const s = reed.s;
            const x = reed.x;
            const z = reed.z;
            const tall = reed.tall;
            const lean_a = reed.lean_a;
            const line = world_mod.reeds.spine(reed);
            const foot = line[0];
            const top = line[2];
            // its stem, near: the edges of the very shapes that stop Hum and hide what is behind,
            // so the stem's own black shape never covers its lines
            var room: [2]form.Shape = undefined;
            var sink = form.Sink{ .out = &room };
            world_mod.reeds.shapes(reed, &sink);
            m.hide(sink.slice());
            for (sink.slice()) |shape| {
                const stem = shape.stalk;
                for (0..stem.sides()) |e| {
                    const ends = stem.edge(e);
                    m.nearLine(ends[0], ends[1], 1.0, col8(straw, 0.5));
                }
            }
            // the plume: seeds hanging from the top
            for (0..5) |f| {
                const fa = lean_a + (@as(f32, @floatFromInt(f)) - 2.0) * 0.45;
                const fl = 4.0 + 5.0 * unit(s *% @as(u32, @intCast(f + 7)));
                m.nearLine(top, .{ top[0] + maths.cos(fa) * fl * 0.6, top[1] - fl, top[2] + maths.sin(fa) * fl * 0.6 }, 1.0, col8(plume, 0.5));
            }
            // two long leaves from its foot
            for (0..2) |f| {
                const la = lean_a + 1.6 + @as(f32, @floatFromInt(f)) * 3.0;
                const ll = tall * (0.18 + 0.1 * unit(s *% @as(u32, @intCast(f + 11))));
                const bend = V{ x + maths.cos(la) * ll * 0.35, ll * 0.7, z + maths.sin(la) * ll * 0.35 };
                const tip = V{ x + maths.cos(la) * ll * 0.8, ll * 0.45, z + maths.sin(la) * ll * 0.8 };
                m.nearLine(.{ x, ll * 0.05, z }, bend, 1.0, col8(straw, 0.5));
                m.nearLine(bend, tip, 0.9, col8(straw, 0.45));
            }
            m.midLine(foot, top, 1.1, col8(straw, 0.5));
            m.midLine(top, .{ top[0] + maths.cos(lean_a) * 3.0, top[1] - 6.0, top[2] + maths.sin(lean_a) * 3.0 }, 1.0, col8(plume, 0.45));
            if (k % 2 == 0) m.farLine(foot, top, 1.3, col8(straw, 0.45));
        }
        // the pool's still edge under this group's reeds: a faint line on the water's rim
        m.of(lines.no_note, 0);
        const arc = 8;
        for (0..arc) |k| {
            const a0 = (@as(f32, @floatFromInt(g)) + @as(f32, @floatFromInt(k)) / @as(f32, arc)) * (2.0 * std.math.pi / @as(f32, groups));
            const a1 = (@as(f32, @floatFromInt(g)) + @as(f32, @floatFromInt(k + 1)) / @as(f32, arc)) * (2.0 * std.math.pi / @as(f32, groups));
            const a = V{ px + r0 * maths.cos(a0), 0.05, pz + r0 * maths.sin(a0) };
            const b = V{ px + r0 * maths.cos(a1), 0.05, pz + r0 * maths.sin(a1) };
            m.nearLine(a, b, 1.2, col8(still, 0.4));
            m.midLine(a, b, 1.1, col8(still, 0.3));
        }
    }
}

/// Generic place-agnostic harmonic feature models (place/features.zig): chord-tagged leaves,
/// Lean-aligned golden grass strips, static stepping stones/terraces, and walk-in Helmholtz
/// cavities (each tagged with its real World.things resonator body so sound = light strictly).
fn buildFeatures(set: features.Set, cavity_first: u32) void {
    const terracotta = [3]f32{ 0.90, 0.54, 0.34 };
    const dry_leaf = [3]f32{ 0.78, 0.70, 0.52 };
    const stone_base = [3]f32{ 0.72, 0.70, 0.66 };
    const blade_gold = [3]f32{ 0.80, 0.74, 0.44 };

    // 1. LeafPlates (floating Cove / Bridge Puddle teal leaves & Great Aster chord stair)
    for (set.leaves) |lf| {
        if (model_n >= max_models) break;
        const m = newModel(lf.x, lf.z);
        const hue = if (lf.cell < 12) colour.ofCell(lf.cell) else dry_leaf;
        const tint = [3]f32{
            dry_leaf[0] * 0.52 + hue[0] * 0.48,
            dry_leaf[1] * 0.52 + hue[1] * 0.48,
            dry_leaf[2] * 0.52 + hue[2] * 0.48,
        };
        m.of(lf.cell, (react.Reacts{ .rise = lf.rise }).byte());
        const p = features.leafOutline(lf, lf.base_y);
        for (0..8) |k| m.nearLine(p[k], p[(k + 1) % 8], 1.65, col8(tint, 0.88));
        m.nearLine(p[0], p[4], 1.25, col8(tint, 0.62));
        m.nearLine(p[1], p[5], 0.95, col8(tint, 0.45));
        m.nearLine(p[7], p[3], 0.95, col8(tint, 0.45));
        m.midLine(p[0], p[2], 1.35, col8(tint, 0.75));
        m.midLine(p[2], p[4], 1.35, col8(tint, 0.75));
        m.midLine(p[4], p[6], 1.35, col8(tint, 0.75));
        m.midLine(p[6], p[0], 1.35, col8(tint, 0.75));
        m.farLine(p[0], p[4], 1.4, col8(tint, 0.60));
        var room: [2]form.Shape = undefined;
        var sink = form.Sink{ .out = &room };
        sink.plate(&p, world_mod.covers.leaf_thick);
        m.hide(sink.slice());
        // Water-surface ripple ring under floating cove/puddle leaves (stays calm on the water)
        if (lf.on_water) {
            m.of(lines.no_note, 0);
            const rr = maths.max(lf.len, lf.wide) * 1.05;
            for (0..16) |k| {
                const a0 = @as(f32, @floatFromInt(k)) * (2.0 * std.math.pi / 16.0);
                const a1 = @as(f32, @floatFromInt(k + 1)) * (2.0 * std.math.pi / 16.0);
                m.nearLine(.{ lf.x + rr * maths.cos(a0), 0.04, lf.z + rr * maths.sin(a0) }, .{ lf.x + rr * maths.cos(a1), 0.04, lf.z + rr * maths.sin(a1) }, 1.1, col8(still, 0.45));
            }
        }
    }

    // 2. LeanStrips (directional ribbons of tall golden G/D blades aligned with Lean)
    const blade_reacts = (react.Reacts{ .tilt = feel.blade_tilts }).byte();
    for (set.strips) |st| {
        if (model_n >= max_models) break;
        const m = newModel((st.x0 + st.x1) * 0.5, (st.z0 + st.z1) * 0.5);
        const rdx = st.x1 - st.x0;
        const rdz = st.z1 - st.z0;
        const rlen = maths.max(@sqrt(rdx * rdx + rdz * rdz), 0.001);
        const dir_a = maths.atan2(rdz, rdx);
        for (0..st.count) |i| {
            const b = features.stripBlade(st, i);
            const hue = if (b.cell < 12) colour.ofCell(b.cell) else blade_gold;
            const tint = [3]f32{
                blade_gold[0] * 0.50 + hue[0] * 0.50,
                blade_gold[1] * 0.50 + hue[1] * 0.50,
                blade_gold[2] * 0.50 + hue[2] * 0.50,
            };
            m.of(b.cell, blade_reacts);
            const way = dir_a + b.lean;
            const bend = b.tall * 0.24;
            const half: f32 = 0.24;
            const ax = -maths.sin(way) * half;
            const az = maths.cos(way) * half;
            const b0 = V{ b.x + ax, 0.0, b.z + az };
            const b1 = V{ b.x - ax, 0.0, b.z - az };
            const k0 = V{ b.x + maths.cos(way) * bend * 0.35 + ax * 0.7, b.tall * 0.56, b.z + maths.sin(way) * bend * 0.35 + az * 0.7 };
            const k1 = V{ b.x + maths.cos(way) * bend * 0.35 - ax * 0.7, b.tall * 0.56, b.z + maths.sin(way) * bend * 0.35 - az * 0.7 };
            const tip = V{ b.x + maths.cos(way) * bend, b.tall * 0.96, b.z + maths.sin(way) * bend };
            m.nearLine(b0, k0, 1.35, col8(tint, 0.72));
            m.nearLine(k0, tip, 1.2, col8(tint, 0.72));
            m.nearLine(b1, k1, 1.35, col8(tint, 0.72));
            m.nearLine(k1, tip, 1.2, col8(tint, 0.72));
            m.nearLine(.{ b.x, 0.0, b.z }, tip, 0.95, col8(tint, 0.42));
            m.midLine(.{ b.x, 0.0, b.z }, tip, 1.25, col8(tint, 0.62));
            if (i % 3 == 0) m.farLine(.{ b.x, 0.0, b.z }, tip, 1.4, col8(tint, 0.50));
            // Minimal single black triangle so the runway blades catch depth cleanly
            if (m.occ_n + 3 <= occ_cap) {
                m.occ[m.occ_n] = b0;
                m.occ[m.occ_n + 1] = b1;
                m.occ[m.occ_n + 2] = tip;
                m.occ_tags[m.occ_n] = black.tagOf(0.0, b.cell, blade_reacts);
                m.occ_tags[m.occ_n + 1] = black.tagOf(0.0, b.cell, blade_reacts);
                m.occ_tags[m.occ_n + 2] = black.tagOf(tip[1], b.cell, blade_reacts);
                m.occ_n += 3;
            }
        }
        // Faint side guide rails on the ground along the runway so sightline reads instantly
        m.of(st.cell_a, 0);
        const nx = -rdz / rlen * (st.width * 0.55);
        const nz = rdx / rlen * (st.width * 0.55);
        m.nearLine(.{ st.x0 + nx, 0.06, st.z0 + nz }, .{ st.x1 + nx, 0.06, st.z1 + nz }, 1.1, col8(blade_gold, 0.35));
        m.nearLine(.{ st.x0 - nx, 0.06, st.z0 - nz }, .{ st.x1 - nx, 0.06, st.z1 - nz }, 1.1, col8(blade_gold, 0.35));
    }

    // 3. Static StonePillars (takeoff/landing terraces & C/E/A Common-Tone Trio; dynamic modes draw per frame)
    for (set.stones) |st| {
        if (st.mode != .static or model_n >= max_models) continue;
        const m = newModel(st.x, st.z);
        const hue = if (st.cell < 12) colour.ofCell(st.cell) else stone_base;
        const tint = if (st.cell < 12) [3]f32{
            stone_base[0] * 0.56 + hue[0] * 0.44,
            stone_base[1] * 0.56 + hue[1] * 0.44,
            stone_base[2] * 0.56 + hue[2] * 0.44,
        } else stone_base;
        m.of(st.cell, 0);
        const sides = 10;
        for (0..sides) |k| {
            const a0 = @as(f32, @floatFromInt(k)) * (2.0 * std.math.pi / @as(f32, sides));
            const a1 = @as(f32, @floatFromInt(k + 1)) * (2.0 * std.math.pi / @as(f32, sides));
            const t0 = V{ st.x + st.r * maths.cos(a0), st.h, st.z + st.r * maths.sin(a0) };
            const t1 = V{ st.x + st.r * maths.cos(a1), st.h, st.z + st.r * maths.sin(a1) };
            const b0 = V{ st.x + st.r * maths.cos(a0), 0.04, st.z + st.r * maths.sin(a0) };
            const b1 = V{ st.x + st.r * maths.cos(a1), 0.04, st.z + st.r * maths.sin(a1) };
            const in0 = V{ st.x + st.r * 0.62 * maths.cos(a0), st.h, st.z + st.r * 0.62 * maths.sin(a0) };
            const in1 = V{ st.x + st.r * 0.62 * maths.cos(a1), st.h, st.z + st.r * 0.62 * maths.sin(a1) };
            m.nearLine(t0, t1, 1.6, col8(tint, 0.90));
            m.nearLine(b0, b1, 1.1, col8(tint, 0.55));
            m.nearLine(in0, in1, 1.0, col8(tint, 0.45));
            if (k % 2 == 0) m.nearLine(b0, t0, 1.2, col8(tint, 0.70));
            if (k % 2 == 0) {
                const a2 = @as(f32, @floatFromInt(k + 2)) * (2.0 * std.math.pi / @as(f32, sides));
                m.midLine(t0, .{ st.x + st.r * maths.cos(a2), st.h, st.z + st.r * maths.sin(a2) }, 1.4, col8(tint, 0.72));
                m.midLine(b0, t0, 1.1, col8(tint, 0.55));
            }
        }
        m.farLine(.{ st.x - st.r, st.h, st.z }, .{ st.x + st.r, st.h, st.z }, 1.5, col8(tint, 0.58));
        var room: [2]form.Shape = undefined;
        var sink = form.Sink{ .out = &room };
        sink.stalk(.{ st.x, 0.0, st.z }, .{ st.x, st.h, st.z }, st.r, st.r);
        m.hide(sink.slice());
    }

    // 4. Walk-In Helmholtz Cavities (e.g. Wonder w12 Giant Clay Flowerpot — real World.things resonator!)
    for (set.cavities, 0..) |cv, ci| {
        if (model_n >= max_models) break;
        const m = newModel(cv.x + cv.dir_x * (cv.len * 0.5), cv.z + cv.dir_z * (cv.len * 0.5));
        if (cavity_first != world_mod.no_thing) {
            m.body = @floatFromInt(aster_lines.thing_body + cavity_first + @as(u32, @intCast(ci)));
        }
        m.of(cv.cell, 0);
        const nx = -cv.dir_z;
        const nz = cv.dir_x;
        const ribs: usize = 7;
        const arc_segs: usize = 10;
        for (0..ribs) |ri| {
            const frac = @as(f32, @floatFromInt(ri)) / @as(f32, @floatFromInt(ribs - 1));
            const along = frac * cv.len;
            // Clay flowerpot tapers gently from base (0.82 r) to flared terracotta mouth lip (1.12 r)
            const rad = cv.r * (0.82 + 0.30 * frac);
            const hw: f32 = if (ri == ribs - 1) 2.0 else 1.35;
            const alpha: f32 = if (ri == ribs - 1) 0.96 else 0.78;
            for (0..arc_segs) |k| {
                const a0 = @as(f32, @floatFromInt(k)) * (std.math.pi / @as(f32, @floatFromInt(arc_segs)));
                const a1 = @as(f32, @floatFromInt(k + 1)) * (std.math.pi / @as(f32, @floatFromInt(arc_segs)));
                const p0 = V{ cv.x + cv.dir_x * along + nx * (rad * maths.cos(a0)), rad * maths.sin(a0) + 0.25, cv.z + cv.dir_z * along + nz * (rad * maths.cos(a0)) };
                const p1 = V{ cv.x + cv.dir_x * along + nx * (rad * maths.cos(a1)), rad * maths.sin(a1) + 0.25, cv.z + cv.dir_z * along + nz * (rad * maths.cos(a1)) };
                m.nearLine(p0, p1, hw, col8(terracotta, alpha));
                if (ri == 0 or ri == ribs / 2 or ri == ribs - 1) m.midLine(p0, p1, hw * 0.9, col8(terracotta, alpha * 0.85));
                if (ri == ribs - 1 and k % 2 == 0) m.farLine(p0, p1, 1.8, col8(terracotta, 0.82));
            }
        }
        // Flared outer mouth collar ring (distinct terracotta lip)
        const lip_r = cv.r * 1.24;
        for (0..arc_segs) |k| {
            const a0 = @as(f32, @floatFromInt(k)) * (std.math.pi / @as(f32, @floatFromInt(arc_segs)));
            const a1 = @as(f32, @floatFromInt(k + 1)) * (std.math.pi / @as(f32, @floatFromInt(arc_segs)));
            const p0 = V{ cv.x + cv.dir_x * cv.len + nx * (lip_r * maths.cos(a0)), lip_r * maths.sin(a0) + 0.25, cv.z + cv.dir_z * cv.len + nz * (lip_r * maths.cos(a0)) };
            const p1 = V{ cv.x + cv.dir_x * cv.len + nx * (lip_r * maths.cos(a1)), lip_r * maths.sin(a1) + 0.25, cv.z + cv.dir_z * cv.len + nz * (lip_r * maths.cos(a1)) };
            m.nearLine(p0, p1, 1.8, col8(terracotta, 0.92));
        }
        // Longitudinal staves from back wall to mouth
        for (0..7) |si| {
            const a = @as(f32, @floatFromInt(si)) * (std.math.pi / 6.0);
            const r0 = cv.r * 0.82;
            const r1 = cv.r * 1.12;
            const p0 = V{ cv.x + nx * (r0 * maths.cos(a)), r0 * maths.sin(a) + 0.25, cv.z + nz * (r0 * maths.cos(a)) };
            const p1 = V{ cv.x + cv.dir_x * cv.len + nx * (r1 * maths.cos(a)), r1 * maths.sin(a) + 0.25, cv.z + cv.dir_z * cv.len + nz * (r1 * maths.cos(a)) };
            m.nearLine(p0, p1, 1.25, col8(terracotta, 0.72));
            if (si % 2 == 0) m.midLine(p0, p1, 1.2, col8(terracotta, 0.65));
        }
        // Closed back-wall spiral spokes so the interior feels like a real hollow clay bell
        const back_c = V{ cv.x, cv.r * 0.45, cv.z };
        for (0..6) |k| {
            const a = @as(f32, @floatFromInt(k)) * (std.math.pi / 5.0);
            const r0 = cv.r * 0.82;
            m.nearLine(back_c, .{ cv.x + nx * (r0 * maths.cos(a)), r0 * maths.sin(a) + 0.25, cv.z + nz * (r0 * maths.cos(a)) }, 1.1, col8(terracotta, 0.58));
        }
        var room: [12]form.Shape = undefined;
        var sink = form.Sink{ .out = &room };
        features.cavityShapes(cv, &sink);
        m.hide(sink.slice());
    }
}

/// Make every one of the Garden's own things, once.
pub fn build(w: *const world_mod.World) void {
    model_n = 0;
    buildHose();
    buildSpigot();
    buildReeds();
    buildFeatures(features.garden, w.cavity_first);
}

/// Stand every one of the Garden's own things on the ground (`height` at a place), once, after build.
pub fn liftModels(height: *const fn (f32, f32) f32) void {
    for (models[0..model_n]) |*md| {
        lines.lift(md.near[0..md.near_n], height);
        lines.lift(md.mid[0..md.mid_n], height);
        lines.lift(md.far[0..md.far_n], height);
        lines.liftPoints(md.occ[0..md.occ_n], height);
    }
}

/// The Garden's own things for where the eye is now, each at the detail its distance asks for.
/// What stands within the squares of ground round Hum (`grid`, their corner, from
/// aster_lines.ground) takes that square's body, so a call's ring lights it as it crosses. What is
/// near also gives its black shapes to `occ`.
pub fn pick(eye_x: f32, eye_z: f32, grid: [2]i32, out: []Inst, occ: *black.Tris) usize {
    var n: usize = 0;
    for (models[0..model_n]) |*m| {
        const dx = m.x - eye_x;
        const dz = m.z - eye_z;
        const far = @sqrt(dx * dx + dz * dz);
        if (far < near_within and occ.n + m.occ_n <= occ.out.len) {
            @memcpy(occ.out[occ.n..][0..m.occ_n], m.occ[0..m.occ_n]);
            if (occ.n + m.occ_n <= occ.tags.len) {
                @memcpy(occ.tags[occ.n..][0..m.occ_n], m.occ_tags[0..m.occ_n]);
            }
            occ.n += m.occ_n;
        }
        const from: []const Inst = if (far < near_within) m.near[0..m.near_n] else if (far < mid_within) m.mid[0..m.mid_n] else m.far[0..m.far_n];
        if (n + from.len > out.len) continue;
        @memcpy(out[n..][0..from.len], from);
        if (far < near_within + 60.0) {
            for (out[n..][0..from.len]) |*l| {
                // Keep real World.things resonator bodies (e.g. Clay Pot Cavity) intact so sound = light!
                if (l.body != aster_lines.day_body) continue;
                const cx: i32 = @intFromFloat(@floor((l.a[0] + l.b[0]) * 0.5 / 16.0));
                const cz: i32 = @intFromFloat(@floor((l.a[2] + l.b[2]) * 0.5 / 16.0));
                const ix = cx - grid[0];
                const iz = cz - grid[1];
                if (ix >= 0 and ix < aster_lines.cover_side and iz >= 0 and iz < aster_lines.cover_side) {
                    l.body = @floatFromInt(@as(i32, @intCast(aster_lines.cover_body)) + ix + iz * aster_lines.cover_side);
                }
            }
        }
        n += from.len;
    }
    return n;
}

const water = [3]f32{ 0.55, 0.82, 1.0 };
const figure_blue = [3]f32{ 0.42, 0.64, 1.0 };
const hum_green = [3]f32{ 0.70, 1.0, 0.75 };

/// The hose humming: along the stretch nearest Hum a glow that pulses at its note brought down eight
/// octaves, as every sound shines: slow and hollow while it is stopped, twice as quick sprung open.
pub fn humLines(w: *const world_mod.World, out: []Inst) usize {
    if (!w.in_garden or w.hose_thing == world_mod.no_thing) return 0;
    const near = hose.nearest(w.hum_x, w.hum_z);
    const reach: f32 = 260.0;
    if (near.d > reach) return 0;
    const hz: f32 = if (w.hose_open) world_mod.hose_open_hz else world_mod.hose_stopped_hz;
    const t = @as(f32, @floatFromInt(w.step)) * world_mod.dt;
    const beat = 0.5 + 0.5 * maths.sin(2.0 * std.math.pi * t * hz / 256.0);
    const glow = (0.18 + 0.30 * beat) * (1.0 - near.d / reach) * (if (w.hose_open) @as(f32, 1.4) else 1.0);
    var n: usize = 0;
    var d = maths.max(0.0, near.along - 80.0);
    const end = maths.min(hose.length, near.along + 80.0);
    while (d < end and n < out.len) : (d += 5.0) {
        const p = hose.at(d);
        const q = hose.at(maths.min(d + 5.0, hose.length));
        const fade = 1.0 - @abs(d - near.along) / 80.0;
        out[n] = .{ .a = .{ p[0], land.hose_bore, p[1] }, .b = .{ q[0], land.hose_bore, q[1] }, .half_width = 1.8, .body = 0.0, .col = col8(hum_green, glow * fade) };
        n += 1;
    }
    return n;
}

/// The water once the knot springs open: a bright front running down the hose from the knot to its
/// mouth; then the whole hose flowing, drops of light running down it; and at the mouth the water
/// pouring into the pool, rings spreading out on it.
pub fn waterLines(w: *const world_mod.World, out: []Inst) usize {
    if (w.water_from == world_mod.never) return 0;
    var n: usize = 0;
    const since = @as(f32, @floatFromInt(w.step - w.water_from)) * world_mod.dt;
    const knot_along = hose.length - land.hose_knot;
    if (w.water_at == world_mod.never) {
        const front = knot_along + since * world_mod.water_speed;
        var d = maths.max(knot_along, front - 60.0);
        while (d < front and n < out.len) : (d += 4.0) {
            const p = hose.at(d);
            const q = hose.at(maths.min(d + 4.0, front));
            const bright = 0.35 + 0.6 * (1.0 - (front - d) / 60.0);
            out[n] = .{ .a = .{ p[0], land.hose_bore * 1.05, p[1] }, .b = .{ q[0], land.hose_bore * 1.05, q[1] }, .half_width = 2.0, .body = 0.0, .col = col8(water, bright) };
            n += 1;
        }
        return n;
    }
    // flowing: a drop of light every thirty metres, running down at the water's speed
    const run = since * world_mod.water_speed;
    const shift = run - @floor(run / 30.0) * 30.0;
    var d: f32 = shift;
    while (d < hose.length and n < out.len) : (d += 30.0) {
        const p = hose.at(d);
        const q = hose.at(maths.min(d + 5.0, hose.length));
        out[n] = .{ .a = .{ p[0], land.hose_bore * 1.05, p[1] }, .b = .{ q[0], land.hose_bore * 1.05, q[1] }, .half_width = 1.6, .body = 0.0, .col = col8(water, 0.55) };
        n += 1;
    }
    // the pour, from the mouth over the reeds' feet into the water
    const m = hose.path[hose.count - 1];
    const px = land.pool[0];
    const pz = land.pool[1];
    const ox = px - m[0];
    const oz = pz - m[1];
    const ol = maths.max(@sqrt(ox * ox + oz * oz), 0.001);
    const inflow = [2]f32{ px - ox / ol * land.pool[2], pz - oz / ol * land.pool[2] };
    for (0..3) |k| {
        const s = @as(f32, @floatFromInt(k)) - 1.0;
        const a = V{ m[0], land.hose_bore * 0.5, m[1] };
        const mid = V{ (m[0] + inflow[0]) * 0.5 + s * 1.5, land.hose_bore * 0.8, (m[1] + inflow[1]) * 0.5 };
        const b = V{ inflow[0] + s * 2.0, 0.05, inflow[1] };
        if (n + 2 > out.len) return n;
        out[n] = .{ .a = a, .b = mid, .half_width = 1.4, .body = 0.0, .col = col8(water, 0.6) };
        out[n + 1] = .{ .a = mid, .b = b, .half_width = 1.4, .body = 0.0, .col = col8(water, 0.6) };
        n += 2;
    }
    // rings spreading on the pool from where it pours in, for the first six seconds
    const after = @as(f32, @floatFromInt(w.step - w.water_at)) * world_mod.dt;
    if (after < 6.0) {
        for (0..3) |k| {
            const r = (after - @as(f32, @floatFromInt(k)) * 0.8) * 22.0;
            if (r <= 0.0) continue;
            const fade = 0.6 * (1.0 - after / 6.0);
            const parts = 40;
            for (0..parts) |i| {
                if (n >= out.len) return n;
                const a0 = @as(f32, @floatFromInt(i)) * (2.0 * std.math.pi / @as(f32, parts));
                const a1 = @as(f32, @floatFromInt(i + 1)) * (2.0 * std.math.pi / @as(f32, parts));
                const p0 = [2]f32{ inflow[0] + r * maths.cos(a0), inflow[1] + r * maths.sin(a0) };
                const p1 = [2]f32{ inflow[0] + r * maths.cos(a1), inflow[1] + r * maths.sin(a1) };
                // only on the water
                const d0x = p0[0] - px;
                const d0z = p0[1] - pz;
                if (d0x * d0x + d0z * d0z > land.pool[2] * land.pool[2]) continue;
                out[n] = .{ .a = .{ p0[0], 0.06, p0[1] }, .b = .{ p1[0], 0.06, p1[1] }, .half_width = 1.2, .body = 0.0, .col = col8(water, fade) };
                n += 1;
            }
        }
    }
    return n;
}

/// For a second, a blue figure sits on the pool's edge (SPEC.md 6.1): at the garden's own size, as
/// a person sits by a garden pond, legs over the water, leaning back on its hands. Lines only, no
/// face, no name. Who it is stays Morgan's.
pub fn figureLines(w: *const world_mod.World, out: []Inst) usize {
    if (!w.figureNow()) return 0;
    const at = world_mod.figure_at;
    const fx = land.pool[0] - at[0];
    const fz = land.pool[1] - at[1];
    const fl = maths.max(@sqrt(fx * fx + fz * fz), 0.001);
    const u = [2]f32{ fx / fl, fz / fl };
    const r = [2]f32{ -u[1], u[0] };
    // there at once and gone at once, a few steps either way
    const into = w.step - w.figure_from;
    const left = world_mod.figure_for - into;
    const edge = maths.min(into, left);
    const col = col8(figure_blue, maths.min(1.0, @as(f32, @floatFromInt(edge)) / 6.0));
    const P = struct {
        fn place(a: [2]f32, uu: [2]f32, rr: [2]f32, fwd: f32, side: f32, up: f32) V {
            return .{ a[0] + uu[0] * fwd + rr[0] * side, up, a[1] + uu[1] * fwd + rr[1] * side };
        }
    };
    var n: usize = 0;
    const segs = [_][2][3]f32{
        // spine, shoulders, neck
        .{ .{ 0.0, 0.0, 6.0 }, .{ -4.0, 0.0, 62.0 } },
        .{ .{ -4.0, -18.0, 60.0 }, .{ -4.0, 18.0, 60.0 } },
        .{ .{ -4.0, 0.0, 62.0 }, .{ -5.0, 0.0, 70.0 } },
        // arms, back to the hands on the bank
        .{ .{ -4.0, -18.0, 60.0 }, .{ -14.0, -24.0, 32.0 } },
        .{ .{ -14.0, -24.0, 32.0 }, .{ -22.0, -25.0, 4.0 } },
        .{ .{ -4.0, 18.0, 60.0 }, .{ -14.0, 24.0, 32.0 } },
        .{ .{ -14.0, 24.0, 32.0 }, .{ -22.0, 25.0, 4.0 } },
        // hips, thighs over the water, shins down into it
        .{ .{ 0.0, -11.0, 6.0 }, .{ 0.0, 11.0, 6.0 } },
        .{ .{ 0.0, -10.0, 6.0 }, .{ 40.0, -12.0, 16.0 } },
        .{ .{ 40.0, -12.0, 16.0 }, .{ 47.0, -14.0, 0.0 } },
        .{ .{ 0.0, 10.0, 6.0 }, .{ 40.0, 12.0, 16.0 } },
        .{ .{ 40.0, 12.0, 16.0 }, .{ 47.0, 14.0, 0.0 } },
    };
    for (segs) |s| {
        if (n >= out.len) return n;
        out[n] = .{ .a = P.place(at, u, r, s[0][0], s[0][1], s[0][2]), .b = P.place(at, u, r, s[1][0], s[1][1], s[1][2]), .half_width = 2.6, .body = 0.0, .col = col };
        n += 1;
    }
    // the head: two rings across each other, so it is round from any side, and nothing in it
    const head = [3]f32{ -6.0, 0.0, 80.0 };
    const hr: f32 = 10.0;
    for (0..2) |ring| {
        for (0..18) |i| {
            if (n >= out.len) return n;
            const a0 = @as(f32, @floatFromInt(i)) * (2.0 * std.math.pi / 18.0);
            const a1 = @as(f32, @floatFromInt(i + 1)) * (2.0 * std.math.pi / 18.0);
            const p0 = if (ring == 0) P.place(at, u, r, head[0], hr * maths.cos(a0), head[2] + hr * maths.sin(a0)) else P.place(at, u, r, head[0] + hr * maths.cos(a0), 0.0, head[2] + hr * maths.sin(a0));
            const p1 = if (ring == 0) P.place(at, u, r, head[0], hr * maths.cos(a1), head[2] + hr * maths.sin(a1)) else P.place(at, u, r, head[0] + hr * maths.cos(a1), 0.0, head[2] + hr * maths.sin(a1));
            out[n] = .{ .a = p0, .b = p1, .half_width = 2.6, .body = 0.0, .col = col };
            n += 1;
        }
    }
    return n;
}
