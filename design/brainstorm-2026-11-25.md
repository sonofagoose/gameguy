# Brainstorm, 2026-11-25: reading the notebook again

> **Status, 2026-11-26.** History. This is Claude's brainstorm note of 2026-11-25, in four parts.
> The direction that came out of it is `design/the-game.md` and its parts two and three, which
> Morgan called "absolutely 100% the direction" on 2026-11-26; where this note disagrees with them,
> they win. Its "one idea" (the note underneath), its twelve-shares tuning dial and its three states
> of trouble are dropped or parked (`the-game.md`, "What I am dropping or parking"), and its
> controls (the stick at rest as the island, Drip as lock-on on L2) are not the direction's. Part
> four, the game as it stood on 2026-11-25, is still the record of what the build did that day. Its
> sketches a to i are in `design/listen/sketches/`.
> The opening is now told in `design/the-pulse.md`, "The opening, as Morgan told it", from his own
> words in `material/the-opening.md` (2026-12-05). Where this file tells it another way, that wins.

_A brainstorm note, not canon. Written by Fable in a session with Morgan, who asked for a return to
brainstorming: read everything as raw material, say honestly what is alive and what is scaffolding,
and propose small experiments. Nothing here is decided. Every idea is a proposal unless it is marked
as Morgan's. The working words I coined are listed near the end so that none of them gets used later
as if it were settled._

_The note has three parts. Part one is the sorting Morgan first asked for. Part two was written
after his reply the same day: it is the whole game imagined, and it corrects part one in places,
which are marked. Part three, after his next reply, is about trouble: why there is any, what a fight
is like in the hands, and how theory is taught and rewarded. Part four is what the game actually is
today, looked at after he asked when I last had, and it corrects part three's account of what is
built._

# Part one: what is alive, and what is scaffolding

## What I read

- **In full:** `SPEC.md`, `PROGRESS.md`, `DECISIONS.md`, `SCRATCH.md`, the audit
  (`audit-2026-11-25.md`), Morgan's pieces (`material/`), the poem and sections 9 to 16 of the first
  brainstorm, the three shapes, `thirteenth-morning.md`, `the-wheel.md`, `the-way-home.md`,
  `experience-fixes.md`, `memory-in-rhythm.md`, `the-page-and-the-place.md`, `the-whole-game.md`,
  `drawn-in-light.md`, `after-the-first-plays.md`, `whats-next.md`, `true-actionable-vision.md`,
  `morgans-room-session.md`, `docs/two-games-as-felt.md`, the playthroughs' report, `spec/laws.md`,
  `spec/shape.md`, `spec/world.md`, `spec/people.md`, `spec/years.md`, the toys' notes and the wheel
  toy's arithmetic (`toys/wheel/src/music.zig`).
- **In part:** `look.md`, `the-card.md`, `together.md`, `spec/sky.md`.
- **Not read today:** the seven diaries themselves; `spec/size.md`, `texture.md`, `engine.md`,
  `stages.md`, `ideas.md`, `together.md`, `promises.md`; the hardware sheet; the first brainstorm's
  hardware sections; the game's code beyond its layout.
- **Checked:** the game's 105 rule tests pass on the laptop as the code stands today. Every number
  in this note was worked out again by a script; the sums are in the last section.

## My part in what hardened

- **`SPEC.md` says "decided". I wrote that**, on 2026-11-19. Morgan had asked for a specification he
  would edit. He never edited it: "Morgan reads and edits `SPEC.md`" is still the first line under
  "Next" in `PROGRESS.md`. So it is my draft of the game, and it has been read as law ever since.
- **The promise book is mine too.** Morgan asked for a guard that covers every claim, after I called
  something written that was not. I answered a real fault of mine with a machine, and the machine
  turned every sentence of a draft into a debt. Its count (none of 2,160 kept) says nothing about
  the game.
- **The counts are mine.** Morgan said be maximal and far past the deepest game he knows. I answered
  with numbers: 96 lives, 288 wants, 144 wonders, 12 great instruments, a world 7.7 km across, a
  garden 665 nights out. Counts are the weakest way to be maximal. What his words ask for is reach:
  how far one rule goes, and how much of a person it holds.
- **`CLAUDE.md` still tells every session to read `SPEC.md` first and to treat every sentence as a
  claim.** While it says that, the next session will harden things again. It is Morgan's file to
  change; I have not touched it, or `SPEC.md`, or `PROGRESS.md`.

## What is alive

Each of these has Morgan's hands, ears or words behind it.

1. **The first evening.** The dark, the call, being answered, breathing with Drip, the third note,
   "Oh. You're in.", the page standing up. His first warm words were for it ("really liked the
   little 'oh' moment"), and the room said yes to being answered, to falling into step and to the
   page standing up.
2. **What sounds, shines.** Lines of light on black ("VASTLY cooler"). He could tell what was
   loudest by how brightly it shone.
3. **The page and the place on one hinge.** He asked for the page at the top of the right stick's
   dial, and thinks it will solve puzzles later.
4. **His body in time.** The sprint's breath on the half beats, a timed strike feeling stronger,
   letting go on the one feeling like landing: three yeses. (His words "absolutely yes and I fucking
   love this!" were first quoted here for the sprint. They most likely belong to clip 22; see the
   correction in part two.) And his own sentence: "The first musical concept that the player is ever
   exposed to is rhythm."
5. **Home, and one note that means seven things.** Clip 4 and clip 26 both got a yes, and
   "absolutely does feel like seven things" most likely belongs to clip 26 (part two).
6. **Bringing a thing home instead of beating it.** "Kinder than beating them": yes.
7. **A world that answers by law.** He called just to hear what would answer, and the asters felt as
   tall as cathedrals. "Laws, not lists" was his ask.
8. **The river singing the day back.** Clip 28 got a yes. It is a listening clip: there is no river
   in the game (part four). (The words "ANCIENT AND STRONG YES" were filed beside it by mistake;
   part two.)
9. **The comma, seen and briefly heard.** Two suns got a yes. ("nasty and hardcore" was most likely
   about the wolf fifth; part two.) The held comma is "really close", and he does not yet know what
   would make it land.
10. **His own cast, from one evening after a storm:** the drip like a leaky faucet, the knot that
    wants to be undone, the pool that wants to return to the ocean, the caravan that wants to make a
    trade, Jeanne, the white cat, the fly.
11. **His sister's sentence** (`whats-next.md`): "the more you interact with stuff, the more they
    start to reflect back and absorb what you've been putting out. And then lo and behold now the
    whole world is singing its own songs all over, and you go around harmonizing everything and
    making music out of it all."

Alive and unproven: the wheel in a fight (he won one in eight minutes without knowing how), past
selves as a band (asked whether the fight's copies felt like his own band, he said no; the page toy
came closest), and lives whose tunes can't reach their endings (never built).

## What is scaffolding

- **The process:** the promise book, its board and claims, the gates, the stage proofs, the work
  orders, the keep-and-revert tables, the order of which file wins. Worth keeping out of it, as
  tools and not as law: the room (the best evidence in this repository is his answers in it), the
  same-take test, takes and saves, the ears.
- **Counts standing in for depth** (above). Every one of those lives and wonders can stay in the
  drawer as material. None of them is owed.
- **The thirteen mornings as a timetable:** sharpward only, a land a morning, Repeat or Onward, and
  freedom arriving at the end. What it found is worth keeping as things that happen, whenever a
  player makes them happen: a fifth is a lift, and a whole lap comes home a comma warm.
- **Tables where a law should be.** The seven named powers. The four doors. Breath counted in homes.
  Which land gets which historical tuning. The eleventh dusk as a timer.
- **The far places:** the sky's ladder, the forty octaves, the country with no octave, eight islets,
  gardens 41, 53, 306 and 665 fifths out, lives handing tunes down. They are a drawer of delights.
  They are not the game.
- **"You never choose a note until the ending."** Morgan has already rejected it.

## What the audit's tensions point at

I read the audit as a map of things that cannot all be true at once. Its "winner" lines measure
against an order of files that Morgan never held. Two notes on its facts:

- **Its theory item 6 comes to the wrong conclusion.** It says eleven fifths is not the wolf. Eleven
  pure fifths fold to 521.505 cents, and the Pythagorean wolf fifth is 678.495 cents. They add up to
  1200: one is the other turned upside down. So an echo eleven fifths behind you does make the wolf
  with you, as the old Volta table said. (C up to E sharp is also an augmented third, not an
  augmented fourth.) The sweet-thirds wolf, 737.637 cents, is a different animal, as the audit says.
- **Its eleven "missed mechanics" are mostly one thing.** The D that cannot please both its
  neighbours, the wolf you could place, and the three ways a major chord turns minor are all views
  of the grid that fifths and thirds make together. Shape 1 named that grid on the first day, and it
  was then put off until after the ending.

### 1. The two wheels are one wheel

The audit's sharpest contradiction is that the wheel is two things: seven moods inside a key
(`the-wheel.md`), and twelve keys with their relative minors (shape 1, and the wheel as now built).
The build shows twelve major letters over a model that has seven homes, so the letter D plays D
minor.

They are the same wheel. Put the seven homes of C's notes on the ordinary two-ring circle of fifths:

| home | its mode | its chord | where it sits | the mood's name so far |
|---|---|---|---|---|
| F | Lydian | major | outer ring, one to the left | wonder |
| C | Ionian | major | outer ring, here | sunny home |
| G | Mixolydian | major | outer ring, one to the right | drive |
| D | Dorian | minor | inner ring, under F | cool soul |
| A | Aeolian | minor | inner ring, under C | tenderness |
| E | Phrygian | minor | inner ring, under G | fierceness |
| B | Locrian | diminished | the thin edge past E minor | the darkest |

Three bright cells on the outside, the three under them, and an edge. That is how noodles lights a
key, as the first brainstorm describes it: IV, I and V on the outside, ii, vi and iii beneath them,
and the diminished chord as a thin wedge "living on the sector's edge". And it is wasatch's rule:
the notes in play are seven places on the circle, and home is which of them you stand on.

- **Proposal: light the wheel as noodles lights it.** Under the thumb that is three directions and
  two depths, which is the half push Morgan already asked for (`SCRATCH.md`). The moods he confirmed
  by ear stay as they are; only their places change. The letters become true.
- **The same picture is the map.** If the lands are the outer ring and what is underneath is the
  inner ring, then where you stand is which cells are lit. "The actual entire world is a gigantic
  circle of fifths" (Morgan, `SCRATCH.md`) becomes literal, and the stick at rest is the middle of
  the lake. A picture of it was drawn for Morgan with this note and is not in the repository; in
  letters, standing in the Garden:

```
      by day, on the shore:      F     C     G
      at night, underneath:      Dm    Am    Em    B°
                                    the island
```

- **Walking is changing key.** Cross into the next land and the lit patch slides one cell. One note
  changes (F becomes F sharp), and what was "drive" from the Garden is "sunny home" once you are
  there. A mood is then a lean toward a neighbouring place and hour: wonder is the Porch's home
  heard through the Garden's notes.
- **The patch is an instrument on the first evening.** With two cells awake you already have home
  and the amen. With three you have the three chords that carry most songs. This is where
  "performance from the first evening" could live: you never pick a bare pitch, and you always pick
  a home. Nothing can sound wrong, and everything is chosen.

It would have to be true in the hands that six cells and an edge can be played without looking. That
is experiment 2.

### 2. Underneath

Morgan's newest thread puts each major land's relative minor underneath it. The audit is right that
the old deep (the mirror) is a different thing, and it worries about 24 worlds. Three things already
in the notebook say what underneath could be.

- **A relative minor is the same notes with another home.** Morgan's style book says "the car at 2am
  and the garden at noon are the same figure, seen at different hours". The atlas already gives
  every land a noon face and a 2am face.
- **`the-wheel.md` already made that home the one that remembers:** tenderness, home on the sixth,
  the power called Remember.
- **The river already sings the day back.**

**Proposal: night is the relative minor of the day.** Underneath is the same land heard from its
other home. The river carries you down through it, and its song is your day with home moved a pure
minor third lower (5/3 against 2, 315.641 cents down). That makes travel, sleep and dream one trip,
which is what Morgan described, and it needs no second set of lands. Whether it works is only a
question for ears: does the same tune over the lower home sound like the day remembered? That is
sketch b.

Two true things come with it, for later:

- **Underneath is a real direction, and it disagrees with round.** The A a pure minor third under
  the Garden's C is 5/3. The A three lands round the shore is 27/16. They are 21.506 cents apart
  (81/80, the other comma). So the inner ring is not the outer ring's notes again: it is its own
  ring, lower by a hair.
- **There are three ways down, and each moves one voice.** In place: C major to A minor, G rises to
  A. To the right: C major to E minor, the Alfalfa's night, C falls to B. Through the mirror: C
  major to C minor, E falls to E flat, and that is the night of the land three round to the left.
  The mirror does turn C's chord over into C minor, so the Mirror Pool could be that third door. The
  audit's "four different structures" would be three doors and one drawer (the country with no
  octave).

### 3. The comma is not a date, and not a monster

The notebook has the comma arrive on the thirteenth morning, and it gives the two ways of living
with it two villains and three endings. The audit says this flattens temperament into moral
opposites, and I agree. Three proposals take its place.

**a. Heard as silence. Home stops answering.**

Law 1 says how much two notes share: all of it when they match, 98% at 2 cents, under a tenth at a
comma (`spec/laws.md`; the width of 15 cents is a number I chose, to tune). So walk the whole shore
by pure fifths, true at every step, carrying your own tuning and taking no step down at the Seam,
and you come back to the Garden 23.460 cents warm. Call, as you did on the first evening. The garden
answers at 8.7%. It stays almost dark.

That is the first verb of the game turned over, and it is Morgan's own line from The Generative
Self: "I keep missing home / by something I can't measure". No sound in it is out of tune. The comma
is heard as an absence, which may be the answer to the held comma that is "really close" and not yet
landing.

