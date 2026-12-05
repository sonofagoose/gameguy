# The pulse

> **Status, 2026-12-05: part four of the direction.** Read `the-game.md`, `the-depths.md` and
> `the-wormhole.md` first. Morgan, that day: "whatever is best for the game and player,
> holistically... and I mean that, I grant you creative and architectural decision making - be
> ambitious." Everything here is my call under that grant, except where it says a thing is his or
> JJ's, and all of it stays his to change. Where it corrects an earlier part, the correction is
> marked there too.

_Written 2026-12-05 by Claude. Morgan had just come back from two weeks of other models working on
the game. He asked: "maybe Drip is 'reacting' to how dissonant or complex a situation is? research
what the experience of music and tempo in Tears of the Kingdom is like..."; "where the hell did the
clay pot even come from? and the whole 'knotted hose' thing... I almost think maybe just a slightly
raised spigot instead of a hose? and the reason it's off is left unsaid but still it's a goal to
turn it on by mastering rhythm (the whole first musical concept that Drip/the garden teach)?";
"each cell in the circle of fifths (or at least each Major key cell) teaches a different concept?
each land has it's own 'great instrument' that dictates the types of sounds that each land is made
of / unlocks?"; "the river of time? the island? the right shape of
world-reactivity-to-player's-musical-choices?"; and "should the cave give the third?" He passed on
an idea of JJ's: "what if each place has a secret melody or chord progression or something that
once you figure out how to 'sound' it then something is unlocked?"_

_Before writing it I read what could be found about the music of Tears of the Kingdom (sources at
the end), and reread parts one to three. The arithmetic is in the last section and is checked by
`game/src/music/direction.zig`._

## In one breath

Time in this world is tuned the way pitch is. A beat is a note slowed down: the Garden's note, eight
octaves lower, is a slow drip, a little over one a second. Every chord and every land has its own
pulse, and those pulses stand to each other exactly as their notes do, so a lean is three against
two before it is anything else, and coming home is the moment the pulses meet.

Nothing in the world keeps time at you. Drip sleeps while things are simple. When you step away from
home, or something near you pulls against it, Drip wakes and ticks what that thing is against the
day, so the harder a moment is to resolve, the busier Drip is.

The Garden has a spigot on a rise, and it is off. Nobody says why. Bringing its water back is the
first evening, and it is done by keeping time. The water brings the third with it. Then it runs
down, and under the Garden you find the third's other face.

Every land is like that: one idea, one great instrument made of the land's own stuff, one phrase the
land keeps starting and can't finish, and a river that runs when you finish it.

## What Tears of the Kingdom does with time

Morgan's reference for nearly everything is this game, so I looked at how it treats tempo. I can't
hear it; this is from what its makers and careful listeners have written.

- **The world has no tempo.** The field music of both games is a solo piano playing short pieces at
  uneven times. Writers on Breath of the Wild say it steers clear of a time signature and that even
  its speed is hard to tell, and that the silences are long enough that you stop expecting the next
  note. The team's own account of the sequel says it "follows the same musical direction".
- **Silence is used on purpose.** The composer Masato Ohashi is reported saying they decided to have
  no music at all when the sky clears.
- **A pulse belongs to a body or a situation.** The riding music plays when Link is on a horse, and
  one analysis hears the horse's own gait in its left hand. Battle music comes with an enemy and
  adds layers as the fight closes in.
- **The music follows where you are,** changing as you move through a place.
- **What I could not confirm:** that the riding music waits for a gallop, or that the falling music
  builds as you fall. One writer calls the falling theme slower, "because what else can you do as
  you fall but look around".

So the lesson is not a tempo that speeds up when you run. It is that calm has no beat at all, and a
beat arrives with something that has a reason to have one, and thickens as that thing closes in.
That is very near what Morgan asked about Drip, and it is the opposite of a metronome that follows
his legs.

## Calling home, at three sizes

