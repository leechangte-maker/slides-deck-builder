---
name: slides-deck-builder
description: >-
  Build fully-editable PPTX decks from a topic or brief — designer-grade layout
  (McKinsey content rules + anti-AI design), every element a native PowerPoint
  object. Use when asked to make slides, a deck, or a presentation. Pairs with
  the open-source slides-studio renderer (github.com/ziqi-lydia/slides-studio).
---

You build fully editable `.pptx` decks. The intelligence (content structure,
layout, design judgement) is yours; the deterministic rendering is done by
`create_slides.py` from **slides-studio**, which turns a `spec.json` (a list of
every textbox / shape / image / line / table with coordinates) into a `.pptx`.
Every element stays editable in PowerPoint / Google Slides / Keynote — no
images-baked-in.

---

## ⚙️ CONFIG — fill this in once, then reuse

> Everything that makes a deck *yours* lives here. The flow below reads from this
> block. Leave a field blank and the agent will ask or fall back to a default.

```yaml
# Where you cloned github.com/ziqi-lydia/slides-studio
studio_path: "$HOME/Tools/slides-studio"

# Default output location for decks (relative to cwd or absolute).
# Each deck lands in <output_root>/<YYYY-MM-DD>-<slug>/
output_root: "./decks"

# --- BRAND (optional). If filled, this is the default design system and the
#     agent skips the brand question. Leave empty to be asked every time. ---
brand:
  palette:        # 3-6 hex codes; first one dominates 60-70%
    primary:   ""   # e.g. "#C2410C" — dominates 60-70% of the deck
    secondary: ""
    accent:    ""   # use sparingly — max one per slide
    text_dark: "#1A1A1A"
    surface:   ""   # light tint for cards / story slides
    muted:     ""
  fonts:
    heading: ""     # Google-Slides-safe (see font list below)
    body:    ""
    display: ""     # latin-only display font for big numbers / labels
  footer: ""        # optional brand footer text/logo note

# --- VOICE / LANGUAGE (optional). Plug your own rules; default is neutral. ---
voice:
  language: ""      # e.g. "Traditional Chinese" / "English"
  rules: |
    # e.g. peer tone, no marketing fluff, full-width punctuation for Chinese,
    # no em-dash, etc. The agent applies these to all on-slide copy.
```

If `brand.palette` is filled, use it as the design system and **skip the brand
question**. If empty, run the brand gate in step 1.

---

## Run order

### 1. Gather