Come down half the comma and the garden answers at 54%. If someone else comes up half, the two of
you are in tune with each other, and each of you is half lit to your own. The poem's "meet in the
middle" then has numbers. That is sketch a.

This needs no calendar. It happens whenever a player closes a lap, in either direction, and a lap
one way undoes a lap the other.

**b. Felt as work. The remainder is an engine.**

Take the oldest turnaround there is: C, A minor, D minor, G, and home. Tune every chord pure, and
let each keep a note of the one before. Home comes back at 80/81, which is 21.506 cents low. Every
chord was in tune, and you sank. Four laps is 86.025 cents, nearly a half step. Play it the other
way round (C, G, D minor, A minor, C) and you rise by the same amount. On the treaty's notes the
same four chords come back exactly, and nothing moves.

So a circuit of pure chords is a ratchet. In a world where height is pitch, it is a pump. The poem
says "ache IS the engine", and The Generative Self says "A closed system has nowhere to go". Here
both are literal: the pure circuit does work because it does not close, and the tempered one closes
and does none.

- **Different circuits are different gears** (heights at 100 m to the octave, the notebook's number,
  to tune):

| circuit | steps | each lap moves home | as height |
|---|---|---|---|
| eight fifths down, then a pure third down | 9 | 1.954 cents down | 0.16 m |
| C, A minor, D minor, G, each keeping a note of the last | 4 | 21.506 cents down | 1.79 m |
| the whole shore by fifths | 12 | 23.460 cents up | 1.96 m |
| three pure major thirds up | 3 | 41.059 cents down | 3.42 m |
| four pure minor thirds up | 4 | 62.565 cents up | 5.21 m |

- **On the wheel, the turnaround is a small loop of the thumb:** here, under, under and left, over
  and right, here. It is a crank. Turn it one way and the thing you are holding sinks; the other way
  and it rises.
- **It keeps the ear rule.** Each chord rings pure. Only where you end up has moved.
- **The human moment** is doing the same loving thing every day, in tune at every step, and finding
  yourself somewhere else.

Sketch c is the turnaround, four laps pure and two on the treaty's notes. Experiment 4 is the crank
in the hand.

**c. The treaty is ground, not a villain.**

Pure ground rings fully, and it carries you off. Treaty ground answers everything a little less (98%
on a fifth, 43% on a third) and keeps you level, so everyone can meet on it. Both are tools. Neither
is a sin. Which one you stand on can be chosen step by step: at a border, step pure and keep the
ring, or give two cents and stay home.

### 4. The island, and the ice

The atlas has no island; the audit says so. But the poem puts the treaty in the middle: equal
temperament is "a 'center' of the space", and "One surface, upon which all agree and the blooming
people can meet in the middle".

- **Proposal: the island is the middle of the wheel.** It is where the stick rests, the same
  distance from every land, and the one place where all twelve lands' music can sound together, a
  little dulled. That would make it the place where what you keep from each land can be played as
  one piece, which is what the last freedom, composing, needs. The Seam can stay on the far shore as
  the place where the shore's two ends miss.
- **The ice is Morgan's image, and I do not know what it is to him.** Two readings, both proposals.
  As a thing to do: ice is a plate, and a plate shows still lines when it is sung to, so the frozen
  lake is the puddle bridge at the size of the world, and the way across depends on what you sing.
  (At the puddle he trusted the lines and then asked "what's this even for?" This would be what it
  is for.) As what it means: the frozen part of the lake repeats exactly, the dry part forgets, and
  the flowing part remembers and changes. A lake that is low and partly frozen then holds both of
  the notebook's dangers at once: nothing comes home, and nothing changes.

### 5. Depth as one law, not a list

The audit asks whether 96 lives and 288 endings are a checklist under another name. Partly they are.
Many of the lives are good because the help they want is something music does: a steady pulse, the
note two rhythms share, a third from someone else. Others are errands (the sock, the clapper).

**Proposal: the depth is his sister's sentence, as a law. The world keeps what you play.** Anything
that can ring keeps the rhythm of what reached it for a while, and gives it back in its own voice,
in tune with home. Move home and everything you have laid down changes chord with you. How long
things remember is the lake's level, which the notebook already says ("a low lake forgets"). The
long shape of the game is then silence becoming song: nothing remembers at first, and at the end the
whole world is singing what you gave it, and you go round harmonizing. A knot is a memory that got
tangled.

It would also make the wheel's effect heard everywhere, which is what his eight minutes with the
tangles were missing. Whether a garden full of your own bars is a band or a mess is experiment 3.

### 6. Put together

One paragraph, all of it a proposal:

You wake in the dark with one note. You call, something answers, you fall into step with it, and the
page stands up. From then on the world is an instrument that keeps what you play. It is laid out as
the wheel in your hand, so where you stand is which chords you have, night is the same land heard
from underneath, and walking is changing key one note at a time. Pure ground rings and carries you
off. The middle of the lake is where everyone can meet, a little dulled. Walk all the way round,
true at every step, and your own home stops answering you, by something you can't measure. What you
do about that, alone or with someone, is the ending. After it you can put home anywhere.

That last line is the poem's two choices as the last freedom: WHERE home is, and HOW HIGH. If the
lands are tuned as a chain of fifths from wherever home is, then moving home moves the seam.

## Ideas of mine I would kill

- **The promise book, and `SPEC.md` as law.** Keep the room and the tests.
- **The seven named powers.** The seven feelings are his, confirmed by ear. The table of powers was
  mine, and a table.
- **The four doors as a list.** Landing home is alive. The turn and the slide never earned their
  places; clip 21 got a no.
- **The eleventh dusk as a timer.** Its arithmetic was right, and it is still a clock dressed as an
  interval.
- **The timetable of thirteen mornings.**
- **Tuning by distance from home,** as a fixed list of which land gets which history. Morgan's own
  idea, that a place can be a tuning, stands. The list was mine.
- **Scale by count.**

## Experiments

Each is small, and each has one question that could kill the idea behind it.

1. **Three listening sketches, made today.** They are outside the repository, in the session's
   scratch folder, and sent to Morgan. They use the same voices as `design/listen/`. I cannot hear
   them. Measured: their roughness reads inside the range of clips he has said yes to.

| sketch | what it is | the question | what a no would kill |
|---|---|---|---|
| a, home a comma later (33 s) | the call answered; twelve pure fifths; the same call 23.460 cents warm, answered at 8.7%; then half way, a second voice, and the garden at 54% | when home stopped answering, was that the comma? | the comma as silence |
| b, the same day underneath (22 s) | a short day over its home; the same notes over the home a minor third lower (the second note gives 21.506 cents to stay pure); then home walks back up by fifths | did the second telling sound like the first one remembered? | night as the relative minor |
| c, the pump (39 s) | C, A minor, D minor, G, pure, four laps, with a bell on the first C before each lap (home ends 86.025 cents under the bell); then two laps on the treaty's notes (home ends on the bell) | could you hear home sinking while every chord still sounded right? | the remainder as an engine |

2. **The wheel, lit as noodles lights it.** In the game as built: three outer cells, the three under
   them and the edge, in place of seven in a row. Entering a cell sounds its chord. Letting go
   re-voices whatever is ringing. Question: can you play home, an amen and a full close without
   looking, and was it playing or choosing from a menu?
3. **The garden keeps your last bar.** Asters and reeds give back the rhythm of the calls and
   strikes that reached them, for a few bars, in home's chord. Moving home moves them. Question, the
   one he answered no to on 2026-11-21: did it feel like your own band? Cost on the handheld is an
   estimate until measured: a few hundred overtones at once, against about 2,100 a core.
4. **The crank.** One float on the Mirror Pool. Turn the turnaround one way and it sinks 1.79 m a
   lap; the other way and it rises. Question: did drifting while in tune feel like something?
5. **The page at the height of the world.** Pull the dial past the garden's page until the lake is
   the wheel, with its letters, and the lit patch where you stand. The picture is a first mock.
   Question: does the world read as the wheel in one lift?
6. **A border.** Walk across the line between two lands. One bell in the air changes. In the pure
   version one more shimmers, a comma apart. Question: could you tell which note changed, and is the
   shimmer a pleasure or a tax?
7. **Your own evening, folded.** Take Morgan's evening of 2026-11-21 from its take, fold every sound
   he made onto eight bars by where it fell in the bar, and sing it back underneath. Question: is it
   yours?

I would do 1 first because it only needs ears, then 2 and 3, because each can kill a pillar with a
small change.

## Questions that are Morgan's

1. **What is underneath:** a place, an hour, or both?
2. **What is the ice?**
3. **Whose home anchors the world's tuning, and can it move?**
4. **The island:** when is it first reached, and what does it keep?
5. **The three freedoms:** would "the patch wakes cell by cell, then borrowing, then placing home"
   be the right shape for performance, exploration and composition?
6. **`CLAUDE.md`, and the word "decided" at the top of `SPEC.md`:** should they say lab notebook?

## Working words I used

None of these is a name in the game. They are handles for this note only: the patch (three cells,
the three under them, and the edge); night side; the pump; the crank; the gears; home not answering;
the world keeps what you play.

## The arithmetic

Worked out by a script on 2026-11-25. Ratios are exact; cents are rounded to three places.

| what | ratio | cents |
|---|---|---|
| a pure fifth | 3/2 | 701.955 |
| the treaty's fifth, and what it gives up | 2^(7/12) | 700, and 1.955 |
| twelve pure fifths past seven octaves (the Pythagorean comma) | 531441/524288 | 23.460 |
| four fifths past a pure third (the syntonic comma) | 81/80 | 21.506 |
| the difference between those two (the schisma) | 32805/32768 | 1.954 |
| A, three fifths round from C | 27/16 | 905.865 |
| A, a pure minor third under C | 5/3 | 884.359 |
| eleven fifths, folded | 177147/131072 | 521.505 |
| the Pythagorean wolf fifth | 262144/177147 | 678.495 |
| home after one lap of C, A minor, D minor, G | 80/81 | -21.506 |
| the D that lap uses, against the D a fifth over G | 10/9 against 9/8 | 21.506 apart |
| three pure major thirds short of an octave | 128/125 | 41.059 |
| four pure minor thirds past an octave | 648/625 | 62.565 |
| F to F sharp at a border, pure | 135/128 | 92.179 |
| law 1 at a comma, and at half a comma (width 15 cents) | | 8.7% and 54.3% |
| a comma beating at middle C | | 3.569 a second |

Heights use 100 m to the octave: 23.460 cents is 1.955 m, 21.506 is 1.792 m, 41.059 is 3.422 m,
62.565 is 5.214 m, and 1.954 is 0.163 m.

---

# Part two: the whole game, imagined

_Written later the same day. Morgan read part one and said: "you still arent holding the full
thing". He gave his newest threads again in his own words and asked: "what should this game really
be? imagine exhaustively, be ambitious." So this part is not a sorting. It is one game, imagined
whole, from everything in the notebook and from his reply. The rules of part one hold: nothing here
is decided, every idea is a proposal unless it is marked as his, and the working words are listed at
the end. Where the two parts disagree, part two is the later thought, and the changes are listed
under "What changed since part one"._

_For this part I read again, in full: his four pieces, the poem, the first brainstorm's sections 6
to 17 and 21, the three shapes, `the-wheel.md`, `thirteenth-morning.md`, `the-way-home.md`,
`the-whole-game.md`, `memory-in-rhythm.md`, `whats-next.md`, `true-actionable-vision.md`,
`after-the-first-plays.md`, `morgans-room-session.md` and its machine log, `SCRATCH.md`, the audit,
`spec/world.md`, `spec/years.md`, the page toy's notes and `design/listen/README.md`. Every number
below was worked out by a script; the sums are in the last section._

## What Morgan said

His words, from the session:

- "world-center island and it's surrounding "great lake" (perhapa at a low water level - parts of it
  frozen, perhaps?) acting as a hub like "Isle Delfino" and "Clock Tower""
- "each of the circle of fifth's major lands (ground level - can see the sky) and it's subsequent
  relative minor (underground - like the depths in Tears of the Kingdom) all the distant realms you
  travel to"
- "like how In super Mario Sunshine each realm is a place you visit multiple times and completing
  something unlocks things and connects the realm to the central hub in a meaningful way"
- "the 'river of time" that carries Hum back to central and compiles Hums day/memories into it's
  central reality is...a dream/sleep? or??"
- "I don't want to be like you get to the end and then you finally get to have the full circle if
  it's in my control over the musically and do all this fun stuff but like you've already beaten the
  game"
- "part of the expiration should be like unlocked by using different harmonics and mechanics of like
  music and theory" (I read "expiration" as exploration.)
- "how much should the wolf note and like everything and equal temperament or pure temperament play
  into the story and game and feel of things like it's so much..."

## A correction first: his clip notes were filed eighteen places off

This changes what his ears are on record as saying, so it comes before any design.

`morgans-room-session.md` has a column of his written notes beside the 41 listening clips. It says
the notes were "numbered from his own count". The table then puts each note beside the clip with the
same number. But his numbers counted every item in the room: the ear check, thirteen walks and the
checks for the hands came first, eighteen items in all, and then the clips. Seven of his notes use
the very words of the question asked eighteen clips earlier:

| his words | filed beside | eighteen earlier | the question asked there | the machine's answer there |
|---|---|---|---|---|
| "what is meant by 'ring'?" | 27, placed and true | 9, the pure land | "does it ring?" | yes |
| "ANCIENT AND STRONG YES" | 28, two tellings | 10, a chant over an open fifth | "ancient and strong, or thin?" | yes |
| "nasty and hardcore, Ganon/Ganondorf energy" | 29, two suns | 11, sweet thirds, then the wolf fifth alone | "is the wolf the right kind of awful?" | yes |
| "No, SEASICK!" | 32, water sings back | 14, the shimmer grove | "beautiful, or seasick?" | no |
| "yes, a twist" | 37, placed then timed | 19, it turns | "a twist, or a mistake?" | yes |
| "not sly and sideways" | 39, a stalk brushed | 21, the slide | "does the second feel sly and sideways?" | no |
| "warnings? something's actively wrong. what is 'howl'?" | 41, jump and glide | 23, rising doubled | "can you hear the warnings, and bear them? is the fourth a howl?" | yes |

