# ASCII reference

## Ramps, dark to dense

| Name | Characters | Use |
|---|---|---|
| Short | ` .:-=+*#%@` | Default, up to 80 columns |
| Blocks | ` ░▒▓█` | Posters, few tones. Check the font has them |
| Dots | ` ·•●` | Soft, halftone feel |
| Binary | ` 01` | Texture only, poor tone |
| Letters | A word, repeated | Tone comes from color or opacity |

Order any custom ramp by measured ink coverage in the real font, not by eye.

## Minimal converter

```python
from PIL import Image
RAMP = " .:-=+*#%@"
def ascii_art(path, cols=100, aspect=0.55, invert=False):
    im = Image.open(path).convert("L")
    rows = max(1, round(cols * im.height / im.width * aspect))
    px = list(im.resize((cols, rows)).getdata())
    ramp = RAMP[::-1] if invert else RAMP
    line = lambda r: "".join(ramp[p * (len(ramp) - 1) // 255] for p in px[r * cols:(r + 1) * cols])
    return "\n".join(line(r).rstrip() for r in range(rows))
```

Needs Pillow. The default suits light text on dark; pass `invert=True` for dark text on light.

## What works in the examples

- Colored characters on black, one subject, plenty of black around it: a jellyfish, a butterfly.
- Horizontal bands of characters used as scanlines, so the image reads from afar and the texture up close.
- Small captions in the same mono type. Keep them true.

## Banknote effect

A related look: tone comes from the thickness of parallel wavy lines in one ink color on a tinted paper, as in engraving. Build it by displacing horizontal lines slightly and setting stroke width from luminance. The example is a classical sculpture in green on cream.

## Tools
- https://www.ascii-magic.com converts images and video in the browser, 100+ effects, no signup.
- https://devault.design/ascii-art-generator/library/ is a library of finished looks, each opening in a generator. Check its terms before reusing a piece.

## Source posts
- https://x.com/Skirook/status/2134901606370156578
- https://x.com/Skirook/status/2132855753224380909 (four videos; frames viewed for three)
- https://x.com/kail_designs/status/2133464496408756248 (banknote effect; one of nine images viewed closely)
