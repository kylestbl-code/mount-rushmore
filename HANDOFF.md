# Mount Rushmore — handoff

Last updated 2026-12-06, for a new Claude Code session, possibly on another computer, that
has none of the earlier conversation. Read this first, then `PLAN.md` and `ANIMATIONS.md`.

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
| 5 Topics and postcard | Done: five topics, and Save produces a picture (drawn by the page, not by Rive) |
| 6 Web page | Done and live at kylestbl.com/mount-rushmore, with a nav link, its own title, description and share image. `QA.md` lists the checks Kyle has not run yet |
| 7 Polish | Not started |

Everything is committed and pushed to a private GitHub repository,
`https://github.com/kylestbl-code/mount-rushmore` (remote `origin`, branch `master`), since
2026-11-30. `rive game --verify` gives 0 errors and `rive game --test` passes 83 tests.

### What is happening right now

**The project is in refinement mode** (see "Two modes" below): the game is built, and
Kyle is refining art and timing. The Rive file is `mount-rushmore` (id 2759694) in his
Personal Files; the link is in `game/rive.yaml`.

**Last sync: a `rive push` on 2026-12-04** (commit `48051db`, Rive revision 50782642).
Local files, the editor file and GitHub matched at that point. Any work in the editor
since then, by Kyle or through the MCP server, puts the editor ahead: ask Kyle, or check
(see "Checking the editor file without pulling" below).

### Two modes: creation by CLI, refinement by MCP

Kyle set this on 2026-11-30.

- **Creation: local files and the Rive CLI.** Big changes: game flow, scripts, layout,
  new artboards or components, anything that needs the tests. Edit the `.rml` and
  `.luau` files, verify, test, commit, then `rive push` when Kyle asks.
- **Refinement: the Rive editor, through its MCP server.** Small changes to what already
  exists: art tweaks such as bringing in a shape Kyle drew, renaming, regrouping,
  restacking, or changing the easing of a reaction and applying it across several
  timelines. These go straight into the editor file, where Kyle is working, and touch
  only the objects named. Do not edit the local files and push for these.
- **If it is unclear which mode a request is, ask Kyle** before starting.
- **Checkpoints, not constant sync.** While refinement is going on, the editor is ahead
  and the local files and GitHub are behind; that is fine. At a checkpoint (Kyle says
  so): commit, `rive pull --yes`, verify, test, commit, and push to GitHub if he asks.
- **Switching from refinement back to creation starts with a pull.** A `rive push`
  replaces the whole editor file, so pushing before pulling would erase the refinement.

What the MCP server can do, checked 2026-11-30 from its tool definitions: draw freeform
shapes with exact curve handles and add points to a path (`path_editor`), rename,
reparent and restack objects, set properties, and read or change keyframes and their
easing (`animation_editor`). It can also render an artboard to a PNG (up to 1536 px on
the long edge). It has no SVG export; `tools/rml_to_svg.py` writes one from the local
files, so pull first if the editor is ahead. None of the editing tools has been used on
this project yet.

Kyle's art list for the editor:

- Done 2026-11-30: the right half of Roosevelt's hair (`roosevelt-hair-r`,
  `roosevelt-hair-r-shade`). Kyle drew it in Illustrator on an SVG export of the Mountain
  artboard (`tools/rml_to_svg.py` writes one). It was added to `mountain.rml` and pushed,
  before the two modes were agreed; a change like it now goes through the MCP server.
- Done 2026-12-01 and pushed to Rive: Kyle's second art pass,
  from `exports/Mountain-v2.svg` (drawn in Illustrator). All four heads moved and grew
  (applied on the `<name>-group` nodes; `scripts/faces.luau` eye positions updated to
  match), about 30 rock shapes were added, several rocks were reshaped, `rock-panel` was
  removed, the rock between Jefferson and Roosevelt (`static-mid`) is shown again with
  new art, and the sky is yellow with a pale beam (`sky-beam`). Names, groups and stacking
  follow the Rive file, not the SVG. The cast shadows stay pinned and clipped as before.
  Known differences from the SVG: strokes scale with the heads (Illustrator left them
  unscaled), and the corner rocks sit under the frame (the SVG has them over it).
