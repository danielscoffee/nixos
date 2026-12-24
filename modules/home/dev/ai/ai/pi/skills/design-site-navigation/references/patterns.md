# Navigation patterns

From https://x.com/koppkev/status/2132780215038571005 (10 clips). Descriptions come from six frames sampled per clip on 2026-12-21, so exact easing was not measured. "Fits" is a judgment, not a claim from the post.

| Pattern | What happens | Example site | Fits |
|---|---|---|---|
| Morphing menu | The trigger grows into a white panel over the right half. Hovering an item opens a second panel of image cards beside it | primeasialeather.com | 4 to 6 items with visual sub-pages, desktop |
| Bouncy bar | A compact centered bar expands downward into a small card with links and one image, over a dimmed page | sunday.ai | 4 to 6 items, friendly tone |
| Layered drawer | Colored bands drop from the top in sequence, then settle as a panel over the upper part of the page | jobyaviation.com | 5 or so items, strong brand colors |
| Side push | A dark panel takes the right half while the page shifts and dims. Large links reveal line by line | inversa.com | 4 to 6 items, editorial or premium |
| Bottom bar | A small bar fixed near the bottom grows upward into a rounded card | flowty.co | Phones first, 3 to 5 items |
| Serif drawer | A narrow white drawer from the left with a plain list of serif links. The page blurs behind | brunellocucinelli.com | 6 to 8 categories, shops |
| Diagonal slide | The page tilts and slides away, revealing a full dark screen with links and a changing image | exoape.com | 4 or so items, portfolios |
| Expanding pill | A small dark pill at the top extends into a narrow vertical panel below it | fourmula.ai | 4 to 8 items, compact product sites |
| Page drop | The page shrinks and drops, revealing tall image cards above it | realevate.agency | 3 to 4 visual destinations |
| Push-down drawer | A dark panel opens at the top in columns and pushes the page down | cominvi.com.mx | 6 to 9 links in groups, corporate |

## Cost

- Diagonal slide and page drop transform the whole page. Test on a slow phone, and with fixed or sticky elements inside the page.
- Push-down drawer moves content, so avoid animating height directly on long pages.
- Pages behind a full cover need `inert`, or keyboard users get lost.

## More examples
- https://www.navbar.gallery has real navbars on desktop and phone with the menu open.
