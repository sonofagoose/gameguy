//! What the carried maths files ask of the compiler's own runtime (lib/compiler_rt.zig), and no
//! more. Written by hand for the game; the files beside it are the compiler's own
//! (game/tools/carry_maths.py).
const builtin = @import("builtin");

/// As the compiler's runtime has it. Where it is true the files do a sum whose only use is to
/// raise a flag the game never reads; the answers are the same either way.
pub const want_float_exceptions = !builtin.cpu.arch.isWasm();

/// The game has no long double.
pub const have_c_longdouble = false;

/// The carried files no longer export anything.
pub inline fn symbol(comptime func: *const anyopaque, comptime name: []const u8) void {
    _ = func;
    _ = name;
}

/// What stands in for the long-double and 128-bit helpers, which are not carried. Nothing the game
/// calls reaches these names.
pub const not_carried = struct {
    pub const rem_pio2l = @compileError("long double maths is not carried into the game");
    pub const exp = @compileError("128-bit maths is not carried into the game");
};