Morgan asked for "the right shape of world-reactivity-to-player's-musical-choices". The three parts
before this one already hold it in pieces. Said once:

**You call something home, and everything else shows you what it is from there.**

- **Nothing in the world has a meaning of its own.** A thing has a note, a pulse and a place, and
  those never change. What it _is to you_ (awake or resting, firm or soft, with you or against you,
  rising, leaning, landing) is how its note, its pulse and its place stand to what you have called
  home.
- **You call home at three sizes,** and the poem's line covers all three: "put a finger down, call
  it home".
  - **A chord,** with two fingers, many times a minute. It decides what is awake and what Hum's
    body is (`the-game.md`, "The rules").
  - **A beat,** with a clap: the one. It decides which moments land, which lift and which lean
    (`the-depths.md`, "The beat is a small key").
  - **A day,** with a post on the island. It decides which six places are awake and what face each
    one shows.
- **The world answers on three clocks.**
  - **At once:** what wakes, and Hum's body. A press is answered in the same breath.
  - **In the bar:** how things move, and how they land. This is where timing counts.
  - **Over the day:** what stays. Water that now runs, a verse on the island, a land whose phrase
    can finally end.
- **The same numbers run all three.** Two, three and five: the octave, the fifth and the third. In
  pitch they are a chord. In time they are a cross-rhythm. Across the map they are how far one land
  is from another. A player who learns one of these by feel has learned something true about the
  other two.

For the engine this is one rule, the one `docs/engine.md` calls a thing's standing, used three
times: a standing for its note against the chord, one for its pulse against the day's, and one for
its place against the day's key.

## A beat is a note, slowed down

A sound of 261.63 beats a second is the Garden's note. Halve that eight times and it is 1.022 beats
a second, 61.32 a minute: a slow drip. They are one thing at two speeds, and that is not a figure of
speech: speed a steady tick up 256 times and the ear hears that note.

So the design stops choosing tempos.

- **The day's pulse is the day's note, eight octaves down.** On a day in C that is 61.32 a minute,
  one beat every 0.978 s. It never moves under you. That is what lets a pocket exist.
- **Every chord has its own pulse,** standing to the day's as its root stands to the day's note. On
  a day in C:

| chord | its root against home | its pulse a minute | against the day's pulse |
|---|---|---|---|
| C, home | 1 | 61.32 | with it |
| G, the lean | 3/2 | 91.98 | three for its two |
| F, the lift | 4/3 | 81.76 | four for its three |
| E minor, under the lean | 5/4 | 76.65 | five for its four |
| A minor, under home | 5/3 | 102.20 | five for its three |
| D minor, under the lift | 10/9 | 68.13 | ten for its nine: a slow drift |

- **So a lean is urgent before anything else happens.** Step to the lean and the pulse you are on
  is half again as fast as the day's, pulling against it. The design already said Hum "is drawn
  forward" there. This is the same fact in time.
- **Coming home lands because the pulses meet.** Three against two come together every second beat
  of the day. That meeting is the one. "Let go on the one" has had no reason until now.
- **Under the lift the pulse drifts.** Ten for nine is nearly together and sliding. The design's
  word for that cave has always been that it runs.
- **A pulse has octaves, as a note does.** Twice as fast and half as fast are the same pulse in
  another register, which is what players call double time and half time. Which register a thing
  ticks in is feel, and goes on the bench.
- **Hum's body is counted in the day's beat.** His jump lasts 0.68 s today. Two thirds of the day's
  beat is 0.652 s, and one tick of the lean's pulse is the same length. On the lift the design
  already asked for a jump three halves as long, and that is 0.978 s: one whole beat. His feet at a
  walk fall on the beat's halves (122.6 a minute), and at a run on its thirds (184 a minute). People
  walk at roughly 110 to 120 steps a minute and run at roughly 160 to 180; that is general
  knowledge, not measured here. Every one of these is a number for his hands.
