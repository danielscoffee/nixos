# Page transition patterns

From https://x.com/koppkev/status/2133877969215230256 (7 clips). Descriptions come from six frames sampled per clip on 2026-12-21; durations in the clips were not measured.

| Pattern | What happens | Example site | Build with |
|---|---|---|---|
| Blue scribble | A thick brand-colored stroke draws across until it fills the screen, then unwinds from the new page | extrafazant.nl | SVG path with animated `stroke-dashoffset` in an overlay |
| Gradient sweep | The page fades through white, then a dark gradient clears to the new page | icomat.co.uk | Overlay with animated opacity or mask |
| Color stack | Each page has its own flat color. The next slides up over the last like a card | mindmarket.com | View Transitions, new page slides up |
| Diagonal wipe | The post names a diagonal wipe from a light page to a dark one; the sampled frames do not show the edge | estrela.studio | View Transitions with animated `clip-path` |
| Bending images | The old page dims, a white panel rises, and a row of project images bends as it slides in | segerman.dev | WebGL. The most expensive by far |
| Expanding box | The new page appears in a box that grows to full screen over the dimmed old one | coffee-tech.com | View Transitions with `clip-path: inset()` |
| Logo cover | A dark panel covers the page, the mark assembles in the center, and the panel leaves | dapper.agency | Overlay with inline SVG |

## Choosing

- Color stack needs a real color per section. Without that it is only a slide.
- Scribble and logo cover hide loading, so they suit slow full loads. They get tiring on repeat.
- Expanding box works best from a clicked card, so the growth has an origin.

## Tools
- https://transitions.dev has ready CSS transitions, including page ones. Its license forbids redistributing the library. Installed as `transitions-dev`.
- https://easings.net for comparing easing curves.
- https://animista.net for generating CSS keyframes.