- Tint, baked 2026-12-01: the art is no longer grey. `tools/bake_tint.py` holds the recipe
  Kyle chose (pink `#FA96C8` at 75% everywhere with the darks crushed slightly; Washington
  and his rocks plus blue `#469BCA` 15% and 6% darker; Jefferson, the rock in front of him
  and the strip beside Roosevelt plus red `#FA6E64` 20%; Lincoln and his rocks plus blue
  10%; sky `#FFC98A` with beam `#FFE2B8`; frame `#FFC98A`, which Kyle set in the Rive
  editor and was carried back here the same day). It reads the grey colours from
  `art/mountain-grey.rml` and writes tinted ones into `game/mountain.rml`, matched by id,
  so it can be re-run. **Change a grey colour in `art/mountain-grey.rml` and re-run the
  tool; do not edit colours in `game/mountain.rml` or the next run overwrites them.** A
  shape added later needs a copy in the grey file, or the tool lists it as not tinted.
  `tools/tint_svg.py` previews a recipe on an SVG export without touching the project.
  A tint changed in the Rive editor is not known to either tool: after a pull, copy the
  new grey art across before baking again.

**The editor file and the local `.rml` files are two copies, and nothing merges them.**
Only one side should be edited at a time. In refinement mode that side is the editor. So:

- Do not `rive push` while the editor has unpulled changes: a push overwrites them.
- At a checkpoint: commit, then `rive pull game --yes`, then verify, test and commit
  again. "What a pull will do" below says what to expect and what to fix up afterwards.
- After the pull, update each moved head's eye position in `scripts/faces.luau`
  (`Faces.list`, and `Faces.CAST_*` if the `cast` node changed), or the eyes aim wrong.
- `rive login` does not persist between terminal windows on this machine. Claude cannot
  sign in; ask Kyle to run `rive login` before a push or pull. Check with `rive workspace`.
- The first push renumbered every id, so ids quoted in older commit messages no longer
  match. Look things up by name.

**The Rive editor's MCP server** was added to Claude Code for this project on 2026-11-28
(`claude mcp add --transport http rive http://127.0.0.1:9791/mcp`). That setting is
stored per computer, so it has to be added again on any other machine. A session only
gets the tools if it starts after the server was added, and the server only answers
while the Rive desktop app is open; with the app closed it shows as failed to connect.
It dropped out for a few minutes after the 2026-11-30 push and came back on its own. It
edits the editor's copy, so the two-copies rule above applies to it as well.

### What a pull will do

First run for real on 2026-12-01. Expect this from every pull:

- **The six markup files stay six files.** No `scene.rml` is added; the scene goes into
  `assets.rml`.
- **Every comment in the `.rml` files is removed.** The comments in `mountain.rml` explain
  the groups, shadows, draw rule and hidden rock; after a pull, this file, `PLAN.md` and
  `ANIMATIONS.md` are the only record of that. Keep them up to date for that reason.
- **Almost every line changes.** The editor reorders attributes, drops values that equal
  the default (an animation of exactly 60 frames loses its `duration`), and rounds
  numbers differently (`1.18` comes back as `1.1799999`). So the diff of a pull cannot be
  read line by line. Compare what matters instead: which named elements exist, the
  transforms of the `<name>-group` nodes, the animation list. Then verify, run the
  tests, and compare renders.
- **The tests drop out of `assets.rml`.** The test scripts are deliberately not sent
  to the Rive file (`excludeFromRev` in `rive.yaml`), so the file's asset list has no
  entries for them. After every pull, put the five `tests/*_test.luau` lines back into
  `assets.rml` from the previous commit, then check `rive game --test` reports 78.
- **Fonts live at the top of `game/`, under the names the Rive file gives them**
  (`IBMPlexSansCondensed-Regular.ttf` and so on). The old `game/fonts/` folder was removed
  on 2026-12-01 so that a pull no longer leaves duplicates.
- A harmless difference: Jefferson's Whoa keys his mouth in two separate blocks locally,
  and the editor merges them into one.

### Checking the editor file without pulling

To see whether the editor file has changed, download it somewhere else. Never do this
inside the project folder:

