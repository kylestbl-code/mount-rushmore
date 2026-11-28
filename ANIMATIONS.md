# Mount Rushmore — animations

Every animation on the `Mountain` artboard (`game/mountain.rml`), one table per president.
We work through these one at a time; the Status column tracks where each one is.

- Directions are as you see them on screen. "Right" is the viewer's right.
- Lengths are at 60 frames a second.
- Reactions play when `PresidentVM.reaction` is set to the number shown, then return to idle.
- Status: **First pass** = Claude's first version, not yet reviewed by Kyle. **Carried over** = rebuilt from Lincoln's signed-off version as a new starting point, scaled to this face; not yet reviewed by Kyle. **In review** = being worked on now. **Done** = Kyle signed it off.
- Roosevelt's words: his mustache is his mouth, and the short line under it is a crease (the rig names that line `roosevelt-mouth`).
- Washington's brows are arched at rest (their curve handles turned 0.35 rad upward, 2026-11-27). Jefferson's and Roosevelt's are not: Kyle prefers Jefferson's flat brows at rest, and an arch during his Head Shake was tried and removed.
- Jefferson has a small crease under his mouth (`jefferson-lip-crease`), smaller than Lincoln's. Nothing animates it yet.
- Jefferson has a middle part on his left side only (on purpose), layered like Lincoln's hair: a lighter lock on top (`jefferson-part-lock`) sweeping from the centre top of his face down-left behind Washington, and a darker shade under it nearest the eyes (`jefferson-part-shade`). Added 2026-11-27, in review. Nothing animates it; it moves with his head.
- Jefferson's hair is cut short on the right: the hair shape itself ends just below eye level and tapers to a tip behind the edge of his face, above the mouth. Nothing of his head continues below that on the right or under the jaw. (Tried and removed: covering the lower hair with a darker shape, which still read as hair.) The bottom of the hair has a slightly darker shade (`jefferson-hair-shade`), a loose shape clipped to the hair so the outline is untouched. This exposes the left edge of Roosevelt's hair, which used to be hidden; Kyle said to leave that for now. 2026-11-27, in review.
- A two-tone rock stands between Jefferson and Roosevelt (`static-mid`: `mid-rock` darker, `mid-rock-facet` lighter in front, `mid-rock-ground` in the base colour lapping over its bottom), after Kyle's sketch. A slim sloping upright that turns into a base tapering away under Roosevelt's jaw. Static; in front of Roosevelt, behind Jefferson and the front rocks. 2026-11-27, in review.
- Roosevelt was moved 8 to the right on 2026-11-27 to make room for the rock (`roosevelt` node x 1117.08 to 1125.08; `Faces.list` eyeX 1154 to 1162 in `scripts/faces.luau`).
- Washington casts a static shadow to his right: `washington-shadow-on-jefferson` (multiply, 50%, clipped to his face; it sits inside Jefferson between his face and his hair lock, pinned by a TransformConstraint to the fixed `washington-shadow-anchor`, so it darkens the face only and does not move with him) and `washington-shadow-on-rock` (the same on the rock behind, filling the slot between the two heads). They do not move, so the shaded strip on Jefferson's face widens as he moves left and narrows as he moves right. Added 2026-11-27, in review.
- Trial, 2026-11-28, in review: the rock between Jefferson and Roosevelt is hidden (opacity 0 on `static-mid`, not deleted) and Jefferson casts a static shadow instead, built like Washington's: `jefferson-shadow-on-roosevelt` on Roosevelt's face (pinned to the same anchor) and `jefferson-shadow-on-rock` on the rock behind.
- Roosevelt's jaw shadow is no longer part of his head (2026-11-28, in review). It lies on the mountain behind the light ledge (`roosevelt-jaw-shadow-follow` in `static-back`), so the ledge cuts its bottom edge, and it follows his head's rotation fully through a RotationConstraint. It is a smaller version of the original wedge: visible down the lower-left of his jaw, deepest under the left corner, and it stops short of the ledge. (Tried: half-strength follow; a thin sliver under the chin only.)
- To do later (Kyle, 2026-11-27): redo Roosevelt's hair. Its left corner (his sideburn) is now exposed beside the rock and was drawn to be hidden.
- Notes for later: Kyle wants more arch in the brows of the other presidents. Lincoln's mouth has a spare middle point (`lincoln-mouth-bend`) for bending it. Every president has a `<name>-features` group (brows, eyes, nose, mouth) that can slide across the head.

