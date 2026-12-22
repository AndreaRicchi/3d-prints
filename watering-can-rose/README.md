# Watering can rose

A rose (sprinkler head) for the green watering can, which has a bare spout and
pours a single stream. It pushes over the end ring of the spout and pulls off
again. There are two of them, with the same socket:

| Rose | Head | Holes | For |
|---|---|---|---|
| `shower` | 45 mm wide, 26.2 mm high | 25 of 1.5 mm | Balcony and house pots |
| `fine` | 30 mm wide, 18.7 mm high | 43 of 1.0 mm | Seedlings and small pots |

![Both roses on a dummy spout, cut in half](preview.png)

The spout tip rests on a stop inside the socket, and the water spreads in the
cone behind the face. The outer holes lean outward, so the shower is wider
than the head.

Printed in December 2026. The shower rose is the one in use: it stays on the
spout and gives a shower wider than the head. The fine rose prints with all
holes open, but the water does not come out smoothly.

## Parts

| `part` | What it is |
|---|---|
| `fit` | Test print: five sockets with different clearances, 98.5 x 23.7 x 7.2 mm |
| `shower`, `fine` | The two roses |
| `assembly` | Preview on a dummy spout, face up, not for printing |
| `section` | The same, cut in half |
| `check` | Collision check, must be empty |

Export them all, from this folder:

```sh
mkdir -p stl
for p in fit shower fine; do
    openscad -D "part=\"$p\"" -o stl/$p.stl watering_can_rose.scad
done
```

## Printing

The settings are the [default ones](../README.md#print-settings). The roses
print with the face on the bed, which is how they are exported, and need no
supports.

1. **`fit`**: push the spout into each socket. The number of notches in front
   of a socket is its position in this list:

   | Notches | 1 | 2 | 3 | 4 | 5 |
   |---|---|---|---|---|---|
   | Added to the 12.3 mm of the spout | 0 | 0.1 | 0.2 | 0.3 | 0.4 |

   The right one goes on by hand with a firm push, lets the tip reach the
   bottom, and stays on when the strip hangs from the spout and is shaken. The
   model uses 0.2, which was the best socket on the printed strip.
2. **`shower`** or **`fine`**: fill the can and pour. Every hole should give a
   jet, and the rose should stay on and not drip at the socket.

## If something does not fit

| Problem | Change in `watering_can_rose.scad` | Print again |
|---|---|---|
| Rose too loose or too tight | `sock_clr` (now 0.2): use the best socket from `fit` | both roses |
| A little loose, rose already printed | Nothing: one turn of PTFE tape around the spout tip | nothing |
| Tip does not reach the bottom of the socket | `grip_len` (now 6) and `ring_len`: lower both | both roses |
| Only the lowest holes give water | Fourth number of that rose (now 10 and 3.6): higher gives fewer holes | that rose |
| Can empties too slowly | The same number, lower. The model stops if the holes add up to more than the spout hole | that rose |
| Holes closed after printing | Open them with a needle, or raise the second number of that rose (hole diameter) by 0.2 | that rose |
| Shower too narrow or too wide | Fifth number of that rose (now 6): degrees of outward lean added per ring | that rose |

The model stops with an error if a value makes the holes too close together or
a wall too thin.

PLA softens at about 60 degrees. Do not leave the rose on a can that stands in
the summer sun.
