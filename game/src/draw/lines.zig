//! Lines of light, kept on the GPU.
//!
//! Each line is one instance of a four-cornered strip: two ends in the world, a width, the body it belongs to and
//! a colour. The vertex shader places it, and sets its brightness from its body's loudness, which
//! is sent each frame as one small table. Black shapes hide what is behind them.
//!
//! Three passes, because each costs this GPU a fixed amount (docs/hardware-target.md):
//!   1. light from things that sound, behind the black shapes, into a full-size target;
//!   2. the phosphor: a half-size copy that keeps the brighter of this frame's light and what is
//!      left of the last frame's, bleeding a little for the halo (from toys/page/src/gfx.zig);
//!   3. the screen: the two together, then the black shapes again, then the ground's own light
//!      (one picture of what has been left on it), then light from things that are only lit.
const std = @import("std");
const maths = @import("../maths.zig");
const plat = @import("../plat/plat.zig");
const m = @import("../m.zig");
const feel = @import("../feel.zig");
const colour = @import("colour.zig");
const black = @import("black.zig");
const c = plat.c;
const gl = plat.gl;

pub const no_note = black.no_note;
pub const tenths = black.tenths;
/// What a corner of a black shape is to the chord (draw/black.zig).
pub const OccTag = black.Tag;
pub const no_tag = black.no_tag;

/// One line. 44 bytes.
pub const Inst = extern struct {
    a: [3]f32,
    b: [3]f32,
    /// Half its width, in pixels.
    half_width: f32,
    /// Which body's loudness lights it.
    body: f32,
    /// Its colour, and how bright it is at full loudness.
    col: [4]u8,
    /// How high each end stands above the ground under its own thing, in tenths of a metre: what
    /// tilts leans by it (law/react.zig).
    up: [2]u16 = .{ 0, 0 },
    /// Its note's colour, nought to eleven clockwise from the garden's note, or `no_note`; and how
    /// much its kind rises and tilts (law/react.zig, `Reacts`, as a byte).
    cell: u8 = no_note,
    reacts: u8 = 0,
    pad: [2]u8 = .{ 0, 0 },

    /// Say what a line is to the chord: its note's colour and its kind's measures. Its ends'
    /// heights are taken as they stand, so this is called before the ground is added under it.
    pub fn tag(self: *Inst, cell: u8, reacts: u8) void {
        self.cell = cell;
        self.reacts = reacts;
        self.up = .{ tenths(self.a[1]), tenths(self.b[1]) };
    }
};

/// How a body shines this frame (spec/texture.md): how loud it is sounding; how much light falls
/// on it from outside, the day or a passing call; how its own light is spread over its lines;
/// and how much of the outside light it gives back. A thing's own light is its loudness spread
/// over all its lines, so a big thing has to be very loud to be bright.
pub const Shine = extern struct {
    sounding: u8 = 0,
    lit: u8 = 0,
    spread: u8 = 255,
    gives: u8 = 255,
};

/// Lift each end of each line by the ground under it (`height`), as a thing's y is its height above
/// its own ground. The sky's lines, given with a width below nought, stand on no ground.
pub fn lift(ls: []Inst, height: *const fn (f32, f32) f32) void {
    for (ls) |*l| {
        if (l.half_width < 0.0) continue;
        l.a[1] += height(l.a[0], l.a[2]);
        l.b[1] += height(l.b[0], l.b[2]);
    }
}

/// Lift each corner of the black shapes the same way.
pub fn liftPoints(ps: [][3]f32, height: *const fn (f32, f32) f32) void {
    for (ps) |*p| p[1] += height(p[0], p[2]);
}

pub const ground_tile = 256;
pub const ground_tiles_side = 8;
/// Each tile of the ground's light is this many squares a side, so it lies on the ground's curve.
pub const ground_cells = 16;
var ground_verts: [ground_tiles_side * ground_tiles_side * (ground_cells + 1) * (ground_cells + 1)][5]f32 = undefined;
/// Four details of each tile: its squares a side are ground_cells, then a half, a quarter, an eighth.
pub const ground_details = 4;
var ground_index: [ground_tiles_side * ground_tiles_side * ground_cells * ground_cells * 6 * 2]u16 = undefined;
/// The most corners the black shapes of what moves can have in a frame.
pub const moving_occ_most = 3000;
pub const body_cols = 256;
pub const body_rows = 64;
pub const max_bodies = body_cols * body_rows;

/// How a point answers the chord (law/react.zig) and parts around Hum and the line of sight
/// (steps 0.6 & 0.7), shared by both vertex shaders so lines and black shapes stay locked together.
/// Every measure comes from feel.zig at compile time so world and picture cannot drift apart.
const react_glsl = std.fmt.comptimePrint(
    \\uniform float u_awake[12];
    \\uniform vec4 u_react;
    \\uniform vec4 u_hum;
    \\uniform vec3 u_eye;
    \\uniform vec4 u_sight;
    \\// measures: rise in low 4 bits, tilt in high 4 bits.
    \\// u_react: rise, tilt, home.x, home.z.
    \\// u_hum: hum.x, hum.y, hum.z, stand (0 on flat page).
    \\// u_sight: unit dir from eye to hum (xyz), distance (w).
    \\vec3 displace(vec3 p, float up, int measures, float awake) {{
    \\    if (measures == 0) return p;
    \\    float dy = 0.0;
    \\    int r = measures & 15;
    \\    if (r != 0) dy = {d:.4} * float(r) * u_react.x * awake;
    \\    int t = measures >> 4;
    \\    if (t == 0 || up <= 0.001) return vec3(p.x, p.y + dy, p.z);
    \\    vec2 chord_shift = vec2(0.0);
    \\    float lean = float(t) * (1.0 / 15.0) * u_react.y * awake * up;
    \\    if (abs(lean) > 0.0005) {{
    \\        vec2 h = u_react.zw - p.xz;
    \\        float far = length(h);
    \\        if (far > 0.001) chord_shift = (h / far) * lean;
    \\    }}
    \\    vec2 part_shift = vec2(0.0);
    \\    if (t >= 8 && u_hum.w > 0.05) {{
    \\        float flex = clamp(up * {d:.5}, 0.0, 1.0) * u_hum.w;
    \\        vec2 dh = p.xz - u_hum.xz;
    \\        float d2 = dot(dh, dh);
    \\        if (d2 < {d:.4}) {{
    \\            float ydiff = p.y - u_hum.y;
    \\            if (ydiff > -1.0 && ydiff < 9.0) {{
    \\                float d = sqrt(d2);
    \\                float push = (1.0 - d * {d:.5}) * {d:.4} * flex;
    \\                vec2 away = d > 0.01 ? dh / d : vec2(1.0, 0.0);
    \\                part_shift += away * push;
    \\            }}
    \\        }}
    \\        vec3 rel = p - u_eye;
    \\        float along = dot(rel, u_sight.xyz);
    \\        if (along > 0.2 && along < u_sight.w - 0.4) {{
    \\            vec3 perp = rel - u_sight.xyz * along;
    \\            float p2 = dot(perp, perp);
    \\            if (p2 < {d:.4}) {{
    \\                float pd = sqrt(p2);
    \\                float push = (1.0 - pd * {d:.5}) * {d:.4} * flex;
    \\                vec2 side = vec2(-u_sight.z, u_sight.x);
    \\                float sl = length(side);
    \\                if (sl > 0.001) {{
    \\                    side /= sl;
    \\                    float sgn = dot(perp.xz, side) >= 0.0 ? 1.0 : -1.0;
    \\                    part_shift += side * (sgn * push);
    \\                }}
    \\            }}
    \\        }}
    \\        float ps = length(part_shift);
    \\        if (ps > 0.001) dy -= min(ps * {d:.4}, up * 0.45);
    \\    }}
    \\    return vec3(p.x + chord_shift.x + part_shift.x, p.y + dy, p.z + chord_shift.y + part_shift.y);
    \\}}
    \\
, .{
    feel.rise_unit,
    1.0 / feel.part_flex_height,
    feel.part_hum_reach * feel.part_hum_reach,
    1.0 / feel.part_hum_reach,
    feel.part_hum_push,
    feel.part_sight_reach * feel.part_sight_reach,
    1.0 / feel.part_sight_reach,
    feel.part_sight_push,
    feel.part_droop,
});