## Washington

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Blinks once per loop | 5.6s loop | First pass |
| 1 | Brow Raise | Head turn, brow raise, head returns. First his whole face slides 10 to the left over 14 frames, like a slight turn of the head, the head tilting a touch right against it. The brow raise starts as the turn is ending and plays with the face still turned: left brow lifts and tilts, the other lowers; the eye under it opens wider, the other narrows; head tips slightly left. Pupils dart right. The mouth rotates. Holds, then returns slowly (brows and eyes over about 22 frames), the face coming back to centre last. (Tried and removed: a glance down at the answer with a blink; a press-down anticipation) | 1.7s | Done |
| 2 | Side Eye | Paired with Jefferson; Washington looks first. Pupils snap right, toward Jefferson; eyes narrow, brows lower; head tilts 2.6° away while his features slide 9 toward Jefferson; mouth tilts, right end down. The head rotation spans the whole 2.4s: first to move and last to stop, out and back. The face parts go out and return, staggered, inside it; his features slide back slowly, over 34 frames | 2.4s | Done |
| 3 | Head Shake | A "nope", a little slower than the others. His features slide side to side across the head five times, first swing to the right (21, then 16, 10, 6.5, 3): a bigger, slower first swing, then each one smaller and quicker. The head barely tips against each (1° at most), because on his big head a larger tip read as a wobble. As secondary motion his hair swings 0.8° after the face, three frames behind each swing, and takes one small extra swing to settle. Eyes and brows only ride along | 1.0s | Done |
| 4 | Surprise | In place of an Eye Roll, which Kyle did not want on him. A four-frame flinch (brows and lids down, head ducks), then everything pops up past its mark and settles: both brows high (18), the whole of each eye bigger (118%) and wide open, pupils shrunk (about 90% overall, so small inside the bigger eye), the whole face stretched 6 up the head, the mouth pulled in small and dropped like a dropped jaw, the head lifted. He holds it, blinks once, and comes back down, head last. Still triggered by reaction 4; the animation is named `Washington Surprise`. (Tried and removed: a fast-in, slow-growth, fast-out version with growing pupils) | 1.5s | Done |
| 5 | Grin | In place of a Whoa, which Kyle did not want on him. Sly, not dopey: he turns his head to the right, tucks his chin and grins out of the left corner of his mouth. The whole face slides 8 right and 6 down while the head tips the other way (the turn and the tuck). Both eyes narrow from above and below at once, like a squint (each eye squashed about its centre, the right one more), with the pupils kept round, looking straight out and a little up, arriving with a quick dart. The left brow snaps up and gives one quick flick partway through the hold; the right brow presses down and slants toward the nose. The mouth line tips up at the left and hands over to a crooked grin shape (`washington-grin`: a blunt rounded end on the left narrowing to a sharp corner on the right, three big teeth with two lines between them), which opens with a pop; a small, gently bowed dimple pops in just left of the blunt end, following its curve, centred slightly below the middle of the mouth. He holds it, the grin closes back into the line, and everything goes home, head last. Still triggered by reaction 5; the animation is named `Washington Grin`. (Tried and removed: eyes looking right; eyes looking left; drooping top lids, which read as dopey) | 1.8s | Done |