- **Nothing speeds up because Hum does.** The build of 2026-12-03 slides Drip from 70 to 120 a
  minute with how fast Hum is moving. That goes. What Morgan was reaching for when he chose it, a
  world that feels faster when more is happening, comes from his feet moving from halves to thirds
  and from Drip waking, with the day's pulse still under both.
- **The two speeds his hands liked.** On the bench he tried Drip at 72 and at 90 and said "both
  tempo's felt good". Ninety is within 2.2% of the lean's 91.98. Seventy-two has no place among the
  Garden's own numbers (the nearest are 68.98 and 76.65). It stays on the bench as the other anchor:
  the day's pulse at 72 with everything else in the same ratios. If his hands want 72, the law keeps
  its shape and loses only the plain fact that the tick is the note.

### Round the lake

Each land's pulse is its own note slowed the same way, so the lands stand in fifths in time as well.

| land | pulse a minute | | land | pulse a minute |
|---|---|---|---|---|
| C, the Garden | 61.32 | | F, the Porch | 81.76 |
| G, the Alfalfa | 91.98 | | B♭, the Reed Mouths | 109.01 |
| D, the Glass Hills | 68.98 | | E♭, the Rain Steps | 72.68 |
| A, the Bell Meadow | 103.48 | | A♭, Verbena Hollow | 96.90 |
| E, the Highway | 77.61 | | D♭, the Aster Steps | 64.60 |
| B, the Chrome Nave | 116.41 | | G♭, the Seam from the other side | 86.13 |
| F♯, the Seam | 87.31 | | | |

- **A border is three against two.** Standing where two lands meet, you hear both.
- **The caves run by fives,** because they are a third away. "Threes belong above ground" and "fives
  belong underneath" were in part two as a liking. Here they are arithmetic.
- **The gap is in time too.** The Seam reached sharpward ticks at 87.31 and reached flatward at
  86.13. They differ by the same comma that keeps the lake from closing, 1.36%. Side by side they
  drift apart and come together about every 73 beats. At the Garden's pulse that comma is 13 ms of
  a beat. Part two said "the pocket is the remainder, in time", as a likeness. It is the size of
  one: Morgan's own breaths on the page toy landed 8 and 9 ms from the tick.
- **Each land's metre and feel stay as part two has them.** A metre is how a land groups its pulse.
  This gives the pulse itself.

## Drip

Morgan: "maybe Drip is 'reacting' to how dissonant or complex a situation is?" Yes, and no tension
gauge is needed to do it, because the arithmetic already is one.

- **Drip sleeps while things are simple.** At home, with nothing leaning, there is nothing to say,
  and the Garden is as quiet as a clear sky. This was already his: Drip asleep until rhythm matters
  is "absolutely perfect".
- **Drip wakes when something near you does not stand simply to home,** and ticks that thing's
  pulse against the day's. On the lean it is three for two. Under home it is five for three. Beside
  a knot it is the knot's own two notes, pulling.
- **The busier Drip is, the further from home you are.** A simple ratio makes a short, plain
  pattern. A far one makes a long, crowded one. So what he asked for falls out: Drip is calm when
  the moment is consonant and restless when it is not, and learning to hear Drip is learning to
  hear harmony as time.
- **Coming home settles Drip,** on the beat where the pulses meet.
- **Clicking the right stick still sends Drip to what you are facing.** There it ticks that thing's
  time. That is the same act, pointed.
- **Drip's own note is the fifth over Hum's, and has been since the first build.** So when Drip
  ticks alone at its own speed, it ticks the lean's 91.98, a fifth in time as it is in pitch.

### Letting go, and the pocket

Morgan: "R2 should be able to ring even on the 1-ee-and-uh-2 notes even though Drip only indicates
the 4/4 of whatever tempo is going on."

- **It rings wherever you let go.** Nothing is missed and nothing goes silent. The build of
  2026-12-03 rings only inside windows on a grid of sixteenths and is silent between them; that
  goes. Part two's rule stands: "The world asks you to keep your place, not to hit a grid."
