//! Everything the game hands to the graphics chip, as one number for each frame.
//!
//! The picture is the chip's and its driver's, and two drivers need not agree on a pixel. What the
//! game is answerable for is what it hands over: every call it makes, in order, with every number
//! in it and every byte behind every pointer (the lines, the tables, the shaders' own text, the
//! textures). `--handed FILE` writes a mark of all of that for each frame, eight bytes a frame.
//! Two builds that hand over the same things have the same file, on the same machine.
//! (docs/engine.md, "The language"; ROADMAP.md, 0.13 and 0.17.)
//!
//! It works by standing in front of every function in `plat.gl`: each call is marked and then
//! passed on unchanged. When the switch is not given nothing is put in front of anything, and the
//! game runs exactly as it did.
//!
//! The numbers the driver gives back (the names of buffers and programs, where a uniform lives)
//! are marked as they are handed back in later calls. On one machine with one driver they are the
//! same from run to run. So the file is for comparing builds on a machine, never machines.
const std = @import("std");
const plat = @import("plat.zig");
const c = plat.c;
const gl = plat.gl;

const start: u64 = 0xcbf29ce484222325;
var file: ?*c.FILE = null;
var installed = false;
var h: u64 = start;
/// Rows of pixels are padded to this many bytes, as the game last told the chip.
var unpack: usize = 4;
/// Calls marked since the file was opened.
pub var calls: u64 = 0;
/// Pictures handed over in a form whose size the mark does not know: their bytes went unmarked.
pub var unread: u64 = 0;

fn mix(v: u64) void {
    h = (h ^ v) *% 0x100000001b3;
}

fn bytes(p: anytype, n: usize) void {
    if (@intFromPtr(p) == 0) return;
    const q: [*]const u8 = @ptrCast(p);
    mix(n);
    var i: usize = 0;
    while (i + 8 <= n) : (i += 8) mix(std.mem.readInt(u64, q[i..][0..8], .little));
    while (i < n) : (i += 1) mix(q[i]);
}

fn text(p: anytype) void {
    if (@intFromPtr(p) == 0) return;
    const s = std.mem.span(@as([*:0]const u8, @ptrCast(p)));
    bytes(s.ptr, s.len);
}

/// How many bytes a picture of this size and kind is, with its rows padded as the chip was told.
fn pictureBytes(w: usize, rows: usize, format: c_uint, kind: c_uint) ?usize {
    if (kind != c.GL_UNSIGNED_BYTE) return null;
    const each: usize = switch (format) {
        c.GL_RED => 1,
        c.GL_RGB => 3,
        c.GL_RGBA => 4,
        else => return null,
    };
    if (w == 0 or rows == 0) return 0;
    const row = (w * each + unpack - 1) / unpack * unpack;
    return row * (rows - 1) + w * each;
}

fn scalar(a: anytype) void {
    switch (@typeInfo(@TypeOf(a))) {
        .int => |info| mix(if (info.signedness == .signed) @bitCast(@as(i64, a)) else @as(u64, a)),
        .float => |info| mix(if (info.bits == 32) @as(u32, @bitCast(a)) else @as(u64, @bitCast(a))),
        .bool => mix(@intFromBool(a)),
        // a pointer is marked as there or not there; what it points at is marked by name, below
        .pointer, .optional => mix(@intFromBool(@intFromPtr(a) != 0)),
        else => @compileError("handed.zig cannot mark a " ++ @typeName(@TypeOf(a))),
    }
}

/// The calls whose pointers the chip fills in, or that hand over nothing through them.
const gives_back = [_][]const u8{
    "GenBuffers",       "GenTextures",       "GenVertexArrays", "GenFramebuffers", "GenRenderbuffers",
    "GetShaderiv",      "GetProgramiv",      "GetIntegerv",     "ReadPixels",      "GetShaderInfoLog",
    "GetProgramInfoLog",
};
/// The calls with something behind a pointer, each read in `mark` below.
const hands_over = [_][]const u8{
    "BufferData",   "BufferSubData",      "Uniform1fv",          "Uniform3fv",   "Uniform4fv",    "UniformMatrix4fv",
    "ShaderSource", "BindAttribLocation", "GetUniformLocation", "TexImage2D",   "TexSubImage2D", "VertexAttribPointer",
    "DrawElements",
};

fn among(comptime list: []const []const u8, comptime name: []const u8) bool {
    for (list) |one| {
        if (std.mem.eql(u8, one, name)) return true;
    }
    return false;
}

fn is(comptime name: []const u8, comptime other: []const u8) bool {
    return comptime std.mem.eql(u8, name, other);
}