```bash
cd <an empty scratch folder outside the project>
rive create remote_copy --from-remote-file=2759694
```

That writes a separate project from the editor file. Compare its `.rml` files with
`game/` by content, not by text (see above), then delete the scratch copy: it is linked
to the same Rive file, so a push from it would overwrite the editor file.

### What comes next, after the art pass

Kyle's rough thoughts on the page layout (2026-11-28), not decided and not built:

- The `0 / 4` counter might animate into the Save button, but it is too far from the heads,
  especially on a wide page.
  Design agreed 2026-12-02, not built: at 4 of 4 the two numbers smash into the slash (which
  becomes a `|`), the bubble widens and a pink SAVE appears; it presses in elastically on
  click. Removing an answer plays it backwards, about twice as fast, back to `3 / 4`. Save
  shows only while `isFull` is true and only takes clicks once fully shown.
  Motion reference: the Rive file Website Icons (id 2715279), artboard MailIcon, at 60 fps.
  - Pop-in ("Copied", the tooltip): scale x 0 → 103% at frame 19 → 98.5% at 32 → 100% at 48;
    scale y 0 → 110% at frame 10 → 96.2% at 19 → 102.6% at 32 → 100% at 48. Y leads x, so it
    stretches tall before it widens. First segments ease (0.3, 0, 0.5, 1) for x and
    (0.1, 0.6, 0.45, 1) for y; settles ease (0.4–0.5, 0, 0.5–0.6, 1), the last (0.4–0.5, 0, 0.2, 1).
    The box widens 12 → 72.5 over frames 0–23 with ease (0.25, 0.7, 0.35, 1), and a blur on
    the text clears over frames 5–23.
  - Pop-out ("Copied Out"): opacity 100 → 0 and a 2px drop over 10 frames, ease (0.4, 0, 0.8, 1).
  - Press ("Click"): scale 100 → 95% in one frame, then back to 100% by frame 25 on an elastic
    ease-out, amplitude 0.6, period 0.35.
  - Hover: scale 107%, in over 200ms with ease (0.063, 0.664, 0.468, 1), out over 150ms with
    ease (0.4, 0, 0.6, 1).
- The answer list can be much wider than the heads on a wide page; he is considering a
  maximum width.
- A side panel, left or right, with a vertical stack of topic buttons: click "50 States" to
  load that game.

Claude's suggestions, which Kyle has not answered: one centred column with a shared
maximum width for the mountain, slots and list; the counter attached to the slots row;
the topic stack on the left, becoming a row above the game on a narrow page.

Built and signed off 2026-12-02/03 (`game.rml`, `director.luau`):

- **Layout.** `Root` holds only `Main`: `ArtRow` > `Column` (`maxWidth="800"`: title with
  the counter at its right end, the mountain at 2:1, the slots) and below it `PoolArea`.
  Both bubbles fill the page width. The list inside `PoolArea` stops widening at
  `POOL_MAX_W` (1080) and sits centred, so the gap either side grows on a wide page. The
  four slots share the column width (`self.slotW`, at most `SLOT_W`). A placed label wraps
  between words only and shrinks to fit (`fitFontSize`). Settled answers are pinned to
  their slots, so resizing the window never leaves them behind. Kyle rejected: the counter
  on its own centred row, the list at the art's width, words breaking mid-word, and
  capping the bubbles themselves.
- **Save.** At 4 of 4, after a 5-frame pause, the counter is replaced by a pink SAVE bubble
  that pops in (`Save In C`; nothing in "4 / 4" itself animates, Kyle's choice over two
  earlier versions, which are deleted). `Save Out` plays when an answer is removed, and
  `Save Press` on a click. Save takes clicks `SAVE_READY` (0.3s) after the fourth answer.
  A feathered `Fill` needs `fillRule="clockwise"` or it draws nothing.
