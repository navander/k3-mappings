# k3-mappings

Traktor Pro 4 controller mappings for the Allen & Heath Xone:K3, with layer diagrams.
Each mapping is published as a [release](../../releases) and shown on
[acido.tech/tooling/mappings](https://acido.tech/tooling/mappings/).

## Adding or updating a mapping

One folder per mapping; the folder name is its id (`xone-k3-4-deck-without-external-mixer`):

```
xone-k3-4-deck-without-external-mixer/
  xone-k3-4-deck-without-external-mixer.tsi   the mapping (exactly one .tsi)
  mapping.json         title, summary, tags and one entry per layer
  notes.md             description: release notes and the text on acido.tech
```

`mapping.json`:

```json
{
  "title": "Allen & Heath Xone:K3 – 4 decks (Traktor Pro 4)",
  "summary": "One sentence for link previews.",
  "tags": ["traktor", "xone-k3"],
  "layers": [
    { "title": "Mixing", "description": "Loops, hotcues, tempo, cue and play" }
  ]
}
```

Layer titles can't contain commas and descriptions can't contain `|`
(that's how they're passed to the renderer).

Push to `main`. Every mapping folder changed by the push is rendered and released as
`<folder>-v<N>` (one more than its last release), with the `.tsi`, light and dark
PNGs of each layer plus an overview, and `mapping.json`. Then acido.tech rebuilds.
To re-release without changes: *Actions → Release mappings → Run workflow*.

## Trying it locally

Needs [k3-tsi-editor](https://github.com/navander/k3-tsi-editor) next to this repo
(or `EDITOR_DIR=...`), `npm install` done in it, Google Chrome and `jq`.

```sh
scripts/release.sh xone-k3-4-deck-without-external-mixer --dry-run   # renders into dist/xone-k3-4-deck-without-external-mixer/
```

## Secrets (repo settings → Secrets and variables → Actions)

| Secret | Fine-grained token with |
|---|---|
| `EDITOR_TOKEN` | Repository `navander/k3-tsi-editor`, *Contents: Read-only* (to check out the private editor) |
| `SITE_TOKEN` | Repository `navander/acido.tech`, *Contents: Read and write* (to trigger its deploy) |
