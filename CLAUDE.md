# 3d-prints

The user's 3D prints: OpenSCAD models, printed in PLA on a Bambu Lab A1 (bed
256 x 256 mm). One folder per print. `README.md` lists the prints and has the
default print settings and the export command.

## Layout of a print folder

| File | Holds |
|---|---|
| `<name>.scad` | The whole model, in one file |
| `README.md` | For people: what it is, parts, how to print it, what to change if it does not fit |
| `CLAUDE.md` | For Claude: decisions, where the sizes come from, traps, extra checks |
| `HANDOFF.md` | Only while a print is in progress: results form and open points |
| `preview.png` | Render of the model, shown in the README |
| `stl/` | Exports, ignored by git |

Folders are kebab-case, `.scad` files are snake_case. Write each fact in one
file and link to it from the others.

## Model conventions

`ifixit-box/ifixit_box.scad` is the example to follow.

- Millimetres. x is left/right, y is front to back, z is up.
- Order in the file: measurements, clearances, design values, calculated
  layout, checks, parts, test prints. Positions and outer sizes are calculated,
  so a new measurement is a change to one line.
- Say in a comment whether a size was measured, scaled from a photo or is a
  standard value.
- A `part` variable selects what to render. Besides the real parts:
  - `assembly`: preview with dummy contents in place
  - `check`: the overlap between parts and contents, which must be empty
  - `fit`: small test print with the same joint at several clearances
- `assert()` guards what a changed value can break: bed size, thin walls,
  shallow pockets.
- Design for no supports: 45 degree slopes instead of overhangs.
- The user prints the test pieces first. Do not call a long print final before
  they report the fit.

## Checking a model

Run in the print's folder:

```sh
openscad -D 'part="check"' -o /tmp/check.stl <name>.scad
openscad -D 'part="body"' -o stl/body.stl <name>.scad
openscad --imgsize=1200,1000 -D 'part="assembly"' -o /tmp/view.png <name>.scad
```

- An export is good when it says `Simple: yes` and prints no `ERROR` or
  `WARNING`.
- `check` passes when it says `Current top level object is empty.` **and**
  prints no `ERROR`. A failed `assert` also says "empty", so read the whole
  output.
- Do not use the exit code of `check`. It is 1 when the check passes, because
  there is nothing to export, and 0 when parts collide.
- After writing a new `check`, break the model on purpose once (for example a
  negative clearance) to see that it finds the collision.
- Two exports of the same model can list the triangles in a different order.
  Compare them with `diff <(sort a.stl) <(sort b.stl)`.
- Look at a render before reporting. PNG export works on this machine;
  `--camera` and `--render` are optional.

## This machine

- OpenSCAD 2021.01. It has no fast Manifold backend, so a detailed part takes
  from 20 seconds to over a minute.
- No slicer is installed. Slicing, print time and filament use are the user's
  side, so never state them as known.

## Clearances that worked

Measured on the user's printer with `fit` prints. Use these as the starting
values for a new print, and add a row after each new result.

| Joint | Clearance | From |
|---|---|---|
| Hex hole for a 4 mm bit shank | not known yet (model uses 0.3 in total) | `ifixit-box` `fit` |
| Sliding lid in a 45 degree groove | not known yet (model uses 0.35 per side) | `ifixit-box` `fit` |
| Push-on socket over a 12.3 mm spout tip, 6 mm deep | 0.2 on the diameter: tight, goes on by hand | `watering-can-rose` `fit`, 2026-12-22 |

## Photos

Do not commit phone photos. They are large and contain GPS coordinates, and
`.gitignore` only catches names like `IMG_1234.jpg`. Use a render in the
README, or remove the metadata from a photo first.

## Adding a print

1. Ask what it must hold or do and which sizes are measured. Photos with
   calipers in them work well.
2. Create the folder and the model, with the conventions above.
3. Write its `README.md` and `CLAUDE.md`, and add a row to the table in the
   root `README.md`.
4. While it waits for test prints, keep the open points in `HANDOFF.md`.
5. When the print is done, move what was learned to its `CLAUDE.md` and to the
   clearance table above, update the status in the root `README.md`, and
   delete `HANDOFF.md`.
