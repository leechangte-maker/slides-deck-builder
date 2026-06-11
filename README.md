# slides-deck-builder

A portable **Claude skill** that turns a topic or brief into a fully-editable
PPTX with designer-grade layout — McKinsey content rules + anti-AI design, every
element a native PowerPoint object. It's the "brain" layer; the deterministic
PPTX rendering is done by the open-source **[slides-studio](https://github.com/ziqi-lydia/slides-studio)**
renderer, which this installer fetches for you.

Two layers, on purpose:

| Layer | What it is | Needs Claude? |
|---|---|---|
| `slides-studio` (`create_slides.py`) | pure Python: `spec.json` → `.pptx` | No — any Python runs it |
| this skill (`SKILL.md`) | agent instructions: gather → design → content → build | Yes — to *author* a deck from a brief |

The finished `.pptx` opens in PowerPoint / Google Slides / Keynote with **no AI
tool required**. You only need Claude to build a deck from a brief.

## Install

**Easiest — let Claude do it.** In Claude Code, say:

> Install the skill at https://github.com/&lt;you&gt;/slides-deck-builder

Claude clones this repo and runs `install.sh`.

**Manual:**

```bash
git clone https://github.com/leechangte-maker/slides-deck-builder.git
cd slides-deck-builder
./install.sh
```

`install.sh` fetches the slides-studio renderer to `~/Tools/slides-studio`,
sets up a venv with `python-pptx` + `lxml`, and copies the skill to
`~/.claude/skills/slides-deck-builder/` (where Claude finds it globally).

## Customize (do once)

Open the installed skill — `~/.claude/skills/slides-deck-builder/SKILL.md` — and
fill the **CONFIG** block at the top:

- `studio_path` — where slides-studio was installed (the installer prints it)
- `output_root` — where decks should land
- `brand` — your palette + fonts (fill it and the skill stops asking, just uses your look)
- `voice` — your language + on-slide copy rules

Everything brand-/voice-/path-specific lives in that one block. Leave the rest
(run order, content rules, design rules) as-is.

## Use

In Claude, ask for a deck — e.g. "make a 10-slide pitch about X." The skill walks
the run order, writes a `spec.json` (ideally via a small `build_spec.py` it
authors next to the deck), and builds `deck.pptx`. Then: Google Slides → File →
Import → Upload, and swap any `[image: ...]` placeholders.

## Credits & license

This skill is MIT (see `LICENSE`). The renderer it drives,
[slides-studio](https://github.com/ziqi-lydia/slides-studio), is MIT by
ziqi-lydia and is fetched at install time.
