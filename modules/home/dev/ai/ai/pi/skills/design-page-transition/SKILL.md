---
name: design-page-transition
description: Pick and implement one transition between pages or routes on a website. Use when the user wants navigation between pages to feel smooth, asks for a wipe, cover or shared-element route change, or mentions page transitions without naming React's ViewTransition API. Do not use for motion inside one page (use animate), for the hero's intro (use design-hero-section) or for React ViewTransition code (use react-view-transitions).
---

# Design a page transition

## Inputs

- Framework and router, and whether navigation is client-side or full page loads.
- Which routes need it. Rarely all of them.
- Brand color, mark, or shared image that could carry the transition.
- Browser support needed.

## Steps

1. Read the router setup. Decide the mechanism in this order:
   - full page loads: cross-document View Transitions in CSS
   - client-side router: the framework's own View Transitions support, else `document.startViewTransition`
   - overlay element only if the effect cannot be done with the above
2. Check current browser support for that mechanism. Unsupported browsers must simply navigate.
3. Open `references/patterns.md` and choose one pattern. If users move between pages many times per session, choose a crossfade or none.
4. Set timing: 200 to 400ms for frequent navigation, 700ms at most for a showpiece. Start the route change at once. Never wait for the animation to begin loading.
5. Make it interruptible: a second click, Back or Escape must win, with no queue and no blocked input.
6. Preserve state: move focus to the new page's heading or main region, announce the title, restore scroll on Back, start at the top on new pages, and respect hash links.
7. Under `prefers-reduced-motion: reduce`, skip it.
8. Implement on one route pair, test, then extend.
9. Test: slow network, fast double click, Back and Forward, keyboard only, reduced motion, opening in a new tab.

## Output

- **Pattern, mechanism, duration, easing** and routes covered.
- The code change, as a small diff.
- **Test results** for the list in step 9.

## Done when

- [ ] One transition only, and it never delays the data request.
- [ ] Double click and Back during the animation work.
- [ ] Focus and scroll are correct after every navigation.
- [ ] Reduced motion and unsupported browsers navigate instantly.