- **Topics.** Five in `topics.luau`: US States (50), Woodstock '99 Performers (49),
  American Presidents (45), Big Ten Schools (18), Fast Food Chains (50, the top 50 by
  gross sales). A topic can carry `cues`: reactions that always play when a named answer
  is placed from the list, instead of the random pick (`Picker.forced`). American
  Presidents uses them: George Washington → Washington's Grin; Thomas Jefferson →
  Jefferson's Whoa; Theodore Roosevelt → Washington and Jefferson share a Side Eye;
  Abraham Lincoln → Lincoln's Whoa, the only time it plays.

### What the page plugs into (embed prep, 2026-12-03)

The side panel that was in the Rive file for reference is gone; the page (Framer) owns
the title block, Share and the topic list. The page talks to the game through `GameVM`:

| Property | Direction | Use |
|---|---|---|
| `topicIndex` (number, 1 to 5) | page → game | Set it to start a new round on that topic |
| `reset` (trigger) | page → game | Start the current topic over |
| `fullHeight` (number) | game → page | The height the game needs to show the whole list. Set the embed to this height and the page scrolls instead of the list |
| `minListHeight` (number) | page → game | The least height the answer list is given in `fullHeight`, so a short topic (Big Ten) is not much shorter than the others. 0 means no minimum |
| `dragging` (boolean) | game → page | True while an answer is in the hand. The page uses it to decide whether a touch scrolls or drags |
| `cancelDrag` (trigger) | page → game | Puts back whatever is in the hand without placing it (the touch turned out to be a scroll) |
| `save` (trigger) | game → page | Fires when Save is pressed |
| `topicTitle`, `answer1` … `answer4` (strings) | game → page | What to save: read them when `save` fires |
| `isFull`, `filledCount` | game → page | Whether all four slots are filled |

`fullHeight` depends on the width (narrower means more rows), so the page must keep
listening to it. `images/lincoln-logo.png` is no longer in the Rive file; it stays in the
repo for the page to use.

### The Framer page (started 2026-12-03)

The page is `/mount-rushmore` in the Framer project "Portfolio Site 3". It does not use
Main Layout: it has the Top Nav bar component placed directly on it and no bottom bar.
Under the nav is the code component `MountRushmoreGame.tsx`, which:

- loads the Rive WebGL2 runtime (`@rive-app/webgl2@2.57.1`) from unpkg and plays the
  `Game` artboard with `Fit.Layout`, filling the page width;
- sets its own height from `fullHeight`, one frame after the game reports it (resizing
  inside the callback re-enters the runtime and overflows its stack);
- stays hidden until the game has drawn at its real height, then fades in over 0.25s.
  Kyle tried placeholder panels with a hard cut and preferred the fade;
- has a Topic control and an `onSave` event (topic and four answers); nothing is wired
  to either yet.

**Updating the game on the page.** A web runtime rejects unsigned scripts, so the file
must come from `rive game --publish` (signed, needs `rive login`), which writes
`game/build/mount-rushmore.riv`. Upload that to the Framer project and put its new URL in
the component's File field.

**Later the same day.**

- The game is flush: its own page margins are gone (Root padding is 1, so the panels'
  border stroke is not clipped). The margins and the gap to the side panel are on the
  `Game Row` stack in Framer, which Kyle capped at 1300 wide.
- The side panel is built in Framer beside the game: logo image, title, Share (no action
  yet) and the topic bubbles, a second code component `MountRushmoreTopics.tsx`. Clicking
  a bubble sends a window event, `mount-rushmore-topic` with `detail.topic`, and the game
  component listens for it.
- The game only takes the mouse wheel when its list actually moves, so the page scrolls
  with the cursor over the list.
- The game component resizes the canvas in the same frame the game draws (no flash of
  page colour on a topic change), and has controls for Min List (sets `minListHeight`,
  300 now), Fill Screen (never shorter than the window below it) and Topic Scroll
  (scroll to top on a topic change; off, Kyle did not like it).
- The nav logo's Rive animation is switched off site-wide with the Animate control on
  `RiveLogo.tsx`; it is not removed.

**Side panel pass (still 2026-12-03, Framer only; no game changes).**

- Topic bubbles (`MountRushmoreTopics.tsx`) were rebuilt after several tries. Every
  bubble is the same height in a fixed place, so gaps are even and nothing is pushed
  around. Only the clicked bubble springs (a scale, from its left edge, with a kick and
  overshoot); the one being left eases back, and colours never bounce. Animating font
  size or letting bubbles displace each other made the letters shake; do not go back to
  that. Controls: Height 40, Radius 12, Gap 10, Selected Grow 1.18.
