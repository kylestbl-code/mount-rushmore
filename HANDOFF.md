# Mount Rushmore — handoff

Last updated 2026-11-28, for a new Claude Code session in this folder that has none of the
earlier conversation. Read this first, then `PLAN.md` and `ANIMATIONS.md`.

## What this is

A web game for kylestbl.com/mount-rushmore. Pick a topic, drag four answers out of a pool
onto four slots under Mount Rushmore, and the four presidents react. It is one Rive file,
built locally with the Rive CLI. The Rive project is the `game/` folder.

## Where things stand

| Phase (see `PLAN.md`) | State |
|---|---|
| 0 Setup, 1 Greybox, 2 Feel | Done |
| 3 Presidents (rig) | Done, and pushed to Rive |
| 4 Reactions | Done: all 20 animations signed off, and the picker that plays them is built, tuned with Kyle and committed |
| 5 Topics and postcard, 6 Web page, 7 Polish | Not started |

Everything is committed (nothing has been pushed to a git remote). `rive game --verify`
gives 0 errors and `rive game --test` passes 77 tests.

### What is happening right now

**The project was pushed to Rive on 2026-11-28, and Kyle is about to make art changes in
the Rive editor.** The file is `mount-rushmore` (id 2759694) in his Personal Files; the
link is in `game/rive.yaml`. Kyle opened it and said it looks correct.

Kyle's art list for the editor:

- Draw the right half of Roosevelt's hair. Only the left half (`roosevelt-hair-l`) and the
  sideburn exist; the right of his head is bare on purpose until he draws it.
- Slightly adjust the heads' sizes and positions, using the `<name>-group` nodes. He does
  not plan to make any head smaller.

**The editor file and the local `.rml` files are two copies, and nothing merges them.**
Only one side should be edited at a time. Right now the editor side is Kyle's. So:

- Do not `rive push` while Kyle has unpulled changes in the editor: a push overwrites them.
- When Kyle says his art changes are done: commit, then `rive pull --yes`, then verify,
  test and commit again. A pull writes the whole scene into one markup file and this
  project has six (`assets`, `bubble`, `data`, `game`, `mountain`, `slot`), so expect the
  first pull to change the file layout. That has not been tried yet.
- After the pull, update each moved head's eye position in `scripts/faces.luau`
  (`Faces.list`, and `Faces.CAST_*` if the `cast` node changed), or the eyes aim wrong.
- `rive login` does not persist between terminal windows on this machine. Claude cannot
  sign in; ask Kyle to run `rive login` before a push or pull. Check with `rive workspace`.
- The first push renumbered every id, so ids quoted in older commit messages no longer
  match. Look things up by name.

**The Rive editor's MCP server** was added to Claude Code for this project on 2026-11-28
(`claude mcp add --transport http rive http://127.0.0.1:9791/mcp`), and this new session
was started so its tools would load. It only works while the Rive desktop app is open.
Nobody has used it yet, so find out what it can do before relying on it. It edits the
editor's copy, so the two-copies rule above applies to it as well.

### What comes next, after the art pass

Kyle's rough thoughts on the page layout (2026-11-28), not decided and not built:

- The `0 / 4` counter might animate into the Save button, but it is too far from the heads,
  especially on a wide page.
- The answer list can be much wider than the heads on a wide page; he is considering a
  maximum width.
- A side panel, left or right, with a vertical stack of topic buttons: click "50 States" to
  load that game.

Claude's suggestions, which Kyle has not answered: one centred column with a shared
maximum width for the mountain, slots and list; the counter attached to the slots row;
the topic stack on the left, becoming a row above the game on a narrow page.

After that, `PLAN.md` phases 5 (topics and postcard) and 6 (web page). Only the US States
topic exists; Kyle will supply two more lists.

### Art and behaviour added since the animation review

All recorded at the top of `ANIMATIONS.md`:

- Washington's reaction 4 is a Surprise and his reaction 5 is a Grin (with new grin, teeth
  and dimple shapes). Roosevelt's reaction 5 is his own "oh lawd". The numbers no longer
  mean the same thing on every president.
- Washington's brows are arched. Jefferson has a small crease under his mouth, a middle
  part in his hair, and shorter hair on the right with a darker tip.