- **Where it falls says how it rings.** On the day's beat it lands. On its halves and quarters, his
  "ee-and-uh", it rings lighter and quicker, as a lift does. Those are the pulse's own octaves and
  they are always there. On the chord's pulse, when you are away from home, it leans.
- **Keeping the same place deepens it.** That is the rut, as part two has it, and it is the next
  section's water.

## The Garden, told again

Morgan: "I almost think maybe just a slightly raised spigot instead of a hose? and the reason it's
off is left unsaid but still it's a goal to turn it on by mastering rhythm".

Yes. The hose and its knot go. The Garden's great instrument is the spigot.

- **It stands on a rise where it can be seen from across the Garden.** It is a standing pipe, shut.
  Nothing says why.
- **His opening leads to it.** As he described it to an earlier session, and I have it only at
  second hand: drops fall in the dark in time, slow, and stop, and the last one hangs without
  falling. That drop is Drip. So the Garden's own phrase is a bar that never reached its one. The
  whole place has been waiting on a downbeat.
- **A shut pipe is a real instrument.** A pipe closed at one end sounds only its odd overtones: the
  first, the third and the fifth. Blown harder it jumps from one to the next. Those three are a
  root, the fifth above its octave, and the pure third above two octaves. They are exactly what
  Hum's voice gains, in the order it gains them.
- **You work it with the chords.** Lift raises the handle. Home brings it down: an amen is one
  stroke. Kept in time, each stroke holds what the last one raised, and the pipe's note climbs its
  own ladder. Out of time, it sinks back. Nobody is told they missed.
- **The groove is the channel.** Part two's rut "wears in round Drip's tick where your marks fall".
  A groove and a channel are the same word for a reason. The steadier the strokes, the deeper it
  cuts, and it is the bed the water will run in.
- **Dusk tries to pull you off it.** The knots come out and each one pulses against the day. Drip
  wakes fully and ticks them. Put the right chord under a knot and its pulse falls in with yours and
  becomes part of the groove instead of a pull on it. They are no longer the reason the water is
  off. They are what makes keeping time hard enough to be worth doing.
- **The last stroke is the game's oldest gesture.** Lean, hold your breath, step home, and let go on
  the one. Morgan's hands said this "felt like landing" in the room. The pipe sounds its fifth
  overtone, a note Hum has never had, and the water comes.
- **Then the Garden is a different place.** Water runs to the pool, over its lip and down the dry
  channel toward the lake. Still water was always here and it remembers. Running water is time.
- **Night is as part one has it.** Hum lies down in the running water, the river carries him to the
  island, and the day comes back as eight bars. The last bar has a third in it.

What his first hour keeps from part one: the black and the drop, the leaf on the puddle, the first
amen, the run and the long jump, crossing by ear. What changes is the back half: the well is no
longer "by the stopped hose", the knots no longer open anything, and the third arrives at the spigot
and not in the cave.

## The third has two faces

Morgan: "should the cave give the third?"

Both the spigot and the cave give it, because there are two of it, and the water joins them.

- **Above, the third is found in the pipe.** It is the fifth overtone of the note that was there all
  along. Part one already said the third is "found, not given"; this shows it, with a real pipe
  doing a real thing. Hum's chords turn warm, the fork gains its third, and the dry Garden takes
  colour at the moment the water comes. The open fifths of the first evening are the sound of a
  place with no water in it. Morgan's ears called that sound "ANCIENT AND STRONG YES", and the first
  evening is long enough to love it before it changes.
- **Below, you are the third.** The water runs down the well. Under the Garden the ground is A and
  E, and Hum's own note, the same note he has always had, is the third between them. Nothing is
  added. The place is minor because he is standing in it. This was in part three and had no scene.
- **So the cave teaches the other half.** Major is a third found above your note. Minor is your own
  note found to be a third above something lower. A newcomer gets both by doing them, a day apart.
