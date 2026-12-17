# iFixit box: handoff

Written 2026-12-17. The design is finished and exported. **Nothing had been
printed yet** when this was written.

## To restart

1. Fill in **Print results** below. `README.md` explains what to look for.
2. Start `claude` in the root of this repo and say: *"Read
   ifixit-box/HANDOFF.md, I filled in the print results."*

To get the old conversation back instead, in the same folder:
`claude --resume 3e22207e-1427-4753-8d4b-1f632c7577be`

## Print results

**`fit.stl`**
- Hex hole that feels best (0.2 / 0.3 / 0.4 / 0.5 / 0.6):
- Lid groove that slides best (0.25 / 0.35 / 0.45):

**`outline.stl`**
- Tools that do not fit, and whether the pocket is too short, too narrow or too
  loose:

**`body.stl` and `lid.stl`**
- Lid (slides well / tight / loose):
- Click (holds / too weak / too stiff):
- Closed, upside down and shaken, what moves or falls out:
- Tools that are hard to lift out:
- Engraved names readable:

## Not tested yet

- Any real print: bit fit, lid fit, click strength, readable names.
- Pocket depths. `outline` only tests length and width, so the depths are first
  tested by the real box.
- Print time and filament use.

## When the box is done

Follow the last step of "Adding a print" in the root `CLAUDE.md`: record what
was learned, update the status, and delete this file.