- Roosevelt moved 8 to the right. His hair was redrawn as a short left half with a middle
  part, plus a curved sideburn on the left of his face.
- Cast shadows: Washington's on Jefferson, Jefferson's on Roosevelt, each also on the rock
  between them. Roosevelt's jaw shadow lies on the mountain and turns with his head.
- A two-tone rock between Jefferson and Roosevelt (`static-mid`) exists but is hidden
  (opacity 0). Kyle chose the shadow instead. It is kept, not deleted.
- Idle behaviour is calmer: blinks are rarer, and the presidents mostly look straight
  ahead until an answer is picked up.

## Setting up the other computer

1. Download the whole folder, **including the hidden `.git` folder**. `game/build/` is
   not needed (it is ignored by git and only holds test captures).
2. Install the Rive CLI. In PowerShell:
   ```powershell
   irm https://releases.rive.app/cli/install.ps1 | iex
   ```
   Open a new terminal, then check it and sign in:
   ```powershell
   rive doctor
   rive login
   ```
   This was built with CLI 1.11.0; it needs at least 1.9.2 (`rive update`). If `rive` is not found from a shell, it lives at
   `~/.rive/bin/rive` (`rive.exe` on Windows).
3. Check the project builds and the tests pass, from the project root:
   ```powershell
   rive game --verify
   rive game --test
   ```
   Expect 0 errors and 77 tests passed.
4. Open the preview to play it:
   ```powershell
   rive game
   ```

Git identity: commits here are authored as Kyle Stiebel with his Gmail address, set for
this repository only (in `.git/config`, so it travels with the folder).

## How Kyle and Claude have been working

- **One animation at a time.** Claude loops it in a preview window, describes what it does
  in a small timing table, and gives its own honest notes. Kyle replies with changes.
  Claude applies them, re-captures, and reports. When Kyle says it is done, Claude marks
  it Done in `ANIMATIONS.md` and commits.
- **Kyle judges in motion; Claude only sees stills.** Do not argue with what Kyle sees
  moving. Claude was wrong once claiming a mouth tilt "cancelled out" from the numbers.
- **Ask when a note is ambiguous** (a single quick question), do not guess on timing words.
- **Commit only when Kyle signs something off** or asks. Never `rive push` or `rive pull`
  unless Kyle asks; commit first when he does, because a pull overwrites local files.
- **Never commit with a test failing.** Check that the test run says every test passed
  before committing. Claude once committed with one failing because a chained command
  carried on; the failure turned out to be a real flaw.
- **For art, Kyle often gives reference images. Use their essence, do not copy them.** He
  usually wants one small change at a time and will say "done, next" or "commit".
- **When Kyle asks for options or a recommendation, give them and wait.** Do not build
  ahead of his answer.
- **Kyle's priority:** something that works, fairly quickly, and shows off Rive. Plain UI
  such as the topic dropdown does not need to be built in Rive.
- Kyle is a motion designer. He will refine art and timing himself in the Rive editor later.

### The review loop

`tools/review.sh` opens the preview and replays a reaction every four seconds, with the
presidents' idle eye movement switched off:

```bash
tools/review.sh roosevelt 1
tools/review.sh lincoln 2 roosevelt 2    # a pair
```

Reactions are numbered 1 Brow Raise, 2 Side Eye, 3 Head Shake, 4 Eye Roll (Washington:
Surprise), 5 Whoa (Washington: Grin; Roosevelt: "oh lawd"). The window rebuilds on every
save and keeps looping. The script's header says how to switch what is looping. It has
been used throughout and works. It switches reactions and eye movement off between
loops, so to play the real game, close it and run `rive game` instead. Closing the
terminal that started a preview closes the preview.

To check work without a window, drive it headless. Example: play Roosevelt's Brow Raise
on the Mountain artboard and capture a frame 30 frames in:

```bash
printf 'artboard Mountain\nadvance 5\ndata roosevelt/reaction=1\nadvance 3\ndata roosevelt/reaction=0\nadvance 30\nscreenshot game/build/check.png\nquit\n' | rive game --commands
```

From the Game artboard the same property is `mountain/roosevelt/reaction`.

