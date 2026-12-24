---
name: design-hero-section
description: Pick one hero concept for a website and specify its layout, motion and copy slots. Use when designing or fixing the first screen of a landing page, homepage or portfolio. Do not use for transitions between pages (use design-page-transition), for only the background (use pick-background-effect) or for the whole page (use impeccable).
---

# Design a hero section

## Inputs

- The visitor, what they already know, and the one action wanted.
- Real assets: product shots, video, photography, wordmark. Note what is missing.
- Framework, performance limits and brand tokens.

## Steps

1. Write the one message in a sentence of 12 words or fewer. If it needs "and", choose. Do not go on without it.
2. List the copy slots: headline, one supporting line, main action, optional second action, optional proof. Leave `[NEEDS REAL DATA]` where proof is missing.
3. Open `references/patterns.md`. Choose the pattern that serves the message with assets that exist. "None, static" is a valid choice.
4. Specify the first static frame as if motion did not exist. The message and the main action must be readable in it.
5. Specify the motion: trigger, what moves, duration, end state. An intro must not hold back the headline or action for more than a second, and must not replay on every visit.
6. Set a budget and write it down. Starting point: LCP under 2.5s on a mid-range phone, layout shift under 0.1, video under 2MB with a poster, no animation library loaded only for the hero.
7. Specify the phone version: crop, type size, order of slots. Do not just shrink the desktop.
8. Specify reduced motion: show the end state at once and pause video.
9. If asked to build, screenshot the first frame with JavaScript off, then at 390px and 1440px.

## Output

- **Message**, then **Pattern** and the reason it serves that message.
- **Copy slots**, filled.
- **Layout** for desktop and phone.
- **Motion spec** and reduced-motion version.
- **Budget** as numbers.

## Done when

- [ ] One message, and the headline states it.
- [ ] The static frame works without motion or JavaScript.
- [ ] Phone and reduced-motion versions are specified.
- [ ] The budget has numbers, measured if built.
- [ ] No invented proof.