By the same shift, and this is my inference:

| his words | filed beside | eighteen earlier |
|---|---|---|
| "absolutely yes and I fucking love this!" | 40, a sprint | 22, stand where they meet: three against five, and then the low note under both comes in on the one |
| "jail for ears" | 35, wonder | 17, two ways home, played in held synth tones |
| "abrasive... OoT Owl energy is what's needed" | 33, the bee | 15, the land with no octave, in a clarinet-like tone |
| "higher pitched fast tinkling and drone are overbearing" | 34, underfoot | 16, a rhythm sped up until it is a fifth |
| "BOTH" | 25, twelve mornings | 7, the day rises a fifth: "does it lift, or feel restless?" |

Two more could not have been placed by number. "absolutely does feel like seven things" uses the
words of clip 26's question (one held note while home walks under it), not clip 4's. And the
write-up calls the comma hold "#43", which by this shift is clip 25: twelve pure fifths in one
breath, and then the first note beside the last. That is the one he called "really close", and its
machine answer is no.

- **What is not in doubt.** The machine's yes and no for every clip, and every walk's answers. Those
  lines carry the clip's or the promise's own name.
- **What it changes.**
  - His strongest words belong to the root arriving under two rhythms, to pure fifths over a ground,
    and to one note meaning seven things. They do not belong to the sprint, the river's song or the
    two suns, which each got a plain yes.
  - "SEASICK" was the shimmer grove, the one place built to beat on purpose. `whats-next.md` damped
    the puddle's bloom "to prevent seasick disorientation (Clip 32 fix)" on the misfiled note. Clip
    32 did get a no. The reason given for it was probably not his.
  - The wolf fifth, alone for two seconds, is the sound with "Ganon/Ganondorf energy". He likes it
    as the right kind of awful.
  - The same shift probably moves the "OoT Owl" note off the bee, which `whats-next.md` also acted
    on.
- **What I have fixed.** Items 4, 5, 8 and 9 of "What is alive" in part one quoted four of these
  beside the wrong clips. They are corrected in place.
- **Only Morgan can confirm it.** It is the first of the questions at the end.

## The one idea: the note underneath

Read with the notes back where they belong, his strongest yeses are one thing.

| what he heard or did | his answer |
|---|---|
| a lower note comes in under Hum and Drip that neither is singing, and "Oh. You're in." | the room's three questions about it: yes. Of the page toy, a week earlier: "really liked the little 'oh' moment" |
| three against five stumbling, and then the low note under both comes in on the one (clip 22) | "absolutely yes and I fucking love this!" |
| one held note while home walks under it (clip 26) | "absolutely does feel like seven things" |
| five reeds wandering, and one low held note comes in (clip 30) | yes |
| a chant over an open fifth (clip 10) | "ANCIENT AND STRONG YES" |
| two voices lock and a lower third voice appears (clip 8) | yes |

Every one of these is the same event: two things that don't seem to belong together, and then the
note underneath that holds them both. His newest thread is underneath too. And his poems have it as
what one person is to another: "I will be the rock that shelters you till spring", and "a steady
breeze upon which, you may fold and twirl your wings".

**Proposal: build the whole game on that one act, at every size.** A hum is a ground. Hum is small,
has one note, and learns what its note is under.

| size | the two things | what is underneath |
|---|---|---|
| two voices | Hum, and Drip a fifth above | the C below them both (130.81 Hz), sung by neither |
| two rhythms | three against five | the one they share |
| a chord | its notes | home |
| a land and its night | the land above, and the same notes from below | the two notes they share, and the point half way between them |
| twelve lands | twelve homes | the island |
| two people | two tunings | what they carry between them |

Everything below is that table, built out.

## The game in one paragraph

You are a small thing with one note. The world is laid out as the wheel in your hand: an island in
the middle of a low, half-frozen lake, twelve lands round the shore under the sky, and under each
land the same land in the dark, with home a third lower. Everything in it can ring, and keeps what
you play. You make music from the first minute, by moving, calling, singing and striking in time,
and by choosing what is underneath. Your one note opens upward into its own overtones as you meet
others, and each new overtone is a new note to play, a new rhythm to feel and a new way to go
somewhere. Each day you go out to a land. Each night its river carries you under the ground to the
island, and what you played is set into the island's song. Bringing a land's river back joins it to
the island: its chord comes under your thumb wherever you are, its people come to the middle, the
lake rises, and more of the world remembers. When the song can go all the way round, it comes home a
comma high, as it must. What the world does with that remainder, where it is warm, where it is
frozen, and who carries the difference, has been yours to arrange the whole time.

## Seven moments, as played

Each has the moment first, then what the hands do, then what is true underneath it.

### 1. The Garden's first day

- **The moment.** Morning, and nothing is asked of you yet. You strike an aster's stalk, twice and
  then once, and it keeps that in its bells, a bar long, over and over. You call at the reeds in the
  gap and they keep the call. You run, and land on a leaf on the one. Then you hold the wheel and
  put home on the cell to the left, and everything you set going changes chord together. You have
  made something, and nobody asked for it.
- **In the hands.** A strike, a call, a jump, and R1.
- **Underneath.** While the lake is low a thing keeps what you give it for a bar or two. Home
  decides which of its notes it uses.

### 2. The first night

- **The moment.** Dusk. The hose runs, the pool is full, and where it spills over the old shore the
  water goes into the ground. Drip's tick slows. You lie down in the stream and it takes you under.
  It is black, and then your own day comes back to you off the walls: the calls, the strikes, the
  three notes with Drip, folded into eight bars, with a lower note under them than they had all day.
  It sounds like someone who was there, telling it. Roots hang in the dark and ring as you pass.
  Near the end there is a phrase you never played. Then grey light. You are lying on a mound in the
  middle of a frozen lake, and your eight bars are playing, very quietly, from a post on its shore.
  Eleven other posts are dark.
- **In the hands.** Nothing is asked. You can hum along, and what you hum is in the song tomorrow.
- **Underneath.** The same notes, with home a pure minor third lower (315.641 cents). One note of
  the tune gives 21.506 cents to stay pure with it.

### 3. Morning on the island

- **The moment.** Cold, and very quiet. A sapling stands on top of the mound. A path runs round the
  shore past twelve posts, and one of them is lit green and faces north. Far off that way, up on its
  cliff, there is a green light: the garden, where you were yesterday. Eleven more cliffs stand
  round the horizon, dark. The ice is good to run on. You run the path, strike the green post as you
  pass, and the garden's chord goes out over the lake. Something on the north cliff answers, late.
  You come round to where you began, and the path is over your head: a ledge twice your height. You
  jump down.
- **In the hands.** Running and sliding, a strike, a call. Nothing to solve.
- **Underneath.** The ledge is twelve pure fifths against seven octaves: 23.460 cents, which is
  1.955 m if height is pitch.

### 4. Underneath, awake

- **The moment.** At the foot of the garden's cliff the stream comes out of a mouth in the rock.
  Inside is the black of the first evening. You call. A ring of light runs out along roots as thick
  as roads, hanging from a ceiling you can't see. The ones that share your note ring, and far above,
  faintly, their asters answer. You have been here: last night's dream came through this room.
  Everything you learned above still works. But the lowest thing that answers is not the garden's
  note. It is the note a third below it, and with that under you, your own note is small and close.
- **In the hands.** Tap R1 to see. Hold R2 at a root, and its aster lights above, and the light
  comes down the root to you.
- **Underneath.** The garden's seven notes, with home on A. Hum's C is its minor third: the mood the
  notebook calls tenderness.

### 5. A stranger in the east

- **The moment.** Three lands sharpward, in the Bell Meadow, bells as big as houses swing in six.
  You call, as you always do, and almost nothing answers. Your note is not one of this land's seven.
  You try the fifth you learned from Drip. Nothing. Somebody is singing by the mill-race, and what
  they sing is warm in a way nothing of yours is. You fall into step with them and breathe with
  them, and above your own note a new one opens, one you could never have stacked up by yourself.
  That one is in this land's seven. You call with it, and the whole meadow rings.
- **In the hands.** The breath you learned with Drip, now with someone else. Then a button that did
  nothing yesterday.
- **Underneath.** A major has no C and no G. Of Hum's overtones it has the 5th (its E), the 9th, the
  15th, the 45th, and the 27th, which is its home. To belong far from home, you sing from higher in
  yourself.

### 6. A border in the cold

- **The moment.** Night, on the bridge between the Glass Hills and the Bell Meadow. It is bitterly
  clear. The bell at each end rings a fifth with the other that stands perfectly still, and every
  chord for three lands round is thin and bright, with nothing soft in it. The caravan is camped at
  the near end, lamps lit, smelling of somewhere else. You have something from far away that it
  wants. It leaves a pinch of what it carries on the bridge, and tells you which bridge, far round
  the lake, it took it from. The two bells begin to turn against each other, very slowly, like
  breathing. Behind you, in the Garden and its neighbours, the thirds come sweet, and things flower.
  Somewhere on the far side a bridge you have never seen has gone colder and clearer.
- **In the hands.** A trade is a choice of two places. There are no numbers.
- **Underneath.** A grain is 1.955 cents. A fifth with three on it still shares 85.8%. A grain on
  that bridge sweetens the thirds of four lands by a grain each: the Porch, the Garden, the Alfalfa
  and the Glass Hills. The total never changes.

### 7. The twelfth river

- **The moment.** The last instrument sounds and the last river runs, and that night the dream is
  longer than it has ever been. In the morning all twelve posts are lit, and there are people from
  every shore on the island. The song starts at the garden's post, as it always has, and goes round,
  land by land, each part coming in on its turn. For the first time there is no rest in it anywhere.
  It comes all the way round. And where the garden's part should begin again there are two of them,
  a hair apart, and the whole island is listening to see what you do.
- **In the hands.** Everything you have: the wheel, the voice, and someone beside you.
- **Underneath.** 23.460 cents. Where it goes is the rest of the game, and that is his.

## The world

Two pictures were drawn for this part (the world from above, and in section). They are outside the
repository, with the sketches.

### From above: the wheel is the map

- **Stick at rest is the island. A full push is a land, under the sky. A half push is the same land
  from underneath.** The half push is Morgan's (`SCRATCH.md`: "if I go halfway up well then guess
  what I'd probably be selecting the relative minor of the very top one which is C major but then if
  I push the you know right stick all the way up well then the c major cell is selected"). So is the
  sentence that makes the map: "the actual entire world is a gigantic circle of fifths".
- **Walking out from the island, you reach a land's foot before its top,** the way the thumb reaches
  the half push before the full one. So underneath is entered from the lake side: mouths in the old
  shore, under the lip of the land.
- **The lake is low, so there is dry lake bed between the island's water and every land,** and
  across it twelve river beds, like spokes. A river that runs is a land joined to the island. At the
  start none of them does.
- **Round the shore, neighbours share six of their seven notes.** One note changes at each border.
- **North is only where the first finger went down.** The Garden is C because the poem says so: "may
  as well put a finger down, call it home (C)".

### In section: one stands up, the other hangs down

- **A land stands up from its ground.** Count 4, 5, 6 up from a low note and you have its chord: C,
  E, G.
- **Underneath hangs down from the land's third.** Count 4, 5, 6 down from E and you have the chord
  below: E, C, A. The same numbers, turned over. That is what a minor chord is, and it is why
  "underground" and "relative minor" are the same thought.
- **They share two notes of three,** C and E. The land has the note toward the sky (G). Underneath
  has the floor (A). If height is pitch, at the notebook's 100 m to the octave: E is 32.2 m up, G
  58.5 m up, and the floor underneath is 26.3 m down.
- **The mirror between them has one fixed point:** the note exactly half way through the pure third,
  193.157 cents above C. The D the land uses (9/8, 203.910) and the D that underneath wants (10/9,
  182.404) sit either side of it, 21.506 cents apart, and the turn swaps them. So the audit's best
  find, the D that cannot please both its neighbours, is the surface of the water. One D belongs
  above and one below.
- **Tears of the Kingdom's Depths are its surface turned upside down** (general knowledge). Here
  that would not be a look. It is the arithmetic.
- **The tree and its reflection.** His worksheet has, directly in front of him, "a Box elder
  sappling", and a still pool that "holds the sapplings reflection". Offer: the sapling stands on
  the island. Overtones are its branches going up, and the same numbers going down are its
  reflection. Where the sapling really belongs is his.

### The lake

Three things the lake's level could be, and they are one thing.

- **Whether music comes home.** This is wasatch's rule: "the piece literally can't come home until
  the lake does". While the lake is low, the world's own songs end on almost-endings (clip 6: he
  said yes, longing and not wrong). Every life's tune stops short for that one reason, not for
  ninety-six separate ones. As the lake rises the world's songs begin to finish themselves. That is
  his sister's sentence as the long shape of the game: "lo and behold now the whole world is singing
  its own songs all over".
- **How long the world remembers.** Low, a thing keeps what you played for a bar, and a land has
  forgotten your day by morning. Full, things keep it for days.
- **How high home is.** A lap of pure chords that doesn't close moves home (part one, 3b). The
  oldest turnaround sinks 21.506 cents a lap, which is 1.79 m if height is pitch. So a world that
  sang its favourite song in tune would sink, a comma at a time. And on the treaty's notes nothing
  moves at all: water that cannot drift does not flow, and still water freezes.

**The ice is the treaty.**

- The poem: "One surface, upon which all agree and the blooming people can meet in the middle". Ice
  is a floor. Anyone can walk straight across it to the middle, and from the middle to anywhere,
  which is what the treaty gives: every key next door.
