# iFixit box

A box with a sliding lid that replaces the iFixit 54-bit case. It also holds
the black and blue driver, the angled tweezers and the spudger, which have no
place in the original case. Everything stays in its place when the box is
carried, even upside down.

Size: 158.2 x 181 x 33.6 mm.

![The open box with dummy tools in place](preview.png)

From back to front: silver driver, flexible extension, black and blue driver
with the adapter beside it, tweezers, spudger, six nut drivers, 48 bits.

- To take out a tool, press its left end down: the other end comes up.
- The tweezers lie logo up, with the tip cover on and the bent tip on the left.
- The lid slides out at the front, so a half-open lid already shows the bits.

The iFixit case marks some bits with symbols. Here they have letters: `P2`,
`P5` and `P6` are the star (pentalobe) bits, `TRI3` is the triangle bit (the
flat 3.0 is in the same row), and `MAG` is the magnet, next to the nut drivers.

## Parts

| `part` | What it is |
|---|---|
| `fit` | Test print: hex holes and lid grooves at several clearances, and a loose lid piece |
| `outline` | Test print: 2 mm plate with the pocket outlines |
| `body`, `lid` | The box |
| `assembly` | Preview with dummy tools, not for printing |
| `check` | Collision check, must be empty |

Export them all, from this folder:

```sh
mkdir -p stl
for p in fit outline body lid; do
    openscad -D "part=\"$p\"" -o stl/$p.stl ifixit_box.scad
done
```

## Printing

The settings are the [default ones](../README.md#print-settings). The lid goes
on the bed with its wide face down, which is how it is exported.

Print the two test pieces first. The body is a long print to get wrong.

1. **`fit`**: try a bit in each hex hole and slide the loose lid piece into
   each groove. The bit should drop in and lift out easily without wobbling
   much. The lid piece should slide freely without rattling. The model uses the
   0.3 hole and the 0.35 groove.
2. **`outline`**: lay the five long tools, the nut drivers and the adapter in
   it. It shows whether the length and width of each pocket are right, but not
   the depth.
3. **`body`** and **`lid`**: load the box, close it, turn it upside down and
   shake it. Nothing should leave its place and the lid should stay shut.

## If something does not fit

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
| Tools hard to lift out | `proud` (now 4): higher sticks out more, up to 4.7; or raise `well_d` (now 4) | body |
| Names hard to read | `label_size` (now 3.4) or `label_depth` (now 0.6) | body |

The model stops with an error if a value makes a wall too thin or a pocket too
shallow.

Narrower lid for a body that is already printed, 0.2 mm less per side:

```sh
openscad -D 'part="lid"' -D 'lid_w=152.8' -o stl/lid.stl ifixit_box.scad
```
