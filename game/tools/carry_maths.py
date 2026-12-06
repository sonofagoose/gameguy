#!/usr/bin/env python3
"""Carry the compiler's own maths into the game's tree, or check that what is there is still it.

The game's sine, cosine, tangent, exponential and logarithms are the pinned Zig compiler's own
(lib/compiler_rt, ported there from musl). Its power, arc tangents and arc sine are that compiler's
too (lib/std/math, ported there from Go, from musl and from Arm's optimized routines). Until 2026-12-06 the game reached them through the
builtins (@sin and the rest), which let the compiler join a sine to a cosine, or work an answer out
for itself at build time by another routine. That made one number in the world differ between the
laptop and the handheld (game/results/whole/first-run-2026-12-06.txt). So the files are carried
into game/src/maths/from_zig and called as plain functions (game/src/maths.zig).

They are carried unchanged but for four things, all done here and nowhere else:
  - the import of the compiler's runtime becomes the small file rt.zig beside them;
  - the block that exports the C names (sinf, expf, ...) is left out, so nothing here can be taken
    for the system's maths library;
  - the imports of the long-double and 128-bit helpers, which the game never calls, point at a
    name in rt.zig that is an error only if something does call them;
  - the files' own tests, which try those wider kinds too, are left out.
    The game's test is stricter: every answer equal to the compiler's own (game/src/maths.zig, and
    game/tools/maths_check.zig over every f32 there is).
And for the four from lib/std/math, two more:
  - the power routine asks for an exponential and a logarithm by the builtins, which is the very
    thing this is here to stop: it asks the game's plain ones;
  - the two-number arc tangent asks the standard library for the one-number arc tangent: it asks
    the carried one beside it.
Those four still take from the standard library the helpers that take a number's bits apart and put
them together (frexp, scalbn, modf, isNan and the like), which are exact by what they are.

  carry_maths.py            write the files
  carry_maths.py --check    say whether the files in the tree are what this would write
"""
import pathlib, re, sys

HERE = pathlib.Path(__file__).resolve().parent
ZIG = HERE.parent.parent / '.tools' / 'zig'
SRC = ZIG / 'lib' / 'compiler_rt'
STD = ZIG / 'lib' / 'std' / 'math'
STD_FILES = ['pow', 'atan2', 'atan', 'asin']
DEST = HERE.parent / 'src' / 'maths' / 'from_zig'
FILES = ['sin', 'cos', 'tan', 'trig', 'rem_pio2', 'rem_pio2f', 'rem_pio2_large', 'exp', 'log', 'log2', 'log10']
NOT_CARRIED = ['rem_pio2l', 'exp_f128', 'log_f128']
LICENCES = {'LICENSE-zig': ZIG / 'LICENSE', 'LICENSE-musl': ZIG / 'lib' / 'libc' / 'musl' / 'COPYRIGHT'}


def once(text: str, old: str, new: str, name: str) -> str:
    assert text.count(old) == 1, (name, old)
    return text.replace(old, new)


def carried(name: str) -> str:
    from_std = name in STD_FILES
    where = 'lib/std/math' if from_std else 'lib/compiler_rt'
    text = ((STD if from_std else SRC) / f'{name}.zig').read_text(encoding='utf-8')
    text = re.sub(r'@import\("\.\./compiler_rt\.zig"\)', '@import("rt.zig")', text)
    if from_std:
        text = once(text, 'const std = @import("../std.zig");\n', 'const std = @import("std");\n', name)
    if name == 'pow':
        text = once(text, 'const std = @import("std");\n',
                    'const std = @import("std");\nconst maths = @import("../../maths.zig");\n', name)
        assert text.count('@exp(') == 2 and text.count('@log(') == 2, name
        text = text.replace('@exp(', 'maths.exp(').replace('@log(', 'maths.log(')
    if name == 'atan2':
        text = once(text, 'const std = @import("std");\n',
                    'const std = @import("std");\nconst carried_atan = @import("atan.zig");\n', name)
        assert text.count('math.atan(') == 4, name
        text = text.replace('math.atan(', 'carried_atan.atan(')
    # the block that exports the C names: from "comptime {" at the margin to the first "}" at the margin
    text, n = re.subn(r'^comptime \{\n(?:.*\n)*?\}\n', '', text, count=1, flags=re.M)
    assert n <= 1, name
    for other in NOT_CARRIED:
        text = text.replace('@import("' + other + '.zig")', '@import("rt.zig").not_carried')
    # the files' own tests: each block from "test ..." at the margin to the first "}" at the margin
    text = re.sub(r'^test [^\n]*\{\n(?:.*\n)*?\}\n', '', text, flags=re.M)
    assert not re.search(r'^test ', text, flags=re.M), (name, 'a test is left')
    text = re.sub(r'\n{3,}', '\n\n', text).rstrip('\n') + '\n'
    for found in re.findall(r'@import\("([^"]+)"\)', text):
        ok = found in ('std', 'builtin', 'rt.zig', '../../maths.zig') or found[:-4] in FILES + STD_FILES
        assert ok, (name, found)
    for builtin in ('@sin(', '@cos(', '@tan(', '@exp(', '@log(', '@log2(', '@log10('):
        assert builtin not in text, (name, builtin)
    head = (f'// Carried from the Zig compiler\'s own library ({where}/{name}.zig) by\n'
            f'// game/tools/carry_maths.py, which says what was changed. Do not edit this file: change that\n'
            f'// script, or the game\'s maths stops being what the same-take reference was made with.\n\n')
    return head + text


def main() -> int:
    check = '--check' in sys.argv
    if not SRC.is_dir():
        print(f'carry_maths: no compiler at {ZIG}; nothing to compare with')
        return 0 if check else 1
    want = {f'{name}.zig': carried(name) for name in FILES + STD_FILES}
    for out, src in LICENCES.items():
        want[out] = src.read_text(encoding='utf-8')
    if check:
        wrong = [f for f, text in want.items()
                 if not (DEST / f).is_file() or (DEST / f).read_text(encoding='utf-8') != text]
        if wrong:
            print('carry_maths: these are not what the compiler\'s library gives: ' + ', '.join(wrong))
            return 1
        print(f'carry_maths: {len(FILES + STD_FILES)} files are the compiler\'s own, as carried')
        return 0
    DEST.mkdir(parents=True, exist_ok=True)
    for f, text in want.items():
        (DEST / f).write_text(text, encoding='utf-8')
    print(f'carry_maths: wrote {len(want)} files to {DEST}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