## Jefferson

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Double blink once per loop | 7.1s loop | First pass |
| 1 | Brow Raise | Right brow lifts and tilts, the other lowers; the eye under it opens wider, the other narrows; head tips slightly. Pupils dart left. The mouth rotates. Holds, then returns | 1.4s | Done |
| 2 | Side Eye | Paired with Washington; Jefferson looks a beat (0.17s) after him. Pupils snap left, toward Washington; eyes narrow a little, brows lower; head tilts 2.6° away while his features slide 6 toward Washington; mouth tilts, left end down. Same 2.4s head envelope as Washington. His face returns quicker than Washington's, on purpose | 2.4s | Done |
| 3 | Head Shake | A double shake: a quick "nope", a pause of 20 frames, then "nope" again, a little smaller and a little slower. In each one his features slide side to side across the head three times, first to the left (14, 10.5, 5.5, then 12, 9, 4.5), each swing smaller and quicker. The head barely tips against each (under 1°), so it does not read as a wobble. Eyes and brows only ride along. (Tried and removed: arching the brows during the shake; lifting them 5) | 1.35s | Done |
| 4 | Eye Roll | Pupils snap right and wait a moment (the gather), then roll in one smooth arc up, over and down the far side, and return quickly to centre. No blink. Lids lift slightly near the top of the arc; the head leans a little with the roll. The brows give the pair more arch without reshaping: each turns 3.4° about its own outer end, so the inner ends lift and open a little space above the nose, over about 13 frames, then settles slowly. They go out together and are staggered only on the way back: the left brow settles first and the right follows 4 frames behind | 1.6s | Done |
| 5 | Whoa | A wince and an "ooh". Eyes shut and are replaced by > < squint marks, 30% bigger than on the others, which squeeze toward the middle of the face; brows lift 8 to clear the marks, squeeze inward, inner ends tipping up; the nose scrunches up slightly; the mouth line pinches in and opens into the "ooh", on him a very rounded rectangle a bit wider than the others' O, which narrows as the breath goes out, then closes back to the line; the crease under it shrinks to half width while it is open; mouth and crease both sit a little lower for the wince, to clear the nose. It opens with a pull-back, like the moment before a big laugh: a clear dip first (head down 8 and tipped forward over 7 frames, face down 4), then the head rears up 10 and back 4°, leaning toward Washington, his face sliding 11 up the head with it, a little too far and settling; it holds there through the wince and is last home. (Tried and removed: a head bob before the returns) | 2.1s | Done |

## Roosevelt

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Blinks once per loop | 6.4s loop | First pass |
| 1 | Brow Raise | Left brow lifts and tilts, the other lowers; the eye under it opens wider, the other narrows; head tips slightly. Pupils dart right. The mouth rotates, and his mustache tips with it, a little less. Holds, then returns | 1.4s | Done |
| 2 | Side Eye | Waits a beat (0.17s), then pupils snap right, toward Lincoln; eyes narrow a little, brows lower; head tilts 2.6° away while his features slide 5 toward Lincoln; mouth tilts, right end down, and the mustache tips over about 6° while shifting 6 toward Lincoln, cockeyed on purpose. The head rotation spans the whole 2.4s: it is first to move and last to stop, out and back. The face parts go out and return, staggered, inside it | 2.4s | Done |
| 3 | Head Shake | A firm "nope": right, left, right, not a spring. His features slide side to side across the head five times, first swing to the right (14, then 11, 7.5, 5, 2.5), each move a firm slide that sticks at the extreme for a couple of frames, each swing smaller and quicker, with the head tipping slightly against each. His mustache and glasses lag behind each slide and catch up about two frames after the face stops, the glasses a little less. Eyes and brows only ride along | 0.9s | Done |
| 4 | Eye Roll | Pupils snap left and wait a moment (the gather), then roll in one smooth arc up, over and down the far side, and return quickly to centre. He blinks as they arrive. Brows barely move. Lids lift slightly near the top of the arc; the head leans a little with the roll. A quarter faster than the others. (Tried and removed: dropping his nose, mustache and crease as the eyes roll; a dart of the eyes to the bottom before the roll) | 1.2s | Done |
| 5 | Whoa | His own version, "oh lawd", because he has no mouth to purse: his mustache is his mouth. The head turns 5° toward Jefferson: first thing to move, last to come home. Inside that, after a small dip his whole face slides 12 up the head, the pupils go to the top of the eyes and the lids lift, so he looks up at the sky. Brows rise 7 on top of that, squeeze inward, inner ends tipping up. His mustache bends further without changing shape: each arm turns as one piece 17° about the middle, like closing a boomerang, then opens back out. No > < marks and no "ooh". (Tried and removed: a small shake of the head while he holds the look) | 1.85s | Done |

