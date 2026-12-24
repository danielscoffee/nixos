---
name: design-site-navigation
description: Pick and specify one navigation pattern for a website, including open, close, focus and reduced-motion states. Use when designing or redesigning a site header, menu, hamburger menu or full-screen menu for a marketing, portfolio or content site. Do not use for a sidebar inside an app or dashboard (use design-app-sidebar).
---

# Design site navigation

## Inputs

- Every destination, with its priority. Mark the one conversion action.
- Devices and their share, if known.
- Brand tone: quiet, playful, premium, technical.
- Framework, and whether the page already uses a motion library.

## Steps

1. Count the top-level destinations. Merge until there are 7 or fewer. If there are 4 or fewer and they fit, show them as plain links on desktop: hiding them behind a menu costs discovery.
2. Open `references/patterns.md` and choose one pattern by item count, device and tone. State why the runner-up lost.
3. Keep the conversion action visible outside the menu at every width.
4. Specify each state: closed, opening, open, item hover and focus, current page, closing. Give durations and easing, and keep opening under 400ms. The menu must accept a close while it is still opening.
5. Specify keyboard and assistive behavior:
   - the trigger is a `<button>` with `aria-expanded` and `aria-controls`
   - Escape closes and returns focus to the trigger
   - a menu that covers the page traps focus and makes the rest `inert`
   - a small dropdown does not trap focus, and closes when focus leaves
6. Specify reduced motion: same layout, an opacity change or no transition.
7. Specify phone: reachable trigger, targets of 44px or more, no hover-only content, scroll when the menu is taller than the screen.
8. If asked to build, implement and then test with the keyboard only.

## Output

- **Pattern** and one-line reason.
- **Structure:** ordered items, groups, visible action.
- **State table:** state, layout, motion, duration, focus.
- **Phone and reduced-motion versions.**

## Done when

- [ ] One pattern, with 7 or fewer top-level items.
- [ ] Open, close, focus and reduced-motion states are all specified.
- [ ] Tab, Shift+Tab, Enter and Escape behavior is written, and tested if built.
- [ ] The conversion action is visible with the menu closed.
