# Mount Rushmore — plan

A web game for kylestbl.com/mount-rushmore. Pick a topic, drag four answers onto the
mountain, and the presidents judge you. Save the result as a postcard.

Living document: updated as phases finish. Each phase starts only on Kyle's go-ahead.

## Decisions so far

- **One Rive file**, built locally with the Rive CLI, main artboard `Game`, view model `GameVM`.
- **Rive does the fun parts**: mountain, presidents, bubbles, drag and drop, slots, postcard art.
- **The web page does the plain parts**: topic dropdown, save dialog (name field, size
  buttons, preview), PNG download. It talks to the game only through `GameVM`.
- **Slots are equal.** Four unranked answers, not tied to a president.
- **Reactions are random**, not tied to the answer: a weighted mix of nothing, small, big,
  and multi-president bits. They can aim at the slot that was just filled.
- **Desktop first.** The answer pool is wrapped rows of bubbles that scroll.
- **Used bubbles leave the pool** and the row closes up; the X on a placed answer sends it back.
- **Topics**: US States (50) first. Two more later, lists from Kyle.
- **Look**: kylestbl.com/style — Cooper Hewitt headings, IBM Plex Sans Condensed body,
  bubble colors `#FA9E58 #F9EA60 #FA6E64 #FA96C8`, page `#F8F2ED`, panels `#FFF0B3`,
  ink `#1D1D1D`, 1px border, 26px radius, inset bottom shadow.
- **Art**: started as `mount-rushmore-rig-v3.svg` (2000×1000; deleted 2026-12-06, in the git history), converted with `rive svg` and rigged by Claude,
  refined by Kyle in the editor.

## Structure

The Rive project is the `game/` folder. Preview it with `rive game`.

| Piece | File | Job |
|---|---|---|
| `Game` + `GameVM` | `game.rml`, `data.rml` | main artboard: heading, mountain, the slot and pool areas. `GameVM` holds `topicIndex` and `reset` (set by the page) and `topicTitle`, `filledCount`, `countLabel`, `isFull`, `answer1`–`answer4` (written by the game) |
| Director | `scripts/director.luau` | layout script on `Game`: makes the Bubble and Slot instances, lays out the pool, runs drag and drop |
| `Bubble` + `BubbleVM` | `bubble.rml` | component: `label`, and `state` (idle, hover, grabbed, overSlot, placed) driving its state machine |
| `Slot` + `SlotVM` | `slot.rml` | component: `state` (empty, target, filled) driving its state machine; X to remove |
| rules | `scripts/rules.luau` | place, swap, replace, remove, full |
| flow | `scripts/flow.luau` | wrapping rows and scroll limits |
| spring | `scripts/spring.luau` | the damped spring behind every bubble move |
| topics | `scripts/topics.luau` | answer lists per topic |
| picker | `scripts/picker.luau` | which presidents react to an answer landing, and how |
| tests | `tests/*_test.luau` | 83 cases, run with `rive game --test` |
| fonts, scripts list | `assets.rml`, font files beside it | |
| `Mountain` + `MountainVM`, `PresidentVM` | `mountain.rml`, `data.rml` | the rigged presidents; eyes driven through `GameVM.mountain` |
| faces | `scripts/faces.luau` | where each president's eyes point to look at something |
| Save picture | Framer code file `MountRushmoreSave.tsx`, not in this repo | drawn on a canvas by the page; there is no `Postcard` artboard |

How it plays now: drag a bubble onto a slot, or click it to send it to the first empty
slot. Drop on a taken slot to replace; drag between slots to swap. The X, or dragging a
placed bubble back to the pool, removes it. Mouse wheel scrolls the pool.

## Phases

### 0 — Setup (done)
Git repo, `rive create`, fonts and palette in, read the CLI docs for scripting, pointer
events, components and data binding. **Done when:** an empty `Game` artboard previews with `rive .`.

### 1 — Playable greybox (done)
Plain boxes. 50 states in scrolling rows, four slots, drag to place, drag onto a filled slot
to swap, X to remove, topic name, a grey mountain placeholder. Game rules covered by tests.
**Done when:** Kyle can play a full round in the preview.

### 2 — Feel (done)
Built so far: bubbles keep one of three colours; a placed bubble grows to become the answer
box (20px corners, 25px label, X in its corner) and the empty slot shows again when it is
dragged away; inner shadows on bubbles and the pool; spring motion for dragging (stretch
along the direction of travel), landing (pop), returning home, and rows closing up; slots
swell while a bubble is held over them. The feel numbers are the `FEEL_*`, `SCALE_*`,
`POP_*` and `STRETCH_*` constants at the top of `scripts/director.luau`.

Later tweaks: pool rows are fixed for the whole game, so taking an answer only slides the
ones to its right in that row. Placing is a short throw: a bubble held over a slot lifts,
letting go strikes at once, and the impact bursts it open, wobbles it and shakes the other
slots. A dropped-on answer is knocked out on impact. A bubble can be caught mid-throw.

Original scope:
Bubble stretches as it is pulled out of its row, row closes up, slot reacts as the bubble
hovers, satisfying snap into place, removed bubble pops back into its row. Styled to the site.
**Done when:** dragging feels good to Kyle. This is the phase most likely to need rounds of feedback.

### 3 — Presidents (done; pushed to Rive 2026-11-28)
Built: `game/mountain.rml`, the `Mountain` component, converted once from the SVG with
`rive svg` and then rigged. It is hand-edited source from here on; do not re-convert.
Each president (`washington`, `jefferson`, `roosevelt`, `lincoln`) is a node that pivots
at the base of his face, with its eye clips inside it so they follow a tilt. Per eye: a
`-look` node moved by data, the `-pupil` inside it free for animations, and a `-lid` that
slides down 30 to close. Brows, mouth and nose carry ids for keying. Each president blinks
on his own idle layer. `MountainVM` holds one `PresidentVM` (`lookX`, `lookY`) per
president and hangs off `GameVM.mountain`; the director uses it to make their eyes follow
the mouse, or a bubble while it is dragged or thrown (`scripts/faces.luau`).

