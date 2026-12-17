# ifixit-box

`README.md` has the parts, the print steps and the table of what to change if
something does not fit. `HANDOFF.md`, while it exists, has the user's print
results and what is still open: read it first.

## Decisions

The user's, do not reopen them:

- The box replaces the iFixit case and holds everything in one place.
- Nothing moves or falls out while it is carried.
- Bits stand in upright holes, and the lid slides.
- Sizes come from calipers.

Claude's, open to change:

- Nut drivers lie flat, which keeps the box low.
- Names are engraved, so one filament colour is enough.
- Bits sit at the front, where the lid opens.
- No handle and no logo.

## Where the sizes come from

If something does not fit, suspect the scaled sizes first.

- **Measured by the user:** total tool lengths, main diameters, longest bit 28,
  nut drivers 35.5 x 7, adapter length 25, spudger thickness 6.2.
- **Scaled from the photos, less certain:** lengths of the sections within each
  tool, driver handle diameters, extension grip 9.2, tweezers heights and the
  width of the bent tip.
- **Standard values, not measured:** bit shank 4, widest bit head 7, adapter
  width 7.4.

The photos are ignored by git and exist only on the user's machine:
`IMG_8713` and `IMG_8714` show the whole kit, `IMG_8716` to `IMG_8728` the
caliper readings, `IMG_8729` to `IMG_8737` the bit names.

## Traps

- The extension measures 7.4 at its metal end, but the ribbed grip is wider.
  The pocket uses the grip.
- The right ends of the tweezers and the spudger are thin. `fences()` adds guide
  walls up to the lid there, so they cannot leave their pockets upside down.
- `bit_front` is 16 so that the front wall does not hide the front row of names.
- `bit_names` starts with the back row, `nut_names` with the front row.
- The lid has no clearance of its own: `lid_clr` only widens the groove in the
  body. That is why a tight lid on a printed body is fixed with `lid_w`.

## Lid travel test

`check` only tests the closed lid. After a change to the lid, the groove or the
click bumps, also test that it slides. Run in this folder. `lid_z` is the third
`outer_size` number minus `lid_t` (33.6 - 3):

```sh
cat > /tmp/slide.scad <<EOF
use <$PWD/ifixit_box.scad>
d = 0;
lid_z = 30.6;
intersection() { body(); translate([0, -d, lid_z + 0.05]) lid(); }
EOF
for d in 90 10 2.5; do
    openscad -D "d=$d" -o /tmp/slide.stl /tmp/slide.scad
done
```

Expected: no `ERROR`, and empty at 90 and 10. At 2.5 it is not empty, because
the lid touches the two click bumps there on purpose.

## Checked so far (2026-12-17)

- All four exports are closed meshes, and nothing collides with the lid closed.
- The collision check finds collisions: two deliberately wrong versions failed.
- It still passes with each of these changed alone: `bit_clr` 0.5, `lid_clr`
  0.25 and 0.45, `tool_clr` 0.7, `click_h` 1.1 and 1.2, `proud` 3 and 4.7,
  `lid_gap` 0.3.

## Preview image

```sh
openscad --imgsize=1200,1000 --colorscheme=Tomorrow -D 'part="assembly"' \
    -D lid_open=1000 --camera=0,88,12,38,0,20,560 -o preview.png ifixit_box.scad
```

`lid_open=1000` moves the lid out of the picture.