Other things that proved useful:

- **Headless runs use a fixed random seed**, so the same commands give the same result
  every time. The real window seeds from the clock.
- **To prove an edit changed nothing visible**, render a set of frames before and after
  and compare the files byte for byte. This is how the regrouping was checked.
- **To play the game headless**, set `viewport 1280x860`, then `pointer click@x,y` on an
  answer (it flies to the first empty slot) or `pointer drag@x,y>x,y`; `data-dump <file>`
  writes the view model, where each president's `reaction` shows what fired;
  `data reset=true` starts a new round.

### Editing animations

Animations are plain keyframes in `game/mountain.rml`, hand-edited. `tools/anim_lib.py` is
a small helper Claude used to rewrite one animation's keys from a short Python snippet
(run from inside `game/`). It edits the file in place; it is an editing aid, not a
generator, and the `.rml` is the source of truth. `game/AGENTS.md` has the Rive CLI's own
rules for agents: look types up with `rive schema`, read `rive docs <topic>`, run
`--verify` and `rive inspect . --summary` after every edit.

## How the project is put together

`PLAN.md` has the full table. The short version:

| File | What it holds |
|---|---|
| `game/game.rml` | `Game` artboard: heading, the Mountain, slot and pool areas, and the Director script in an overlay |
| `game/mountain.rml` | `Mountain` component: the rigged presidents and every animation |
| `game/bubble.rml`, `game/slot.rml` | The answer bubble and answer slot components |
| `game/data.rml` | View models: `GameVM`, `MountainVM`, `PresidentVM`, `BubbleVM`, `SlotVM` |
| `game/assets.rml` | Fonts, script list, component list |
| `game/scripts/director.luau` | Runs the game: bubbles, drag and drop, the throw, gaze, landing reactions |
| `game/scripts/rules.luau`, `flow.luau`, `spring.luau`, `faces.luau`, `topics.luau` | Game rules, pool rows, spring motion, where eyes point, answer lists |
| `game/scripts/picker.luau` | Which presidents react when an answer lands, and how. Its rules are tables and constants at the top of the file |
| `game/tests/` | 77 unit tests |

Things that are easy to break:

- **`mountain.rml` was converted once from the SVG and rigged by one-off scripts. Never
  re-convert it.** It is hand-edited source now.
- **`Faces.CAST_*` and every eye position in `scripts/faces.luau` must match
  `mountain.rml`**: the `cast` node, and where each president's eyes end up after his
  group's transform. If the presidents are moved or resized in the editor, the
  eye-following will aim wrong until these are updated.
- **Each president has a `<name>-group` node for moving and resizing him in the editor**
  (added 2026-11-28). Transform the group, never the head node inside it: the animations
  key the head node's position. Washington's group also holds his lapels, neck, chin shadow
  and chest; Lincoln's holds his head and his rock (`lincoln-block`), which a `DrawRules`
  keeps drawing behind Roosevelt.
- **Each shadow follows the group of the president it belongs to, but not his animation.**
  Each group holds a `<name>-shadow-anchor`; a shadow is pinned to one with a
  `TransformConstraint`. Washington's anchor carries his shadow on Jefferson and on the rock;
  Jefferson's carries his shadow on Roosevelt and on the rock, and his own jaw shadow;
  Roosevelt's carries his jaw shadow, which also turns with his head.
- **If a reaction animation's length changes, update `Picker.REACTION_FRAMES`** in
  `scripts/picker.luau`, which times the second half of a double reaction.
- **After any president is moved or resized, `scripts/faces.luau` needs his new eye
  position**, or his eyes will aim wrong.
- **The `NestedStateMachine` under `Mountain Art` in `game.rml` is what makes blinks and
  reactions play inside the game.** Without it they only play on the Mountain artboard alone.
- **Reactions are triggered by setting `PresidentVM.reaction` to 1..5 and back to 0.** The
  director holds it for 0.25s. A reaction only starts from the idle state.
- **Module names are file paths:** `require('scripts/rules')`. A module must be declared in
  `assets.rml` above any script that requires it.
- **A script-driven file needs a signed build for the web** (`rive game --publish`), and
  that build is watermarked unless the Rive workspace is on the Cadet plan or higher.

