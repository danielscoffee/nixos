---
name: pick-motion-library
description: Pick one animation or rendering library for a task after checking maintenance and license. Use when the user asks which library to use for UI motion, video in code, canvas scenes, math explainers, Lottie playback, GIF export or 3D. Do not use to write the animation (use animate, the gsap skills or remotion-best-practices) or to choose a whole frontend stack (use high-end-frontend).
---

# Pick a motion library

## Inputs

- What moves, what triggers it, and where the result is seen: live page, video file, GIF.
- Framework and language, and animation libraries already installed.
- Bundle, license and team-size limits.

## Steps

1. Read `package.json` or the equivalent. If an installed library can do it, recommend that and stop.
2. Classify the task: interface motion, scroll or timeline sequence, video render, 2D canvas, vector playback, 3D, or export.
3. Check whether CSS alone is enough. Hover, fade, simple enter and exit usually are. If so, say so and stop.
4. Open `references/libraries.md` and take the row for the task. Consider at most three.
5. Check each repo now: last commit, last release, license, open critical issues. The dates in the table age. Treat no commits in 18 months as a risk to justify, and archived as a no.
6. Check license against use. Some need payment above a company size.
7. Recommend one. Name one condition that would change the answer.

## Output

- **Pick:** name, repo, license, last commit with the date you checked.
- **Why it fits,** in one sentence tied to the task.
- **Cost:** bundle size or render time, and what must be learned.
- **Would change if:** one condition.
- **Next:** the skill that writes the code.

## Done when

- [ ] Existing dependencies and plain CSS were ruled out explicitly.
- [ ] Last commit and license were checked in this session.
- [ ] Exactly one recommendation.
- [ ] No animation code was written.
