---
name: pick-icon-set
description: Pick one icon family for a project and set its size and stroke rules. Use when the user asks which icons to use, when an interface mixes icon styles, or before adding icons to a new project. Do not use to draw a logo or app icon (use logo-design) or an isometric illustration (use isometric-technical-drawing).
---

# Pick an icon set

## Inputs

- The list of icons needed, by meaning ("archive", "refund"), not by picture.
- Framework, body font and its weight, and the sizes icons will appear at.
- License and budget limits.

## Steps

1. Search the project for icon imports and inline SVGs. If one family already covers most needs, keep it and skip to step 5.
2. Write the needed list. Mark the 5 hardest, domain-specific ones. Those decide coverage.
3. Open `references/icon-sets.md`, shortlist three, and search each for the hard five first.
4. Check the license and whether the needed icons are in the free part. Pick the family with the best coverage. Never fill a gap from a second family: draw the missing icon on the same grid or change the label.
5. Match stroke to type. Compare the icon stroke with the stem of the body text at the real size: 1.5px usually suits regular weight at 20 to 24px, 2px suits medium and above.
6. Set the rules: one grid, two or three sizes, one stroke per size, one corner style, `currentColor`, and one meaning for filled icons (usually "selected").
7. Set accessibility: decorative icons get `aria-hidden="true"`. Icon-only buttons get a label and a target of at least 24px, or 44px on touch.

## Output

- **Family:** name, URL, license, price, package.
- **Coverage:** needed icons, matching name, and any gap.
- **Rules:** sizes, stroke, corners, fill meaning.
- **Migration:** files that use another family, if any.

## Done when

- [ ] Every needed icon maps to a name that exists in the set, or is listed as a gap.
- [ ] The license was opened in this session.
- [ ] Only one family remains in the plan. Brand logos are the only exception.
- [ ] Size and stroke rules are numbers.
