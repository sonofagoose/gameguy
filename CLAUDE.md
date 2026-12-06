# gameguy

An original musical game for two R36S-clone handhelds. What the game is: `design/the-game.md`, then
its parts two, three and four: `design/the-depths.md`, `design/the-wormhole.md` and
`design/the-pulse.md`. The order it gets built in: `ROADMAP.md`. How its engine is shaped:
`docs/engine.md`. What the build does today: `PROGRESS.md`. The consoles themselves, and their plan:
`../r36s-cradle/`.

A session starts already holding the game: `.claude/settings.json` runs `.claude/ground.sh` when a
session starts and again after a conversation is compacted, and that prints `design/in-one-page.md`
and where the road stands. That page is a digest. When the direction changes, change it too.

## The direction

On 2026-11-26 Morgan said of the first three documents: "this is absolutely 100% the direction". On
2026-12-05 he said: "whatever is best for the game and player, holistically... and I mean that, I
grant you creative and architectural decision making - be ambitious." Part four was written under
that grant.

- Read the four in order. A later part corrects an earlier one, and each correction is marked where
  it stands.
- **The creative and architectural calls are Claude's to make,** by that grant. Make them, say why,
  mark them as Claude's where they land, and keep them his to change. Do not hand him a list of
  questions in place of a decision.
- **Morgan decides what the game is.** His word in a session outranks every file, including one
  Claude wrote under the grant.
- **His own layer is never decided for him:** the name of the game; who the vine is, who sat on the
  pool's edge and in the chair; who first sings the third with Hum; the odd and even passage; every
  word Drip says. JJ's idea, a secret in each place, is JJ's.
- **The opening is his, and it was nearly lost.** He told it to another model on 2026-11-27 and no
  file here held it until 2026-12-05. His words are in `material/the-opening.md`, and the direction
  follows them beat by beat in `the-pulse.md`, "The opening, as Morgan told it". Never retell it
  from memory or shorter than he did: read the file.
- **Building a thing does not make it tested.** Each part has a table, "What is sure, and what is
  still a bet". A thing counts as tested when his hands or ears have said so, and his words are
  quoted where they land.
- `the-game.md`, "What the older notes had, and where each stands", gives the status of every piece
  of the older design: kept, changed, dropped, or open.

## Which source wins

1. Morgan, in the session.
2. The four parts of the direction.
3. Measured facts: `docs/hardware-target.md`, the room's logs and takes in `game/results/`, the
   toys' measurements, and what `../r36s-cradle/library/hardware-facts.md` records.
4. Morgan's own words, as material: `material/`, his answers inline in `SCRATCH.md`, the poem
   (Appendix A of `r36s-game-brainstorm.md`), his answers in the room.
5. History: `SPEC.md`, `spec/`, `DECISIONS.md`, the rest of `design/`, `r36s-game-brainstorm.md`.
   Each says at its top what of it the direction keeps. Where history disagrees with the direction,
   the direction wins. Never cite history as a decision.

## The build is not the design

- The build goes forward along `ROADMAP.md` (nine legs, 0 to 8) without waiting for a verdict on
  each step. Morgan, 2026-11-26: "we just gotta build the damn thing eh?" Each step still goes in
  alone, is measured, and reaches a handheld playable, and what his hands and ears say can change
  anything after it.
- **The whole world small before any of it large** (the road's rule 11, Morgan's). It exists so the
  whole vision is held at once. The systems are never built small; ground and count start small.
- `ROADMAP.md` gives the order and never says what the game is. Where it and the direction
  disagree, the direction wins and the roadmap is corrected.
- `docs/engine.md` is the engine's shape. Measured facts outrank it.
- **Before saying what the game does, run it and read the path in the code.** `PROGRESS.md` is not
  evidence that a thing can be reached by playing. From 2026-11-27 to 2026-12-04 other models built
  and wrote here; `PROGRESS.md`, "The audit of 2026-12-05", says what of that held. Their entries'
  own claims of checking are theirs.

## The hardware, measured (`docs/hardware-target.md`)

- RK3326: four Cortex-A35 cores, 918 MiB of memory, 640×480, one mono speaker.
- The screen starts at 58.5 Hz and the game switches it to a mode near 60, because the world steps
  60 times a second. On the black's system of 2026-12-04 that mode is 59.73 Hz. A run's log says
  what the screen really did ("the screen: a frame shown every ... ms"): read it before trusting
  any feel. On 2026-12-05 the evening's opening showed a frame every 18.26 ms there, which is over
  budget (`PROGRESS.md`, "Now").
- Three cores for the game; the fourth takes the storage interrupts.
- One core renders about 2,100 overtones in half a 2.67 ms sound buffer.
- Each render pass costs a fixed amount: three passes at most.
- Two units: the black (134, Morgan's) and the purple (164, JJ's). Both are development units until
  the consoles are settled (Morgan, 2026-12-05). The black is on the cable day to day. Under long
  load the purple's cores average about 1,010 MHz against the black's 1,190, so a step with less
  than 15% to spare on the black is measured on the purple too.