- "Woodstock '99 Performers" is always two lines: a line break in a name in the Topics
  control splits it there. On one line it filled the panel and could not grow.
- Share is a code component, `MountRushmoreShare.tsx`: it copies the page's address and
  reads "Link Copied!" for 1.5s, hard cuts. The old Share layer is hidden in the panel,
  not deleted.
- The side panel waits for the game: the game component's Reveal With field names the
  layer (`Side Panel`) and hides it until the game shows, then both fade in. Renaming
  the layer means updating that field. The hiding rule must be set as raw HTML
  (`dangerouslySetInnerHTML`): as a text child its quotes are escaped in the published
  HTML and the panel flashes on first load.
- Things Kyle tried and turned down: scrolling to the top on every topic change, the
  topic list anchored to its bottom, placeholder panels with a hard cut.

The three components exist only in the Framer project; they are not in this repo.

**Phone pass (2026-12-04).** Kyle added a Phone breakpoint (390) to the page.

- Framer, Phone only: panel above the game, both full width; the panel shows the title,
  description and Share (the "What is this?" label, logo and "Topics" label are hidden);
  topics are one row that scrolls sideways (`MountRushmoreTopics` Layout = Row), the
  selected one is brought to the middle, the last one included.
- Topic bubbles now match the game's topics by name, not by position, so their order in
  the Topics control is free (Kyle put Fast Food above Big Ten).
- The game is compact below 600 wide (`COMPACT_W` in `director.luau`): the header shows
  only the topic name, at 17, beside the counter; the slots sit two by two, 52 tall with
  a 10 gap; a placed answer's text is 85% size and takes the slot's size at once (easing
  into it made long answers swell and shrink). New `GameVM` values the script drives for
  this: `titleLead`, `titleTopic`, `titleSize`, `slotAreaHeight`; and `labelScale` on
  `BubbleVM`. `topicTitle` is still the full name for the page to read on Save.
- Touch: the runtime is created with `isTouchScrollEnabled`, so a finger scrolls the
  page. The game component stops that while an answer is dragged. Because answers fill
  the list, a quick up-or-down swipe that starts on one still scrolls; holding for
  180ms (`HOLD_TO_DRAG`) or moving sideways first drags. A tap places.
- Rive icons (`RiveIcon`, `RiveMailCopy`) draw at 2x at least and re-size on zoom; they
  were soft at 1x. Topic text is never left under a resting scale, for the same reason.
- Kyle tested the last game changes (slot size, 85% text, title at 17, the swell fix)
  on a phone and they work (confirmed 2026-12-05). He is not sure the topic name in the
  header will stay.

**Nav link (2026-12-05, in Framer).** The `Top Nav bar` component has a third link,
"Mount Rushmore", between Work and About, built as a copy of the About link (same font,
link style and `withIntroReplayLink` override). A fourth variant, `Mount Rushmore Active`,
shows it in Semibold, and the nav instance on `/mount-rushmore` is set to that variant.
The page still has no bottom bar and does not use Main Layout.

- Kyle published it once and the game page still showed the plain variant. Found: the
  published page code asked for `Variant 1` although the project said
  `Mount Rushmore Active`. Claude's reading, not confirmed: the page was built in the same
  publish that first introduced the variant, and was not rebuilt afterwards because the
  page itself had not changed. The instance layer was renamed (`Top Nav Bar`) to force a
  rebuild. Kyle published and confirmed it works on desktop and phone (2026-12-05). If it
  happens again with a new variant: publish the component first, then change the page
  and publish again.
- Phone sizing: the code override `withNavLinksFit` (Framer file `Nav_Links_Fit.tsx`) is on
  the frame holding the three links (`Links`). Below about 535 wide it shrinks the link
  text and the gap together so they fit beside the logo (about 13px at 390), on every
  page, because most pages have no Phone breakpoint to hang a variant on. The numbers are
  constants at the top of the file. Kyle confirmed it on a phone.
