<p align="center"><img src="logo/fox_c.png" width="120" alt="Foxberry logo"></p>

<h1 align="center">Foxberry</h1>

<p align="center">A light <a href="https://www.nordtheme.com">Nord</a> theme, consistent across the terminal, editors, prompt and slides.<br>
Nord's accents, darkened by role for a light background, plus one accent from outside Nord: the muted pink <b>foxberry</b>.<br>
<i>The deeper meaning of the foxberry color shall remain a secret.</i></p>

<p align="center"><img src="docs/img/hero.jpg" width="100%" alt="Foxberry in Neovim, in visual mode, and on a Typst slide, over a foggy forest"></p>

## Why

Nord has no official light variant. Most community attempts either flip the background and keep the pastel accents (which drop below 2:1 contrast on a light background) or darken the accents by eye, losing Nord's character.

Foxberry uses one rule instead: **the role of a color decides its shade.** Every accent comes in three versions:

| Role       | Used for                                   | Target on the background          |
|------------|--------------------------------------------|-----------------------------------|
| **text**   | words, icons and syntax                    | ≥ 3:1, darkened Nord accent       |
| **bright** | bars, borders, git markers, charts         | ≥ 2.5:1                           |
| **badge**  | label backgrounds with dark `#2E3440` text | ≥ 4.5:1, the original Nord pastel |

<p align="center"><img src="docs/img/palette.png" width="100%" alt="Foxberry palette: text, bright and badge versions of every accent, and the 16 ANSI colors"></p>

