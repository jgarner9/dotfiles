# Matrix colorscheme

Detail document for `plan.md`. The decisions were made in the session.
The colorscheme decision has a record in `docs/adr/`, accepted on
2026-12-05.

## 1. Where the colors come from

| Source | What it defines | Used for |
|---|---|---|
| `~/.config/kitty/matrix.conf` | Background, foreground, cursor, selection and the 16 terminal colors | Must match exactly: kitty draws the terminal, Neovim draws inside it |
| OpenCode TUI theme, `packages/tui/src/theme/assets/matrix.json` in `anomalyco/opencode` | Named colors and their roles: backgrounds, borders, diff colors | Panel and floating-window backgrounds, borders, diff highlights |
| OpenCode UI theme, `packages/ui/src/theme/themes/matrix.json` in the same repo | Syntax colors: comment, keyword, string, type, constant and so on | Code highlighting groups |
| OpenCode TUI highlighter, `packages/theme/src/tui/syntax.ts` in the same repo | Gives each kind of token its color and its style | The tokens the theme files do not color (builtins, tags) and all styles |
| `~/.config/herdr/config.toml` | Three overrides on the terminal palette: active row `#1e2a1b`, accent `#2eff6a`, panel background `#0a0e0a` | Confirms the background and accent pairing |

The three OpenCode files were read from the `dev` branch on 2026-12-05:
the TUI theme file, the UI theme file and the TUI highlighter. They
are the reference for syntax and surface colors, so the editor and the TUI
agree on what a keyword or a string looks like.

One mismatch to know about: `herdr-app/themes/` holds only `atom-one-dark`
and `win98`. The Herdr desktop app has no Matrix file. It does not affect
this config.

## 2. How to build the colorscheme

| Approach | Match with the other tools | Cost |
|---|---|---|
| A. Own colorscheme file, `colors/matrix.lua` | Exact. Every group is set from the colors above | About 150 lines to maintain in this config. New plugin highlight groups may need a line each |
| B. Generate it with `mini.hues` from a background and foreground color | Loose. The generated shades will not be OpenCode's syntax colors | One more plugin, and a result that is Matrix-like rather than Matrix |
| C. Take a colorscheme plugin and override its palette | Depends on the plugin's structure | A plugin plus an override layer |

Decision: A. It needs no plugin, which fits the stdlib-first rule, and it is
the only option that can match the TUI color for color.
Record: `../../adr/0006-matrix-colorscheme.md`.

## 3. Mapping

Compared against the OpenCode TUI on 2026-12-05. Nothing to adjust. Where
the TUI differs from the table, the table stays, for three colors:
properties, function calls and todo comments.

| Highlight group | OpenCode role | Color |
|---|---|---|
| Normal text | syntax-variable | `#62ff94` |
| Background | matrixInk0 | `#0a0e0a` |
| Comment | syntax-comment | `#8ca391` |
| Keyword, statement | syntax-keyword | `#c770ff` |
| String | syntax-string | `#1cc24b` |
| Number, constant | syntax-constant | `#ffa83d` |
| Type, structure | syntax-type | `#e6ff57` |
| Identifier, variable | syntax-variable | `#62ff94` |
| Property | syntax-property | `#24f6d9` |
| Operator | syntax-operator | `#24f6d9` |
| Punctuation | syntax-punctuation | `#62ff94` |
| Function | syntaxFunction (the UI theme file calls it syntax-primitive) | `#30b3ff` |
| Error | error | `#ff4b4b` |
| Warning | warning | `#e6ff57` |
| Info | info | `#30b3ff` |
| Added lines | diffHighlightAdded on diffAddedBg | `#77ffaf` on `#132616` |
| Removed lines | diffHighlightRemoved on diffRemovedBg | `#ff7171` on `#261212` |
| Selection (kitty) | selection_background | `#1e2a1b` |
| Cursor | cursor | `#2eff6a` |
| Active border | borderActive | `#2eff6a` |
| Subtle border | border (matrixInk3) | `#1e2a1b` |
| Panel and floating-window background | backgroundPanel (matrixInk1) | `#0e130d` |
| Element background | backgroundElement (matrixInk2) | `#141c12` |
| Markdown heading | markdown-heading | `#00efff` |

### Beyond the table

Follows the TUI highlighter:

- Builtins and tags are red, `#ff4b4b`.
- Escape sequences, regular expressions, import, export and tag attributes
  are purple, `#c770ff`, upright.
- Constructors are blue, `#30b3ff`.
- Comments and keywords are italic, not bold.
- The keyword that introduces a function is blue and upright.
- A defined type name is bold.
- Markdown headings are bold; level 1 is underlined.
- Markdown block quotes are italic.
- TODO and NOTE comments are bold and italic. TODO is yellow `#e6ff57`,
  NOTE is blue `#30b3ff`.
- A changed line is gray `#8ca391` on panel background `#0e130d`.

Decided where OpenCode has no color:

- A hint is teal, `#24f6d9`.
- A deprecated symbol is struck through, the line in salmon `#ff7171`.
- The shadow of a floating window with a "shadow" border is `#1e2a1b`.
- The current entry in the quickfix window looks like the cursor line:
  normal text on `#141c12`.

Known differences that stay:

- WARNING and ERROR comments are upright in Neovim. The TUI draws them
  bold and italic.

Limitation:

- The dark surface shades (selection, borders, panels) are not among the
  16 terminal colors. Without true color they fall back to the background
  and cannot be seen.

Rules for the rest:

- Plugins get no colors of their own. Their highlight groups link to the
  standard groups above, which is what lualine, which-key, telescope, blink.cmp,
  gitsigns and the others already do by default.
  Two exceptions, decided with the owner on 2026-12-22 ("follow my Herdr
  and kitty Matrix theme"): mini.icons' groups (`MiniIcons*`) take the
  palette color of their hue directly, and lualine has its own theme in
  `lua/config/plugins/lualine.lua`, in Herdr's look, because its `auto`
  theme derives grays and shifted greens.
- Each of the 16 terminal colors is also set as a fallback (`cterm` index
  alongside the hex value), so the theme still matches on a terminal without
  true color.
- The terminal's own 16 colors inside `:terminal` are set from
  `kitty/matrix.conf`, so the bottom terminal and the OpenCode TUI in the
  sidebar draw with the same palette.

## 4. Dark only

OpenCode is set to follow the system's light or dark mode and its theme has
a light variant. Kitty's Matrix config is dark only, and Neovim runs inside
kitty.

Decision: dark only, with no light variant.
Record: ADR 0006.

## 5. Decisions in this document

| Topic | Decision | Record |
|---|---|---|
| Source of the palette | kitty's port plus OpenCode's two Matrix theme files | 0006 |
| Implementation | Own `colors/matrix.lua` | 0006 |
| Light mode | None | 0006 |
| Three colors differ from the TUI | Properties teal, function calls blue, todo comments yellow; the mapping table stays | plan.md, ticket 2 |
| Builtins, tags and some tokens follow the TUI highlighter | Red for builtins and tags, purple for escapes/regex/import/export/tag attributes, blue for constructors | plan.md, ticket 2 |
| Styles follow the TUI highlighter | Italic comments and keywords, bold type names, bold and underlined h1, italic block quotes, bold italic TODO/NOTE | plan.md, ticket 2 |
| Colors where OpenCode has none | Hint teal, deprecated struck through in salmon, shadow `#1e2a1b`, quickfix current on `#141c12` | plan.md, ticket 2 |