- Framer's screenshot tool renders Cooper Hewitt unreliably, and a freshly copied text
  layer can show a fallback font in the editor until it is clicked. Judge fonts on the
  published site.

Also on 2026-12-03: the counter never reads 4 (it holds on "3 / 4", then Save replaces
it), and the nav logo's Rive animation is switched off site-wide with the `RiveLogo`
component's Animate control (the poster shows instead; turn Animate back on to restore).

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

## Setting up another computer

The project folder carries the code, the history and the link to the Rive file. Everything
else below is per computer and has to be done again on each one.

1. **Get the project from GitHub.** It is a private repository, so git will ask Kyle to
   sign in to GitHub the first time (a browser window opens):
   ```powershell
   git clone https://github.com/kylestbl-code/mount-rushmore.git "Mount Rushmore"
   ```
   Then set the commit identity for this copy, as on the first computer (Kyle Stiebel and
   his Gmail address): `git config user.name` and `git config user.email` inside the
   folder. `game/build/` is not in the repository and is not needed; it only holds
   captures.
2. **Switching computers: push before leaving one, pull before starting on the other.**
   `git push` when a piece of work is committed, and `git pull` first thing on the other
   machine. Avoid working on both at once: the `.rml` files are large and a pull from Rive
   rewrites almost every line, so git merges of them are not practical. Claude only
   pushes to GitHub when Kyle asks.
3. **Install the Rive CLI.** On Windows, in PowerShell:
   ```powershell
   irm https://releases.rive.app/cli/install.ps1 | iex
   ```
   On a Mac the install command is different: take it from Rive's documentation rather
   than guessing. Then open a new terminal and check it:
   ```powershell
   rive doctor
   ```
   This was built with CLI 1.11.0. An older CLI refuses to build the project and says
   which version it needs: run `rive update`. If `rive` is not found from a shell, it lives
   at `~/.rive/bin/rive` (`rive.exe` on Windows).
4. **Sign in to Rive**, needed only for push, pull and listing files, not for building or
   previewing. Only Kyle can do this, and on the first computer it had to be repeated in
   each new terminal window:
   ```powershell
   rive login
   ```
   `rive workspace` shows whether the sign-in is active. The Rive file itself lives in
   Kyle's account, so it is reachable from any computer once signed in.
5. **Check the project builds and the tests pass**, from the project root:
   ```powershell
   rive game --verify
   rive game --test
   ```
   Expect 0 errors and 83 tests passed.
6. **Open the preview to play it:**
   ```powershell
   rive game
   ```
7. **The Rive editor's MCP server, needed for refinement work.** Install the Rive desktop app, open it, then:
   ```powershell
   claude mcp add --transport http rive http://127.0.0.1:9791/mcp
   ```
   and start a new Claude Code session in the project folder.

Other tools the work has used, none of them in the folder:

- **Python 3**, for `tools/anim_lib.py` and for one-off edits. Standard library only.
- **A POSIX shell** (Git Bash on Windows) for `tools/review.sh`.
- **Git.**

