# 3d-prints

Things I design in [OpenSCAD](https://openscad.org/) and print in PLA on a
Bambu Lab A1. Each folder is one print, with its own README.

| Print | What it is | Status |
|---|---|---|
| [ifixit-box](ifixit-box/README.md) | Sliding-lid box for the iFixit 54-bit kit and three extra tools | Designed, test prints pending |
| [watering-can-rose](watering-can-rose/README.md) | Push-on rose for a watering can with a 12.3 mm spout tip, in a shower and a fine version | Printed: the shower rose is in use, the fine rose does not pour smoothly |

## Export and print

The STL files are not in git, because they can be exported from the `.scad`
files at any time. Each model has a `part` variable that selects what to
export, and the print's README lists its parts:

```sh
cd ifixit-box
mkdir -p stl
openscad -D 'part="lid"' -o stl/lid.stl ifixit_box.scad
```

Then open the STL in Bambu Studio. To look at a model or change it, open the
`.scad` file in OpenSCAD: the sizes are variables at the top of the file.

Engraved text uses the font Liberation Sans Narrow. On Ubuntu it is in the
package `fonts-liberation-sans-narrow`. Without it OpenSCAD uses another font,
and the text may not fit.

## Print settings

These apply unless a print's README says otherwise:

| Setting | Value |
|---|---|
| Material | PLA |
| Nozzle | 0.4 mm |
| Layer height | 0.2 mm |
| Walls | 3 |
| Infill | 15% |
| Supports | none |

How tightly parts fit depends on the printer and the filament. Prints with
parts that must fit together come with a small test piece: print that first.
