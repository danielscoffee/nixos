# Palettes

Hex codes were read from the values printed on the source images (2026-12-21).

| Name | Suggested for | Background | Surface | Primary | Accent | Text |
|---|---|---|---|---|---|---|
| Velvet | portfolio, editorial | #120A14 | #1E1222 | #C8407A | #E7B7D4 | #F6EAF1 |
| Matcha | wellness, habits | #F2F4E8 | #FBFCF5 | #4F7A2E | #D98E3B | #1B2414 |
| Indigo | productivity, teams | #0A1026 | #121A3A | #3D6BFF | #FF8A5C | #E9EDFF |
| Sorbet | social, lifestyle | #FFF1EA | #FFFBF8 | #E23E68 | #7C5CFF | #2B1420 |
| Lagoon | travel, booking | #04181B | #0A262B | #17B8A6 | #F4C95D | #E4F6F4 |
| Lilac | notes, journaling | #F3EFFA | #FCFAFF | #7A4FC4 | #8FB02E | #1F1730 |
| Crimson | sports, live scores | #160709 | #251012 | #E8263C | #F2D7B6 | #FBECEE |
| Sand | commerce, marketplace | #F6EFE3 | #FFFBF3 | #B5652D | #2F5D62 | #241B12 |
| Nebula | AI, creative tools | #0E0A1F | #191233 | #8B5CF6 | #3EE6C1 | #EFEAFF |
| Citrus | food, recipes | #FFF9E3 | #FFFEF6 | #D9720B | #2E7D5B | #2A2110 |
| Glacier | weather, outdoor | #E8F0F6 | #F8FBFD | #1E6FA8 | #E2554F | #0F1E2B |
| Copper | finance, investing | #14100C | #211A14 | #D07A45 | #6FB7A7 | #F5EDE4 |

## Contrast, already computed

Text on background and on surface is above 14 in all twelve. The button label is where they fail.

| Name | White on primary | Black on primary | Primary on background |
|---|---|---|---|
| Velvet | 4.69 | 4.47 | 4.14 |
| Matcha | 5.05 | 4.15 | 4.54 |
| Indigo | 4.42 fails | 4.74 | 4.25 |
| Sorbet | 4.09 fails | 5.12 | 3.71 |
| Lagoon | 2.48 fails | 8.44 | 7.33 |
| Lilac | 5.61 | 3.74 | 4.95 |
| Crimson | 4.39 fails | 4.77 | 4.46 |
| Sand | 4.31 fails | 4.86 | 3.77 |
| Nebula | 4.23 fails | 4.95 | 4.58 |
| Citrus | 3.30 fails | 6.36 | 3.12 |
| Glacier | 5.39 | 3.89 | 4.68 |
| Copper | 3.20 fails | 6.55 | 5.90 |

## Two-color pairings

| Pair | Ratio |
|---|---|
| Aubergine #3B1F4A + Lemon Curd #F2E3A1 | 10.99 |
| Forest #1F3D2B + Blush #F4C3C2 | 7.62 |
| Midnight #141B3C + Saffron #F2B632 | 9.19 |
| Cobalt #2340B0 + Marigold #F5A623 | 4.26, large text only |
| Espresso #3A241C + Powder Blue #BFD9EE | 9.92 |
| Plum #5E2750 + Sage #B9C9A3 | 6.34 |
| Cherry #B3123A + Buttercream #FBE8B5 | 5.64 |
| Olive #4E5426 + Lavender #CFC0F0 | 4.75 |

## Contrast snippet

```python
def L(h):
    v = [int(h.lstrip('#')[i:i+2], 16) / 255 for i in (0, 2, 4)]
    v = [c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4 for c in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]

def ratio(a, b):
    hi, lo = sorted((L(a), L(b)), reverse=True)
    return (hi + .05) / (lo + .05)
```

Round down when reporting: 4.49 fails.

## Generators
- https://huemint.com (suggests colors by role)
- https://colorhunt.co (four-color palettes; you assign the roles)

## Source posts
- https://x.com/adrien_ninet/status/2133870602260021439 (12 palettes)
- https://x.com/adrien_ninet/status/2133501247483506832 (8 pairings)
- https://x.com/tobiadonadon_/status/2130422810359087576 (the default AI look)
