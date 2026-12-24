# Word images — the box contract

The app side is wired and waiting. Whoever pushes the image box to the
`content-packs` branch only has to land these files; no app change is
needed afterwards.

## Where

On branch `content-packs`, next to `content-v2/`:

```
media/
  media_manifest.json
  256/<app_key>.webp    (card)
  512/<app_key>.webp    (zoom)
```

## Manifest

`media/media_manifest.json`:

```json
{
  "base_url": "https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/media",
  "items": {
    "W00001": {"card": "256/W00001.webp", "zoom": "512/W00001.webp"}
  }
}
```

- Keys are the word record ids (`app_key` in the image box), the same
  ids the word packs carry, so one picture serves every language.
- `base_url` may be omitted; the app defaults to the URL above.
- A plain string value (`"W00001": "256/W00001.webp"`) is accepted and
  serves both sizes, but the two-size form is the contract.
- Only relative `.webp` paths inside `media/` are loaded. Absolute
  URLs, `..`, other formats, and half entries (card without zoom or
  zoom without card) are dropped by the app, never guessed.

## Honest absence

Until the box lands, the manifest 404s and every word simply has no
picture: no placeholder, no broken frame. The same holds per word —
a key missing from `items`, or a file that fails to load, renders as
nothing. Pictures are 1:1, photorealistic, no text, no collages, no
people, no animals (repo constitution).