- Never switch a port's 5 V on with a computer on that port.

## Commands

```
game/build.sh                 # everything: tests, laptop runs, handheld build, pack
game/build.sh test            # the unit tests only
game/build.sh dev             # the laptop build only
game/build.sh laptop          # tests and every laptop run (the scripted evening, ears, take, save)
game/build.sh push            # the handheld build, pushed to the unit on the cable (UNIT=134)
../r36s-cradle/tools/cradle-host list
../r36s-cradle/tools/cradle-host ssh 134 'COMMAND'
../r36s-cradle/tools/cradle-host run 134 /opt/cradle/apps/Gameguy.sh --bot --frames 900
../r36s-cradle/tools/cradle-host pull 134 /roms/ports/gameguy/results/ game/results/
SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy game/build/gameguy-x86_64 --headless --dump DIR
SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy game/build/gameguy-x86_64 --headless --pause-dump DIR
game/build/ears FILE.wav      # roughness of a sound (48 kHz input)
python3 spec/tools/wrapmd.py FILE FILE    # wrap a document to 100 columns
```

- The same-take check on a handheld: `cd /roms/ports/gameguy && ./same-take-aarch64 10`. It writes
  to the error stream. Compare it with `game/build/same-take-x86_64.txt`, and keep a matching run as
  `game/results/same-take-aarch64.txt`.
- A run on a handheld leaves its log in `/roms/ports/gameguy/results/`, newest last.
- Zig is at `.tools/zig/zig`. `.tools/` is never committed: it holds the handhelds' key and images.
- `spec/tools/promises.py` and `spec/tools/check_numbers.py` belong to the retired specification.
  The build still runs `promises.py --zig` to write the list the game's witness code reads. Don't
  extend either.

## Rules that are easy to break

- **Maximal, not minimal.** Morgan: "I don't want anything to be held back just for the sake of
  optimization". Never present smallness as a virtue.
- **Solid things hide and stop.** Morgan, 2026-11-26: "objects in the world shouldn't be
  see-through/clippy right?" A thing is a strand of light or a solid. A solid hides what is behind
  it and is never passed through, by Hum or by the eye (`docs/engine.md`, 7 to 10).
- **One way of reacting.** Morgan, the same day: the way the world's parts react must be
  "canon/shared/modular" and "established and solid". A kind of thing is data made from the shared
  reactions. No kind gets code of its own, and a thing answers the chord under it now, never a
  timer (`docs/engine.md`, 4 to 6; `the-pulse.md`, "Calling home, at three sizes").
- **Never start the game with a window by accident.** Every run from a session on the laptop takes
  `SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy` and `--headless`. `--help` starts the game.
- **Never call a thing done, written, checked or played that isn't.** Say what was run and what was
  only read.
- **Nothing rests on rumble, a microphone, or two unlinked speakers.** There is no motor.
- **Thumbs.** Nothing may need the right stick and a face button at once. Before calling a control
  done, name the digit that performs each of any two things done together.
- **The same on every machine.** Never fuse a multiply and an add; maths only through
  `game/src/maths.zig` (`maths.sin`, never `@sin`; `maths.max`, never `@max`: the compiler answers a
  builtin its own way on one machine and not another, and the build refuses one); a float remainder
  only by a power of two; the world never reads a clock. Run the same-take test. `game/build.sh
  laptop` also checks every number in the world after every step against
  `game/results/whole/reference.txt`.
- **It must sound good.** Consonant by default; roughness brief and going somewhere. Claude can't
  hear: measure with `game/build/ears`, and ask Morgan.
- **Every cue has a sound and a light.**
- **Music theory must be right,** with ratios or cents shown when it matters, and stated at exactly
  the size it is true. A table of theory in the code gets a test that checks every case.
- **Never estimate how long work will take, and never trim scope to save effort.**
- **Don't stop while work is still owed.** Ordinary obstacles are yours to work through.
- **Needs his word first, each time:** switching a port's 5 V on; anything that would erase a card
  or a unit's storage. A general go-ahead is not that word.

## Working

- One step at a time. Commit and push each finished step, with a plain message and no attribution
  lines. Keep `PROGRESS.md` true: its "Now" says what is in, what was measured and what is owed.
- Every few tool calls, one line on where things stand.
- Documents are in plain words, wrapped at 100 columns. A number is either measured, with its
  source, or marked as an estimate.
- A decision of Claude's goes into the direction marked as Claude's, with what would settle it in
  that part's table of bets. A correction to the direction is marked where it stands, as the four
  parts do. Morgan's words are quoted where they land.
- The repository is public (Morgan, 2026-12-05: "yes public repo is fine").