fn mark(comptime name: []const u8, args: anytype) void {
    calls += 1;
    mix(comptime std.hash.Fnv1a_64.hash(name));
    comptime var points = false;
    inline for (args) |a| {
        scalar(a);
        switch (@typeInfo(@TypeOf(a))) {
            .pointer, .optional => points = true,
            else => {},
        }
    }
    if (comptime points and !among(&gives_back, name) and !among(&hands_over, name))
        @compileError("handed.zig does not know what gl" ++ name ++ " points at: add it to gives_back or hands_over");

    if (comptime is(name, "BufferData")) bytes(args[2], @intCast(args[1]));
    if (comptime is(name, "BufferSubData")) bytes(args[3], @intCast(args[2]));
    if (comptime is(name, "Uniform1fv")) bytes(args[2], @as(usize, @intCast(args[1])) * 4);
    if (comptime is(name, "Uniform3fv")) bytes(args[2], @as(usize, @intCast(args[1])) * 12);
    if (comptime is(name, "Uniform4fv")) bytes(args[2], @as(usize, @intCast(args[1])) * 16);
    if (comptime is(name, "UniformMatrix4fv")) bytes(args[3], @as(usize, @intCast(args[1])) * 64);
    if (comptime is(name, "BindAttribLocation")) text(args[2]);
    if (comptime is(name, "GetUniformLocation")) text(args[1]);
    if (comptime is(name, "ShaderSource")) {
        const count: usize = @intCast(args[1]);
        for (0..count) |i| {
            const one = args[2][i];
            if (@intFromPtr(args[3]) != 0 and args[3][i] >= 0) bytes(one, @intCast(args[3][i])) else text(one);
        }
    }
    if (comptime is(name, "TexImage2D")) {
        if (@intFromPtr(args[8]) != 0) {
            if (pictureBytes(@intCast(args[3]), @intCast(args[4]), args[6], args[7])) |n| bytes(args[8], n) else unread += 1;
        }
    }
    if (comptime is(name, "TexSubImage2D")) {
        if (@intFromPtr(args[8]) != 0) {
            if (pictureBytes(@intCast(args[4]), @intCast(args[5]), args[6], args[7])) |n| bytes(args[8], n) else unread += 1;
        }
    }
    // these two pointers are places in the buffer that is bound, not memory
    if (comptime is(name, "VertexAttribPointer")) mix(@intFromPtr(args[5]));
    if (comptime is(name, "DrawElements")) mix(@intFromPtr(args[3]));
    if (comptime is(name, "PixelStorei")) {
        if (args[0] == c.GL_UNPACK_ALIGNMENT and args[1] > 0) unpack = @intCast(args[1]);
    }
}

/// The function that stands in front of `gl.<name>`: it marks the call and passes it on.
fn InFront(comptime name: []const u8) type {
    const P = @TypeOf(@field(gl, name));
    const info = @typeInfo(@typeInfo(P).pointer.child).@"fn";
    const R = info.return_type.?;
    const A = info.param_types;
    return struct {
        var real: P = undefined;
        const f = switch (A.len) {
            0 => struct {
                fn f() callconv(.c) R {
                    mark(name, .{});
                    return real();
                }
            }.f,
            1 => struct {
                fn f(a: A[0].?) callconv(.c) R {
                    mark(name, .{a});
                    return real(a);
                }
            }.f,
            2 => struct {
                fn f(a: A[0].?, b: A[1].?) callconv(.c) R {
                    mark(name, .{ a, b });
                    return real(a, b);
                }
            }.f,
            3 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?) callconv(.c) R {
                    mark(name, .{ a, b, d });
                    return real(a, b, d);
                }
            }.f,
            4 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e });
                    return real(a, b, d, e);
                }
            }.f,
            5 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?, g: A[4].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e, g });
                    return real(a, b, d, e, g);
                }
            }.f,
            6 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?, g: A[4].?, i: A[5].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e, g, i });
                    return real(a, b, d, e, g, i);
                }
            }.f,
            7 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?, g: A[4].?, i: A[5].?, j: A[6].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e, g, i, j });
                    return real(a, b, d, e, g, i, j);
                }
            }.f,
            8 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?, g: A[4].?, i: A[5].?, j: A[6].?, k: A[7].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e, g, i, j, k });
                    return real(a, b, d, e, g, i, j, k);
                }
            }.f,
            9 => struct {
                fn f(a: A[0].?, b: A[1].?, d: A[2].?, e: A[3].?, g: A[4].?, i: A[5].?, j: A[6].?, k: A[7].?, l: A[8].?) callconv(.c) R {
                    mark(name, .{ a, b, d, e, g, i, j, k, l });
                    return real(a, b, d, e, g, i, j, k, l);
                }
            }.f,
            else => @compileError("handed.zig: gl" ++ name ++ " takes more numbers than it can stand in front of"),
        };
    };
}

/// Start marking, into `path`. Call it before the first thing is handed over.
pub fn open(path: [*:0]const u8) void {
    if (file != null) return;
    file = c.fopen(path, "wb") orelse return;
    if (!installed) {
        inline for (@typeInfo(gl).@"struct".decl_names) |name| {
            if (comptime @typeInfo(@TypeOf(@field(gl, name))) == .pointer) {
                InFront(name).real = @field(gl, name);
                @field(gl, name) = &InFront(name).f;
            }
        }
        installed = true;
    }
    h = start;
    calls = 0;
    unread = 0;
}

/// A frame is over: write its mark and begin the next.
pub fn frame() void {
    const f = file orelse return;
    var record: [8]u8 = undefined;
    std.mem.writeInt(u64, &record, h, .little);
    _ = c.fwrite(&record, 1, record.len, f);
    h = start;
}

pub fn close() void {
    if (file) |f| _ = c.fclose(f);
    file = null;
}