const line_vs_head =
    \\#version 300 es
    \\layout(location = 0) in vec3 a_a;
    \\layout(location = 1) in vec3 a_b;
    \\layout(location = 2) in vec2 a_wb;
    \\layout(location = 3) in vec4 a_col;
    \\layout(location = 4) in vec2 a_up;
    \\layout(location = 5) in vec2 a_tag;
    \\uniform mat4 u_vp;
    \\uniform vec2 u_half;
    \\uniform highp sampler2D u_loud;
    \\uniform float u_fade;
    \\uniform vec2 u_far;
    \\uniform float u_stand;
    \\uniform float u_emit;
    \\uniform vec3 u_hue[12];
    \\uniform vec3 u_wake;
    \\out vec2 v_uv;
    \\out vec3 v_col;
    \\
;

const line_vs_main =
    \\void main() {
    \\    int id = gl_VertexID;
    \\    float e = (id >= 2) ? 1.0 : 0.0;
    \\    float s = ((id & 1) == 1) ? 1.0 : -1.0;
    \\    // unpack chord tag once; skip displacement on the ~85% of lines with measures == 0
    \\    int cell = int(a_tag.x);
    \\    int measures = int(a_tag.y);
    \\    float awake = cell < 12 ? u_awake[cell] : 0.0;
    \\    vec3 wa = a_a;
    \\    vec3 wb = a_b;
    \\    if (measures != 0) {
    \\        wa = displace(a_a, a_up.x * 0.1, measures, awake);
    \\        wb = displace(a_b, a_up.y * 0.1, measures, awake);
    \\    }
    \\    // the hinge: on the page everything lies flat, and it stands up from where it lies
    \\    vec4 pa = u_vp * vec4(wa.x, wa.y * u_stand, wa.z, 1.0);
    \\    vec4 pb = u_vp * vec4(wb.x, wb.y * u_stand, wb.z, 1.0);
    \\    const float nr = 0.05;
    \\    if (pa.w < nr && pb.w < nr) {
    \\        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    \\        v_uv = vec2(0.0);
    \\        v_col = vec3(0.0);
    \\        return;
    \\    }
    \\    if (pa.w < nr) pa = mix(pa, pb, (nr - pa.w) / (pb.w - pa.w));
    \\    if (pb.w < nr) pb = mix(pb, pa, (nr - pb.w) / (pa.w - pb.w));
    \\    vec2 sa = pa.xy / pa.w * u_half;
    \\    vec2 sb = pb.xy / pb.w * u_half;
    \\    vec2 d = sb - sa;
    \\    float len = max(length(d), 0.0001);
    \\    vec2 dir = d / len;
    \\    vec2 nrm = vec2(-dir.y, dir.x);
    \\    vec4 p = e > 0.5 ? pb : pa;
    \\    // Far parts of a figure are fainter and thinner; the sky's lines, given with a width below
    \\    // nought, are not.
    \\    bool sky = a_wb.x < 0.0;
    \\    float nearness = sky ? 1.0 : clamp(u_fade / p.w, u_far.x, 1.0);
    \\    float hw = abs(a_wb.x) * (0.55 + (0.45 + u_far.y) * nearness);
    \\    vec2 px = (e > 0.5 ? sb : sa) + nrm * (s * hw) + dir * ((e * 2.0 - 1.0) * hw * 0.5);
    \\    gl_Position = vec4(px / u_half * p.w, p.z, p.w);
    \\    int body = int(a_wb.y);
    \\    vec4 t = texelFetch(u_loud, ivec2(body & 255, body >> 8), 0);
    \\    // its own sound, spread over its lines; and the light that falls on it, given back
    \\    float shine = t.r * t.b * u_emit + t.g * t.a;
    \\    v_uv = vec2(e, s);
    \\    // what is in the chord is awake: brighter, and in its note's own colour; what is not rests
    \\    vec3 tint = a_col.rgb;
    \\    float gain = 1.0;
    \\    if (cell < 12) {
    \\        gain = mix(u_wake.x, u_wake.y, awake);
    \\        tint = mix(tint, u_hue[cell], u_wake.z * awake);
    \\    }
    \\    v_col = tint * (a_col.a * shine * nearness * gain);
    \\}
;

const line_vs = line_vs_head ++ react_glsl ++ line_vs_main;

const line_fs =
    \\#version 300 es
    \\precision mediump float;
    \\in vec2 v_uv;
    \\in vec3 v_col;
    \\out vec4 o;
    \\void main() {
    \\    float a = 1.0 - smoothstep(0.30, 1.0, abs(v_uv.y));
    \\    o = vec4(v_col * a, 0.0);
    \\}
;

const occ_vs_head =
    \\#version 300 es
    \\layout(location = 0) in vec3 a_pos;
    \\layout(location = 1) in vec4 a_tag;
    \\uniform mat4 u_vp;
    \\uniform float u_stand;
    \\
;

const occ_vs_main =
    \\void main() {
    \\    // a black shape is moved by the chord and parting exactly as its thing's lines are
    \\    int measures = int(a_tag.w);
    \\    vec3 p = a_pos;
    \\    if (measures != 0) {
    \\        int cell = int(a_tag.z);
    \\        float awake = cell < 12 ? u_awake[cell] : 0.0;
    \\        p = displace(a_pos, (a_tag.x + a_tag.y * 256.0) * 0.1, measures, awake);
    \\    }
    \\    gl_Position = u_vp * vec4(p.x, p.y * u_stand, p.z, 1.0);
    \\}
;

const occ_vs = occ_vs_head ++ react_glsl ++ occ_vs_main;

// Depth-only black shapes (ColorMask is FALSE, no discard -> keeps Mali-G31 Early-Z active).
const occ_fs =
    \\#version 300 es
    \\precision lowp float;
    \\void main() {}
;

// The ground: one picture of the light that has been left on it, drawn flat under everything.
const ground_vs =
    \\#version 300 es
    \\layout(location = 0) in vec3 a_pos;
    \\layout(location = 1) in vec2 a_uv;
    \\uniform mat4 u_vp;
    \\uniform float u_stand;
    \\out vec2 v_uv;
    \\out float v_w;
    \\void main() {
    \\    v_uv = a_uv;
    \\    gl_Position = u_vp * vec4(a_pos.x, a_pos.y * u_stand, a_pos.z, 1.0);
    \\    v_w = gl_Position.w;
    \\}
;

const ground_fs =
    \\#version 300 es
    \\precision mediump float;
    \\in vec2 v_uv;
    \\in float v_w;
    \\uniform sampler2D u_ground;
    \\uniform float u_gain;
    \\uniform float u_fade;
    \\out vec4 o;
    \\void main() {
    \\    float nearness = clamp(u_fade / max(v_w, 0.001), 0.10, 1.0);
    \\    o = vec4(texture(u_ground, v_uv).rgb * (u_gain * nearness), 0.0);
    \\}
;

const full_vs =
    \\#version 300 es
    \\out vec2 v_uv;
    \\void main() {
    \\    vec2 p = vec2(float((gl_VertexID << 1) & 2), float(gl_VertexID & 2));
    \\    v_uv = p;
    \\    gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);
    \\}
;

const decay_fs =
    \\#version 300 es
    \\precision mediump float;
    \\in vec2 v_uv;
    \\uniform sampler2D u_src;
    \\uniform sampler2D u_cur;
    \\uniform float u_keep;
    \\uniform float u_floor;
    \\uniform vec2 u_texel;
    \\uniform float u_spread;
    \\out vec4 o;
    \\void main() {
    \\    vec3 c0 = texture(u_src, v_uv).rgb;
    \\    vec3 near = texture(u_src, v_uv + vec2(u_texel.x, 0.0)).rgb + texture(u_src, v_uv - vec2(u_texel.x, 0.0)).rgb
    \\              + texture(u_src, v_uv + vec2(0.0, u_texel.y)).rgb + texture(u_src, v_uv - vec2(0.0, u_texel.y)).rgb;
    \\    vec3 left = max(mix(c0, near * 0.25, u_spread) * u_keep - u_floor, 0.0);
    \\    o = vec4(max(left, texture(u_cur, v_uv).rgb), 1.0);
    \\}
;