## Lincoln

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Blinks twice per loop, well apart | 8.1s loop | First pass |
| 1 | Brow Raise | Left brow lifts and tilts, right brow lowers; left eye opens wider, right narrows; head tips 2° left. Pupils dart right. The mouth rotates, right end up, and the crease under it follows a little. Holds, then returns | 1.4s | Done |
| 2 | Side Eye | Pupils snap left, toward Roosevelt; eyes narrow, brows lower; head tilts 2.6° away while his features slide 9 toward Roosevelt; mouth tilts, left end down. The head rotation spans the whole 2.4s: it is first to move and last to stop, out and back. The face parts go out and return, staggered, inside it | 2.4s | Done |
| 3 | Head Shake | A quick "nope". His features slide side to side across the head five times: a bigger, slower first swing, then each one smaller and quicker, with the head tipping slightly against each. Eyes and brows only ride along | 0.8s | Done |
| 4 | Eye Roll | Pupils snap right and wait a moment (the gather), then roll in one smooth arc up, over and down the left side, and return quickly to centre. He blinks as they arrive. Brows barely move. Lids lift slightly near the top of the arc; the head leans a little with the roll | 1.6s | Done |
| 5 | Whoa | A wince and an "ooh", after Kyle's reference GIF. Eyes shut with > < squint marks drawn over them, and squeeze toward the middle of the face; brows knit and squeeze in with them, inner ends tipping up; the nose scrunches up slightly; the mouth line pinches in and opens into small pursed lips, which narrow as the breath goes out, then close back to the line. His right eye squeezes in further than his left. The head recoils a touch and settles | 1.85s | Done |

## Interactions (parked)

Reactions that involve two presidents at once. Nothing here is built as a paired animation
yet; these are the pieces that could become one. Set aside until the single reactions are right.

| Pair | Idea | What exists today |
|---|---|---|
| Washington + Jefferson | Share a glance | Their Side Eyes are built as a pair like Roosevelt and Lincoln's: started together, Washington looks first, Jefferson a beat after |
| Roosevelt + Lincoln | Share a glance | Their Side Eyes are built as a pair: started together, Lincoln looks first, Roosevelt a beat after, and they break off at the same moment |
| Lincoln + Washington | Share a glance and raise an eyebrow ("really?") | Not built. They are at opposite ends, so each would need a long look across |
| Lincoln | Brow Raise with his eyes down at the answer below him | Built as `Lincoln Brow Raise Down`: the same as his Brow Raise but with the pupils at the bottom of the eye. Nothing plays it yet; it suits an answer in the slot under him |
| Lincoln | Eyes dart down at the answer below him, shakes head, cranes his neck | Head Shake has the eyes-down and the shake; no neck crane, and it does not aim at a slot |
| Any | Look at the slot an answer just landed in | Not built. The eyes can be pointed anywhere by the game, so this is a game change, not new animation |

## What is shared

Washington, Jefferson and Roosevelt now start from Lincoln's signed-off reactions, mirrored
and scaled to each face (travel distances shrink with the size of the eye). So all four
again share the same performances; giving each president his own character is the work ahead.
Kyle wants more arch in the other presidents' brows: not done yet.