Not carried over, and not needed: `.claude/` (ignored by git; it only holds this
computer's permission settings) and Claude's own conversation history.

Git identity: commits here are authored as Kyle Stiebel with his Gmail address, set for
each copy of the repository only (in `.git/config`). A fresh clone does not carry that
setting, so set it again there.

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
Surprise), 5 Whoa (Washington: Grin; Roosevelt: "oh lawd"; Lincoln's never plays: Kyle turned it off on 2026-12-01 by setting its weight to 0 in `picker.luau`, and the animation stays in the Rive file). The window rebuilds on every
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
| `game/tests/` | 83 unit tests |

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

## Page details and share images (2026-12-06)

All set in Framer and published, except where noted.

- **Side panel line:** "Pick your top 4. The presidents will judge.", on two lines. It
  replaced "Rank the top 4 of any topic." because there are only five topics.
- **`/mount-rushmore` metadata:** title "Mount Rushmore Web Game | Kyle Stiebel";
  description "Pick your top 4 and put them on Mount Rushmore. The presidents will judge.";
  its own share image, `art/share-image.png` (the mountain rendered from Rive with Lincoln
  30 frames into his Brow Raise, the same reaction as the side panel's image, on the
  frame's apricot).
- **Site-wide share image:** `art/site-share-image.png`: the Stbl logo in a pale bubble with
  the site's inset shadow, on bright yellow `#f9ea60`, over an irregular grid of project
  cards (greyscale, more contrast, multiplied at 30%), with Lincoln top left. Kyle chose
  it from many options; the working files are in `art/social-options/`, which is not in
  the repository. Things he turned down: small text on the image, a logo on plain colour,
  flush or thin cards, cards with competing colours.
- **LinkedIn shows the preview soft** in the Featured strip on a profile, because it uses a
  tiny copy there. Known and accepted; Kyle does not want a separate image for LinkedIn.
  Letting LinkedIn fetch the image is sharper than uploading it by hand.
- **`QA.md`** at the root is the checklist of what is still untested.
- **The site spec** is a separate public repository, `kylestbl-code/kylestbl-site-spec`,
  cloned beside this project at `ClaudeFolder/kylestbl-site-spec`. It was recaptured on
  2026-12-06 and includes this page. Its capture needs Node, now installed on the home PC
  (v26); its README says how to run it.
- **Kyle's home PC often has a Windows contrast theme on.** It overrides page colours in
  every browser, including headless Chrome and Claude's browser pane, so colours seen
  there can be wrong. Ask him to switch it off when colours matter. A standalone SVG is
  not affected, which is how the share images were rendered.

## Open questions for later phases

- Current SVGs of the mountain, exported 2026-12-06 with `tools/rml_to_svg.py`:
  `art/mountain-tinted.svg` (from `game/mountain.rml`) and `art/mountain-grey.svg` (the same
  shapes with the grey colours from `art/mountain-grey.rml`, matched by id). The frame's
  soft inner shadow is left out; SVG cannot draw it. Re-export after any art change.
  The original art, `mount-rushmore-rig-v3.svg`, was deleted on 2026-12-06 at Kyle's
  request; it is in the git history.
- Save panel, built 2026-12-04 in Framer and published (Kyle confirmed 2026-12-05):
  the Framer code file `MountRushmoreSave.tsx`, which `MountRushmoreGame.tsx` imports and
  opens when the game's `save` trigger fires. It draws the picture on a canvas (a random one
  of nine stills of the mountain, the topic, the four answers, an optional "BY: NAME" bubble,
  up to 12 characters) and shows it as a real image: Download button, or press and hold on a
  phone. Shapes: 3:4 (first), Square, 9:16; on a phone 3:4, 9:16, Square. The 4:3 shape was
  removed on 2026-12-05 at Kyle's request, and its drawing code was deleted from the file
  on 2026-12-06. That deletion is not published and the Save panel has not been run
  since: try a save in each shape after the next publish. One fixed panel size per layout; cream panel,
  yellow picture; the page behind gets a 50% cream wash with its colour drained. Entry: the
  wash cuts on, the panel grows from 80% height and rises 40 in 225ms without bounce, then the
  picture, controls and X slide up on a spring. The stills and the three font files it uses
  are uploaded to the Framer project; the stills were rendered from the `Mountain` artboard
  with the CLI (poses 3, 7, 8, 9, 10, 14, 15, 18, 26 of the candidate sheets in `exports/poses/`,
  which is not in the repo).
- `GameVM.cursor` (string, named under `cursor:` in `rive.yaml`): the director writes
  `pointer` while the mouse is over Save and Save can be pressed, otherwise `arrow`. The web
  runtime does not change the cursor itself, so `MountRushmoreGame.tsx` reads it and sets the
  canvas cursor. Built 2026-12-04; the page uses the build `hAOnMEtyxVDiLZs56Qhb0vKOpQY.riv`.
- The topic buttons are bubbles built in Framer, not Rive. Kyle tried `A37510` for them
  and dropped it: no new colours. Active topic bubbles are `FFF0B3`, Share stays dark.
- Rebalancing pool rows for topics with few answers is not built.
- Parked from the rig: `Lincoln Brow Raise Down`, which nothing plays.
