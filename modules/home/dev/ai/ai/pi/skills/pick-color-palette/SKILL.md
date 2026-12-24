---
name: pick-color-palette
description: Pick a color palette with roles (background, surface, primary, accent, text), check its WCAG contrast and output CSS variables. Use when the user asks for colors, a color scheme, theme colors or a two-color pairing for an app or site. Do not use for chart or data-series colors (use dataviz) or for a full brand (use create-brand-direction).
---

# Pick a color palette

## Inputs

- Product type and audience.
- Mood in up to three words, and light, dark or both.
- Fixed colors: logo, brand, competitor colors to avoid.

## Steps

1. If brand colors exist, keep them and only fill the missing roles.
2. Open `references/palettes.md`. Match on product type first, then mood. Shortlist two. If neither fits, use a generator listed there or build from one fixed color.
3. Reject the default AI look: cream background, terracotta accent and a serif logo together. The Sand palette is close to it, so use it only when the brand gives a reason.
4. Assign the five roles. Primary is for the main action only. Accent never carries meaning alone.
5. Compute contrast with the snippet in the reference file. Do not estimate:
   - text on background and text on surface: at least 4.5
   - button label on primary: at least 4.5. Try white, black, then the palette's own text and background
   - primary on background, when it marks a control or large text: at least 3
6. Fix failures by changing lightness and keeping hue. Recompute every pair the changed color touches.
7. If both themes are needed, build the second from the same hues and run step 5 again.

## Output

```css
:root {
  --background: ; --surface: ; --primary: ; --on-primary: ; --accent: ; --text: ;
}
```

Then a table of pair, ratio and pass or fail, and one sentence on why this palette fits.

## Done when

- [ ] All roles have a value, including `--on-primary`.
- [ ] Ratios were computed, and every required pair passes.
- [ ] Any value changed from the source palette is listed.
- [ ] The result is not the cream, terracotta and serif default.
