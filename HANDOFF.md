# Mount Rushmore — handoff

Written 2026-11-25 to continue this project on another computer, with a new Claude Code
session that has none of this conversation. Read this first, then `PLAN.md` and
`ANIMATIONS.md`.

## What this is

A web game for kylestbl.com/mount-rushmore. Pick a topic, drag four answers out of a pool
onto four slots under Mount Rushmore, and the four presidents react. It is one Rive file,
built locally with the Rive CLI. The Rive project is the `game/` folder.

## Where things stand

| Phase (see `PLAN.md`) | State |
|---|---|
| 0 Setup, 1 Greybox, 2 Feel | Done |
| 3 Presidents (rig) | Built. Never pushed to Rive, so Kyle has not seen it in the editor |
| 4 Reactions | All 20 animations signed off. The picker (`scripts/picker.luau`) is built and waiting on Kyle's review |
| 5 Topics and postcard, 6 Web page, 7 Polish | Not started |

**The animation review is finished** (2026-11-27). All five reactions for all four
presidents are Done in `ANIMATIONS.md`, which also records what each one does and what was
tried and removed. Two are no longer what their number suggests: Washington's reaction 4 is
a Surprise and his reaction 5 is a Grin.

Art changes made along the way, all noted at the top of `ANIMATIONS.md`: Washington's
arched brows, Jefferson's middle part and shorter hair on the right, a rock between
Jefferson and Roosevelt, Roosevelt moved 8 to the right, and Washington's static shadow
on Jefferson.

- **Still to do, from Kyle:** redo Roosevelt's hair (its left corner is now exposed).
- **Next:** not decided. Phase 4 proper (which president reacts to which answer) is the
  next unbuilt piece in `PLAN.md`.

Everything is committed. Nothing has been pushed to a git remote.

**Pushed to Rive on 2026-11-28**: file `mount-rushmore` (id 2759694) in Kyle's Personal
Files; the link is in `game/rive.yaml`. That first push wrote an id onto every element and
renumbered the existing ones, so ids quoted in older notes and commit messages no longer
match: look things up by name. Kyle is making art changes in the editor (Roosevelt's right
hair, head sizes and positions). Before pulling: commit. A pull writes the whole scene
into one markup file, and this project has six, so expect the first pull to change the
file layout; then update the eye positions in `scripts/faces.luau` for any head he moved.
`rive login` does not persist between terminal windows on this machine.

**The Rive editor's MCP server** was added to Claude Code for this project on 2026-11-28
(`claude mcp add --transport http rive http://127.0.0.1:9791/mcp`). It only works while
the Rive desktop app is open. With it, Claude can work in the open editor file directly.
The same rule applies as with push and pull: the editor file and the local `.rml` files
are two copies, so decide which one is being edited and bring the other up to date
(pull, or push) before switching.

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

Reactions are numbered 1 Brow Raise, 2 Side Eye, 3 Head Shake, 4 Eye Roll, 5 Whoa. The
window rebuilds on every save and keeps looping. The script's header says how to switch
what is looping. This script is a tidied copy of what was used; it has not itself been run.

To check work without a window, drive it headless. Example: play Roosevelt's Brow Raise
on the Mountain artboard and capture a frame 30 frames in:

```bash
printf 'artboard Mountain\nadvance 5\ndata roosevelt/reaction=1\nadvance 3\ndata roosevelt/reaction=0\nadvance 30\nscreenshot game/build/check.png\nquit\n' | rive game --commands
```

From the Game artboard the same property is `mountain/roosevelt/reaction`.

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
| `game/tests/` | 77 unit tests |

Things that are easy to break:

- **`mountain.rml` was converted once from the SVG and rigged by one-off scripts. Never
  re-convert it.** It is hand-edited source now.
- **`Faces.CAST_*` and Lincoln's eye position in `scripts/faces.luau` must match the
  `cast`, `lincoln` and `lincoln-block` nodes in `mountain.rml`.** If the presidents are
  moved or resized in the editor, the eye-following will aim wrong until these are updated.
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
- **Still wanted:** more arch in the brows of Washington, Jefferson and Roosevelt.
- **Parked:** paired "interaction" animations beyond the Side Eyes, and
  `Lincoln Brow Raise Down` (eyes down at the answer below him), which nothing plays yet.

## Open questions for later phases

- The topic text in the heading ("US States") becomes the dropdown button. Whether the
  dropdown itself is drawn in Rive or is a web control on the page is undecided.
- Only the US States topic exists. Kyle will supply two more lists.
- Phase 4 proper (which president reacts, how strongly, to which slot) is not built. Right
  now one or two random presidents play a random reaction when an answer lands.
- Rebalancing pool rows for topics with few answers is not built.