- It answers a little less (98.3% on a fifth, 43.5% on a third), and nothing grows on it.
- "Equal temperament is the quantization": freezing is what quantizing is, a liquid locking into a
  lattice.
- His worksheet has both sides of it: "to be a rock and not to roll, safe, stable, and cold",
  against "stay warm in a whirling irrational stroll".

**Low and partly frozen, read this way:** the world has stopped coming home, and the middle has gone
numb where everyone agreed and nobody listens any more. Nobody did it. "bloom, touch me, please, I'm
numb."

**A real lake stands behind it** (general knowledge, and the lake of his own wasatch): the Great
Salt Lake has no way out. The old levels of the far bigger lake it is left over from are still drawn
as lines on the mountains above it, and that older lake once rose until it spilled over a pass and
ran to the ocean. His pool "wants: TO RETURN TO THE OCEAN" and "knows something about: TIME". Offer:
the lake is the pool at the size of the world, and its old levels are terraces on every land's
cliff.

### The island

What Delfino Plaza and Clock Town do (general knowledge): you come back to them after every outing,
they are a pleasure to move through for their own sake, they change as the world is mended, and they
keep the game's one big idea in plain sight (a town getting its sun back, a clock counting down).

- **The island keeps what comes home.** Twelve posts stand round its shore, each facing its land and
  made of that land's stuff: a glass bowl, a reed, a bell-flower, a wire, a porch chime. A post
  wakes when its land's river arrives. Run the shore and you strum them, as noodles strums by
  dragging across wedges. The island is the wheel at the size of a playground.
- **The island's song.** Each morning it plays what is kept. At first that is one thin line and long
  rests. Each land that arrives fills its turn. It has to take turns round the wheel: twelve homes
  at once is a cluster, as the audit says, and part one was wrong to have them sound together.
- **The path round it does not meet itself** (an offer). Walk the posts by pure fifths and you
  arrive above where you set out, at a ledge 1.955 m high if height is pitch: twice Hum's height.
  You would see it every morning. It is "by something I can't measure", made into something you can
  stand beside. Jump down and you have faked the closure, fondly. Morgan, in `SCRATCH.md`: "as
  ridiculous as it is when I look at it to realize that it's really not a circle and that it is a
  spiral".
- **It fills with people.** Once a land is joined, its people can come to the middle. Lives from
  lands on opposite shores meet here.
- **The middle of the road.** The line of his worksheet he marked as having heat has a mound in the
  middle of the road, cats gone into their holes in it, "but one white cat center of the road,
  staring back", and something that "extends invitation". I only point at it: a mound in the middle,
  holes going under, and one who waits. Where it goes is his.
- **Under the island.** His worksheet again: "On the gap in the center of the hourglass", and "does
  the last grain of sand fall through the eye?" And his fifth favourite, Phantom Hourglass, is built
  on one place in the middle that you go down into again and again, further each time (general
  knowledge). Proposal: under the island is where all twelve underneaths meet. Each land that
  arrives lets you go one level further down. Further down is slower: a note becomes a beat, a beat
  a bar, a bar a day, until at the bottom your whole game so far is one tune. What is at the very
  bottom is his.

### The rivers, and the night

His question: is the river a dream, or sleep, "or??"

**Proposal: it is the night.**

- The lake is too low for any river to reach it over the ground. So at the old shore each river goes
  under, and runs beneath the lake bed to the island.
- Riding it is sleep. On the way you pass through the land's underneath, where the day is being laid
  down.
- The dream is your day sung back with home a third lower, mixed with what was already down there
  (sketch b).
- You wake on the island, and the day is in its song.

So travel, sleep and dream are one trip. And the first time you walk underneath awake, you know the
place: you have been through it in your sleep.

- **"Compiles."** What the river keeps is what you did on purpose and in time, folded onto bars by
  where it fell in the bar (part one's experiment 7). A day becomes eight bars. The island keeps
  bars. Nothing is lost by that: a take is its inputs, so the whole day can still be walked again.
- **Dreams join things** (`memory-in-rhythm.md`, idea 2), because under the ground neighbouring
  rivers run close. A day in the Garden can wake with a phrase from under the Porch in it.
- **What the river does not carry is the land's own state.** While the lake is low, the land forgets
  (below).
- **His line for it** is from SAFE AND SOUND: "together we can make it home safe downstreeeeam."

### Underneath

- **The same land, from below:** its roots, the undersides of its pools, its pipes and cellars.
  Dark.
- **You see by calling.** It is the first evening's dark again, as a whole country, and "what
  sounds, shines" at its plainest. (In the walk about calling he called 52 times in two minutes, and
  said yes to "Did you start calling just to hear what would answer?")
- **Every ringing thing above has a root below.** Sing to a root and the thing above answers, and
  its light comes down the root. So you mend above from below, and below from above.
- **The same seven notes, with home a third lower.** Everything learned above still works and means
  something else. Turned over, the moods swap: wonder with the darkest, sunny home with fierceness,
  drive with tenderness. Cool soul is the mirror itself, and stays. (The old table gave cool soul
  the power to ride water, by luck.)
- **Three ways down, and each moves one voice while two stay** (the audit's missed mechanic 3; part
  one, section 2):

| the way | which two notes stay | which moves, and how far | where it lands you |
|---|---|---|---|
| a well, or a root: straight down | the root and third (C, E) | G up to A, 182.404 cents | under your own land (A minor) |
| a slip under the sharp border | the third and fifth (E, G) | C down to B, 111.731 cents | under the next land sharpward (E minor) |
| still water: through the mirror | the root and fifth (C, G) | E down to E flat, 70.672 cents | under the land three round, flatward (C minor, under E flat) |

- **Every cave has three ways up as well.** From under the Garden you can come up into the Garden,
  into the Porch next door, or through still water into the Bell Meadow, three lands round. So
  underneath is where the short ways are.
- **Getting out.** The land's own notes lead up: the chord on G lifts to C, and it is morning. A
  note that is not the land's, G sharp, makes underneath a home with a pull of its own. Sketch e
  asks whether that can be heard. The human moment: the past is somewhere you could decide to live.

**Time is minor.** This is the idea with the most reach in this part.

- Things that happen every 4, 5 and 6 beats, sped up, are a minor chord (10:12:15).
- Things that happen 4, 5 and 6 times a beat, sped up, are a major chord (4:5:6).
- The numbers are the same. One counts how often. The other counts how long between.
- So a world of rounds and returns, where someone is at the bridge every third day, is a minor chord
  played very slowly. (`spec/world.md` already noticed that rounds of 3, 4 and 5 mornings make a
  minor chord. It did not notice why.)
- **Underneath a land is its clockwork:** its tides, rounds and returns. That is why memory is down
  there, and why the river that turns days into memories runs there. Sketch g.

**It is not 24 countries built by hand.**

- Underneath is worked out from the land above: its ground turned over so that heights become
  depths, the roots of its things, its water seen from below, and what the player's own days have
  laid down.
- Made by hand: the mouths, the meeting places and a few set pieces.
- The dark is cheap to draw, because only what sounds is lit. That is an estimate until it is
  measured on the purple.

### The sky, briefly

The sky over a land is the higher overtones of its note, closer together as they climb. It is where
the notes no wheel has are (overtones 7, 11 and 13). It stays in the drawer for now.

## What you do

### The first evening stays

It has his first warm words and his yeses. It also already teaches the one idea: two voices, a
figure between them, and a note underneath that neither is singing. What it lacked, in his own walk,
was any sense of what to try next. That is a fault in the teaching, not in the evening.

### The hands: performance from the first minute

- **Move.** His standard: Mario in Super Mario 64, crossed with Link in Tears of the Kingdom.
- **Call** (tap R1), and things that share your note answer.
- **Sing** (hold R2): the swell grows a band each bar, and letting go on the one is landing.
- **Strike** (left face): at once, and fuller when it is timed.
- **The wheel** (hold R1): choose what is underneath.
- **L1 and L2 step home flatward and sharpward while you sing.** That is his decision: "YES WE ARE
  GOING WITH THIS RECOMMENDATION".
- **The world keeps what you give it.** A thing you strike or call on purpose keeps that rhythm for
  a bar or two, in its own voice and in home's chord, and for longer as the lake rises. On stage he
  is a looper ("bass and guitar as the loops stack"). This is the garden as a loop station.
- **One guard, from his ears:** nothing rings by itself underfoot. Clip 34, walking through ticks
  and ringing leaves, got a no. Only what you mean is kept.
- **The D-pad stays open,** as he asked.

### One voice that opens

Hum has one note. A bugle has one note too, and it plays tunes, by its overtones.

**Proposal: Hum's voice opens upward through the overtones of its one note. Each new one is three
things at once: a note to play, a rhythm to feel, and a way to reach.**

| overtone | as a note | as a rhythm | as a reach | it comes from |
|---|---|---|---|---|
| 1 | Hum's own | the pulse | the call: what shares your note answers | waking |
| 3 | the fifth | threes | leaning: what sits a fifth above falls toward you, and you toward a fifth below; the land next door | Drip (the figure between you is three lobes by two) |
| 2 | the octave | twos and halves | the same place higher or lower: up through a floor, down through one | the hose opening (a stopped pipe jumps an octave) |
| 5 | the pure third | fives | warmth: melting, growing, mending; the ways underneath | someone else, always |
| 7 | the low seventh, 968.826 cents, 31.174 under the treaty's | sevens | wanting: any chord can be made to lean, so there is a road toward any land; the notes off the wheel | the caravan, by a trade |

- **In the order play would meet them:** 1, 3, 2, 5, 7.
- **A bugle plays its calls with four of them:** overtones 3, 4, 5 and 6 (general knowledge). Higher
  up, 8 to 16 are a whole scale, with two notes in it that no wheel has (11 at 551 cents, 13 at
  841).
- **"The third you can't reach alone"** (shape 2) is how the 5 arrives. No stack of 3s and 2s is
  ever a 5.
- **Products are combinations.** 9 is a fifth of a fifth. 15 is a fifth's third: the note that slips
  under a border. 27 is three fifths: the land due east. This is Tears of the Kingdom's "few rules,
  many combinations", with the primes for rules.
- **How the hand picks an overtone is an experiment, not a design.** One candidate: while R2 is
  held, the four face buttons are overtones 3, 4, 5 and 6. That is an ocarina's layout, which his
  hands know from his first and third favourite games.
- **This answers his worry.** The circle does not arrive after the ending. The voice opens from the
  first evening, a cell of the wheel wakes with every land joined, and with the 7 you can lean
  toward any land from wherever you stand.

### Home moves under you

- **Hum's note does not move. What is under it moves, and that changes what it is.** This is his yes
  to clip 26, and it is why I would answer the audit's contradiction 4 with one note.
- **So the wheel is the hand that composes, and the voice is the constant.** Sketch d is that, as a
  tune.
- **The patch from part one stands:** three cells outside, the three under them, and the edge.
- **Hum belongs in seven lands and is a stranger in five.** Seven lands have Hum's C among their
  seven notes: D flat, A flat, E flat, B flat, F, C and G. Five do not: D, A, E, B and F sharp.
  Shape 1 said what the game is about: "losing your own note inside someone else's key; finding it
  again". This is where that happens, by arithmetic.
  - **Sharpward, an overtone is the passport.** D is Hum's 9th overtone, E its 5th, B its 15th, A
    its 27th. And the low part of the voice falls away first: in D, Hum's own note is not one of the
    seven; in A its fifth is gone too; by B only the 5th, 15th and 45th are left. To belong far that
    way, you sing from higher in yourself.
  - **Flatward, it is the other way round.** Hum's note is their overtone: the 3rd of F, the 5th of
    A flat, the 9th of B flat, the 15th of D flat, the 27th of E flat. There Hum does nothing to
    belong. It is held. And the top of the voice falls away first: in F the 15th is gone, in B flat
    the 5th, and by D flat the one note is nearly all that is left. There it is the seventh note of
    the land, the one that leans hardest toward home.
  - **One way round the lake you are the ground. The other way you are carried.**

### Rhythm first

His sentence: "The first musical concept that the player is ever exposed to is rhythm."

- **Drip is the pulse, and sleeps and wakes** (his "absolutely perfect").
- **Finding the one under two rhythms is his strongest yes.** It should be the first thing a tangle
  asks of the player, and the last.
- **Each land has a metre.** The atlas has them: three in the Alfalfa, six danced as three against
  two in the Bell Meadow, twelve shuffled on the Highway.
- **Swing is what a frozen thing cannot do.**
- **Moving home could move the downbeat.** The seven-note scale is also a seven-stroke bell pattern
  in twelve (shape 1), so where home sits is where the one falls. This is unbuilt, and it may be too
  much.

## A day, and coming back

- **Morning on the island.** The song plays what is kept. You can see which rivers run, where the
  ice is and who has come. You set out.
- **Ways out.**
  - Over the ice where it is frozen: straight, quick and a little numb.
  - Down a dry river bed on foot, to a land's foot.
  - By boat where there is water. The wind is the land's note, and you tack by moving home (the
    atlas's sail).
  - Round the rim from land to land: one note changes at each border.
- **A land's day is a song:** dawn, noon, dusk, 2am. Key is the place and not the date (part one).
- **At dusk, the river.**

**A low lake forgets.** Until a land's river reaches the lake, the land wakes each morning as it
was: its great instrument stuck, its people where they were. What you keep is what you learned, what
your voice can now do, and what the river carried. That is the reset of his favourite game, with no
clock and no menu, and it ends one land at a time.

**Joining a land.** Every land's river is stopped at its great instrument. The atlas has twelve: a
knotted hose, a wind harp, an armonica, a belfry, a looper, an organ, a piano, a bell jar, a music
box, a cistern, a mouth organ and a guitar. Setting one right is playing it. Then the river runs,
and:

