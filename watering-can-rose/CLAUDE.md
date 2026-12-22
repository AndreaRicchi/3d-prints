# watering-can-rose

`README.md` has the parts, the print steps and the table of what to change if
something does not fit. `HANDOFF.md`, while it exists, has the user's print
results and what is still open: read it first.

## Decisions

The user's, do not reopen them:

- Two roses: one for balcony and house pots, one for seedlings.
- The shower rose is the one in use. The fine rose does not pour smoothly and
  stays as it is (2026-12-22): do not rework it unless asked.

Claude's, open to change:

- The rose goes over the outside of the end ring and holds by friction. A plug
  in the 8 mm hole would halve the flow.
- It is in line with the spout. An angled head needs supports or a glue joint.
- The socket grips only the straight end ring, because the taper behind it is
  not measured well enough to wedge onto.
- Head sizes, hole sizes and hole counts.

## Where the sizes come from

| Size | Value | Source |
|---|---|---|
| End ring, outside | 12.3 | caliper photo |
| Spout hole | 8.0 | caliper photo, taken twice |
| Outside 8 mm behind the tip | about 16 | the user's words: "After ~8mm is ~16mm" |
| Length of the straight end ring | about 6 | scaled from the photos, never measured. The tip reaches the bottom of the printed 6 mm socket |
| `far_at`, `far_d`, `spout_wall` | 40, 22, 2 | scaled from the photos, preview only |

"After ~8mm is ~16mm" can also mean that the ring is 8 mm long. The socket is
6 mm deep with a 0.8 mm chamfer at its mouth, which fits both readings.

`IMG_8761` to `IMG_8763` show the can and the spout tip. They are ignored by
git and exist only on the user's machine. The caliper photos were pasted into
the chat and are not in the folder.

## The hole-area rule

`fill` is the total hole area divided by the area of the 8 mm spout hole. The
model keeps it between `fill_min` 0.6 and `fill_max` 1.0. Above 1 the spout
cannot keep the head full, and only the lowest holes give water. The limit
comes from reasoning. One print supports it: the shower rose, with a drawn
`fill` of 0.88, fills and gives water from the upper holes too. Nothing above
0.88 has been tried.

Printed holes come out smaller than drawn, so the real `fill` is below the
echoed one.

## Traps

- The fourth number of a rose is a wanted distance. The number of holes in a
  ring is rounded, so a small change can add or remove a whole hole per ring.
  Read the echoed `per_ring` and `fill` after a change.
- `sock_clr` is on the diameter, not per side.
- `check` uses the dummy spout, which is only as good as the table above. It
  shows that the socket matches the numbers, not that it fits the can.
- The roses in `assembly` and `section` are turned face up. The printable
  parts and `check` have the face at z = 0.
- The cone is 45 degrees by construction (`z_cone`, `z_thr`). A flatter head
  needs a new profile in `rose_2d`, not a changed number.

## Print results (2026-12-22)

Printed in PLA on the A1, one after the other.

- `fit`: socket 3 (0.2 on the diameter) holds tight and the tip reaches the
  bottom. This is the value the model already had, so the roses were printed
  from the first export. The strip is 98.5 x 23.7 x 7.2, as designed.
- `shower`: stays on, also with the can tipped steeply. Jets leave the whole
  face and fan out wider than the head. The user calls the shower good. Seen
  by Claude only in a 720 x 1280 phone video, which cannot show a single
  closed hole or a slow drip at the socket, and the user did not report on
  those two.
- `fine`: all 43 holes print open, but the water "doesn't come out smoothly"
  (the user's words, no video). The cause is not investigated. Claude's guess:
  at the low pressure of a tipped can, 1.0 mm holes are small enough for
  surface tension to hold the water back. A rework would start with a larger
  hole diameter, the second number of `fine_rose`.

## Checked in OpenSCAD (2026-12-20)

- `shower`, `fine` and `fit` export as closed meshes without warnings.
- `check` is empty with `sock_clr` 0.1, 0.2 and 0.4, and finds the collision
  with -0.2.
- The guards stop the model for a hole distance of 6 on the shower rose (fill
  1.44) and for `grip_len` 7.
- Echoed: shower 25 holes, rings of 4, 8 and 12, fill 0.88. Fine 43 holes,
  rings of 7, 14 and 21, fill 0.67.

## Preview image

```sh
openscad --imgsize=1200,1000 --colorscheme=Tomorrow --autocenter --viewall \
    -D 'part="section"' -o preview.png watering_can_rose.scad
```