## Rig vocabulary (names in `mountain.rml`)

Per president (`washington`, `jefferson`, `roosevelt`, `lincoln`):

- `<name>`: the head, pivoting at the base of the face.
- `<name>-features`: brows, eyes, nose, mouth as one group. Sliding it sideways while the
  head tilts the other way reads as the head turning.
- `<name>-eye-l` / `-r` (viewer's left and right), each holding `-open` (the normal eye:
  socket, eyeball, lid, pupil) and `-squint` (a > or < mark, hidden except in Whoa).
- `<name>-eye-l-look`: moved by the game for eye-following. `-pupil` inside it is free for
  animations. `-lid` slides down to close the eye.
- `<name>-brow-l` / `-r`, `<name>-mouth`, `<name>-mouth-o` (pursed lips, hidden), `<name>-nose`.
- Lincoln's mouth has three points (`lincoln-mouth-corner-l`, `-bend`, `-corner-r`).
  Roosevelt's mustache has six named points across its middle.

## What Kyle has already decided about the animations

So these do not need re-litigating on the other presidents:

- **Head Shake** is a quick "nope": features slide side to side in swings that get smaller
  and quicker, with a bigger, slower first swing. Not a rocking tilt. Eyes and brows only
  ride along.
- **Eye Roll:** snap to the start, a short gather, one smooth arc, a quick return, a blink
  as the pupils arrive. Brows barely move. No heavy lids, no head drop, no mouth movement.
- **Whoa** follows a reference GIF Kyle supplied: a wince and an "ooh". > < marks replace
  the eyes (one eye shape or the other, never both), eyes and brows squeeze inward, lips
  purse with no visible swap, a small head recoil. No smile.
- **Side Eye** is built in pairs (Lincoln then Roosevelt; Washington then Jefferson). The
  head rotation spans the whole 2.4s and is first to move and last to stop; its return uses
  the ease `0.7, 0, 0.3, 1`; a slow return is intentional.
- **Smiles did not work** on Lincoln or Roosevelt and were removed. Roosevelt's mustache
  tipping over (cockeyed is fine) is his reaction instead. A mustache "chuckle" hop was
  tried and removed.
- **Brow arch:** Washington's brows are arched and Kyle likes them. Jefferson's were tried
  arched and Kyle prefers them flat. Roosevelt's are unchanged.
- **Since the review, each president's reactions have their own character**, so the
  shared descriptions above are the starting point, not the final word. `ANIMATIONS.md`
  has what each one actually does and what was tried and removed.
- **Parked:** paired "interaction" animations beyond the Side Eyes, and
  `Lincoln Brow Raise Down` (eyes down at the answer below him), which nothing plays yet.

## What Kyle has decided about the reaction picker

All of these are settings at the top of `scripts/picker.luau`:

- Something happens on 70% of landings; the rest get nothing.
- Who reacts is weighted by slot. Washington and Jefferson favour slots 1 and 2, Roosevelt
  and Lincoln 3 and 4. Washington never reacts to slot 4, and Lincoln never to slot 1.
- Brow Raise, Side Eye and Head Shake are the everyday reactions; reactions 4 and 5 are
  special and rare. Kyle asked for Side Eyes slightly more often and specials slightly
  less: the weights are 3.5, 4.5, 3.5, 0.8, 0.8.
- A Side Eye is always shared with the neighbour it was built with.
- About one reaction in ten is a double: a second president follows with a different
  reaction, starting when the first is 80 to 90% through. Never with a Side Eye. Kyle did
  not want the two playing at the same moment.
- Everyday reactions may repeat within a round, but never twice running; each special
  plays at most once a round.
- Removing an answer never gets a reaction. Neither does moving a placed answer to
  another slot. Only an answer coming from the pool can.

## Open questions for later phases

- The page layout: see "What comes next" near the top.
- Whether the topic picker is drawn in Rive or is a web control on the page is undecided.
- Only the US States topic exists. Kyle will supply two more lists.
- Rebalancing pool rows for topics with few answers is not built.
- Parked from the rig: `Lincoln Brow Raise Down`, which nothing plays.