| what changes | where |
|---|---|
| its post wakes, and its part joins the island's song | the island |
| its cell is awake on the wheel wherever you are, so you can borrow its chord | your hands |
| its people can come to the middle, and they remember you | the island and the land |
| the land keeps what you do there | the land |
| the lake rises a step: some ground becomes water, some mouths drown, others can now be reached by boat | everywhere |
| the world's own songs come home a little more often | everywhere |

**Going back.** What makes a land different on each visit is the state of the world, not a list of
episodes: the hour you arrive, the lake's level, which neighbours are joined, how warm it is there
(below), who has come and gone, and what you can sing now.

**What each favourite gives this shape** (my reading of his list):

| game | what it gives |
|---|---|
| Super Mario Sunshine | a middle you come home to; lands you go back to; washing a place clean, as thawing; a town getting its sun back |
| Majora's Mask | the reset; people who keep their own time; four freed giants called to the middle |
| Phantom Hourglass | one place in the middle that you go down into again and again, further each time |
| Tears of the Kingdom | sky, ground and depths; the depths as the ground turned over; few rules that multiply |
| Ocarina of Time | two states of one map, through a hinge in the middle; an instrument on the buttons |
| The Wind Waker | a world under water; conducting |
| Outer Wilds | knowing is the key; the band gathered for one song |
| Fallout | the trade: choose, and live with it |
| Paper Mario: The Thousand-Year Door | the timed press; the page and the place |

**A question this raises.** `spec/people.md` says a player who never helps anyone can still reach
the ending. In this shape the main line is the rivers, and lives are the depth. Whether a river can
be freed without its people is his.

## What opens what

His ask: part of the exploration unlocked "by using different harmonics and mechanics of like music
and theory". Each row is a true thing, and what it could open.

| what you can do | why it is true | what it opens |
|---|---|---|
| call, and be answered | things that share a note answer each other | seeing in the dark; finding what is kin |
| find the one under two rhythms | two rhythms share a pulse, as two notes share a root | knots, anything tangled, a crowd's step |
| land on the one | a cadence | whatever leans; doors that are "not locked but unresolved" (the first brainstorm) |
| put home under a thing | a note means what its ground makes it mean | carrying, pulling, calming |
| the octave (2) | the same note, higher or lower | up through a floor and down through one; the sky's first rung |
| the fifth (3) | neighbours share six notes of seven | crossing a border: hold a note both lands have, and step |
| hold two notes and move one | the three ways down | underneath |
| the third (5), given by someone | warmth | thawing, growing; the water's surface thins where thirds are sweet |
| three voices | a third voice closes what two can't (clip 31: yes) | a border that howls |
| the seventh (7) | a chord with the seventh in it leans | a road toward any land from where you stand |
| the far side shares your restless interval | the two leaning chords on opposite sides of the wheel share it, but only on the treaty's notes | the straight way across the lake, and it has to be over ice |
| a pure lap that doesn't close | the pump | locks, lifts and the lake's own level |
| everyone gives the same small share | the treaty | the lake freezes over: a floor to meet on |
| give more at one border | warmth is gathered there | sweet thirds on the lands beside it, and colder somewhere else |
| carry the difference with someone | what singers do | the seam |

One of his ears' answers bears on this table: the far side's half-step way home (clip 21) did not
feel "sly and sideways" to him. So the straight way across is offered as a crossing, not as a
cadence.

## Tuning: how much, and how

His question: how much should the wolf, equal temperament and pure tuning play into the story, the
game and the feel?

**My answer: all the way down, as the ground and the weather, and almost never as a sour sound.**

His ears set the terms.

- "most of the game sounding out of tune is just going to be so fucking irritating" (2026-11-13).
- A grove built to beat on purpose: "No, SEASICK!" Held synth tones: "jail for ears".
- Pure fifths over a ground: "ANCIENT AND STRONG YES".
- The wolf fifth alone for two seconds: "nasty and hardcore, Ganon/Ganondorf energy". Yes.
- Keys with different colours (clip 13): yes.
- The treaty's twelve chords falling exactly home (clip 12), "do you feel the closure?": no.

### Three ways tuning is felt

1. **As how much the world answers you.** Law 1: all of it when two notes match, 98.3% at two cents,
   8.7% at a comma (the width of 15 cents is my number, to tune). A mismatch is heard as dimness and
   quiet, not as beating. This is part one's 3a.
2. **As drift that does work.** A pure lap that doesn't close moves things: part one's 3b, and above
   it is what moves water.
3. **As warm and cold.** This is the new part.

### One dial: the size of the fifth

The poem: "Two pins and a generator, music?" The two pins are where and how high. The size of the
generator is the one thing left to choose.

| the fifth | twelve of them against seven octaves | a major third from four of them | the twelfth fifth, if eleven are this size |
|---|---|---|---|
| pure, 701.955 | 23.460 over | 21.506 sharp | 678.495: narrow, and it howls |
| the treaty, 700 | closes | 13.686 sharp | 700 |
| a sixth of a comma narrow, 698.371 | 19.553 short | 7.169 sharp | 717.923 |
| a quarter of a comma narrow, 696.578 | 41.059 short | pure | 737.637: wide, and it howls |

- **The treaty is the one size at which the walk closes.** Any wider and it overshoots. Any narrower
  and it falls short. It is a freezing point.
- **On the cold side:** pure fifths and harsh thirds. Sung as fifths, octaves and drones, it is the
  sound he called ancient and strong.
- **On the warm side:** sweet thirds and full chords, and somewhere one fifth far too wide: the
  sound with Ganon's energy.
- **"Temperament" and "temperature" come from the same word,** to mix in proportion (general
  knowledge). His fourth piece begins "freezing and heated / winter sun come on" and has "she sends
  me intently / the melting of steel".
- **Each tuning is a style, and each sounds good as itself.** Cold lands sing in fifths over a
  ground. Warm lands sing chords. Frozen ground lets you go anywhere. Nothing has to sound wrong for
  the difference to be felt.

### Twelve shares of the comma

For the ring to close, the twelve borders between lands must give up 23.460 cents between them. That
sum cannot change. Where it sits can.

Call a twelfth of it a grain: 1.955 cents. His hourglass has grains of sand, and his caravan carries
spice. Then the big comma is 12 grains, the comma between fifths and thirds is 11 (to a thousandth
of a cent), and their difference is 1.

| where the grains sit | what that tuning is | what you hear |
|---|---|---|
| one on every border | the treaty | every land alike; every third 13.686 sharp (43.5%) |
| all twelve on one border | the old tuning by fifths, with its wolf | eleven borders ring; one howls; the four thirds that cross the wolf are nearly pure (1.954 flat) |
| three each on four borders | Werckmeister III | home's third 3.91 sharp; the far side's 21.51 sharp |
| two each on six borders | Vallotti | home's third 5.87 sharp; the far side's 21.51 sharp |
| 2.75 on each of eleven, and the twelfth 18.25 the other way | sweet thirds | eight thirds pure; one fifth 35.682 wide, and the four thirds that cross it 41.059 sharp: the wolf's valley |

- **A grain sweetens every third that crosses it, and dulls its own fifth by a hair:** 98.3% for one
  grain, 85.8% for three, 54.3% for six.
- **So warmth is bought with give, and it can be gathered:** sweet at home, cold far away. That is
  what "every key its own colour" means, and he said yes to it. Sketch f.
- **In the cold placing, the wolf guards the warmth.** Pile the whole remainder on one border and
  the thirds that cross that border are the sweetest in the world. In the warm placing it is the
  other way round: everywhere is sweet except the valley.
- **His caravan.** The worksheet: "A GYPSY FAMILY SPICE CARAVAN "No. 27"", "It came from: BEYOND
  EASTERN PLAINS", "It wants: TO MAKE A TRADE", "It knows something about: HARMONY".
  - 27 is three fifths stacked: the A of the land due east on the wheel.
  - The A a pure sixth over the Garden is 5/3. The two differ by 81/80, which is the 11 grains.
  - So the caravan's own number is the first place where round and underneath disagree. And a trade,
    give here and take there, is what a temperament is.
  - Offer: the caravan carries grains. I did not plan this. It fell out of his worksheet.

### Frozen into the ground, or carried between people

- **The remainder can sit in the ground.** That is a treaty: ice.
- **Or it can be carried live.** Singers who listen to each other keep every chord pure and take up
  the comma in the moving notes, a hair at a time. No fixed tuning does that. Things that cannot
  listen need the ice. (General knowledge: choirs and string quartets tune this way, and the drift
  that comes when nobody takes the comma up was written about in the sixteenth century. To be
  checked before anything is built on it.)
- **So the treaty is for strangers, and for things that can't listen.** With someone who is
  listening you don't need it. You carry the difference between you. The poem: "through all we keep
  between us, our gravity, I pull".
- **The old duet ending is this, as a skill.** And who takes the comma on a given lap is something
  two people can pass back and forth.

### Wolves, the frozen and the old endings

- **A wolf is not a kind of creature. It is a place:** the border that holds too much. Where the
  remainder is, something wants.
- **The frozen** are what stopped listening (the old Greys). They want nothing, so nothing brings
  them home until someone gives them a third.
- **The three old endings are three places in one space.** Everything even, with nobody listening.
  Everything on one border, with nobody sharing. And the difference carried between two.
- **None of them is an enemy in a small amount.** Ice is how strangers meet. In the cold placing,
  the howling border is where the warmth is. Nobody can carry everything live.
- **How much of this a player must understand:** none of the arithmetic. They hear how much the
  world answers. They feel drift. They see and feel how warm or cold a border is. They make a trade.

## The twelve lands, and what is under each

The lands and their great instruments are from the atlas (`spec/world.md`): mine, built on his
worksheet and his style book. The underneaths are new offers. Which of any of it stays is his.

| land | its key | what stops its river | under it | what is down there (an offer) |
|---|---|---|---|---|
| the Garden | C | the knotted hose | A minor | the asters' roots, the buried run of the hose, the pool from beneath |
| the Alfalfa | G | the wind harp | E minor | the field's roots and burrows; the wires that run under everything |
| the Glass Hills | D | the armonica | B minor | where glass is still sand and fire |
| the Bell Meadow | A | the belfry | F sharp minor | the pits the bells were cast in; the sad third every bell carries in its own sound |
| the Highway | E | the looper | C sharp minor | the culvert and the underpass at 2am |
| the Chrome Nave | B | the organ | G sharp minor | under the hood and under the seats: springs, and what was lost down there |
| the far side | F sharp, or G flat | the piano | E flat minor | inside the piano; the pendulum |
| the Aster Steps | D flat | the bell jar | B flat minor | the seed vault under the dome |
| Verbena Hollow | A flat | the music box | F minor | the den |
| the Rain Steps | E flat | the cistern | C minor | the cistern itself, which the Garden's still water also leads to |
| the Reed Mouths | B flat | the mouth organ | G minor | the mud, and the frogs' winter |
| the Porch | F | the guitar | D minor | under the porch, where the cats go |

- **The far side loses its city.** In the old atlas the treaty's city stood on the far rim. In this
  shape the treaty's home is the middle, so that city, its market and its clock shop would move to
  the island. The far side is then simply the land farthest from where you woke. Hum's note sits
  straight across from its home there, the hardest place to belong.
- **Morgan's decision from the room stands:** "All creatures should be unique and intentional based
  whatever one of 12 lands they are from".

## Who you meet

His own cast, in this shape. All of these are offers, and where each belongs is his.

- **Drip:** the pulse, the first friend, on Hum's head, asleep until rhythm matters.
- **The knot:** fear. "It wants: TO BE UNDONE." It stops the first river.
- **The pool:** perhaps the lake itself.
- **The caravan:** the trade, and the 7.
- **Jeanne:** she carries a compass, refuses to explain where she has been, and wants to make
  friends. The worksheet's secret story has "we're the faces, of all the places in between the
  journey and the destination, we are the spaces she will roam". So perhaps she belongs to the
  in-between: the borders and the dry lake bed.
- **The white cat:** the middle.
- **The fly:** whenever you sit still.
- **The sapling:** the island's tree.
- **Whoever gives the 5.** Someone has to. Who is his.
- **Lives.** Each is a tune that can't reach its ending while the lake is low. The help a life wants
  is something music does: a steady pulse, the one that two rhythms share, a third, an ending. As
  the lake rises they finish their own tunes, and you stop mending and play along. No counts.

## Trouble

_Part three replaces this section._

- **Knots** are tangles of rhythm. Find the one underneath, strike on it and let the cadence land.
  His note in `SCRATCH.md`: none before a peaceful time in the garden.
- **The frozen** can't swing. Swing loosens them, and a third brings them back.
- **Wolves** gather at a border with too much on it.
- **The great instruments are the big pieces.** You go inside one and play it right.
- **Nothing dies.** "Kinder than beating them": yes.
- **The honest part.** He won a fight in eight minutes without knowing how. If the one idea is
  right, a fight has one question, and it has to be visible as one thing: where is the note under
  these two? The page toy is still the bar for that.

## The long shape

1. **The first evening, the Garden's first day, the first river, and waking on the island.** The
   world opens out from the middle, and the garden is a green light on the north shore.
2. **The near lands.** The patch fills. The 2 and the 5 arrive. You walk underneath awake for the
   first time. The lake rises, and the island gets its first people.
3. **The far lands.** Hum is a stranger there, and overtones are passports. The 7. Borders with too
   much on them. The caravan. The straight way across the ice.
4. **The twelfth river.** The island's song goes all the way round for the first time and comes home
   23.460 cents high. No date brings it. The player's own finishing does, and they have walked past
   the ledge every morning.
   - Smaller versions arrive long before: the two Ds as soon as there is a land and its underneath,
     the pump inside one land, the first cold third at four lands.
5. **What happens then is Morgan's.** Three things this shape offers him:
   - The remainder is now loose in the world, and wherever it sits something wants. It can be
     placed, frozen or carried.
   - One last piece: a lap of the island sung with someone, the two of you passing the comma, every
     land's post joining as you pass it. It is Outer Wilds' last song and Majora's giants (general
     knowledge).
   - The pool's want: a full lake spills over the pass and runs to the ocean. The Generative Self:
     "A closed system has nowhere to go."
