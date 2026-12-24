---
name: make-ascii-art
description: Turn an image or shape into ASCII art for the web, as text or canvas, with an accessible label. Use when the user asks for ASCII art, a text-rendered image, a terminal-style picture or a character-grid effect. Do not use for halftone or line graphics with labels (use make-micrographic) or for a page background (use pick-background-effect).
---

# Make ASCII art

## Inputs

- The source image or shape, and the right to use it.
- Where it goes, its size in pixels, still or animated.
- Background and text colors, one color or many.

## Steps

1. Check the source. It needs one clear subject, strong light and dark areas, and a plain background. Crop, remove the background and raise contrast before converting.
2. Choose the output:
   - text in `<pre>`: one color, up to about 120 columns, selectable and light
   - canvas: color per character, large grids or animation
3. Choose the grid. Start with columns = width in px / (font size x 0.6). Rows = columns x image height / image width x (character width / line height), about 0.5 to 0.6 for that last factor. Without it the picture is stretched.
4. Choose a ramp from `references/ascii.md`. On a dark background dense characters are bright; on a light one reverse the ramp.
5. Convert with a short local script: resize to the grid, compute luminance, map to the ramp. Do not upload private images to a web tool.
6. Render in the real font and look at it at display size. If the subject is not recognizable in two seconds, fix contrast or crop first, then add columns.
7. Set `font-family` to a mono stack, fixed `line-height`, `white-space: pre`, no ligatures, and scale the font size with the container so it never wraps.
8. Make it accessible: the wrapper gets `role="img"` and an `aria-label` that says what is pictured; the characters get `aria-hidden="true"`. If it is only decoration, hide the whole thing.
9. If animated, cap it near 12 to 24 frames per second, pause off screen, and show a still frame under reduced motion.

## Output

- The art as a file or component, plus the conversion script.
- Settings: columns, rows, ramp, font, colors.
- The label text.

## Done when

- [ ] The subject is recognizable at display size on desktop and at 390px.
- [ ] Proportions match the source.
- [ ] Screen readers get one label and no characters.
- [ ] Reduced motion shows a still, if it was animated.