// The day coming up: light low in the sky, most toward where the sun is. It is drawn behind
// everything, so the black shapes of things stand against it.
const sky_vs =
    \\#version 300 es
    \\out vec2 v_uv;
    \\void main() {
    \\    vec2 p = vec2(float((gl_VertexID << 1) & 2), float(gl_VertexID & 2));
    \\    v_uv = p;
    \\    gl_Position = vec4(p * 2.0 - 1.0, 0.9999, 1.0);
    \\}
;

const sky_fs =
    \\#version 300 es
    \\precision mediump float;
    \\in vec2 v_uv;
    \\uniform vec3 u_sky;
    \\uniform vec2 u_dawn;
    \\out vec4 o;
    \\void main() {
    \\    float up = v_uv.y - u_dawn.y;
    \\    float glow = up > 0.0 ? exp(-up * 3.4) : exp(up * 26.0);
    \\    float side = v_uv.x - u_dawn.x;
    \\    o = vec4(u_sky * (glow * (0.30 + 0.70 * exp(-side * side * 1.8))), 0.0);
    \\}
;

const comp_fs =
    \\#version 300 es
    \\precision mediump float;
    \\in vec2 v_uv;
    \\uniform sampler2D u_cur;
    \\uniform sampler2D u_phosphor;
    \\uniform vec3 u_base;
    \\uniform float u_seed;
    \\out vec4 o;
    \\void main() {
    \\    vec3 lit = max(texture(u_cur, v_uv).rgb, texture(u_phosphor, v_uv).rgb);
    \\    vec3 c = u_base + lit;
    \\    float n = fract(sin(dot(gl_FragCoord.xy + u_seed, vec2(12.9898, 78.233))) * 43758.5453);
    \\    o = vec4(c + (n - 0.5) / 255.0, 1.0);
    \\}
;

