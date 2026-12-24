---
name: pick-background-effect
description: Pick one background treatment for a page or section (gradient, shader, blob or retro video filter), or decide it needs none. Use when the user asks for an animated background, gradient, shader, aurora, noise or VHS look behind content, or says a section feels flat. Do not use to design the whole first screen (use design-hero-section) or to choose brand colors (use pick-color-palette).
---

# Pick a background effect

## Inputs

- The section, its content and its text colors.
- What feels wrong today, in the user's words.
- Brand colors, framework, target devices.

## Steps

1. Test the section with a flat color and better spacing first. If that fixes the complaint, recommend "none" and stop.
2. Name the job in a few words: depth, warmth, brand recognition, period mood. "Looks cool" is not a job.
3. Open `references/effects.md` and choose the cheapest type that does the job, in this order: CSS gradient, static image, blob, shader, filtered video.
4. Use brand colors. Keep detail and movement away from text.
5. Check contrast over the brightest and the darkest frame, sampling pixels behind the text. Body text needs 4.5 in both. Fix with placement or a scrim, not a text shadow.
6. Set the budget and write it down: one live canvas per page, device pixel ratio capped at 1.5, about 30 frames per second, paused off screen and in hidden tabs, under 4ms of GPU time per frame on the target phone.
7. Provide a static fallback: a poster image or CSS gradient. Use it under reduced motion, without WebGL and on data saver, and as the first paint.
8. Check the license of the asset or library.

## Output

- **Decision:** the effect, or none, with the job it does.
- **Source and license.**
- **Settings:** colors, speed, placement.
- **Contrast table:** brightest and darkest frame.
- **Budget and fallback.**

## Done when

- [ ] "None" was considered, and the reason is written.
- [ ] One effect only, and contrast passes on both extreme frames.
- [ ] The static fallback exists and was viewed.
- [ ] It pauses off screen and under reduced motion.
