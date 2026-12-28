# Banner

`docs/assets/banner.png` (1800×945) is rendered from `banner.html` at 1.5× device scale.

The look follows the Blood language theme: `#0a0a0a` ground, `#dc1f3a` crimson, Anton wordmark with the drop mark and an ink-displacement filter, IBM Plex Mono copy with stamped highlights, and a grain overlay. The panel on the right is the Fluent design prototype screenshot in `design/screens/b-fluent-fire.png`.

Regenerate on macOS with headless Chrome:

```sh
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --hide-scrollbars \
  --force-device-scale-factor=1.5 --window-size=1200,630 \
  --screenshot=docs/assets/banner.png \
  "file://$PWD/design/banner/banner.html"
```

Fonts: Anton and IBM Plex Mono, both SIL Open Font License 1.1 (see `fonts/`).