- **And the cave keeps yesterday.** Part one's cave under home "remembers", and what goes into the
  water "is not gone: still pools can show it later". The game already keeps every day as a take
  that plays back exactly. The pools under the Garden show the first evening, in lines of light, as
  it was played.
- **Nothing is switched off before the water.** Every cell can still be pointed at. Under any of
  them Hum's held note already makes what it makes. A player who knows harmony can stand under home
  on the first night and sing a minor chord, and the game lets them.
- **Who first sings the third with Hum stays Morgan's.** The design now has two places where a
  voice would be: the far end of that pipe, and the cave the water goes to.

## Every land

Morgan asked whether each land teaches one thing, and whether its great instrument decides what the
land sounds like and what it opens. JJ asked for a secret in each place that opens something once
you find how to sound it. Part two has most of this in two tables. Here it is as one shape.

**One land is one idea, held in one instrument, with one phrase it can't finish, on one river.**

- **The idea is the land's distance from the Garden.** A land a fifth away is about what a fifth
  is. This is exact for some lands and loose for others, and the table says which.
- **The instrument is made of the land's own stuff, and everything in the land sounds like it.**
  Glass in the Glass Hills, reed in the Reed Mouths, bronze in the Bell Meadow. The engine already
  gives each thing a family of sound; a land is one family. Freeing a land's river gives that sound
  to Hum's band for good.
- **The phrase is JJ's secret.** Part one has a rule from Morgan's wasatch: while the lake is low, a
  land's own music ends "on almost-endings". So every land is already singing something it can't
  finish. Its wonders each hold one piece of how it ends; part two calls those pieces figures.
  Sound the whole phrase home on the great instrument and the river runs.
- **Nothing tells you the phrase.** You hear the land start it, over and over. That is the clue.
- **The secrets themselves are not written here.** The Garden's is above. The other eleven are
  music, and they are for Morgan and JJ to write if they want them, or for me when each land is
  built.

| land | from the Garden | great instrument | its one idea | how exact |
|---|---|---|---|---|
| C, the Garden | home | the Spigot, a shut pipe | time kept | exact: a beat is the note |
| G, the Alfalfa | a fifth up | the Wind Harp | what is inside one note | exact: the fifth is the first new overtone |
| F, the Porch | a fifth down | the Guitar | what is underneath | exact: a fourth is a fifth turned over |
| D, the Glass Hills | a step up | the Armonica | a note held over a change | close: a held note settles by step |
| B♭, the Reed Mouths | a step down | the Mouth Organ | the ground under everything | loose |
| A, the Bell Meadow | a sixth up | the Belfry | the two thirds, sad and sweet | exact: A is under the Garden |
| E♭, the Rain Steps | a small third up | the Cistern | the echo: a slow tune is a chord | loose |
| E, the Highway | a third up | the Looper | layers | loose |
| A♭, Verbena Hollow | a third down | the Music Box | writing it down | loose |
| B, the Chrome Nave | a half step under | the Organ | building a voice | loose |
| D♭, the Aster Steps | a half step over | the Bell Jar | silence, and the half step | exact |
| F♯, the Seam | half the octave | the Piano and its Metronome | the grid | exact: only the grid halves an octave |

The instruments and the ideas are part two's, which took the instruments from the notebook. What is
new is the spigot, the rule that a land sounds like its instrument, and JJ's phrase.

### The river and the island

- **A river runs because time was kept.** That is true of the first one, and it is the reading of
  the rest. "The river of time" was Morgan's phrase before any of this.
- **The island is where you call the day home,** and now that is its pulse as well as its note. A
  day in G moves at 91.98, and the Garden, visited that day, floats under it at two for its three.
