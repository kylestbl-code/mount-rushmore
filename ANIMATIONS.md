# Mount Rushmore — animations

Every animation on the `Mountain` artboard (`game/mountain.rml`), one table per president.
We work through these one at a time; the Status column tracks where each one is.

- Directions are as you see them on screen. "Right" is the viewer's right.
- Lengths are at 60 frames a second.
- Reactions play when `PresidentVM.reaction` is set to the number shown, then return to idle.
- Status: **First pass** = Claude's first version, not yet reviewed by Kyle. **In review** = being worked on now. **Done** = Kyle signed it off.
- Notes for later: Kyle wants more arch in the brows of the other presidents. Lincoln's mouth has a spare middle point (`lincoln-mouth-bend`) for bending it. Every president has a `<name>-features` group (brows, eyes, nose, mouth) that can slide across the head.

## Washington

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Blinks once per loop | 5.6s loop | First pass |
| 1 | Brow Raise | Right brow lifts and tilts, left brow lowers; right eye opens wider, left narrows; head tips 2° right; holds, then returns | 1.4s | First pass |
| 2 | Side Eye | Pupils dart right, toward Jefferson; eyes narrow, brows lower; head turns slightly away; holds, then returns | 1.6s | First pass |
| 3 | Head Shake | Eyes drop and narrow, brows lower; head shakes left-right four times, getting smaller; eyes return | 1.8s | First pass |
| 4 | Eye Roll | Brows and lids lift; pupils sweep left, up and over to the right, then back to centre; slight head sway | 1.5s | First pass |
| 5 | Whoa | Eyes shut, brows lift, mouth becomes an O that swells and shrinks like a breath out; head tips back 3°; returns | 2.0s | First pass |

## Jefferson

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Double blink once per loop | 7.1s loop | First pass |
| 1 | Brow Raise | Left brow lifts and tilts, right brow lowers; left eye opens wider, right narrows; head tips 2° left; holds, then returns | 1.4s | First pass |
| 2 | Side Eye | Pupils dart left, toward Washington; eyes narrow, brows lower; head turns slightly away; holds, then returns | 1.6s | First pass |
| 3 | Head Shake | Same as Washington's | 1.8s | First pass |
| 4 | Eye Roll | Brows and lids lift; pupils sweep right, up and over to the left, then back to centre; slight head sway | 1.5s | First pass |
| 5 | Whoa | Same as Washington's, head tipping the other way | 2.0s | First pass |

## Roosevelt

| # | Animation | What happens | Length | Status |
|---|---|---|---|---|
| – | Idle | Blinks once per loop | 6.4s loop | First pass |
| 1 | Brow Raise | Right brow lifts and tilts, left brow lowers; right eye opens wider, left narrows; head tips 2° right; holds, then returns | 1.4s | First pass |
| 2 | Side Eye | Waits a beat (0.17s), then pupils snap right, toward Lincoln; eyes narrow a little, brows lower; head tilts 2.6° away while his features slide 5 toward Lincoln; mouth tilts, right end down, and the mustache tips over about 6° while shifting 6 toward Lincoln, cockeyed on purpose. The head rotation spans the whole 2.4s: it is first to move and last to stop, out and back. The face parts go out and return, staggered, inside it | 2.4s | Done |
| 3 | Head Shake | Same as Washington's | 1.8s | First pass |
| 4 | Eye Roll | Brows and lids lift; pupils sweep left, up and over to the right, then back to centre; slight head sway | 1.5s | First pass |
| 5 | Whoa | Same as Washington's. The O sits under his mustache, which does not move | 2.0s | First pass |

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
| Washington + Jefferson | Share a glance | Their Side Eyes already point at each other; playing both at once reads as a shared look |
| Roosevelt + Lincoln | Share a glance | Their Side Eyes are built as a pair: started together, Lincoln looks first, Roosevelt a beat after, and they break off at the same moment |
| Lincoln + Washington | Share a glance and raise an eyebrow ("really?") | Not built. They are at opposite ends, so each would need a long look across |
| Lincoln | Brow Raise with his eyes down at the answer below him | Built as `Lincoln Brow Raise Down`: the same as his Brow Raise but with the pupils at the bottom of the eye. Nothing plays it yet; it suits an answer in the slot under him |
| Lincoln | Eyes dart down at the answer below him, shakes head, cranes his neck | Head Shake has the eyes-down and the shake; no neck crane, and it does not aim at a slot |
| Any | Look at the slot an answer just landed in | Not built. The eyes can be pointed anywhere by the game, so this is a game change, not new animation |

## What is shared

All four presidents use the same five reactions with the same timing. The only differences
today are direction (which way they glance, which brow lifts, which way the head tips) and
the idle blink pattern. Giving each president his own character is part of the work ahead.