6. **After.** He said: "composition after the ending removes a constraint". I don't know which
   constraint he means. Four candidates:
   - The river's one direction. Days become material: go upstream into any kept day, and lay days
     beside each other. Composing is performing with time taken off.
   - The snap to the scale and the beat.
   - The size of the generator. Other fifths close other rings: 19 lands, 31, 53. At the two ends of
     the range are 7 equal steps, where every step is the same and no home differs from another, and
     5, where the half steps vanish and nothing leans.
   - Where, and how high, home is for the whole world.

   My pick is the first. The third is the far country.

## Two consoles

Unchanged from the notebook, with two additions. You are each other's 5: neither of you can make the
other's third alone. And passing the comma between two players, lap by lap, is the duet as something
two people do with their hands.

## On this handheld

- Lines of light, and sound made live, as before.
- Underneath costs few lines, because it is dark, and its ground is worked out from the land above.
  An estimate, to be measured on the purple.
- The island's song is bars, which is almost nothing to store.
- A land that forgets is less to keep, not more, until it is joined.
- Nothing new was measured today. The costs that matter are the ones they always were: the places
  made by hand, and his ears and hands in the room.

## What changed since part one, and what I would kill

**Changed.**

- **"Underneath can be an hour, not a place"** (part one, section 2). It is both: a place, and the
  night's road through it. He wants a place.
- **"The one place where all twelve lands' music can sound together"** (part one, section 4). Wrong.
  Twelve homes at once is a cluster. They take turns.
- **Four quotations of his** were beside the wrong clips (above).

**Killed today.**

- **Every step singing a note.** I considered making walking a melody. His no to clip 34 already
  answers it.
- **The treaty's city on the far rim.** It moves to the middle.
- **The three endings as three offers at a gate.**
- **Underneath as an hour only.**

**Not sure of.**

- **The island's path with its ledge.** It may be too neat.
- **Grains as something the player handles.** It could turn into a spreadsheet. Experiment 12 would
  say.
- **The downbeat moving with home.**
- **The sapling, the mound and the caravan's number.** These readings may be mine and not his.

**What could harden next, if nobody watches it.**

- "Time is minor" is true, and it may never need saying or building beyond rounds.
- Primes as reaches must never become a skill tree in a menu.
- Twelve posts, twelve rivers and twelve instruments are a count. The count is not the game.

## Experiments

Ears first. All seven sketches are outside the repository. I cannot hear them. Measured with the
game's own tool, their roughness reads inside the range of clips he has said yes to. The four new
ones use no held tones: everything is struck or sung and dies away.

| sketch | what it is | the question | what a no would kill |
|---|---|---|---|
| a, b, c | part one's | part one's | part one's |
| d, one voice over a moving ground (46 s) | a tune made only of overtones 3, 4, 5, 6 and 8 of Hum's note; it never changes; the ground under it goes C, A, F, G, E, D, G, C | did it sound like a different tune each time the ground moved, and would you play it? | the voice as the constant and the wheel as the composing hand |
| e, down and back up (34 s) | C's chord; two notes stay and G rises to A; the same notes from underneath; the chord on G lifts back to C; then down again, and G sharp makes underneath a home | did the first change feel like going under? did the lift feel like morning? did the last ending feel like staying? | underneath as the relative minor; the way out as a choice |
| f, the trade (34 s) | one phrase at home and on the far side under the treaty; then at home with sweet thirds; then the far side as that leaves it, sung as fifths; then once as a full chord | home got sweeter and the far side got colder: is that a trade you would make? | warmth as something you gather |
| g, standing and hanging (30 s) | 4, 5, 6 up from a low note; 4, 5, 6 down from a high one; then three bells every 4, 5 and 6 beats, sped up into that second chord | did the second chord sound like the first upside down? did the bells turn into it? | time is minor |

Then hands, in the page toy, because that is his bar:

8. **The bugle.** While R2 is held the four face buttons are overtones 3, 4, 5 and 6. L1 and L2 move
   home. One aster keeps your last bar. Question: did you keep playing after you had seen what it
   does?
