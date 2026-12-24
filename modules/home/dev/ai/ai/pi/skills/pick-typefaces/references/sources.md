# Type sources

Checked 2026-12-21.

| Site | Use it for | License note |
|---|---|---|
| https://fonts.google.com | Browsing, filtering by language, fast hosting | Open licenses, mostly OFL. Confirm per family |
| https://www.fontshare.com | Free fonts from Indian Type Foundry | Free service under its own license. Read it before self-hosting |
| https://www.collletttivo.it | Expressive open-source display faces | Open-source foundry. Check diacritics, sets vary |
| https://fontjoy.com | Generating pairing ideas | Suggests pairs, does not supply fonts |
| https://www.typewolf.com | Seeing type on real sites | Editorial. Many fonts shown are commercial |

## Pairing rules of thumb

- Contrast in structure or in weight, not a little of both.
- Similar x-heights keep mixed lines even.
- A display face with weak diacritics can still work for a fixed Latin wordmark, never for headlines in Portuguese.
- Avoid pairing the first font the generator offers with the default sans. It reads as unchosen.

## Fallback metrics

Use `size-adjust`, `ascent-override` and `descent-override` on a local fallback `@font-face`, so text does not jump when the web font arrives.

## Source post
- https://x.com/hiimeprem/status/2133812035192496437
