# iFixit box: handoff

Written 2026-12-17. The design is finished and exported. **Nothing had been printed yet** when this was written.

## To restart

1. Fill in **Print results** below.
2. Start `claude` in `/home/rcc/Projects/ricchi/3d-prints` and say: *"Read ifixit-box/HANDOFF.md, I filled in the print results."*

To get the old conversation back instead, in the same folder: `claude --resume 3e22207e-1427-4753-8d4b-1f632c7577be`

## Print results

**`fit.stl`**
- Hex hole that feels best (0.2 / 0.3 / 0.4 / 0.5 / 0.6):
- Lid groove that slides best (0.25 / 0.35 / 0.45):

**`outline.stl`**: which tools don't fit, and is the pocket too short, too narrow or too loose?
- 

**`body.stl` and `lid.stl`**
- Lid: slides well / tight / loose:
- Click: holds / too weak / too stiff:
- Closed, upside down and shaken, what moves or falls out:
- Tools that are hard to lift out:
- Engraved names readable:

## What this is

A PLA box for a Bambu Lab A1 that replaces the iFixit 54-bit case. It also holds the black/blue driver, the angled tweezers and the spudger. Size: 158.2 x 181 x 33.6 mm.

Decided by the user: bits in upright holes, sliding lid, sizes taken with calipers. What matters most: everything in one place, and nothing moves or falls out while it is carried.

Design choices made by Claude, open to change: nut drivers lie flat, names are engraved, bits sit at the front where the lid opens, no handle, no logo.

## Files

| File | What it is |
|---|---|
| `ifixit_box.scad` | The whole model. Sizes are in section 1, clearances in section 2, design values in section 3. Positions and outer size are calculated from them. |
| `stl/fit.stl` | Test print: hex holes, lid grooves and a loose lid piece |
| `stl/outline.stl` | Test print: 2 mm plate with the pocket outlines |
| `stl/body.stl`, `stl/lid.stl` | The box, made with `bit_clr` 0.3 and `lid_clr` 0.35 |
| `IMG_8713`, `IMG_8714` | Photos of the whole kit |
| `IMG_8716` to `IMG_8728` | Caliper photos |
| `IMG_8729` to `IMG_8737` | Photos of the bit names |
| `notes.txt` | Printing instructions |

This folder is one project in the `3d-prints` git repo. Git ignores the STLs, because they can be exported again, and the photos, because they are large and contain GPS coordinates. Both exist only on this machine.

Print settings: 0.4 mm nozzle, 0.2 mm layers, 3 walls, 15% infill, no supports, lid with its wide face down (already oriented that way).

## Which value to change

| Problem | Change in `ifixit_box.scad` | Print again |
|---|---|---|
| Bits too tight or too loose | `bit_clr` (now 0.3): use the best hole from `fit` | body |
| Lid too tight or too loose, body not printed yet | `lid_clr` (now 0.35): use the best groove from `fit` | body |
| Lid too tight, body already printed | Leave the file alone and export a narrower lid, see below | lid |
| Click too weak or too stiff | `click_h` (now 0.8): higher is stronger, stay at 1.2 or less | body and lid |
| One tool does not fit | That tool's line in section 1: `[length, width, height, sideways offset]` per section, left to right | body, and lid if the outer size changes |
| All tools too tight or too loose | `tool_clr` (now 0.5 per side) | body and lid |
| Bits or tools rattle up and down | `lid_gap` (now 0.6): lower is tighter | body |
| Lid presses on the bits | `bit_len` (now 28): set the real longest bit | body |
| Tools hard to lift out | `proud` (now 4): higher sticks out more, up to 4.7; or raise `well_d` | body |
| Names hard to read | `label_size` (3.4) or `label_depth` (0.6) | body |

The model stops with a message if a value makes a wall too thin or a pocket too shallow.

Narrower lid for a body that is already printed (0.2 mm less per side):

```bash
openscad -D 'part="lid"' -D 'lid_w=152.8' -o stl/lid.stl ifixit_box.scad
```

## Export and check

Run in `ifixit-box/`. The body takes about 20 seconds. In a fresh clone, run `mkdir stl` first.

```bash
# Collision check: must say "Current top level object is empty." and show no ERROR line.
# A rejected value prints ERROR and also "empty", so "empty" alone is not a pass.
openscad -D 'part="check"' -o /tmp/check.stl ifixit_box.scad

# Export: must say "Simple: yes" for body and lid
openscad -D 'part="body"' -o stl/body.stl ifixit_box.scad
openscad -D 'part="lid"' -o stl/lid.stl ifixit_box.scad

# Look at it with the tools in place and the lid half open
openscad -D 'part="assembly"' ifixit_box.scad
```

If the lid, the groove or the click changed, also check that the lid can slide. Set `lid_z` to the third `outer_size` number minus 3 (33.6 - 3 = 30.6 now):

```bash
cat > /tmp/slide.scad <<'EOF'
use </home/rcc/Projects/ricchi/3d-prints/ifixit-box/ifixit_box.scad>
d = 0;
lid_z = 30.6;
intersection() { body(); translate([0, -d, lid_z + 0.05]) lid(); }
EOF
for d in 90 10 2.5; do openscad -D "d=$d" -o /tmp/slide.stl /tmp/slide.scad; done
```

Expected: no ERROR lines, and empty at 90 and 10. At 2.5 it is not empty, because the lid touches the two click bumps there on purpose.

## What is checked and what is not

Checked on 2026-12-17:
- The four STLs match the current `ifixit_box.scad`.
- All four are closed meshes, and nothing collides with the lid closed.
- The lid slides freely until the click bumps.
- The collision check does find collisions: two deliberately wrong versions failed it.
- It still passes with `bit_clr` 0.5, `lid_clr` 0.25 and 0.45, `tool_clr` 0.7, `click_h` 1.1, `proud` 3 and `lid_gap` 0.3, changed one at a time.

Not checked:
- Any real print: bit fit, lid fit, click strength, readable names.
- Print time and filament use. There is no slicer on this machine.

## Where the sizes come from

If something does not fit, suspect the estimated sizes first.

- **Measured by the user:** total tool lengths, main diameters, longest bit 28, nut drivers 35.5 x 7, adapter length 25, spudger thickness 6.2.
- **Scaled from the photos, less certain:** lengths of the sections within each tool, driver handle diameters, extension grip (9.2), tweezers heights and the width of the bent tip.
- **Standard sizes, not measured:** bit shank 4, widest bit head 7, adapter width 7.4.

`outline.stl` tests length and width only, not pocket depth. The depths are first tested by the real box.

## Easy to get wrong

- The extension measures 7.4 mm at its metal end, but the ribbed grip is wider. The pocket uses the grip.
- The tweezers lie logo up, tip cover on, bent tip on the left. Their right end is thin, so guide walls (`fences()`) hold it and the spudger in place upside down.
- `bit_front` is 16 so that the front wall does not hide the front row of names.
- Names that differ from the iFixit case: `P2`, `P5`, `P6` are the star bits, `TRI3` is the triangle bit, `MAG` is the magnet. The case uses symbols for these.