pub const Renderer = struct {
    fb_w: i32 = 0,
    fb_h: i32 = 0,
    half_w: i32 = 1,
    half_h: i32 = 1,
    half_float: bool = false,

    line_prog: c.GLuint = 0,
    line_u_vp: c.GLint = -1,
    line_u_half: c.GLint = -1,
    line_u_loud: c.GLint = -1,
    line_u_fade: c.GLint = -1,
    line_u_far: c.GLint = -1,
    line_u_stand: c.GLint = -1,
    occ_u_stand: c.GLint = -1,
    /// The hinge between the page (0) and the place (1): every height is multiplied by it.
    stand: f32 = 1.0,
    sky_prog: c.GLuint = 0,
    sky_u_sky: c.GLint = -1,
    sky_u_dawn: c.GLint = -1,
    line_u_emit: c.GLint = -1,
    line_u_hum: c.GLint = -1,
    line_u_eye: c.GLint = -1,
    line_u_sight: c.GLint = -1,
    occ_u_hum: c.GLint = -1,
    occ_u_eye: c.GLint = -1,
    occ_u_sight: c.GLint = -1,
    /// Parting around Hum and the sight line (steps 0.6 & 0.7): Hum's un-hinged middle + stand,
    /// the eye's position, and the unit sight direction + distance from eye to Hum.
    part_hum: [4]f32 = .{ 0.0, 0.0, 0.0, 0.0 },
    part_eye: [3]f32 = .{ 0.0, 0.0, 0.0 },
    part_sight: [4]f32 = .{ 0.0, 0.0, 1.0, 0.0 },
    /// How bright a thing's own sound makes it, against the light that falls on it.
    emit: f32 = 1.3,
    /// How faint a line may get with distance, and how much heavier a near line is drawn.
    far_floor: f32 = 0.12,
    heft: f32 = 0.0,
    /// The colour of the light low in the sky, and where on the screen the horizon is (y) and
    /// where the sun will come up (x), both as parts of the screen from 0 to 1.
    sky: [3]f32 = .{ 0.0, 0.0, 0.0 },
    dawn: [2]f32 = .{ 0.5, 0.0 },
    occ_prog: c.GLuint = 0,
    occ_u_vp: c.GLint = -1,
    ground_u_stand: c.GLint = -1,
    /// The ground's light lies on a grid of squares over the ground's curve, made once.
    ground_vao: c.GLuint = 0,
    ground_vbo: c.GLuint = 0,
    ground_ibo: c.GLuint = 0,
    /// Where each tile's details start in the index, and how many corners each draws.
    ground_detail: [ground_tiles_side * ground_tiles_side][ground_details][2]u32 = undefined,
    ground_side: u32 = 1,
    /// For measuring: leave out the trail's pass, or the ground's light.
    without_trail: bool = false,
    without_ground: bool = false,
    /// Lines to draw on top of everything (unoccluded by world geometry, like the wheel & swell).
    top_first: u32 = 0,
    top_count: u32 = 0,
    decay_prog: c.GLuint = 0,
    decay_u_src: c.GLint = -1,
    decay_u_cur: c.GLint = -1,
    decay_u_keep: c.GLint = -1,
    decay_u_floor: c.GLint = -1,
    decay_u_texel: c.GLint = -1,
    decay_u_spread: c.GLint = -1,
    ground_prog: c.GLuint = 0,
    ground_u_vp: c.GLint = -1,
    ground_u_tex: c.GLint = -1,
    ground_u_gain: c.GLint = -1,
    ground_u_fade: c.GLint = -1,
    /// The ground's picture is kept as small squares, each its own texture: this GPU copies a
    /// whole texture when one that is still being drawn from is changed, so a big one hitches.
    ground_tiles: [ground_tiles_side * ground_tiles_side]c.GLuint = @splat(0),
    /// Which tiles hold any light at all: a black one is never drawn.
    ground_lit: [ground_tiles_side * ground_tiles_side]bool = @splat(false),
    /// Where the eye is on the ground and which way it looks, so that tiles far off or behind it
    /// are left out. The caller sets these each frame.
    /// Frames drawn since the ground got its picture. For the first few, one tile is drawn even if
    /// it is black: this GPU builds a program the first time it is drawn with, and that must not
    /// happen in the middle of a walk.
    ground_frames: u32 = 0,
    ground_eye: [2]f32 = .{ 0.0, 0.0 },
    ground_look: [2]f32 = .{ 0.0, -1.0 },
    ground_size: i32 = 0,
    /// The corners of the ground's picture in the world: x and z of one, then of the other.
    ground_from: [2]f32 = .{ 0.0, 0.0 },
    ground_to: [2]f32 = .{ 0.0, 0.0 },
    ground_gain: f32 = 0.85,
    comp_prog: c.GLuint = 0,
    comp_u_cur: c.GLint = -1,
    comp_u_phosphor: c.GLint = -1,
    comp_u_base: c.GLint = -1,
    comp_u_seed: c.GLint = -1,

    line_vao: c.GLuint = 0,
    line_vbo: c.GLuint = 0,
    dyn_vbo: c.GLuint = 0,
    dyn_count: u32 = 0,
    occ_vao: c.GLuint = 0,
    occ_vbo: c.GLuint = 0,
    occ_tag_vbo: c.GLuint = 0,
    /// The black shapes of what moves: Hum, and whatever else is rebuilt each frame.
    moving_occ_vao: c.GLuint = 0,
    moving_occ_vbo: c.GLuint = 0,
    moving_occ_tag_vbo: c.GLuint = 0,
    moving_occ_verts: u32 = 0,
    /// How the world answers the chord now (law/react.zig), as the shaders are told it: how awake
    /// each colour is; how far what rises has risen, how far what tilts leans, and where home is.
    react_awake: [12]f32 = @splat(0.0),
    react: [4]f32 = .{ 0.0, 0.0, 0.0, 0.0 },
    line_u_awake: c.GLint = -1,
    line_u_react: c.GLint = -1,
    line_u_hue: c.GLint = -1,
    line_u_wake: c.GLint = -1,
    occ_u_awake: c.GLint = -1,
    occ_u_react: c.GLint = -1,
    empty_vao: c.GLuint = 0,
    loud_tex: c.GLuint = 0,

    cur_fbo: c.GLuint = 0,
    cur_tex: c.GLuint = 0,
    cur_depth: c.GLuint = 0,
    fbo: [2]c.GLuint = .{ 0, 0 },
    tex: [2]c.GLuint = .{ 0, 0 },
    ping: usize = 0,
    seed: f32 = 0.0,

    /// Lines from things that sound come first in the buffer, then lines that are only lit.
    sounding: u32 = 0,
    lit: u32 = 0,
    occ_verts: u32 = 0,

    /// The share of its light the phosphor keeps from one frame to the next.
    keep: f32 = 0.6,
    /// How much what lingers bleeds into the pixels beside it: the halo.
    bloom: f32 = 0.6,
    base: [3]f32 = .{ 0.039, 0.039, 0.039 },
    /// Lines keep their full brightness out to this distance, then fade with it.
    fade: f32 = 45.0,

    pub fn init(self: *Renderer, fb_w: i32, fb_h: i32) bool {
        self.* = .{};
        self.fb_w = fb_w;
        self.fb_h = fb_h;
        self.line_prog = plat.linkProgram(line_vs, line_fs, "lines") orelse return false;
        self.occ_prog = plat.linkProgram(occ_vs, occ_fs, "black shapes") orelse return false;
        self.decay_prog = plat.linkProgram(full_vs, decay_fs, "phosphor decay") orelse return false;
        self.comp_prog = plat.linkProgram(full_vs, comp_fs, "phosphor to screen") orelse return false;
        self.line_u_vp = gl.GetUniformLocation(self.line_prog, "u_vp");
        self.line_u_half = gl.GetUniformLocation(self.line_prog, "u_half");
        self.line_u_loud = gl.GetUniformLocation(self.line_prog, "u_loud");
        self.line_u_fade = gl.GetUniformLocation(self.line_prog, "u_fade");
        self.line_u_far = gl.GetUniformLocation(self.line_prog, "u_far");
        self.line_u_stand = gl.GetUniformLocation(self.line_prog, "u_stand");
        self.occ_u_stand = gl.GetUniformLocation(self.occ_prog, "u_stand");
        self.occ_u_vp = gl.GetUniformLocation(self.occ_prog, "u_vp");
        self.decay_u_src = gl.GetUniformLocation(self.decay_prog, "u_src");
        self.decay_u_cur = gl.GetUniformLocation(self.decay_prog, "u_cur");
        self.decay_u_keep = gl.GetUniformLocation(self.decay_prog, "u_keep");
        self.decay_u_floor = gl.GetUniformLocation(self.decay_prog, "u_floor");
        self.decay_u_texel = gl.GetUniformLocation(self.decay_prog, "u_texel");
        self.decay_u_spread = gl.GetUniformLocation(self.decay_prog, "u_spread");
        self.comp_u_cur = gl.GetUniformLocation(self.comp_prog, "u_cur");
        self.comp_u_phosphor = gl.GetUniformLocation(self.comp_prog, "u_phosphor");
        self.comp_u_base = gl.GetUniformLocation(self.comp_prog, "u_base");
        self.comp_u_seed = gl.GetUniformLocation(self.comp_prog, "u_seed");
        self.sky_prog = plat.linkProgram(sky_vs, sky_fs, "the sky's glow") orelse return false;
        self.sky_u_sky = gl.GetUniformLocation(self.sky_prog, "u_sky");
        self.sky_u_dawn = gl.GetUniformLocation(self.sky_prog, "u_dawn");
        self.line_u_emit = gl.GetUniformLocation(self.line_prog, "u_emit");
        self.line_u_hum = gl.GetUniformLocation(self.line_prog, "u_hum");
        self.line_u_eye = gl.GetUniformLocation(self.line_prog, "u_eye");
        self.line_u_sight = gl.GetUniformLocation(self.line_prog, "u_sight");
        self.occ_u_hum = gl.GetUniformLocation(self.occ_prog, "u_hum");
        self.occ_u_eye = gl.GetUniformLocation(self.occ_prog, "u_eye");
        self.occ_u_sight = gl.GetUniformLocation(self.occ_prog, "u_sight");
        self.line_u_awake = gl.GetUniformLocation(self.line_prog, "u_awake");
        self.line_u_react = gl.GetUniformLocation(self.line_prog, "u_react");
        self.line_u_hue = gl.GetUniformLocation(self.line_prog, "u_hue");
        self.line_u_wake = gl.GetUniformLocation(self.line_prog, "u_wake");
        self.occ_u_awake = gl.GetUniformLocation(self.occ_prog, "u_awake");
        self.occ_u_react = gl.GetUniformLocation(self.occ_prog, "u_react");
        // the twelve colours of the wheel, and how bright rest and waking are: told once
        var hues: [12][3]f32 = undefined;
        for (&hues, 0..) |*h, cell| h.* = colour.ofCell(cell);
        gl.UseProgram(self.line_prog);
        gl.Uniform3fv(self.line_u_hue, 12, @ptrCast(&hues));
        gl.Uniform3f(self.line_u_wake, feel.rest_bright, feel.wake_bright, feel.wake_hue);
        gl.UseProgram(0);
        self.ground_prog = plat.linkProgram(ground_vs, ground_fs, "the ground") orelse return false;
        self.ground_u_vp = gl.GetUniformLocation(self.ground_prog, "u_vp");
        self.ground_u_stand = gl.GetUniformLocation(self.ground_prog, "u_stand");
        gl.GenVertexArrays(1, &self.ground_vao);
        gl.GenBuffers(1, &self.ground_vbo);
        gl.GenBuffers(1, &self.ground_ibo);
        gl.BindVertexArray(self.ground_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.ground_vbo);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 20, null);
        gl.EnableVertexAttribArray(1);
        gl.VertexAttribPointer(1, 2, c.GL_FLOAT, c.GL_FALSE, 20, @ptrFromInt(12));
        gl.BindBuffer(c.GL_ELEMENT_ARRAY_BUFFER, self.ground_ibo);
        gl.BindVertexArray(0);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, 0);
        self.ground_u_tex = gl.GetUniformLocation(self.ground_prog, "u_ground");
        self.ground_u_gain = gl.GetUniformLocation(self.ground_prog, "u_gain");
        self.ground_u_fade = gl.GetUniformLocation(self.ground_prog, "u_fade");

        gl.GenVertexArrays(1, &self.empty_vao);

        // the lines: one buffer of instances, four corners each from the vertex's number
        gl.GenVertexArrays(1, &self.line_vao);
        gl.GenBuffers(1, &self.line_vbo);
        gl.GenBuffers(1, &self.dyn_vbo);
        gl.BindVertexArray(self.line_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.line_vbo);
        const stride: c.GLsizei = @sizeOf(Inst);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(@offsetOf(Inst, "a")));
        gl.VertexAttribDivisor(0, 1);
        gl.EnableVertexAttribArray(1);
        gl.VertexAttribPointer(1, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(@offsetOf(Inst, "b")));
        gl.VertexAttribDivisor(1, 1);
        gl.EnableVertexAttribArray(2);
        gl.VertexAttribPointer(2, 2, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(@offsetOf(Inst, "half_width")));
        gl.VertexAttribDivisor(2, 1);
        gl.EnableVertexAttribArray(3);
        gl.VertexAttribPointer(3, 4, c.GL_UNSIGNED_BYTE, c.GL_TRUE, stride, @ptrFromInt(@offsetOf(Inst, "col")));
        gl.VertexAttribDivisor(3, 1);
        gl.EnableVertexAttribArray(4);
        gl.VertexAttribPointer(4, 2, c.GL_UNSIGNED_SHORT, c.GL_FALSE, stride, @ptrFromInt(@offsetOf(Inst, "up")));
        gl.VertexAttribDivisor(4, 1);
        gl.EnableVertexAttribArray(5);
        gl.VertexAttribPointer(5, 2, c.GL_UNSIGNED_BYTE, c.GL_FALSE, stride, @ptrFromInt(@offsetOf(Inst, "cell")));
        gl.VertexAttribDivisor(5, 1);
        gl.BindVertexArray(0);

        // the black shapes: plain triangles, and beside each corner what it is to the chord
        gl.GenVertexArrays(1, &self.occ_vao);
        gl.GenBuffers(1, &self.occ_vbo);
        gl.GenBuffers(1, &self.occ_tag_vbo);
        gl.BindVertexArray(self.occ_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.occ_vbo);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 12, null);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.occ_tag_vbo);
        gl.EnableVertexAttribArray(1);
        gl.VertexAttribPointer(1, 4, c.GL_UNSIGNED_BYTE, c.GL_FALSE, 4, null);
        gl.BindVertexArray(0);

        // and the black shapes of what moves, sent every frame. They are built where they are, so
        // the chord has nothing to move: every corner says it has no note, once
        gl.GenVertexArrays(1, &self.moving_occ_vao);
        gl.GenBuffers(1, &self.moving_occ_vbo);
        gl.GenBuffers(1, &self.moving_occ_tag_vbo);
        gl.BindVertexArray(self.moving_occ_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.moving_occ_vbo);
        gl.EnableVertexAttribArray(0);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, 12, null);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.moving_occ_tag_vbo);
        const no_tags: [moving_occ_most]OccTag = @splat(no_tag);
        gl.BufferData(c.GL_ARRAY_BUFFER, @sizeOf(@TypeOf(no_tags)), &no_tags, c.GL_STATIC_DRAW);
        gl.EnableVertexAttribArray(1);
        gl.VertexAttribPointer(1, 4, c.GL_UNSIGNED_BYTE, c.GL_FALSE, 4, null);
        gl.BindVertexArray(0);

        // each body's loudness, one byte, sent every frame
        gl.GenTextures(1, &self.loud_tex);
        gl.BindTexture(c.GL_TEXTURE_2D, self.loud_tex);
        gl.PixelStorei(c.GL_UNPACK_ALIGNMENT, 1);
        gl.TexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGBA8, body_cols, body_rows, 0, c.GL_RGBA, c.GL_UNSIGNED_BYTE, null);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MIN_FILTER, c.GL_NEAREST);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MAG_FILTER, c.GL_NEAREST);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_S, c.GL_CLAMP_TO_EDGE);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_T, c.GL_CLAMP_TO_EDGE);
        if (!plat.checkGl("line renderer")) return false;

        // this frame's sounding light, full size, with depth for the black shapes
        if (!target(fb_w, fb_h, false, &self.cur_fbo, &self.cur_tex)) return false;
        gl.GenRenderbuffers(1, &self.cur_depth);
        gl.BindRenderbuffer(c.GL_RENDERBUFFER, self.cur_depth);
        // 24 bits: with 16, over 0.4 m to 9 km, two surfaces 38 cm apart are one at a hundred metres
        gl.RenderbufferStorage(c.GL_RENDERBUFFER, c.GL_DEPTH_COMPONENT24, fb_w, fb_h);
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, self.cur_fbo);
        gl.FramebufferRenderbuffer(c.GL_FRAMEBUFFER, c.GL_DEPTH_ATTACHMENT, c.GL_RENDERBUFFER, self.cur_depth);
        if (gl.CheckFramebufferStatus(c.GL_FRAMEBUFFER) != c.GL_FRAMEBUFFER_COMPLETE) return false;
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, 0);

        // the trail, half size; half floats keep its faint end smooth
        self.half_w = maths.max(1, @divTrunc(fb_w, 2));
        self.half_h = maths.max(1, @divTrunc(fb_h, 2));
        self.half_float = true;
        if (!target(self.half_w, self.half_h, true, &self.fbo[0], &self.tex[0])) self.half_float = false;
        if (!self.half_float) {
            if (!target(self.half_w, self.half_h, false, &self.fbo[0], &self.tex[0])) return false;
        }
        if (!target(self.half_w, self.half_h, self.half_float, &self.fbo[1], &self.tex[1])) return false;
        plat.log("lines: light {d}x{d}, trail {d}x{d} in {s}", .{
            fb_w,
            fb_h,
            self.half_w,
            self.half_h,
            if (self.half_float) "half floats" else "8 bits a channel",
        });
        return plat.checkGl("line renderer targets");
    }

    fn target(w: i32, h: i32, half: bool, fbo: *c.GLuint, tex: *c.GLuint) bool {
        gl.GenTextures(1, tex);
        gl.BindTexture(c.GL_TEXTURE_2D, tex.*);
        if (half) {
            gl.TexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGBA16F, w, h, 0, c.GL_RGBA, c.GL_HALF_FLOAT, null);
        } else {
            gl.TexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGBA8, w, h, 0, c.GL_RGBA, c.GL_UNSIGNED_BYTE, null);
        }
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MIN_FILTER, c.GL_LINEAR);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MAG_FILTER, c.GL_LINEAR);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_S, c.GL_CLAMP_TO_EDGE);
        gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_T, c.GL_CLAMP_TO_EDGE);
        gl.GenFramebuffers(1, fbo);
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, fbo.*);
        gl.FramebufferTexture2D(c.GL_FRAMEBUFFER, c.GL_COLOR_ATTACHMENT0, c.GL_TEXTURE_2D, tex.*, 0);
        const ok = gl.CheckFramebufferStatus(c.GL_FRAMEBUFFER) == c.GL_FRAMEBUFFER_COMPLETE;
        if (ok) {
            gl.ClearColor(0.0, 0.0, 0.0, 1.0);
            gl.Clear(c.GL_COLOR_BUFFER_BIT);
        }
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, 0);
        // a failed half-float attempt leaves an error behind; it is not one
        while (gl.GetError() != c.GL_NO_ERROR) {}
        return ok;
    }

    /// Hand the GPU a piece of land: its sounding lines, its lit lines, and its black shapes
    /// (three points to a triangle), with what each of their corners is to the chord.
    pub fn setLand(self: *Renderer, sounding: []const Inst, lit: []const Inst, occ: []const [3]f32, occ_tags: []const OccTag) void {
        std.debug.assert(occ_tags.len == occ.len);
        self.sounding = @intCast(sounding.len);
        self.lit = @intCast(lit.len);
        self.occ_verts = @intCast(occ.len);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.line_vbo);
        const total: c.GLsizeiptr = @intCast((sounding.len + lit.len) * @sizeOf(Inst));
        gl.BufferData(c.GL_ARRAY_BUFFER, total, null, c.GL_STATIC_DRAW);
        if (sounding.len > 0) gl.BufferSubData(c.GL_ARRAY_BUFFER, 0, @intCast(sounding.len * @sizeOf(Inst)), sounding.ptr);
        if (lit.len > 0) gl.BufferSubData(c.GL_ARRAY_BUFFER, @intCast(sounding.len * @sizeOf(Inst)), @intCast(lit.len * @sizeOf(Inst)), lit.ptr);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.occ_vbo);
        gl.BufferData(c.GL_ARRAY_BUFFER, @intCast(occ.len * 12), if (occ.len > 0) occ.ptr else null, c.GL_STATIC_DRAW);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.occ_tag_vbo);
        gl.BufferData(c.GL_ARRAY_BUFFER, @intCast(occ_tags.len * 4), if (occ_tags.len > 0) occ_tags.ptr else null, c.GL_STATIC_DRAW);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, 0);
        _ = plat.checkGl("land upload");
    }

    /// Hand the GPU this frame's black shapes of what moves (three points to a triangle).
    pub fn setMovingOcc(self: *Renderer, occ_all: []const [3]f32) void {
        const occ = occ_all[0..maths.min(occ_all.len, moving_occ_most)];
        self.moving_occ_verts = @intCast(occ.len);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.moving_occ_vbo);
        gl.BufferData(c.GL_ARRAY_BUFFER, @intCast(occ.len * 12), if (occ.len > 0) occ.ptr else null, c.GL_DYNAMIC_DRAW);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, 0);
    }

    /// Tell the shaders how the world answers the chord now (law/react.zig): how awake each colour
    /// is, how far what rises has risen, how far what tilts leans, and where home is.
    pub fn setReact(self: *Renderer, awake: [12]f32, rise: f32, tilt: f32, home: [2]f32) void {
        self.react_awake = awake;
        self.react = .{ rise, tilt, home[0], home[1] };
    }

    fn sendReact(self: *const Renderer, u_awake: c.GLint, u_react: c.GLint) void {
        gl.Uniform1fv(u_awake, 12, &self.react_awake);
        // on the page nothing stands, so nothing leans
        gl.Uniform4f(u_react, self.react[0], self.react[1] * self.stand, self.react[2], self.react[3]);
    }

    /// Give the ground its picture: `size` dots on a side (eight tiles of 256), three bytes a dot,
    /// lying between two corners of the world. Passing a size of nought takes it away.
    pub fn setGround(self: *Renderer, size: i32, from: [2]f32, to: [2]f32, pixels: ?[*]const u8) void {
        self.ground_size = size;
        self.ground_from = from;
        self.ground_to = to;
        self.ground_frames = 0;
        if (size == 0) return;
        std.debug.assert(size == ground_tile * ground_tiles_side);
        const all = pixels orelse return;
        gl.PixelStorei(c.GL_UNPACK_ALIGNMENT, 1);
        gl.PixelStorei(c.GL_UNPACK_ROW_LENGTH, size);
        for (0..ground_tiles_side * ground_tiles_side) |i| {
            if (self.ground_tiles[i] == 0) gl.GenTextures(1, &self.ground_tiles[i]);
            const tx: usize = i % ground_tiles_side;
            const ty: usize = i / ground_tiles_side;
            const at = (ty * ground_tile * @as(usize, @intCast(size)) + tx * ground_tile) * 3;
            // is there any light in it yet?
            self.ground_lit[i] = false;
            var row: usize = 0;
            while (row < ground_tile and !self.ground_lit[i]) : (row += 1) {
                const line = (all + at + row * @as(usize, @intCast(size)) * 3)[0 .. ground_tile * 3];
                for (line) |v| {
                    if (v != 0) {
                        self.ground_lit[i] = true;
                        break;
                    }
                }
            }
            gl.BindTexture(c.GL_TEXTURE_2D, self.ground_tiles[i]);
            gl.TexImage2D(c.GL_TEXTURE_2D, 0, c.GL_RGB8, ground_tile, ground_tile, 0, c.GL_RGB, c.GL_UNSIGNED_BYTE, all + at);
            gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MIN_FILTER, c.GL_LINEAR);
            gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_MAG_FILTER, c.GL_LINEAR);
            gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_S, c.GL_CLAMP_TO_EDGE);
            gl.TexParameteri(c.GL_TEXTURE_2D, c.GL_TEXTURE_WRAP_T, c.GL_CLAMP_TO_EDGE);
        }
        gl.PixelStorei(c.GL_UNPACK_ROW_LENGTH, 0);
        _ = plat.checkGl("the ground's picture");
    }

    /// Send again one square of the ground's picture, `w` by `h` dots from (`x`, `y`), which must
    /// lie inside one tile. `all` is the whole picture.
    pub fn updateGround(self: *Renderer, x: i32, y: i32, w: i32, h: i32, all: [*]const u8) void {
        if (self.ground_size == 0) return;
        const tx = @divTrunc(x, ground_tile);
        const ty = @divTrunc(y, ground_tile);
        self.ground_lit[@intCast(ty * ground_tiles_side + tx)] = true;
        gl.BindTexture(c.GL_TEXTURE_2D, self.ground_tiles[@intCast(ty * ground_tiles_side + tx)]);
        gl.PixelStorei(c.GL_UNPACK_ALIGNMENT, 1);
        gl.PixelStorei(c.GL_UNPACK_ROW_LENGTH, self.ground_size);
        const at: usize = @intCast((y * self.ground_size + x) * 3);
        gl.TexSubImage2D(c.GL_TEXTURE_2D, 0, x - tx * ground_tile, y - ty * ground_tile, w, h, c.GL_RGB, c.GL_UNSIGNED_BYTE, all + at);
        gl.PixelStorei(c.GL_UNPACK_ROW_LENGTH, 0);
    }

    fn drawGround(self: *Renderer, vp: *const m.M4) void {
        if (self.ground_size == 0) return;
        gl.UseProgram(self.ground_prog);
        gl.UniformMatrix4fv(self.ground_u_vp, 1, c.GL_FALSE, vp);
        gl.ActiveTexture(c.GL_TEXTURE0);
        gl.Uniform1i(self.ground_u_tex, 0);
        gl.Uniform1f(self.ground_u_gain, self.ground_gain);
        gl.Uniform1f(self.ground_u_fade, self.fade);
        gl.Uniform1f(self.ground_u_stand, self.stand);
        gl.Enable(c.GL_DEPTH_TEST);
        gl.DepthFunc(c.GL_LEQUAL);
        gl.DepthMask(c.GL_FALSE);
        gl.Enable(c.GL_BLEND);
        gl.BlendFunc(c.GL_ONE, c.GL_ONE);
        gl.BindVertexArray(self.ground_vao);
        const step_x = (self.ground_to[0] - self.ground_from[0]) / @as(f32, ground_tiles_side);
        const step_z = (self.ground_to[1] - self.ground_from[1]) / @as(f32, ground_tiles_side);
        for (0..ground_tiles_side * ground_tiles_side) |i| {
            const tx: f32 = @floatFromInt(i % ground_tiles_side);
            const tz: f32 = @floatFromInt(i / ground_tiles_side);
            const x0 = self.ground_from[0] + tx * step_x;
            const z0 = self.ground_from[1] + tz * step_z;
            // the tile the eye is over, which fills the lower half of the screen
            const over_x = maths.clamp((self.ground_eye[0] - self.ground_from[0]) / step_x, 0.0, @as(f32, ground_tiles_side - 1));
            const over_z = maths.clamp((self.ground_eye[1] - self.ground_from[1]) / step_z, 0.0, @as(f32, ground_tiles_side - 1));
            const over = @as(usize, @intFromFloat(over_z)) * ground_tiles_side + @as(usize, @intFromFloat(over_x));
            const warming = self.ground_frames < 4 and i == over;
            if (!self.ground_lit[i] and !warming) continue;
            // leave out a tile that is far off, or wholly behind the eye
            const cx = x0 + step_x * 0.5 - self.ground_eye[0];
            const cz = z0 + step_z * 0.5 - self.ground_eye[1];
            const reach = maths.max(@abs(step_x), @abs(step_z)) * 0.75;
            if (!warming) {
                if (cx * cx + cz * cz > (420.0 + reach) * (420.0 + reach)) continue;
                if (cx * self.ground_look[0] + cz * self.ground_look[1] < -reach) continue;
            }
            gl.BindTexture(c.GL_TEXTURE_2D, self.ground_tiles[i]);
            // the detail its distance asks for: squares no smaller on the screen than near by
            const near_x = maths.max(@abs(cx) - @abs(step_x) * 0.5, 0.0);
            const near_z = maths.max(@abs(cz) - @abs(step_z) * 0.5, 0.0);
            const far = @sqrt(near_x * near_x + near_z * near_z);
            const level: usize = if (far < 150.0) 0 else if (far < 300.0) 1 else if (far < 600.0) 2 else 3;
            const pick = self.ground_detail[i][level];
            gl.DrawElements(c.GL_TRIANGLES, @intCast(pick[1]), c.GL_UNSIGNED_SHORT, @ptrFromInt(@as(usize, pick[0]) * 2));
        }
        self.ground_frames +|= 1;
        gl.BindVertexArray(0);
        gl.Disable(c.GL_BLEND);
        gl.DepthMask(c.GL_TRUE);
        gl.Disable(c.GL_DEPTH_TEST);
    }

    /// Lines that change every frame (rings, Hum, creatures). They all go through the phosphor.
    pub fn setDynamic(self: *Renderer, insts: []const Inst) void {
        self.dyn_count = @intCast(insts.len);
        if (insts.len == 0) return;
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.dyn_vbo);
        gl.BufferData(c.GL_ARRAY_BUFFER, @intCast(insts.len * @sizeOf(Inst)), insts.ptr, c.GL_STREAM_DRAW);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, 0);
    }

    /// Mark a range of dynamic lines to be drawn on top of all world geometry (e.g. circle of fifths).
    pub fn setTop(self: *Renderer, first: u32, count: u32) void {
        self.top_first = first;
        self.top_count = count;
    }

    /// Lay the ground's light on the ground's curve (`height` at a place): each of its tiles is
    /// ground_cells by ground_cells squares, made once, after setGround.
    pub fn setGroundShape(self: *Renderer, height: *const fn (f32, f32) f32, flat: bool) void {
        // flat ground needs one square a tile
        const side: u32 = if (flat) 1 else ground_cells;
        self.ground_side = side;
        const step_x = (self.ground_to[0] - self.ground_from[0]) / @as(f32, ground_tiles_side);
        const step_z = (self.ground_to[1] - self.ground_from[1]) / @as(f32, ground_tiles_side);
        // each tile's corners, shared by the squares that meet there, so each is worked out once
        const row = side + 1;
        var n: usize = 0;
        var k: usize = 0;
        for (0..ground_tiles_side * ground_tiles_side) |i| {
            const x0 = self.ground_from[0] + @as(f32, @floatFromInt(i % ground_tiles_side)) * step_x;
            const z0 = self.ground_from[1] + @as(f32, @floatFromInt(i / ground_tiles_side)) * step_z;
            const first: u16 = @intCast(n);
            for (0..row * row) |corner| {
                const u = @as(f32, @floatFromInt(corner % row)) / @as(f32, @floatFromInt(side));
                const v = @as(f32, @floatFromInt(corner / row)) / @as(f32, @floatFromInt(side));
                const px = x0 + step_x * u;
                const pz = z0 + step_z * v;
                ground_verts[n] = .{ px, 0.02 + height(px, pz), pz, u, v };
                n += 1;
            }
            // the same corners, every one, every second, every fourth, every eighth: the tile at
            // four details, for near and far
            for (0..ground_details) |level| {
                const skip: u16 = @as(u16, 1) << @intCast(level);
                const cells: u16 = @intCast(maths.max(side / skip, 1));
                const by: u16 = @intCast(side / cells);
                self.ground_detail[i][level] = .{ @intCast(k), @as(u32, cells) * cells * 6 };
                for (0..@as(usize, cells) * cells) |cell| {
                    const cx: u16 = @intCast(cell % cells);
                    const cz: u16 = @intCast(cell / cells);
                    const a: u16 = first + cz * by * @as(u16, @intCast(row)) + cx * by;
                    const b: u16 = a + by;
                    const c_: u16 = a + by * @as(u16, @intCast(row));
                    const d: u16 = c_ + by;
                    for ([6]u16{ a, b, c_, b, d, c_ }) |at| {
                        ground_index[k] = at;
                        k += 1;
                    }
                }
            }
        }
        gl.BindVertexArray(self.ground_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, self.ground_vbo);
        gl.BufferData(c.GL_ARRAY_BUFFER, @intCast(n * 20), &ground_verts, c.GL_STATIC_DRAW);
        gl.BindBuffer(c.GL_ELEMENT_ARRAY_BUFFER, self.ground_ibo);
        gl.BufferData(c.GL_ELEMENT_ARRAY_BUFFER, @intCast(k * 2), &ground_index, c.GL_STATIC_DRAW);
        gl.BindVertexArray(0);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, 0);
    }

    /// Tell the vertex shaders where Hum and the eye are so thin blades bend out of Hum's path
    /// and out of the line of sight (steps 0.6 & 0.7). `on` is 0 on the flat page.
    pub fn setParting(self: *Renderer, eye: [3]f32, hum: [3]f32, on: f32) void {
        const d = [3]f32{ hum[0] - eye[0], hum[1] - eye[1], hum[2] - eye[2] };
        const len = @sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]);
        self.part_hum = .{ hum[0], hum[1], hum[2], on };
        self.part_eye = eye;
        self.part_sight = if (len > 0.001) .{ d[0] / len, d[1] / len, d[2] / len, len } else .{ 0.0, 0.0, 1.0, 0.0 };
    }

    fn sendParting(self: *const Renderer, u_hum: c.GLint, u_eye: c.GLint, u_sight: c.GLint) void {
        gl.Uniform4f(u_hum, self.part_hum[0], self.part_hum[1], self.part_hum[2], self.part_hum[3]);
        gl.Uniform3f(u_eye, self.part_eye[0], self.part_eye[1], self.part_eye[2]);
        gl.Uniform4f(u_sight, self.part_sight[0], self.part_sight[1], self.part_sight[2], self.part_sight[3]);
    }

    fn drawOcc(self: *Renderer, vp: *const m.M4) void {
        if (self.occ_verts == 0 and self.moving_occ_verts == 0) return;
        gl.UseProgram(self.occ_prog);
        gl.UniformMatrix4fv(self.occ_u_vp, 1, c.GL_FALSE, vp);
        gl.Uniform1f(self.occ_u_stand, self.stand);
        self.sendReact(self.occ_u_awake, self.occ_u_react);
        self.sendParting(self.occ_u_hum, self.occ_u_eye, self.occ_u_sight);
        gl.Enable(c.GL_DEPTH_TEST);
        gl.DepthFunc(c.GL_LEQUAL);
        gl.DepthMask(c.GL_TRUE);
        gl.ColorMask(c.GL_FALSE, c.GL_FALSE, c.GL_FALSE, c.GL_FALSE);
        gl.Enable(c.GL_POLYGON_OFFSET_FILL);
        gl.PolygonOffset(1.0, 1.0);
        if (self.occ_verts > 0) {
            gl.BindVertexArray(self.occ_vao);
            gl.DrawArrays(c.GL_TRIANGLES, 0, @intCast(self.occ_verts));
        }
        if (self.moving_occ_verts > 0) {
            gl.BindVertexArray(self.moving_occ_vao);
            gl.DrawArrays(c.GL_TRIANGLES, 0, @intCast(self.moving_occ_verts));
        }
        gl.BindVertexArray(0);
        gl.Disable(c.GL_POLYGON_OFFSET_FILL);
        gl.ColorMask(c.GL_TRUE, c.GL_TRUE, c.GL_TRUE, c.GL_TRUE);
    }

    fn drawLines(self: *Renderer, vp: *const m.M4, vbo: c.GLuint, first: u32, count: u32) void {
        if (count == 0) return;
        gl.UseProgram(self.line_prog);
        gl.UniformMatrix4fv(self.line_u_vp, 1, c.GL_FALSE, vp);
        gl.Uniform2f(self.line_u_half, @as(f32, @floatFromInt(self.fb_w)) * 0.5, @as(f32, @floatFromInt(self.fb_h)) * 0.5);
        gl.ActiveTexture(c.GL_TEXTURE0);
        gl.BindTexture(c.GL_TEXTURE_2D, self.loud_tex);
        gl.Uniform1i(self.line_u_loud, 0);
        gl.Uniform1f(self.line_u_fade, self.fade);
        gl.Uniform2f(self.line_u_far, self.far_floor, self.heft);
        gl.Uniform1f(self.line_u_stand, self.stand);
        gl.Uniform1f(self.line_u_emit, self.emit);
        self.sendReact(self.line_u_awake, self.line_u_react);
        self.sendParting(self.line_u_hum, self.line_u_eye, self.line_u_sight);
        gl.Enable(c.GL_DEPTH_TEST);
        gl.DepthFunc(c.GL_LEQUAL);
        gl.DepthMask(c.GL_FALSE);
        gl.Enable(c.GL_BLEND);
        gl.BlendFunc(c.GL_ONE, c.GL_ONE);
        gl.BindVertexArray(self.line_vao);
        // The instance buffer is read from `first` on: move the attribute pointers there.
        gl.BindBuffer(c.GL_ARRAY_BUFFER, vbo);
        const stride: c.GLsizei = @sizeOf(Inst);
        const base: usize = @as(usize, first) * @sizeOf(Inst);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "a")));
        gl.VertexAttribPointer(1, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "b")));
        gl.VertexAttribPointer(2, 2, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "half_width")));
        gl.VertexAttribPointer(3, 4, c.GL_UNSIGNED_BYTE, c.GL_TRUE, stride, @ptrFromInt(base + @offsetOf(Inst, "col")));
        gl.VertexAttribPointer(4, 2, c.GL_UNSIGNED_SHORT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "up")));
        gl.VertexAttribPointer(5, 2, c.GL_UNSIGNED_BYTE, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "cell")));
        gl.DrawArraysInstanced(c.GL_TRIANGLE_STRIP, 0, 4, @intCast(count));
        gl.BindVertexArray(0);
        gl.Disable(c.GL_BLEND);
        gl.DepthMask(c.GL_TRUE);
        gl.Disable(c.GL_DEPTH_TEST);
    }

    fn drawTopLines(self: *Renderer, vp: *const m.M4, vbo: c.GLuint, first: u32, count: u32) void {
        if (count == 0) return;
        gl.UseProgram(self.line_prog);
        gl.UniformMatrix4fv(self.line_u_vp, 1, c.GL_FALSE, vp);
        gl.Uniform2f(self.line_u_half, @as(f32, @floatFromInt(self.fb_w)) * 0.5, @as(f32, @floatFromInt(self.fb_h)) * 0.5);
        gl.ActiveTexture(c.GL_TEXTURE0);
        gl.BindTexture(c.GL_TEXTURE_2D, self.loud_tex);
        gl.Uniform1i(self.line_u_loud, 0);
        gl.Uniform1f(self.line_u_fade, self.fade);
        gl.Uniform2f(self.line_u_far, self.far_floor, self.heft);
        gl.Uniform1f(self.line_u_stand, self.stand);
        gl.Uniform1f(self.line_u_emit, self.emit);
        self.sendReact(self.line_u_awake, self.line_u_react);
        self.sendParting(self.line_u_hum, self.line_u_eye, self.line_u_sight);
        gl.Disable(c.GL_DEPTH_TEST);
        gl.DepthMask(c.GL_FALSE);
        gl.Enable(c.GL_BLEND);
        gl.BlendFunc(c.GL_ONE, c.GL_ONE);
        gl.BindVertexArray(self.line_vao);
        gl.BindBuffer(c.GL_ARRAY_BUFFER, vbo);
        const stride: c.GLsizei = @sizeOf(Inst);
        const base: usize = @as(usize, first) * @sizeOf(Inst);
        gl.VertexAttribPointer(0, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "a")));
        gl.VertexAttribPointer(1, 3, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "b")));
        gl.VertexAttribPointer(2, 2, c.GL_FLOAT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "half_width")));
        gl.VertexAttribPointer(3, 4, c.GL_UNSIGNED_BYTE, c.GL_TRUE, stride, @ptrFromInt(base + @offsetOf(Inst, "col")));
        gl.VertexAttribPointer(4, 2, c.GL_UNSIGNED_SHORT, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "up")));
        gl.VertexAttribPointer(5, 2, c.GL_UNSIGNED_BYTE, c.GL_FALSE, stride, @ptrFromInt(base + @offsetOf(Inst, "cell")));
        gl.DrawArraysInstanced(c.GL_TRIANGLE_STRIP, 0, 4, @intCast(count));
        gl.BindVertexArray(0);
        gl.Disable(c.GL_BLEND);
        gl.DepthMask(c.GL_TRUE);
    }

    fn drawSky(self: *Renderer) void {
        if (self.sky[0] + self.sky[1] + self.sky[2] <= 0.0) return;
        gl.UseProgram(self.sky_prog);
        gl.Uniform3f(self.sky_u_sky, self.sky[0], self.sky[1], self.sky[2]);
        gl.Uniform2f(self.sky_u_dawn, self.dawn[0], self.dawn[1]);
        gl.Enable(c.GL_DEPTH_TEST);
        gl.DepthFunc(c.GL_LEQUAL);
        gl.DepthMask(c.GL_FALSE);
        gl.Enable(c.GL_BLEND);
        gl.BlendFunc(c.GL_ONE, c.GL_ONE);
        gl.BindVertexArray(self.empty_vao);
        gl.DrawArrays(c.GL_TRIANGLES, 0, 3);
        gl.BindVertexArray(0);
        gl.Disable(c.GL_BLEND);
        gl.DepthMask(c.GL_TRUE);
        gl.Disable(c.GL_DEPTH_TEST);
    }

    fn fullScreen(self: *Renderer, fbo: c.GLuint, w: i32, h: i32) void {
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, fbo);
        gl.Viewport(0, 0, w, h);
        gl.BindVertexArray(self.empty_vao);
        gl.DrawArrays(c.GL_TRIANGLES, 0, 3);
        gl.BindVertexArray(0);
    }

    /// Draw one frame of the land through `vp`, with each body as loud as `loud` says.
    pub fn frame(self: *Renderer, vp: *const m.M4, loud: *const [max_bodies]Shine) void {
        gl.BindTexture(c.GL_TEXTURE_2D, self.loud_tex);
        gl.PixelStorei(c.GL_UNPACK_ALIGNMENT, 1);
        gl.TexSubImage2D(c.GL_TEXTURE_2D, 0, 0, 0, body_cols, body_rows, c.GL_RGBA, c.GL_UNSIGNED_BYTE, loud);

        const prev = self.ping;
        const next = 1 - prev;

        // 1. light from things that sound, behind the black shapes
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, self.cur_fbo);
        gl.Viewport(0, 0, self.fb_w, self.fb_h);
        gl.ClearColor(0.0, 0.0, 0.0, 1.0);
        gl.ClearDepthf(1.0);
        gl.DepthMask(c.GL_TRUE);
        gl.Clear(c.GL_COLOR_BUFFER_BIT | c.GL_DEPTH_BUFFER_BIT);
        self.drawOcc(vp);
        self.drawSky();
        self.drawLines(vp, self.line_vbo, 0, self.sounding);
        const base_dyn = if (self.top_count > 0 and self.top_first <= self.dyn_count) self.top_first else self.dyn_count;
        self.drawLines(vp, self.dyn_vbo, 0, base_dyn);
        if (self.top_count > 0) self.drawTopLines(vp, self.dyn_vbo, self.top_first, self.top_count);

        // 2. the trail, half size
        gl.Disable(c.GL_DEPTH_TEST);
        gl.UseProgram(self.decay_prog);
        gl.ActiveTexture(c.GL_TEXTURE0);
        gl.BindTexture(c.GL_TEXTURE_2D, self.tex[prev]);
        gl.Uniform1i(self.decay_u_src, 0);
        gl.ActiveTexture(c.GL_TEXTURE1);
        gl.BindTexture(c.GL_TEXTURE_2D, self.cur_tex);
        gl.Uniform1i(self.decay_u_cur, 1);
        gl.Uniform1f(self.decay_u_keep, maths.clamp(self.keep, 0.0, 0.995));
        gl.Uniform1f(self.decay_u_floor, if (self.half_float) 0.0008 else 1.5 / 255.0);
        gl.Uniform2f(self.decay_u_texel, 1.0 / @as(f32, @floatFromInt(self.half_w)), 1.0 / @as(f32, @floatFromInt(self.half_h)));
        gl.Uniform1f(self.decay_u_spread, maths.clamp(self.bloom, 0.0, 1.0));
        if (!self.without_trail) self.fullScreen(self.fbo[next], self.half_w, self.half_h);

        // 3. the screen: the two together, the black shapes again, then what is only lit
        self.seed += 17.0;
        if (self.seed > 1024.0) self.seed -= 1024.0;
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, 0);
        gl.DepthMask(c.GL_TRUE);
        gl.ClearDepthf(1.0);
        gl.Clear(c.GL_DEPTH_BUFFER_BIT);
        gl.UseProgram(self.comp_prog);
        gl.ActiveTexture(c.GL_TEXTURE0);
        gl.BindTexture(c.GL_TEXTURE_2D, self.cur_tex);
        gl.Uniform1i(self.comp_u_cur, 0);
        gl.ActiveTexture(c.GL_TEXTURE1);
        gl.BindTexture(c.GL_TEXTURE_2D, self.tex[next]);
        gl.Uniform1i(self.comp_u_phosphor, 1);
        gl.Uniform3f(self.comp_u_base, self.base[0], self.base[1], self.base[2]);
        gl.Uniform1f(self.comp_u_seed, self.seed);

        self.fullScreen(0, self.fb_w, self.fb_h);
        gl.ActiveTexture(c.GL_TEXTURE0);
        self.drawOcc(vp);
        if (!self.without_ground) self.drawGround(vp);
        self.drawLines(vp, self.line_vbo, self.sounding, self.lit);
        if (self.top_count > 0) self.drawTopLines(vp, self.dyn_vbo, self.top_first, self.top_count);

        self.ping = next;
    }

    /// Read the finished frame (bottom row first, RGBA) into `out`.
    pub fn readFrame(self: *Renderer, out: []u8) void {
        gl.BindFramebuffer(c.GL_FRAMEBUFFER, 0);
        gl.ReadPixels(0, 0, self.fb_w, self.fb_h, c.GL_RGBA, c.GL_UNSIGNED_BYTE, out.ptr);
    }
};