9. **The wheel lit as noodles lights it** (part one's 2).
10. **The dark underneath.** One cave under the garden: black, roots, seeing by calling, and one
    root that answers above. Question: is the dark a place you want to be in?
11. **One border.** Two bells a hair apart, one on each side. Give a grain and they agree. Question:
    did giving feel like something, or like a setting?
12. **Twelve grains on a ring.** Place them, hear each land's chord, and hear the wolf where they
    pile up. Question: is placing the remainder a pleasure?
13. **The island's song, first line.** His own evening of 2026-11-21, folded to eight bars (part
    one's 7), with eleven rests after it. Question: does the song with holes in it make you want to
    fill them?

I would have his ears on the sketches first, and then build 8 and 10.

## Questions that are Morgan's

These replace part one's list.

1. **Did the room file his notes eighteen places off,** as I think?
2. **Underneath:** is "the same land from below, and the night's road" his Depths, or does he see
   somewhere else?
3. **The river as the night under the ground:** is that the dream?
4. **Which constraint does the ending remove?**
5. **The lake:** is it the pool? Does it reach the ocean?
6. **The sapling, the mound, the white cat and the caravan's trade:** do these readings fit, or are
   they only mine?
7. **The treaty's home in the middle,** and not on the far rim?
8. **Hum's one note, fixed for the whole game,** with the voice opening upward?
9. **Can a river be freed without its people?**
10. **`CLAUDE.md`:** it still says to read `SPEC.md` first and to treat every sentence as a claim.
    Should it say lab notebook?

## Working words, part two

None of these is a name in the game. They are handles for this note only: underneath (his word is
"underground"); stands up, hangs down; the patch; a grain (after his hourglass); a post; the ledge;
the island's song; joined (a land whose river reaches the lake); the frozen; a reach; the passport;
time is minor.

## The arithmetic, part two

Worked out by a script on 2026-11-25. Ratios are exact; cents are rounded to three places.

| what | ratio or sum | value |
|---|---|---|
| a grain: one twelfth of the Pythagorean comma | | 1.955 cents |
| the syntonic comma, in grains | | 11.001 |
| the schisma, in grains | | 0.999 |
| a fifth with 1, 3, 6 and 12 grains on it shares (width 15 cents) | | 98.3%, 85.8%, 54.3%, 8.7% |
| the treaty's major third, and what it shares | | 13.686 sharp, 43.5% |
| a major third over four pure fifths, and what it shares | 81/64 | 21.506 sharp, 12.8% |
| a quarter-comma fifth, in grains | | 2.750 |
| the last fifth when eleven are a quarter-comma narrow | | 737.637 cents: 35.682 wide, or 18.25 grains the other way |
| twelve quarter-comma fifths against seven octaves | 125/128 | 41.059 short |
| Werckmeister III: C to E | 9 grains | 3.911 sharp |
| Vallotti: C to E | 8 grains | 5.866 sharp |
| a third across a border that holds all twelve grains | | 1.954 flat |
| the mirror between C major and A minor | the square root of 5/4 | 193.157 cents above C |
| the D above the mirror, and the D below | 9/8, 10/9 | 203.910, 182.404 |
| the mirror swaps | | C with E, F with B, G with A, and the two Ds |
| things every 4, 5 and 6 beats, as rates | 10:12:15 | steps of 315.641 and 386.314: a minor chord |
| things 4, 5 and 6 times a beat | 4:5:6 | steps of 386.314 and 315.641: a major chord |
| things every 3, 4 and 5 beats, as rates | 12:15:20 | a minor chord, with its third in the bass |
| a third across the wide wolf, when eleven fifths are a quarter-comma narrow | | 41.059 sharp |
| Hum on C, Drip a pure fifth over it, and their difference | 261.63, 392.44 | 130.81 Hz: the C below |
| the lands' homes as overtones of C | G 3, D 9, A 27, E 5, B 15, F sharp 45 | |
| C as an overtone of the flatward lands' homes | F 3, B flat 9, E flat 27, A flat 5, D flat 15 | |
| lands whose seven notes include C | | D flat, A flat, E flat, B flat, F, C, G |
| Hum's overtones 1, 3, 5, 9, 15, 27, 45 that are among a land's seven notes, by the wheel's twelve names | sharpward: G all seven; D all but 1; A 5, 9, 15, 27, 45; E 5, 15, 27, 45; B 5, 15, 45 | flatward: F all but 15 and 45; B flat 1, 3, 9, 27; E flat 1, 3, 9; A flat 1, 3; D flat 1 and 45 |
| a grain on the border between D and A sweetens the thirds on | | F, C, G and D |
| A as overtone 27, against A a pure sixth over C | 81/80 | 21.506 |
| overtone 7 | 7/4 | 968.826; 31.174 under the treaty's seventh |
| overtones 8 to 16, in cents over the 8th | | 0, 204, 386, 551, 702, 841, 969, 1088, 1200 |
| down by a well: G to A | 10/9 | 182.404 |
| down by a slip: C to B | 16/15 | 111.731 |
| down by a mirror: E to E flat | 25/24 | 70.672 |
| the fifths that close a ring of 7, 19, 31, 12, 53 and 5 lands | | 685.714, 694.737, 696.774, 700, 701.887, 720 |
| with 7 equal steps, the tone and the half step | | both 171.43 |
| with 5 equal steps, the half step | | 0 |
| heights at 100 m to the octave | third, fifth, the floor underneath | 32.19 m, 58.50 m, 26.30 m down |

---

# Part three: trouble

_Written the same day, after Morgan read part two and asked: "and what about combat/conflict? what's
the reason? the game-feel? like this game should be as deep and vast and exhaustive and coherent as
Tears of the Kingdom.. the circle of fifths should be so much fun to use and theory should be taught
as well as rewarded". The same rules hold: every idea is a proposal unless it is marked as his._

_Read again for this part: `spec/laws.md`, the wheel toy's and the page toy's notes, `the-wheel.md`,
`the-way-home.md`, `experience-fixes.md`, `after-the-first-plays.md`, and the fight rows of
`PROGRESS.md`. I had not run the game or read its fight code when I wrote this part. Part four did,
and two passages below are corrected from it; they are marked._

## Marked as Morgan's

He said two things in that message that are his, in his words:

- "the first meeting with drip being the exposure to rhythm as the first musical concept.. love
  it.."
- "drip as the "Tael" of this game - love it"

A note on the name. In Majora's Mask the fairy who rides with Link is Tatl. Tael is her brother, the
one who stays with the masked child (general knowledge). Either way the job he means is the one on
Hum's head. If he did mean the brother, there is a story in that, and it is under "The reason"
below.

## What part two got wrong

It gave trouble seven lines. It said what the troubles are and never why there are any, or what a
fight is like in the hands. It also treated the plainest fact in the room's log as a footnote: he
won a fight in eight minutes without knowing how. That is the largest unsolved thing in the build,
and this part starts from it.

## Five fights, as played

### 1. The first knot

- **The moment.** After a quiet morning you follow the hose toward where it is stopped, and
  something stumbles out of the reeds: two strands wound round each other, each tugging at its own
  rate. It lashes when you come near, and you can't find when. You hold L2. Drip hops off your head
  onto it and ticks what it hears there, and that is a mess too. You hold R1. Time thickens, the
  garden lies down, and the mess comes apart into two pulses, one in threes and one in fives. A
  thread runs from Drip to one cell, the one on the left. You put home there. A low note comes in on
  the one, and the mess is a groove: three and five, over a one that nobody was singing until you
  did. Now its lash lands on a beat you can feel. You step aside on it and time opens. You strike on
  the one, and again, each strike the next note of the chord. It loses its colour and leans. You
  hold R2 and let go on the one. It springs open into a loop of hose, and water runs.
- **In the hands.** L2, R1 and a flick, a dodge, three strikes, R2 and a release. Each is one press,
  and each has been done once already with nothing at stake.
- **Underneath.** The strands sing C and A: five against three. Both are overtones of F, its third
  and its fifth, and F is the cell on the left. The pulse two rhythms share and the root two notes
  share are one thing. This is clip 22, as a fight (sketch i).

### 2. A pack in the Alfalfa

- **The moment.** Three small things from the field circle you, and behind them a big one. You call:
  the three ring one note, and the big one rings the note above it. The small ones keep falling in
  on you. Your fork goes straight through the big one. You hold R1 and flick right. Everything on
  the screen lurches. The three small ones are with you now: they have fallen into your step, their
  lunges land on your beat and turn on your guard, and you could pick one up as if it weighed
  nothing. The big one, which could not be touched, starts to fall toward you. You let it come, step
  aside on its beat, and ring it until it goes grey. You hold R2. On the downbeat you tap L1 once:
  home falls a fifth, the big one comes home as it passes, and the three small ones go grey and lean
  after it. You let go on the one. All four fold up together, and the chord that lands has every one
  of them in it.
- **In the hands.** A flick, a dodge, strikes, R2, one tap of L1 on a downbeat, a release.
- **Underneath.** The small ones sing G and the big one D. With home on C, the G is a fifth above
  home and falls toward you, and the D is two fifths off and passes through you. With home on G, the
  small ones are kin and the D leans. Then D to G to C, each a fifth falling home: the strongest
  motion in music, and the one thing a tap of L1 does.

### 3. Surrounded, on the far side

- **The moment.** The far side: rows of hammers, dead level, everything marching in fours. Your note
  has never been further from anything, and you are surrounded. You hold R1 and point at the one
  cell you would know in your sleep, your own. For one phrase home is the garden, and from the
  garden everything here is as far away as a thing can be. You strike the nearest and it goes over
  the roofs. The next one's blow lands on you, and you go over the roofs as well, the other way,
  across the gap you could not jump.
- **In the hands.** One flick to a cell you know by heart, a strike, and letting yourself be hit on
  purpose.
- **Underneath.** F sharp is six fifths from C whichever way you count. Law 2 calls that far:
  nothing shared, and rough. "Your blows throw it, and its blows throw you." Borrowing home lasts a
  phrase.

### 4. A border that howls

- **The moment.** Dusk, at a bridge with too much on it. Things come up from under it doubled, two
  outlines a hair apart, red in the eye, and their howl is the sound between the two outlines. You
  do what has always worked. You wear one grey, put home beside it, hold, and let go on the one. It
  falls toward home, lands beside it, and howls. Again. It misses again, by the same gap every time.
  Then the one who came with you sings a single note between the two ends of the gap. Each end moves
  a hair toward it. You hold under all three and let go on the one. The whole pack lies down as a
  chord, and for as long as the three of you keep singing, the bridge is quiet.
- **In the hands.** Everything you know fails once, on purpose. Then the first lesson again: breathe
  with the one beside you, hold, let go.
- **Underneath.** The fifth across this border is 23.460 cents short, and nothing lands on a fifth
  like that. A third note between its two ends gives both something to tune to (clip 31: yes). The
  wolf fifth alone is the sound he called "nasty and hardcore, Ganon/Ganondorf energy". While it is
  carried between you it is quiet. When you walk away it is back, unless the remainder is moved.

### 5. The last one (an offer; the ending is his)

- **The moment.** Under the island, at the bottom, is the note the whole frozen lake has been
  holding. It is not loud. It is simply under everything, and it has never moved. Everything you
  have brought sings into it: the third someone gave you, the low seventh the caravan traded you.
  With those sounding over it, the great still note is not still any more. It leans, and it has
  nothing to lean on. So you do the first thing you ever did. You hold your one note, underneath it.
  On the one you let go, and the largest thing in the world comes home.
- **In the hands.** Hold R2. Let go on the one.
- **Underneath.** A note with its third and its low seventh over it (4:5:6:7) is the chord that most
  wants to fall a fifth. The lake's note is Drip's note, and Hum's is the fifth below it. The poem
  has the whole of this as a stage direction: "(V7 resolving to I)". Sketch h.

## The reason

**Everything that fights you is something that leans, with nothing under it.**

Wanting is what this world runs on: "ache IS the engine". A want with ground under it comes home,
and coming home is what makes music and moves water. A want with nothing under it does one of three
things.

| what it does | what it becomes | his words for it | what brings it home |
|---|---|---|---|
| it grabs, and holds on | a knot | "A DEMON OF FEAR", "It came from: PEOPLE", "It wants: TO BE UNDONE" | the one under its rhythms |
| it throws its ache at whatever is near | a wolf | "nasty and hardcore" | a third voice |
| it stops wanting | the frozen | "bloom, touch me, please, I'm numb" | swing, and then warmth |

- **These are states, not kinds of creature.** Anything can fall into them: a creature, a life, a
  river, a bell, a whole land, and Hum. So a land's troubles and a land's band are one cast, and
  every fight ends with one more voice in the world. His decision from the room fits this: each
  land's things knot, howl and freeze in that land's own metre and material.
- **Why there is so much of it.** The lake is low, so nothing in the world can finish its own phrase
  (part two). Every tune leans for ever. That is where knots, wolves and the frozen come from, and
  it is why there are fewer of each as the lake rises.

**Why the lake is low and frozen: three ages.** This is an offer of mine. It is the real history of
tuning, told as weather.

| age | its fifth | a lap round the ring | the lake | how it sounded | its trouble |
|---|---|---|---|---|---|
| the age of fifths | pure | 23.460 over: rising | high: the old shorelines; it reached the ocean | clear and strong, with harsh thirds | one narrow wolf |
| the sweet age | narrowed, for sweet thirds | up to 41.059 short: sinking | falling | warm chords in every land that asked | a wolf's valley that grew with every land that was warmed |
| the treaty | 700 | closes: nothing moves | frozen where it lay | every land alike, and a little numb | none, and nothing comes home |

- **Nobody in it is wicked.** Each age mended the last one's pain. The poem says so twice: "silly
  human with their silly human crew", and "I mean, I get it."
- **The wolf is in the ice.** The treaty did not get rid of the howl. It cut it in twelve and froze
  a twelfth into every border. That is arithmetic: twelve times 1.955 is the 23.460 the old wolf was
  short by. So every pure thing made in a frozen world lets a grain of it out, and the first one is
  the fifth you lock with Drip.
- **So the trouble grows with your own kindness.** Warm one home and the far side goes cold. Warm
  many, and the sweetness is overdrawn past the twelve grains, and the debt gathers in one valley
  and howls. The game's great enemy is the sum of what was pushed away to make home sweet. That is
  his fixed thing as a plot: "the ache of the remainder is an engine, not a defect".
- **It has two faces.** Frozen, it is a held note that never moves, the sound his ears called "jail
  for ears". Thawed, it is the wolf fifth. Neither should be played at the player for long. Frozen,
  it is felt as the world answering less. Thawed, it howls for seconds at a time. And it has to thaw
  before it can come home: numb, then it hurts, then it resolves.
- **A hum and a drone are the same thing. The difference is listening.** The enemy is what a ground
  becomes when it stops moving under others. His ears already know the difference: the held synth
  tone he could not bear, against the page toy, where (in the room write-up's words) the sustained
  sound has tasteful harmony under it.
- **His worksheet's farthest sound** (an offer). Its listening list has, closest, "water dropping
  like a leaky faucet"; farthest, "the freeway"; and, for a sound that almost sounds like something
  else, "a low rumble in the atmosphere that sounds like the ocean". So his own evening has Drip
  nearest and, farthest, a rumble that sounds like the ocean and is not one. The pool wants the
  ocean.
- **Drip, and Tael.** The lake's frozen note is Drip's note: Drip is one drop of it that never
  froze. So the first evening is the last one, small: a note, and Hum's note under it. If he meant
  the brother who stays with the lost one, this is that.
- **And the player's reason.** Every trouble brought home is a voice the island's song did not have,
  and a thing in the world that now plays with you. Nothing is beaten, so nothing is used up.
- **Failing.** When Hum is shaken apart its note breaks up, the light goes, and the nearest river
  carries it to the island. It is an early night, and the land forgets the day. Nothing else is
  lost. His line again: "together we can make it home safe downstreeeeam".

## The feel

Six things a fight should put in the body, in the order they come:

1. **The lurch,** when home moves and everything in earshot changes what it is to you.
2. **The swing,** when home is right and a stumble turns into a groove.
3. **Opened time,** when you step aside on the beat.
4. **The chord,** when the last strike completes it and it is the brightest thing on the screen.
5. **The fall,** when you put home under a far thing and go to it.
6. **The landing,** when you let go on the one.

His hands have already said yes to the landing and to the timed strike. The other four have never
been built with any weight.

### The wheel must do five things every time it is touched

1. **Sound.** Entering a cell plays its chord, voice-led from wherever you were (noodles).
2. **Move the world.** Things lurch: see "Home is down".
3. **Show.** Every thing's shape and lean change as you hover, before you commit.
4. **Land.** Home moves on the beat, with weight: a still frame or two, the ring at Hum's feet
   jumping, the light changing hue.
5. **Be worth playing with nothing to fight.** Sit in the garden and play the cells, and the things
   that kept your bars follow.

_Corrected from part four._ Today the wheel does the first in small: entering a cell clicks in its
note, resting on one hums it, and moving home rings a note from Hum. It does the fourth a little:
home's ring and Hum's own note change. It does none of the second, third or fifth: nothing in the
world moves or changes shape, and only two of the twenty-four cells can be chosen. On his first
evening home did move silently (`after-the-first-plays.md` counted about 30 holds of R1 and about 6
moves). The note on moving home was added in `5cc88f0`, before his room session the same day. So I
was wrong to say silence is why his eight minutes taught him nothing. I don't know why they didn't,
and it was not his hands.

### Home is down

A picture was drawn for this (one flick moves everything). The table is the notebook's own
(`spec/laws.md`, law 2).

| where a thing's note sits from home | what it is to you | what happens |
|---|---|---|
| on home | kin | weightless to you; it keeps your time |
| a fifth above | it leans to you | it falls toward you |
| a fifth below | you lean to it | you fall toward it |
| two fifths off | passing | you pass through each other |
| three or four | warm | it takes colour, and grows |
| five | grinding | it shakes, and pushes off |
| straight across | far | your blows throw it, and its blows throw you |

- **One flick re-aims every pull in earshot.** A fight changes shape in a beat: what was swarming
  you is with you, what could not be touched is falling toward you, and what was in your way is
  across the valley.
- **It is how you get about as well.** Put home a fifth under a far bell and you fall toward it.
- **It is the one idea again.** Things fall toward the note underneath them, and you choose what
  that is.
- **It has never been felt.** In the toys a creature's shape, its distance and its pulse all change
  with home, and nothing moves with weight. Experiment 14.

### Drip is the lock-on

- **In the games he means, the fairy is the target.** Hold the trigger and she flies to the enemy
  and sits on it (general knowledge).
- **L2: Drip hops to the target and ticks what it hears there.** Now there are two pulses in the
  air, yours and its. That is the stumble.
- **The wheel then shows one thread, not a hundred and sixty:** from Drip to the cell where the two
  pulses share a one.
- **Drip shows the moment coming.** Its light gathers before the target's one, so a dodge is on a
  beat you can see.
- **Drip sings where home wants to go,** until you have done it once yourself.
- **Drip sleeps when rhythm doesn't matter.** His "absolutely perfect".

So his two loves are one design. The first musical idea is rhythm, the one who carries it is the
Tael, and in a fight the Tael is how rhythm is read.

### A fight is a song in three parts

1. **Find the one.** Two pulses, and the note under both. When home is right the fight starts to
   swing, and that moment is the feel the whole game should be known for. It is his strongest yes.
2. **Play.** Strikes are the notes of home's chord, at once, and fuller when timed. A dodge on the
   beat opens time, and in it each strike is the next note. A finished chord rings out, and it is
   the brightest thing on the screen.
3. **Land it.** The swell grows a voice each bar. A tap of L1 on a downbeat lets home fall a fifth
   and brings home what it passes. Letting go on the one is the cadence.

### What is built, what his hands said, and what I would change

_Corrected from part four: "in the game" means the game a person starts today._

| | in the code | in the game today | his hands, on the builds of 2026-11-14 and 2026-11-21 | what I would change |
|---|---|---|---|---|
| the strike | at once; it walks home's chord; timed, it rings with its octave; its ring carries | yes | "Did a timed hit feel stronger?" yes | nothing. It is the best thing there |
| the wheel | two rings with letters, drawn on top; a click, a hum, and a note when home moves | yes, and only two cells can be chosen | he could see which slice to point at; he did not know why, or what it did | the five things above |
| the swell | a voice enters each bar while it is held; L1 and L2 step home; letting go rings home's chord | yes, since 2026-11-22; a step can only go between the two cells, and there is nothing to bring home | landing: yes. Kinder than beating them: yes | nothing yet: what he asked for is built |
| the dodge | on the beat a lunge lands on, it opens time | no: nothing lunges, so the right face only dashes | 46 lashes, 2 found (the page toy) | Drip shows it; the lunge falls on a beat you can already feel |
| the guard | none: L2 swings the view behind Hum | no | nobody has used one | be its note, and its blows turn easily; a blow turned is a ball of dark |
| the call | rings what is kin, late by its distance | yes | calling to hear what answers: yes | in a fight it is how a pack is read: you hear its chord |
| the copies | strikes made in the opened time land again on later bars | no: there is no opened time | "Did the copies feel like your own band?" no | out of fights. The band is whoever you brought home |
| the knots | three, with their lunges, their grey and their doors | no: switched off since 2026-11-22 | the eight minutes, on the build of 2026-11-21 | part three's fight 1 |

- **A strike must always do something.** In the toys a strike only drains a creature when it lands
  on a meeting of the two pulses, and the screen says nothing when it doesn't. He struck 155 times
  in one session and 17 landed on a meeting. An unmet strike should still ring the thing, show its
  note and nudge it. A met one does more.

### The body

- The sprint's breath on the half beats, and landing on the one: both yes.
- A hit holds the picture still for two or three frames. There is no motor, so stillness is the
  thump.
- What sounds, shines. A fight is the brightest thing in the world because it is the loudest.
- Sliding on the ice, which no land's ground lets you do.

### The thumb: which way is up?

- The wheel's cells are thirty degrees wide, and the patch in use is three of them side by side.
  That is narrow for a thumb in a fight.
- **One answer:** draw the true ring, with its letters, turned so that the land you stand in is at
  the top whenever the wheel opens. The hand then makes the same six moves in every land (home up,
  its neighbours either side, the three under them at a half push), and the eye still reads the real
  circle.
- **The other:** north stays up, as noodles has it, and D is always two steps clockwise.
- On the island there is no "your land", and north is up either way.
- Only his hands can say. It is part of experiment 9.

## As deep and as coherent as Tears of the Kingdom

What makes that game hold together is not its size. It is that a few rules multiply, and every
ability turns the whole world into material (shape 1 has this from its makers' own talk).

### Ten rules

Seven are about sound, from `spec/laws.md`. Three are about music.

1. Things answer what they share.
2. Things fall toward the note underneath them.
3. Near rhythms fall into step.
4. A held note makes still places, and you can stand on them.
5. Opposites cancel into dark. Near-misses turn things.
6. Sound takes time to arrive.
7. Pushes in time build up.
8. A note means what is under it.
9. A rhythm and an interval are the same number.
10. What does not close leaves a remainder, and the remainder cannot be destroyed.

Everything in parts two and three is meant to follow from these. Where something doesn't, it is a
list, and it should go.

### The kit: what you can do to a thing or a phrase

These are the things musicians have always done to a phrase. Several are from shape 1.

| in the hand | what it is in music | what it does in the world | the nearest thing in that game |
|---|---|---|---|
| move home | changing the ground | re-aims every pull | nothing: this is the game's own |
| be its note | unison | it is weightless: carry it, stack it, ride it | Ultrahand |
| hold things in a chord | voicing | joints that are in tune hold; the rest shake loose | Ultrahand's glue |
| add a note to a strike | an extension | a fifth splits it, a third makes it seek, a seventh pulls, straight across throws | Fuse |
| the octave | register | up through a floor, down through one | Ascend |
| backwards | retrograde | a thing's last bar runs in reverse | Recall |
| keep and replay | the loop | a thing keeps your bar; a kept phrase can be played again | Autobuild |
| upside down | inversion | a blow turned over; the way underneath | the Depths |
| half speed, double speed | augmentation | thick time; a slow thing's rhythm becomes a note | |
| a late copy | canon | a far wall answers bars later: you strike from two times at once | |
| give a little | tempering | ice to cross on; warmth gathered | clothes for the weather |
| carry it between two | what singers do | the seam | the sages beside you |

### How its pillars would be answered here

| in that game | here | by which rule |
|---|---|---|
| shrines | wonders: one true thing about sound, found by doing it, with no fight and no words | all ten, one at a time |
| roots that light the Depths under each shrine | a root under every ringing thing | 1 |
| temples | the great instruments: you go inside one and play it right | each instrument's own physics |
| the hold-to-slow wheel | the wheel | 2 and 8 |
| the blood moon | a low lake forgets | the lake's level |
| gloom | numbness: near the frozen the world answers you less | 1 |
| stamina and hearts | breath, and steadiness: when Hum is hurt its note wavers | |
| the paraglider | cut, by him. Falling toward a home, and the ice | 2 |
| seeds hidden everywhere | everything answers a call, and some things keep a phrase for you | 1 |
| memories found in the land | pools that remember | 6 |
| the dragons | the caravan, the black train, the cloud that kept everything | rounds |
| the sword that grows with you | Hum's own voice, opening upward | 9 |
| the machines and their batteries | loops, driven by a remainder | 3, 5 and 10 |
| the last enemy | the howl in the ice | 10 |

- **None of this is a count.** It is a check that each thing that game does has an answer here that
  comes from a rule.
- **"Vast" should mean how far a rule reaches,** as part one said about my counts.

## Theory, taught and rewarded

His fixed thing stands over this section: music theory is "the physics and the play, not decoration
and not a quiz".

**Taught.**

1. **You do it before it has a name.**
2. **Drip does it first, beside you.** That is the Tael's job.
3. **The world shows the relation** as a shape, a lean and a thread. One idea has one look and one
   sound, everywhere.
4. **The first time is safe, and free.**
5. **Wonders** teach one thing each, with nothing to fight.
6. **The songbook names it afterwards, if you ask.** By the end it is a harmony book that you wrote
   by playing.
7. **Trouble arrives in the order music is learned:** rhythm, then harmony, then tuning.

**Rewarded.** Knowing more always gets you more.

1. **Outcomes.** How a thing comes home decides what it leaves. A full close springs it open. An
   amen settles it to sleep. A turn puts it beside you for a phrase (his "yes, a twist").
2. **Size.** A longer walk home lands a bigger chord: the seventh, then the ninth. He said yes to
   that.
3. **Reach.** Overtones are passports. The seventh is a road to anywhere.
4. **Short ways.** A note two lands share, held across a border. The straight way over the ice.
5. **Kindness.** The gentlest endings take the most skill: a whole pack sung to sleep in one long
   walk.
6. **Secrets.** Places that open to one particular move and no other.
7. **Company.** What you bring home stays, and plays.

**Never asked.** Nothing in the game ever asks what a thing is called. It asks whether you can get
home from here.

**Trouble as the lessons, in order.**

| trouble | what it asks | what you learn, without the word | what knowing more gets you |
|---|---|---|---|
| a knot | find the one under two rhythms | pulse, metre, a polyrhythm, the root | knots of three rhythms; knots of knots |
| a lash | step aside on its beat | the upbeat | opened time |
| something leaning | let go on the one, with home beside it | the cadence | a choice of what it leaves |
| a pack | hear its chord; be the note it lacks | chords, major and minor | one note of yours turns the whole pack |
| a run of things a fifth apart | walk home the long way | the walk every song uses | longer walks, richer chords |
| a land where your note does not belong | sing from higher in yourself | overtones, borrowed notes | belonging anywhere |
| the frozen | swing; then a third from someone | swing; thirds | a thaw, and a friend |
| a border that howls | three voices | why a third closes what a fifth can't | the remainder, yours to move |
| the great instruments | play it right | how pipes, strings, bars and bells work | the river |
| the note under the lake | be underneath, and hold | the longest cadence there is | home |

## What I would kill, and what I am unsure of

**Killed.**

- **Part two's "Trouble" section,** as written. This replaces it.
- **Copies of your strikes as a band in a fight.** His no.
- **The slide as a way home.** His no.
- **A strike that does nothing unless it lands on a meeting.**
- **About 160 threads on the wheel.** One, from Drip.

**Not sure of.**

- **A creature's rhythm changing as home moves.** It follows from rule 9, and `the-wheel.md` already
  feared it is too much to read in a fight.
- **The three ages.** They are mine. They make one story of the low lake, the ice and the wolf, and
  they may be more history than a game wants.
- **The lake's note being Drip's.** Mine.
- **Being thrown on the far side.** It could be the funniest thing in the game or the wrong tone for
  it.
- **The last one as a hold.** His to decide.

## Experiments

Ears. Two more sketches, outside the repository. I cannot hear them. Both read well under the
roughness of clips he has said yes to.

| sketch | what it is | the question | what a no would kill |
|---|---|---|---|
| h, a floor under the floor (40 s) | a steady G with a figure over it that sounds like home; one note is added, the ground's own low seventh, and it leans; a C comes in underneath and everything falls onto it; then the first figure again, unchanged, over the C | for the first while, did G feel like home? when the C came in under it, was that a relief, or a trick? | the last one as a hold; the world as one long leaning chord |
| i, a fight becomes a song (25 s) | clip 22's stumble; strikes with home in the wrong place; the note under both comes in; four strikes on the one; two bars of swell; the landing, and the garden answers | when the low note came in, did it turn into something you would want to keep playing? did the last chord land? | a fight as a song in three parts |

Hands, in the page toy:

14. **One flick moves everything.** Three things and nothing to fight: one on home, one a fifth
    above, one a fifth below. Flick home, and they lurch. Question: did moving home feel like
    throwing a switch?
15. **Drip is the lock-on.** L2 sends Drip to a knot. You hear two pulses. The wheel shows one
    thread. Question: did you know what to do, without a word?
16. **The first knot, whole.** Question, the one he answered no to on 2026-11-21: after you let go,
    did the tangle fall into step, and did you know why?

I would build 14 first. If moving home has no weight, nothing else in this part stands.

## Questions that are Morgan's, added

11. **Is "something that leans, with nothing under it" the reason?**
12. **Does the trouble have a face?** The rumble that sounds like the ocean, the howl in the ice, or
    nothing with a face at all?
13. **Tael, or Tatl:** did he mean the brother?
14. **The thumb:** the land you stand in at the top, or north?
15. **Can you fail,** and is being carried home the right way to?

## Working words, part three

Handles for this note only: a knot, a wolf and the frozen as states; the three ages; home is down;
the lock-on; the kit; the ten rules. None is a name in the game.

## The arithmetic, part three

| what | ratio or sum | value |
|---|---|---|
| a note with its third and low seventh over it | 4:5:6:7 | the seventh is 968.826 cents over the ground |
| when it falls a fifth, the seventh falls to the new third by | 21/20 | 84.467 cents |
| and its third rises to the new ground by | 16/15 | 111.731 cents |
| twelve grains, frozen one to a border | 12 times 1.955 | 23.460: what the old wolf was short by |
| a lap of pure fifths; of quarter-comma fifths; of the treaty's | | 23.460 over; 41.059 short; closes |
| five against three, as notes | 5/3 | a major sixth, 884.359 cents; both are overtones (5 and 3) of the note under them |
| things on G and D, with home on C | | a fifth above (leans); two fifths off (passing) |
| the same things with home on G | | kin; a fifth above (leans) |
| F sharp from C | six fifths either way | far |

---

# Part four: the game as it stands

_After part three Morgan asked: "when's the last time you actually looked at the current state of
the game?" The honest answer was: not that day. Parts one to three were written from the documents.
That morning I had run the rule tests and read about thirty lines of the rules. Part three's account
of what is built came from `PROGRESS.md`, which other models wrote, and from the toys' notes. So I
looked._

## What I looked at

- **The source as it stands.** The last change to the game's source is `1b576b6`, 2026-11-23. The
  checkpoint of 2026-11-25 did not touch it. I read the step of the world, the wheel, the swell, the
  strike, the dodge, the clap, the knots' start, Drip's leading, and how the evening begins.
- **The laptop program the build made from that source** (2026-11-23 21:27), run with no screen by
  the scripted player for 26,200 steps, from the black to after the wheel. I looked at its frames
  and read its log. The run wrote nothing to the repository.
- **The last build's own frames and log,** and the room's list of walks.
- **Not looked at:** the game on a handheld, and which build is on the purple. Nothing here is from
  hands or ears.

## What is in the game a person starts today

1. **The opening.** The black page. Two drops fall, two seconds apart. A call is a ring of light,
   and what is kin answers late by its distance. Drip answers. Beside it, R2 held and let go on its
   tick, four times, and the two lock (the scripted player locks at 21 seconds). The figure between
   them. The dawn runs out over the ground, "Oh. You're in.", and the page stands up into the place.
2. **Drip rides on Hum's head,** sleeps after two quiet bars, and wakes for the swell and the wheel.
   It leads over the hose's coil, then toward the great aster, then toward the first puddle. After
   that it leads nowhere.
3. **The body.** Running, the sprint and its breath, the skid, a jump of up to 3 m that a tap makes
   a hop, and a dash on the right face.
4. **The garden.** Sixty-eight asters, reeds, clover, moss, fallen leaves, the hose (stopped, and
   droning softly), the spigot, the bee, four puddles whose figures can be walked on, and the sky.
5. **The strike.** At once, walking home's chord, fuller when timed. Its ring carries and strikes
   what it reaches.
6. **The wheel.** Two rings with letters, drawn on top of everything. **Two of its twenty-four cells
   can be chosen:** C, and the F to its left. Every other cell answers with a dull knock, and
   nothing in the game wakes another.
7. **The swell.** A voice enters each bar that R2 is held: root, fifth, third, seventh, ninth. L1
   and L2 step home, which today can only mean between C and F. Letting go rings home's chord and a
   ring on the ground.
8. **The clap, the songbook's pages, the page at the top of the camera's dial, takes and saves.**

In the frames it is a beautiful thing to look at: Hum with Drip on its head and home's ring at its
feet, the hose, the reeds, the asters with their coloured bells, a line of light across black water.

## What is not in it

- **Any trouble at all.** The evening starts with its knots switched off (`knot_count = 0`), and
  nothing switches them on. That was done on 2026-11-22 (`81d9b1e`), to keep the garden peaceful
  until somebody designed when they come, and nobody did. So there is no fight, no lunge, no opened
  time, nothing to turn grey, nothing to bring home, and no hint from Drip about any of it.
- **So the hose can never open.** It opens when every knot is home, and there has to be at least
  one. No water runs, the pool never fills, and nobody sits on its edge. The hose's held tone, which
  is the stopped pipe's, goes on for the whole evening.
- **An end to the evening.** There is no dusk, no river, no night and no second day.
- **Anything pulled by home.** Law 2 is not in the game. Moving home changes Hum's note, which
  things answer a call, which puddle stands, and the strike's chord.
- **Twenty-two cells of the wheel.** The inner ring is drawn as relative minors, and the only two of
  its cells that work are the ones labelled F minor and C minor. They give F major and C major.
  Under the letters the rules are still seven notes of one day.
- **Voices other than Drip; anything on the top face; a guard.** L2 swings the view behind Hum.
- **Four of the room's thirteen walks.** The tangles, striking, singing them in and after the hose
  have no starting point among the saves this build makes. As far as I can tell from the build's
  files, the room can no longer put him in a fight. The running walk still tells him to glide, which
  he cut.
- **A test that would notice.** All 105 tests pass. Seven of them switch knots on, or wake every
  cell, by hand. Those seven test a game that cannot be reached by playing.

After the first puddle there is nothing the game asks of you, and nothing it gives.

## What this corrects

- **Part three's table of what is built, and its paragraph on the wheel.** Both are corrected in
  place and marked.
- **"He won a fight in eight minutes without knowing how."** True, of the build of 2026-11-21, which
  had knots. That was the last time he fought anything in this game.
- **Part one's "what is alive".** His yeses stand. But the river, the fight and "bringing a thing
  home" are alive as clips, as a toy and as one room session. They are not in the game today.
- **`PROGRESS.md` says "done" of pieces 3, 4 and 5.** Each is done as written, in the code. Two of
  them are done for a game that has only two cells awake and nothing to strike.
- **`PROGRESS.md` records two fixes built on the misfiled notes** (part two): the bee's warmer
  voice, and the puddle's smoothed onset. I have not checked either in the sound.

## What it changes in what I would do first

Nothing in parts two and three is disproved by this. But they describe the far end, and the near end
is plainer than I wrote it.

1. **Experiment 14 stands, and is truer than I knew:** nothing in the game is pulled by home, and it
   never has been.
2. **Before any new kind of trouble, the old one has to come back.** The knots are written, with
   their lunges and their doors. What was never decided is when they arrive. `SCRATCH.md` has his
   own words for it: none "until after a like you know peaceful time in the garden".
3. **Wake a third cell,** so that a step of home can go two ways and a walk has somewhere to go.
4. **Then the evening needs an end.** The river is his own thread, his ears said yes to it as a
   clip, and none of it is built.

Those four are small next to parts two and three, and none of them is a decision of mine to make.
