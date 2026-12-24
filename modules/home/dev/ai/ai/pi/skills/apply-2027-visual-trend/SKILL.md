---
name: apply-2027-visual-trend
description: Decide whether one of four predicted 2027 visual trends (mascots, algorithmic nature, modern relics, glossy realism) fits a brand, then apply it to one surface. Use when the user asks for something current, trendy or fresh for 2027, or names one of those trends. Do not use to define a new brand (use create-brand-direction) or to pick a background (use pick-background-effect).
---

# Apply a 2027 visual trend

"None" is the most common right answer.

## Inputs

- The brand: guidelines, live site, tone, audience.
- The surface being considered and how long it will live.
- Production means: illustrator, photographer, image model, code.

## Steps

1. Describe the brand in three words, and the audience's reason to trust it.
2. Open `references/trends.md`. Score each trend 0 to 2 on: supports the brand's idea, suits the audience, can be produced well with the means available, still acceptable in two years.
3. If no trend scores 6 or more out of 8, or "supports the brand's idea" is 0, recommend "none". Suggest what to improve instead, and stop.
4. Otherwise choose one trend. State the brand reason without using the word "trend".
5. Choose one surface: a campaign page, a launch post, an empty state, packaging. Not the logo, navigation or core product UI.
6. Specify the application: subject, palette from the brand, what stays unchanged, and how the result differs from the common version of the trend.
7. If producing images, check license and consent, do not imitate a living artist, and compress before shipping.
8. Write how it could date, and the exit: what gets removed and what the surface looks like after.

## Output

- **Score table** for the four trends.
- **Decision:** one trend, or none, with the reason.
- **Application:** surface, spec, what stays unchanged.
- **How it could date,** and the exit plan.

## Done when

- [ ] All four trends are scored, and "none" was a real option.
- [ ] One surface at most is changed.
- [ ] The brand's colors and type are unchanged.
- [ ] Aging risk and exit plan are written.