Since then: the presidents sit in a `cast` node that enlarges them 18% and lowers them
(`Faces.CAST_*` in `scripts/faces.luau` must match it). Eye-following is occasional: every
1.8 to 4.5 seconds they re-decide who is watching, usually nobody or one, sometimes two.
Each president has five reactions as timeline animations in `mountain.rml`: Brow Raise,
Side Eye, Head Shake, Eye Roll, Whoa (which shows a hidden `-mouth-o` shape). Setting
`PresidentVM.reaction` to 1..5 plays one from the idle state. As a stand-in for phase 4,
one or two random presidents play a random reaction when an answer lands. The game's
`NestedStateMachine` under `Mountain Art` is what runs the blinks and reactions in the game.

Layout tweaks: Lincoln and his rock are 12% larger and 15 nearer Roosevelt. They are two
nodes carrying the same move (`lincoln` and `lincoln-block`), because Roosevelt draws
between them. The cast sits right and down so Washington clears the top left corner, and Lincoln's block runs off the right edge. The dark cliff behind Lincoln is its own group (`cliff-right`), 15% larger. The
`frame` is now one shape on top of the scene with a window cut in it. Idle loops are a
third longer, so blinks are a quarter less frequent.

Original scope:
Import the SVG, build one `President` component rigged for eyes, lids, brows, mouth and head
tilt, with idle blinks. Commit, then `rive push` so Kyle can adjust the rig in the editor.
**Done when:** all four faces can be posed from their view models.

### 4 — Reactions (done)
Built: all 20 animations are signed off (`ANIMATIONS.md`), and `scripts/picker.luau`
chooses what plays when an answer lands. Its rules are tables and constants at the top of
the file: 30% of landings get no reaction; who reacts is weighted by slot (`AFFINITY`:
Washington and Jefferson favour slots 1 and 2, Roosevelt and Lincoln 3 and 4; Washington
never reacts to slot 4, nor Lincoln to slot 1); whoever just reacted sits the next one
out, and presidents who have not reacted yet are preferred; which reaction plays is
weighted (`REACTION_WEIGHTS`: for every president the Brow Raise, Side Eye and Head Shake
are the likely ones, the Side Eye most of all, and his two special reactions together are
about one pick in eight: weights 3.5, 4.5, 3.5, 0.8, 0.8); the three everyday reactions can come round again in a round, but never the same kind
twice running and never the same one from the same president; each special reaction plays
at most once a round; if nobody can react without breaking that, the answer passes in
silence; a Side Eye always brings
in the neighbour it was built with; one reaction in ten that is not a Side Eye is followed
by a second president playing a different one, starting when the first is 80 to 90% through
(the animation lengths are in `Picker.REACTION_FRAMES`). Removing an answer gets no reaction, and neither
does moving a placed answer to another slot (swapping or reordering): only an answer coming
from the pool can. A new game or
topic starts the round over.

Idle behaviour was calmed on 2026-11-28: the idle loops are 1.75 times longer, so blinks
are that much rarer, and eye-following is re-decided every 3 to 7 seconds with nobody
watching three times in four. Picking an answer up makes them decide again at once, and
while it is dragged somebody watches 85% of the time (`Faces.watcherCount`).

Original scope:
A library of reactions (glance between two, eyebrow raise, eyes down plus head shake,
Roosevelt's "whoa", barely-a-blink, and more) and the picker that plays them on each answer.
Decide here whether removing an answer gets a reaction.
**Done when:** a round of four answers gets four varied reactions with no repeats.

### 5 — Topics and postcard (done)
Built 2026-12-02 to 2026-12-04: five topics in `scripts/topics.luau`, switched by
`GameVM.topicIndex`; American Presidents has reactions tied to the presidents' own names.
At 4 of 4 the counter is replaced by a Save bubble. The postcard is not a Rive artboard:
the page draws it (Framer code file `MountRushmoreSave.tsx`) from one of nine stills of
the mountain, the topic and the four answers, in four shapes. `HANDOFF.md` has the detail.

Original scope:
Topic switching resets the game. Filling four slots lights up the Save button. `Postcard`
artboard with a few posed variations and two sizes.
**Done when:** the postcard renders correctly for any four answers.

### 6 — Web page (done; live at kylestbl.com/mount-rushmore)
Built 2026-12-03 and 2026-12-04 in the Framer project "Portfolio Site 3": the game
component, the side panel with topic bubbles and Share, the Save panel with download, and
a Phone layout. The Framer code components are not in this repo. `HANDOFF.md` lists what
the page and the game exchange through `GameVM`, and how to put a new build on the page.

Original scope:
Page with the embedded game, topic dropdown, save dialog and PNG download. Signed build
(`--publish`), then into the Framer site with the nav link.
**Done when:** it works at kylestbl.com/mount-rushmore.

### 7 — Polish
Push/pull loop: Kyle refines art, timing and sound in the editor; Claude handles the
technical follow-ups. Always commit before a push or pull.

## Risks to check early

- **Signed builds on the web.** Scripts only run on the web from a `--publish` build, and that
  build is watermarked unless the workspace is on the Cadet plan or higher.
- **PNG export.** Assumed to be done by the page from the Rive canvas; confirmed in phase 5/6.
- **Framer embed.** Needs a code component that loads the `.riv` and reaches `GameVM`.
- **Push/pull has no conflict resolution.** One side works at a time; pull overwrites local files.