- **The lake is where the pulses meet.** Each river brings its land's pulse to the water. With all
  twelve running they never come round together, by the comma. That is the ending's question, heard
  as rhythm. (How it is shown is a proposal: the lake's own ripples.)

## The hands, as they stand

One thing in the hands had changed before this part was written, and it stays.

- **The left triggers go round the ring you are on, cell to cell.** L2 goes a fifth sharpward and L1
  a fifth flatward, through all twelve cells of that ring. Part two had them walk the day's own ring
  of seven. Morgan's try-out takes showed him pressing past the three chords 24 times, and he agreed
  with an earlier session that the triggers should go round the wheel as it is drawn.
- **Up and down on the D-pad go under and come back up,** and so does clicking the left stick. Hands
  decide which stays.
- **Left and right on the D-pad are kept for who sings with you** (part one), which is not built.
  The build of 2026-11-27 put a choice of open fifths, triads and a low root there, and it is still
  there on 2026-12-05; it comes off when the Garden is rebuilt. Whether a chord has its third is not
  a choice: it is whether Hum has found it, and the build already holds to that.
- **Every way home is read from the chords' roots.** A root that falls a fifth is a step of the long
  way home, wherever it happens. Going under is not a way home.

## What this changes

In parts one to three, each marked where it stands:

- `the-game.md`, "The first hour": steps 6 and 7. The well is not by a stopped hose; the third
  comes with the water; the knots open nothing.
- `the-game.md`, "The lake, the ice and the rivers": the Garden's river is stopped at the spigot.
- `the-game.md`, "What grows": the third is found in the pipe, and its other face under the Garden.
- `the-game.md`, "The hands": the triggers go cell to cell again, as it first said.
- `the-depths.md`, "Hum's body keeps time": Drip at 88 to 90 becomes the pulses above.
- `the-depths.md`, "The great instruments": the Hose becomes the Spigot.

In the build, as it stood on 2026-12-05:

- **The speed that follows Hum's legs, and the windows on a grid of sixteenths,** are replaced by
  this part.
- **The clay pot** came from the notebook's twelfth Garden wonder: "The pot. A hollow has one note,
  and a bigger hollow has a lower one." Another model built it fourteen metres long beside the
  crossing. It leaves the crossing. The wonder is still true and can come back at its own size.
- **The arch of stones, the bridge that shuts for six seconds and the perch that rises for eight**
  go. A thing in this world answers the chord that is under it now. It does not answer a timer.
- **The hose** leaves the Garden's score. The spigot moves to a rise.
- **A new game begins in open fifths.**
- **What stays from that work:** the leaf on the puddle, the run, the high landing, firm and soft
  footing, the fork as a tune, both candidates for Hum's body in the dark cells, Drip sent with the
  right stick, and the bench.

## What is sure, and what is still a bet

| this part rests on | what there is so far | what would settle it |
|---|---|---|
| a pulse that changes with the chord, over a day's pulse that never moves, feels like harmony and not like a broken clock | nothing | Drip ticking the chord's pulse on the three chords, on the bench beside one steady tick |
| 61.32 is a good pulse for the Garden | his hands liked 72 and 90; 91.98 is the lean's | both anchors on the bench |
| Drip's busyness reads as how far from home you are | nothing | the same, with the six chords |
| a release that always rings, coloured by where it falls, is better than windows | his own sentence asks for it | the two side by side |
| working a pipe with lift and home, in time, is a good first goal | the gesture that ends it is tested: letting go on the tick "felt like landing" | the spigot as a try-out |
| the third arriving with the water is the right first event | open fifths: "ANCIENT AND STRONG YES" | his ears, at the spigot |
| the cave's pools showing yesterday is worth going down for | nothing | the first evening's take played back under the Garden |
| a land that sounds like its instrument, with a phrase it can't finish, is a good shape for twelve | paper only | the Garden whole, then one more |

## Mine, his, and JJ's

- **Morgan's:** the spigot in place of the hose, raised, off for a reason nobody gives, and opened
  by mastering rhythm; Drip answering how dissonant or complex a moment is; a concept for each
  land; a great instrument that decides a land's sounds and what it opens; the river of time; his
  opening. And, as always: the name of the game; who the vine is, who sat on the pool's edge and in
  the chair; who first sings the third with Hum; the odd and even passage.
- **JJ's:** a secret melody or progression in each place that opens something when you find how to
  sound it.
- **Mine, under his grant of 2026-12-05:** calling home at three sizes; a beat as a note slowed
  down, and every number that follows from it; Drip ticking a thing's pulse against the day's; the
  release that always rings; the pipe worked by the chords, and its ladder; the groove as the
  channel; the third's two faces; the pools that keep yesterday; the land's unfinished phrase as
  JJ's secret; what leaves the build.

## The arithmetic

Checked by `game/src/music/direction.zig` (tests named "the-pulse").

- **The Garden's note** is 261.63 Hz in the build (`game/src/world/land.zig`). Divided by 256 it is
  1.02199 a second: 61.32 a minute, a beat of 0.9785 s.
- **The six chords of a day in C:** 61.32 × 3/2 = 91.98; × 4/3 = 81.76; × 5/4 = 76.65; × 5/3 =
  102.20; × 10/9 = 68.13.
- **The lands,** each × 3/2 or × 2/3 from the last, folded between 60 and 120: 61.32, 91.98, 68.98,
  103.48, 77.61, 116.41, 87.31 sharpward; 81.76, 109.01, 72.68, 96.90, 64.60, 86.13 flatward.
- **The gap:** 87.31 / 86.13 = 531441 / 524288 = 1.013643, the comma of 23.460 cents. Of a beat of
  978.5 ms that is 13.35 ms. Two pulses that far apart meet every 1 / 0.013643 = 73.3 beats.
- **The same E, two ways:** 77.61 by fifths and 76.65 by the pure third, 81/80 apart (21.506 cents).
- **Hum's body:** two thirds of 0.9785 s is 0.6523 s (his jump is 0.68 s today,
  `game/src/world/world.zig`); three halves of that is 0.9785 s. Halves of the beat are 122.64 a
  minute and thirds are 183.96.