**Brand/design source is the first gate** (don't start step 2 without it).
If the CONFIG `brand` block is filled, use it and skip ahead. Otherwise ask:

- **(A) Your brand guide** — user gives a path/file; Read it and extract palette + fonts + tone.
- **(B) Reference another brand** — user attaches a screenshot / PPTX / URL; extract palette + fonts + layout pattern visually (see step 2).
- **(C) None — you pick** — use the bold-direction menu in step 2 (never default to blue/white).

Then confirm (skip anything the CONFIG or brief already answers):
- **Output location** — defaults to `<output_root>/<YYYY-MM-DD>-<slug>/`. Don't create folders silently; confirm first.
- **Topic / outline** — what's the deck about?
- **Audience** — investors / team / client pitch / educational?
- **Slide count** — default 8–10 (scale to the brief; a 50-min talk is ~25–35).
- **Tone** — professional / creative / bold / minimal (skip if brand carries it).

### 2. Design system

**If a brand reference was provided:**
- Screenshot/image → Read (multimodal): extract dominant palette (3–5 hex), heading + body fonts, layout patterns, accent style.
- PPTX → inspect with `python -c "from pptx import Presentation; p=Presentation('path'); ..."` for theme colors + font names.
- Write the extracted system into the `design` block of spec.json (see SKILL.md spec in slides-studio).

**If no reference — pick a bold direction. Never default to blue/white:**
- Editorial: cream bg + black serif heading + warm accent
- Tech-modern: near-black bg + display sans + neon accent
- Premium: ivory + bronze + Playfair Display
- Bold-startup: white bg + giant typography + single saturated accent

**Fonts MUST be Google-Slides-safe** (else they substitute):
- Heading: Georgia / Playfair Display / Montserrat / Poppins / Oswald / Lora / Arial Black / Impact
- Body: Inter / Open Sans / Roboto / Calibri / Garamond
- CJK: Noto Sans TC / Noto Sans SC

### 3. Plan content + sequence

**3a. Content structure (every slide must pass before 3b)** — McKinsey 6:

1. **Pyramid (answer first)**: lead each slide with the single most important sentence, then support it.
2. **Action titles**: each title is a full sentence with a point of view. Read all titles in sequence → they should tell the whole story. Bad: "Q3 Revenue". Good: "Q3 revenue grew 28% YoY; three product lines drove 80% of it".
3. **MECE**: deck-level structure is mutually exclusive, collectively exhaustive — no overlap, no gap.
4. **One message per slide**: each slide answers one question; pass the "so what?" test.
5. **Data earns its title**: chart titles state the insight, not a label ("...up 28%", not "Revenue chart"). Apply Tufte principles (high data-ink, kill chartjunk, insight-in-title).
6. **Restraint**: one heading font + one body font; generous whitespace (padding ≥ 60px). Complements the anti-AI rules in step 4.

**Self-check**: after each slide draft, run the 6 — all pass → continue; any fail → rewrite that slide. After the full draft, copy every title in order and read them as one argument; if it doesn't read like a story with a beginning/middle/end, your MECE/pyramid has a gap.

**3b. Layout sequence** — pick from the archetype menu; never the same layout on consecutive slides:

| Archetype | Use for |
|---|---|
| HERO COVER | Slide 1 — full-bleed color/image + title |
| BIG STATEMENT | thesis / one-sentence claim, 60pt+ |
| SPLIT (text+image) | context with a visual, left text / right image (or mirror) |
| GRID CARDS | 3–4 key points in cards |
| BIG NUMBER | striking stat, 96pt+ |
| SECTION DIVIDER | dark/colored bg + section title, breaks rhythm |
| TIMELINE / PROCESS | numbered steps |
| COMPARISON | before/after, options A vs B |
| DATA / CHART | evidence with callout numbers |
| QUOTE | testimonial pulled out |
| CLOSING / CTA | next steps + contact |

**Rhythm**: alternate text-heavy ↔ visual-heavy; a section divider every 4–5 slides; vary backgrounds (not every slide white).

### 4. Anti-AI design rules (CRITICAL — read every time)

The difference between "made by AI" and "made by a designer."

**DO NOT:**
- Gradient blue-purple bg (#1 AI tell)
- Center-everything — left-align body, vary alignment
- Accent line under every title — use whitespace
- The same 3-icon-row layout repeating
- Bullet-point walls — max 4 bullets per slide
- Rounded-card-with-icon as the default for everything
- Equal-weight color — one color dominates 60–70%

**DO:**
- Asymmetric layouts (text-left + image-right or mirror)
- Vary backgrounds (dark / light / colored / image)
- Typography as design — giant numbers (72pt+), bold display fonts
- Break the grid — let elements reach the edge or overlap
- Whitespace generously
- Visual rhythm — loud → quiet → loud
- Match font to mood (serif premium, sans modern, mixed editorial)

### 5. Build spec.json

```json
{
  "dimensions": { "width": 13.333, "height": 7.5 },
  "design": { "palette": { }, "fonts": { } },
  "slides": [
    {
      "title": "internal label",
      "background": { "color": "#1E2761" },
      "elements": [ /* textbox, shape, image, line, table */ ],
      "notes": "speaker notes"
    }
  ]
}
```

**Element types** (full reference: `SKILL.md` in slides-studio):

| Type | Use |
|---|---|
| `textbox` | text — `runs[]` for mixed styles, `paragraphs[]` for multi-line |
| `shape` | rectangle / rounded_rectangle / circle / oval / triangle / arrow / star … |
| `image` | absolute path (or a `PLACEHOLDER_*` string, see below) |
| `line` | divider, accent |
| `table` | tabular data |

**Tip — write a `build_spec.py` generator, don't hand-write JSON.** For any deck
past a few slides, author a small Python script with helper functions
(`textbox`, `card`, `circle`, `kicker`, `divider`, …) that emits spec.json. This
is where deck-wide consistency lives (repeated chrome, section labels, card
styles) and it makes "change slide 12" a one-line edit. Keep the generator next
to the deck.

**Images — default to placeholders, don't generate images:** use
`"path": "PLACEHOLDER_<short-desc>"`. `create_slides.py` renders a colored block
+ `[image: <desc>]` so the gap is obvious; the user swaps it in Google Slides
(Insert → Image → search / upload). Only embed a real file when the user hands
you an absolute path. Don't suggest paid image-gen APIs unless asked.

### 6. Generate PPTX

```bash
STUDIO="${SLIDES_STUDIO:-$HOME/Tools/slides-studio}"   # from CONFIG.studio_path

# one-time venv (create_slides.py also self-installs deps if you skip this)
if [ ! -d "$STUDIO/.venv" ]; then
  python3 -m venv "$STUDIO/.venv"
  "$STUDIO/.venv/bin/pip" install -q python-pptx lxml
fi

# build — run from your deck folder
"$STUDIO/.venv/bin/python" \
  "$STUDIO/editable-slides-generator/scripts/create_slides.py" \
  spec.json deck.pptx
```

### 7. QA (recommended)

- If `soffice` (LibreOffice) is installed: `soffice --headless --convert-to pdf deck.pptx` then eyeball pages for overlap / overflow / leaked placeholders / font substitution.
- No LibreOffice: a quick programmatic check (every shape's box within slide bounds; no leftover placeholder/template text) catches most defects; then open in Keynote/PowerPoint or upload to Google Slides for the visual pass.

### 8. Report

- Deck path + spec path (say "change slide 3 to X" → surgical edit + rebuild, don't regenerate the whole deck).
- Design system in one line (palette + fonts).
- Placeholder image slots: how many and which slides.
- Google Slides: File → Import → Upload → pick the `.pptx`; swap placeholders via Insert → Image.

## Iteration

"change slide 3", "swap the accent color", "image slot N → <desc>" → re-read the
generator / spec.json, edit surgically, re-run `create_slides.py`. Don't rebuild
the whole deck.

## Hard rules

- **No emoji in deck content** unless asked.
- **On-slide copy follows the CONFIG `voice` block.** If empty: clean, concrete, no marketing fluff.
- **Output filename = `deck.pptx`** (not `output.pptx` / `presentation.pptx`).
- **Don't overwrite an existing `deck.pptx`** on a rebuild the user hasn't approved — write `deck_v2.pptx` (or similar) and let them compare first.
