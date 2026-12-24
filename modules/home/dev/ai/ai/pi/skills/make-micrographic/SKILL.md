---
name: make-micrographic
description: Produce one small technical-looking graphic as SVG, such as a halftone, lattice, wireframe surface or line field with tiny mono labels. Use when the user asks for a micrographic, a spec-label graphic, a technical ornament or a small generative figure for a site, poster or card. Do not use for charts (use dataviz), isometric objects (use isometric-technical-drawing), component spec sheets (use dimensional-drawing) or logos (use logo-design).
---

# Make a micrographic

The style borrows the look of measurement. Every label must therefore be true.

## Inputs

- The concept or data point it stands for. Ask if there is none.
- Where it goes, at what size, on which background.
- One or two colors, and the project's mono font if it has one.

## Steps

1. Write the concept as "X shown as Y", for example "daily load shown as dot size". If you cannot, stop and ask for a real subject.
2. Open `references/style.md` and choose one motif and one frame layout.
3. Generate the geometry with a short script, not by hand. Use a function of position, a fixed seed and rounded coordinates. Keep the script so the graphic can be regenerated.
4. Add 3 to 6 labels. Each must be a name, a real value, a real date, or a parameter of the drawing itself, such as "grid 24 x 18" or "angle 45°". No invented serial numbers, coordinates or readings.
5. Lay it out: one dominant figure, thin rules, at most two text sizes, at least a third of the area empty.
6. Export a clean SVG: `viewBox`, no editor metadata, `currentColor` where possible, shapes grouped, under about 100KB. Convert text to paths, or name a fallback mono font.
7. Add `<title>` and `<desc>` if it carries meaning. Otherwise mark it `aria-hidden="true"`.
8. Render to PNG at the real display size and look at it. If labels fall under about 9px or dots blur together, simplify and render again.

## Output

- The `.svg` file and the script that made it.
- A table of label, what it means and where the value came from.
- The render at display size.

## Done when

- [ ] One motif, one or two colors, 3 to 6 labels.
- [ ] Every label is traceable to a fact or to the drawing's own parameters.
- [ ] The SVG parses, and was viewed at its real size.
- [ ] It does not reproduce a composition from the references.
