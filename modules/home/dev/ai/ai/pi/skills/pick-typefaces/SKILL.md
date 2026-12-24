---
name: pick-typefaces
description: Pick a heading and body typeface pairing with license, weights, fallback stack, loading code and type scale. Use when the user asks which fonts to use, wants a font pairing, or finds the current type generic. Do not use to restyle existing type without changing fonts (use impeccable typeset) or to draw a wordmark (use logo-design).
---

# Pick typefaces

## Inputs

- Product, audience, and the voice in exactly three words.
- The real headline and one real paragraph.
- Languages needed. Always include Portuguese unless told otherwise.
- Where it runs, plus limits on license, file size and self-hosting.

## Steps

1. Write the three voice words. Reject vague ones such as "modern" or "clean": ask what they rule out.
2. Open `references/sources.md` and shortlist three pairings that read differently from each other. At least one uses a single family in two roles.
3. For each pairing, confirm the license on the foundry page allows this use, including self-hosting web fonts.
4. Render all three with the real headline and paragraph, on one test page. Include:
   - `ação, coração, você, português, às, avô, três, Ã Ç É Õ`
   - `0123456789 1.234,56 R$ 10,00`, and a column of numbers for tabular figures
   - `Il1 O0 rn m`
5. Look at the render at phone and desktop widths. Reject a pairing with missing or badly placed diacritics, fallback glyphs, or confusable characters where codes are shown.
6. Choose one. Keep to two families and the fewest weights that work, usually two or three.
7. Write the loading code with `font-display: swap`, a subset that covers the needed languages, and a metric-matched fallback.

## Output

- **Pairing:** heading and body, with weights, license and source link.
- **Why:** one sentence tied to the three words.
- **Code:** `@font-face` or import, the two font stacks, and a scale of 5 to 7 sizes with line heights.
- **Rejected:** the other two, one line each.

## Done when

- [ ] The rendered test shows ã ç é õ correctly in every weight used.
- [ ] The license was read on the foundry or repository page in this session.
- [ ] No more than two families, and each loaded weight is used in the scale.
- [ ] Fallback stacks end in a generic family.