The same goes for the interface. In the terminal and on desk slides, a status line is one strip of light paper with no colored blocks: the color of the text carries the meaning, so the mode in Neovim and yazi is a colored word. Foxberry itself marks what you hold: the cursor, the selection and visual mode, in every program ([details](docs/PALETTE.md#bars-and-accents)).

The full specification, with every value, contrast tables and the reasoning behind each choice, is in [`docs/PALETTE.md`](docs/PALETTE.md).

For editors at small font sizes, VS Code, Zed and Neovim also have **Foxberry Contrast**, with syntax colors darkened to 5:1 ([comparison](docs/img/contrast.png), [details](docs/PALETTE.md#contrast-variant-for-editors)).

## Screenshots

<p align="center"><img src="docs/img/desktop.jpg" width="100%" alt="Foxberry on a desktop: yazi and btop in kitty, with Zed"></p>

|                                                                                                              |                                                                             |
|--------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|
| <img src="docs/img/neovim.png" alt="Neovim with lualine"><br>**Neovim** · lualine                            | <img src="docs/img/bat.png" alt="bat"><br>**bat**                           |
| <img src="docs/img/zed.png" alt="Zed"><br>**Zed**                                                            | <img src="docs/img/vscode.png" alt="VS Code"><br>**VS Code**                |
| <img src="docs/img/terminal.png" alt="kitty with the Starship prompt and eza"><br>**kitty** · Starship · eza | <img src="docs/img/yazi.png" alt="yazi with yatline"><br>**yazi** · yatline |

Terminal screenshots are taken in kitty. Font: JetBrains Mono.

Wallpaper: [Silhouette of trees covered by fog](https://unsplash.com/photos/KT3WlrL_bsg) by [Paul Pastourmatzis](https://unsplash.com/@paulpastourmatzis) on Unsplash ([Unsplash License](https://unsplash.com/license)), not covered by this repository's MIT license.

## Install

Copy the files you need from `themes/`. Paths below are the usual defaults on macOS and Linux.

<details><summary><b>Ghostty</b></summary>

```sh
cp themes/ghostty/Foxberry themes/ghostty/Nightberry ~/.config/ghostty/themes/
```
In `~/.config/ghostty/config`: `theme = Foxberry`, or `theme = light:Foxberry,dark:Nightberry` to follow the system's light and dark mode.

Optional: a shader that rounds the corners of the block cursor and turns it into a pale patch in a window without focus (Ghostty 1.3 or newer).
```sh
mkdir -p ~/.config/ghostty/shaders
cp themes/ghostty/shaders/foxberry-cursor.glsl ~/.config/ghostty/shaders/
```
```
custom-shader = shaders/foxberry-cursor.glsl
custom-shader-animation = false
cursor-style = block
shell-integration-features = no-cursor
```

[Rex](https://www.superlogical.com/rex) reads Ghostty themes, so the same file can be imported there.
</details>

<details><summary><b>kitty</b></summary>

```sh
cp themes/kitty/foxberry.conf themes/kitty/nightberry.conf ~/.config/kitty/
```
In `kitty.conf`: `include foxberry.conf`

To follow the system's light and dark mode (kitty 0.38 or newer), put `include foxberry.conf` in `~/.config/kitty/light-theme.auto.conf` and `include nightberry.conf` in `~/.config/kitty/dark-theme.auto.conf`. Each file is complete, so switching in either direction leaves nothing behind.
</details>

<details><summary><b>iTerm2</b></summary>

```sh
open themes/iterm2/Foxberry.itermcolors themes/iterm2/Nightberry.itermcolors
```
This imports both presets; pick **Foxberry** in *Settings → Profiles → Colors → Color Presets*. To follow the system's light and dark mode, enable *Use separate colors for light and dark mode* on the same tab and pick **Foxberry** for light, **Nightberry** for dark. For bold text in the theme's stronger color, enable *Use custom color for bold text*.
</details>

<details><summary><b>Zed</b></summary>

```sh
cp themes/zed/foxberry.json themes/zed/nightberry.json ~/.config/zed/themes/
```
In `settings.json`: `"theme": "Foxberry"`, or `"Foxberry Contrast"` for darker syntax colors at small font sizes (see [Contrast variant](docs/PALETTE.md#contrast-variant-for-editors)). To follow the system: `"theme": { "mode": "system", "light": "Foxberry", "dark": "Nightberry" }`.
</details>

<details><summary><b>VS Code</b></summary>

```sh
cp -r themes/vscode ~/.vscode/extensions/foxberry
```
Restart VS Code and pick **Foxberry** in *Preferences: Color Theme*. **Foxberry Contrast** has darker syntax colors (5:1) for small editor fonts; see [Contrast variant](docs/PALETTE.md#contrast-variant-for-editors). **Nightberry** is the dark one; to follow the system, set `"window.autoDetectColorScheme": true` with `"workbench.preferredLightColorTheme": "Foxberry"` and `"workbench.preferredDarkColorTheme": "Nightberry"`.
</details>

<details><summary><b>Neovim</b> (with <a href="https://github.com/gbprod/nord.nvim">nord.nvim</a> and lualine)</summary>

Copy `themes/neovim/lua/` into `~/.config/nvim/lua/`. With lazy.nvim:

```lua
{
  "gbprod/nord.nvim",
  opts = {
    on_colors = function() require("foxberry").on_colors() end,
    on_highlights = function(hl) require("foxberry").on_highlights(hl) end,
  },
},
{ "nvim-lualine/lualine.nvim", opts = { options = {
  theme = "foxberry_flat", section_separators = "", component_separators = "",
} } },
```
Foxberry is applied when `background` is `light`, which Neovim sets from the terminal.
For darker syntax colors (5:1) at small font sizes, set `vim.g.foxberry_contrast = true` before the color scheme loads (see [Contrast variant](docs/PALETTE.md#contrast-variant-for-editors)).

The lualine theme is flat, one bar as the Starship prompt with the mode as bold colored text.
In LazyVim the table above is merged into its lualine options, so its components stay.
For the mode on a colored badge instead, use `theme = "foxberry"` and keep your separators.

For [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) (LazyVim's buffer tabs), text only, with no
bar: the current buffer bold in the normal mode blue, the others grey:

```lua
{ "akinsho/bufferline.nvim", opts = {
  highlights = function(defaults) return require("foxberry").bufferline_highlights(defaults) end,
} },
```

Floating windows (hover, completion, noice, lazy) get a thin rounded frame on the editor background, with no filled box, in both variants. The colors come with the theme; the frame shape is set by Neovim 0.11 or newer:

```lua
vim.o.winborder = "rounded"
```
With LazyVim, also give noice's hover a frame and hide the scroll bar of blink.cmp, which cuts a piece out of the frame:

```lua
{ "folke/noice.nvim", opts = { presets = { lsp_doc_border = true } } },
{ "saghen/blink.cmp", opts = { completion = { menu = { scrollbar = false } } } },
```

The cursor can take the color of the mode, as the mode in lualine: blue in normal, foxberry in visual, frost in insert, orange in replace and purple on the command line. The shape stays a block everywhere, so the mode is told by the color:

```lua
vim.o.guicursor = table.concat({
  "a:block-blinkwait500-blinkon500-blinkoff500",
  "n-sm-o:block-FoxberryCursorNormal",
  "v-ve:block-FoxberryCursorVisual",
  "i-ci:block-FoxberryCursorInsert",
  "c:block-FoxberryCursorCommand",
  "r-cr:block-FoxberryCursorReplace",
  "t:block-FoxberryCursorInsert",
}, ",")
```
Neovim sends the color to the terminal, which needs to support it (Ghostty, kitty, WezTerm and most others do). Outside Neovim the cursor returns to the foxberry of the terminal theme.
</details>

<details><summary><b>Vim</b></summary>

```sh
mkdir -p ~/.vim/colors
cp themes/vim/colors/foxberry.vim ~/.vim/colors/
```

In `~/.vimrc`:

```vim
set termguicolors
set background=light
colorscheme foxberry
```

- Set `termguicolors` before `colorscheme` (if you toggle it later, run `:colorscheme foxberry` again).
- Without `termguicolors`, Vim falls back to the terminal's ANSI palette, so use a terminal with the Foxberry colors.

</details>

<details><summary><b>bat</b></summary>

```sh
mkdir -p "$(bat --config-dir)/themes"
cp themes/bat/Foxberry.tmTheme themes/bat/Nightberry.tmTheme "$(bat --config-dir)/themes/"
bat cache --build
export BAT_THEME=Foxberry
```
With both, bat (0.25 or newer) picks by the terminal's background: `export BAT_THEME_LIGHT=Foxberry BAT_THEME_DARK=Nightberry` instead of `BAT_THEME`.
</details>

<details><summary><b>Codex CLI</b></summary>

```sh
mkdir -p ~/.codex/themes
cp themes/codex/foxberry.tmTheme themes/codex/nightberry.tmTheme ~/.codex/themes/
```
In `~/.codex/config.toml`, section `[tui]`: `theme = "foxberry"`, or `theme = "nightberry"` on a dark terminal. Codex does not follow the terminal, so switch it by hand.

The optional [Foxberry status line](themes/codex-statusline/README.md) follows the saved Codex theme. It shows the directory, Git branch, model, reasoning effort, context usage, remaining limits and agent state on a strip of paper. Try it with Python 3.11 or newer from the repository root.

```sh
python3 -I -S themes/codex-statusline/foxberry.py --try
```

[Install it permanently or restore the default footer](themes/codex-statusline/README.md#install).
</details>

<details><summary><b>yazi</b></summary>

```sh
cp -r themes/yazi/foxberry.yazi ~/.config/yazi/flavors/
```
In `~/.config/yazi/theme.toml`:
```toml
[flavor]
dark = "foxberry"
light = "foxberry"
```
For [yatline.yazi](https://github.com/imsi32/yatline.yazi), copy `themes/yazi/yatline-foxberry.yazi` to `~/.config/yazi/plugins/` and use `theme = require("yatline-foxberry"):setup()` with `show_background = true`.
Both bars are then one flat strip, with the mode as colored text. To keep the top bar as text
only, with no strip, add this to `~/.config/yazi/init.lua` after `require("yatline"):setup(...)`
(yatline has one set of styles for both bars, so they are swapped while the top bar is drawn):

```lua
local fb = require("yatline-foxberry")
local top_b, top_c = fb.header_styles()
local yatline_header = Header.redraw
function Header:redraw()
  local cfg = Yatline.config
  local b, c, bg = cfg.style_b, cfg.style_c, cfg.show_background
  cfg.style_b, cfg.style_c, cfg.show_background = top_b, top_c, false
  fb.set_top(true)
  local ok, res = pcall(yatline_header, self)
  fb.set_top(false)
  cfg.style_b, cfg.style_c, cfg.show_background = b, c, bg
  if not ok then error(res) end
  return res
end
```
</details>

<details><summary><b>Starship</b></summary>

Two prompts: `foxberry.toml` (grey-blue) and `foxberry-pastel.toml` (one badge color per segment). Both use a [Nerd Font](https://www.nerdfonts.com).
```sh
cp themes/starship/foxberry.toml ~/.config/starship.toml
```
</details>

<details><summary><b>Shell</b>: eza / ls, fzf, zsh-autosuggestions, fast-syntax-highlighting, htop</summary>

In `~/.zshrc`, after your plugins:
```sh
source /path/to/foxberry/themes/shell/foxberry.zsh
```
It sets `LS_COLORS`, `EZA_COLORS`, fzf colors and the autosuggestion color, loads the fast-syntax-highlighting styles, and wraps `htop` (htop has no themes; its bars are black text on cyan, which is unreadable on a light background, so the wrapper lightens ANSI 0 while htop runs).
</details>

<details><summary><b>foxbox</b>: the prompt in a rounded box with a shadow</summary>

The terminal itself draws the box, with the kitty graphics protocol, under an ordinary Starship prompt. It works in Ghostty, kitty and terminals built on libghostty, but not inside tmux. For the zsh prompt:
```sh
source /path/to/foxberry/themes/foxbox/foxbox.plugin.zsh   # in ~/.zshrc, after starship init
foxbox on
```
Details, settings and limits are in [themes/foxbox/README.md](themes/foxbox/README.md).
</details>

<details><summary><b>btop</b></summary>

```sh
cp themes/btop/foxberry.theme ~/.config/btop/themes/
```
In `btop.conf`: `color_theme = "foxberry"`
</details>

<details><summary><b>lazygit</b></summary>

Copy the `gui:` section of `themes/lazygit/foxberry.yml` into lazygit's `config.yml` (`lazygit --print-config-dir` shows where it is), or load the theme after your own config:
```sh
export LG_CONFIG_FILE="$(lazygit --print-config-dir)/config.yml,/path/to/foxberry/themes/lazygit/foxberry.yml"
```
The focused panel has a foxberry border and a pale foxberry selected line; the other panels are gray.
</details>

<details><summary><b>Claude Code</b></summary>

```sh
cp themes/claude-code/foxberry.json themes/claude-code/nightberry.json ~/.claude/themes/
```
Then pick it with `/theme`: `foxberry` on the light terminal theme, `nightberry` on the dark one. Claude Code does not follow the terminal, so switch it by hand when you switch the terminal.
</details>

<details><summary><b>Chrome</b> (and other Chromium browsers)</summary>

Open `chrome://extensions`, turn on *Developer mode*, click *Load unpacked* and select `themes/chrome`. The theme colors the browser frame (tabs, toolbar, address bar, new tab page), not the web pages. If macOS is in dark mode, set *Settings → Appearance → Mode* to *Light*; otherwise Chrome keeps some menus and dialogs dark. Incognito windows keep a dark frame so they stay easy to tell apart.
</details>

<details><summary><b>Reveal.js / Quarto slides</b></summary>

Copy `reveal/foxberry.scss` and `reveal/foxberry.theme` next to your presentation:
```yaml
format:
  revealjs:
    theme: foxberry.scss
    highlight-style: foxberry.theme
```
Optional footer bar (section title, progress, slide number): also copy `foxberry-footer.scss` and `foxberry-footer.html`, then set `theme: [foxberry.scss, foxberry-footer.scss]` and `include-after-body: foxberry-footer.html`.

Optional Fira Math for formulas: copy `foxberry-math.html` and set `include-in-header: foxberry-math.html` (MathJax 4).

Example deck in plain Quarto Markdown: [`reveal/example.qmd`](reveal/example.qmd). Copy the `reveal/` folder and run `quarto render example.qmd`.

Layout classes and color rules for slide authors: [`reveal/FOXBERRY-REVEAL.md`](reveal/FOXBERRY-REVEAL.md) (Polish).
</details>

<details><summary><b>Typst slides</b> (Touying)</summary>

<p align="center"><img src="docs/img/typst.png" width="100%" alt="Foxberry Typst slides: title, section, headings and callouts, cards and a table, math environments, figures side by side"></p>

Copy `foxberry.typ`, `core.typ`, `doc.typ` and `Foxberry.tmTheme` from `typst/` next to your deck, and the entire `vendor/` folder, keeping the folder structure:
```typst
#import "foxberry.typ": *
#show: foxberry.with(config-info(title: [Title], author: [Author]))
```
Three styles share the same functions and sizes: `quiet` (the default, for lectures), `vivid` (for popular talks) and `desk` (every box a window, as on the Foxberry desktop), chosen with `style: "vivid"` or `style: "desk"`:

<p align="center"><img src="docs/img/typst-vivid.png" width="100%" alt="Foxberry Typst slides in the vivid style: title slide with a palette stripe, a foxberry section slide, callouts with icons, identity-colored cards and numbers, colored math environments"></p>

Math environments, callouts, fonts and a Pandoc route from Quarto: [`typst/README.md`](typst/README.md). Rules for slide authors and agents: [`typst/FOXBERRY-TYPST.md`](typst/FOXBERRY-TYPST.md) (Polish).
</details>

<details><summary><b>Typst documents</b> (lecture notes, lab instructions)</summary>

<p align="center"><img src="docs/img/typst-doc.png" width="100%" alt="Foxberry Typst documents in the quiet and desk styles: lecture notes with a table of contents, math environments and a callout; lab instructions with tasks and solutions"></p>

The same building blocks on A4 pages: `#show: foxberry-doc.with(title: [Title], style: "quiet")`, with `task` and `answer` for lab sheets (the answer key comes from the same file). Markdown and Quarto files get there through Pandoc or a Quarto extension: [`typst/README.md`](typst/README.md#documents).
</details>

## Layout

```
themes/        ready-to-use theme files, one folder per program
reveal/        Reveal.js theme for Quarto and a guide for slide authors
typst/         Typst slides (Touying) and documents, routes from Markdown and Quarto
site/          showcase page (index.html)
docs/          palette specification and screenshot
logo/          the fox
```

## Credits

Foxberry builds on [Nord](https://www.nordtheme.com) by Arctic Ice Studio and on several community ports. See [CREDITS.md](CREDITS.md) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Built with [Claude Code](https://claude.com/claude-code), Anthropic's AI coding assistant. The palette, the role rule and every visual decision are the author's; Claude Code did a large part of the implementation: the generators that map dark themes to light ones by role, the contrast calculations, the per-app ports and the showcase page. Every color was reviewed by eye in daily use.

## License

MIT, see [LICENSE](LICENSE). Third-party parts keep their own notices (see THIRD_PARTY_NOTICES.md).