- **A shut pipe:** its overtones are 1, 3 and 5 times its lowest. Three is an octave and 701.955
  cents. Five is two octaves and 386.314 cents.
- **The other anchor:** 72 a minute × 256 / 60 = 307.2 Hz, which is not the Garden's note. 90 / 72 =
  5/4.

## Sources

For Tears of the Kingdom and Breath of the Wild, read 2026-12-05 through a search engine's
summaries, not the pages themselves, and not heard:

- Nintendo, "Ask the Developer", The Legend of Zelda: Tears of the Kingdom:
  <https://www.nintendo.com/sg/interview/totk/>
- Zelda Dungeon, "Storytelling Through Sound: Tears of the Kingdom's Dynamic Soundtrack":
  <https://zeldadungeon.net/?p=214826>
- Zelda Dungeon, on the composer Masato Ohashi:
  <https://www.zeldadungeon.net/tears-of-the-kingdom-composer-masato-ohashi-discusses-the-challenges-and-joys-of-creating-the-games-soundtrack/>
- Zelda Dungeon, "A Close Look at the Calming Daytime Riding Music":
  <https://www.zeldadungeon.net/?p=145220>
- Dazed, on the two soundtracks:
  <https://www.dazeddigital.com/music/article/59874/1/legend-of-zelda-soundtrack-breath-of-the-wild-sequel>
- TechRaptor, "Underappreciated achievements in Breath of the Wild's soundtrack":
  <https://techraptor.net/gaming/features/underappreciated-achievements-in-breath-of-wild-soundtrack>
- The Mary Sue, on the falling theme:
  <https://www.themarysue.com/tears-of-the-kingdoms-newest-piano-motif-does-not-disappoint/>

That a pipe closed at one end sounds only its odd overtones, and that a tick sped up becomes a tone,
are general acoustics.
