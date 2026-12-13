# foxbox

A rounded box with a soft shadow, drawn by the terminal itself, in two places:

- **foxbox**: the zsh prompt in the box, with the shadow on the line below;
- **foxline**: the Neovim status line (lualine) in the same box.

The box is the window of the [Foxberry showcase](../../docs/img/showcase.png): light paper, a thin frame, rounded corners and a shadow. The text over it is ordinary text: a [Starship](https://starship.rs) prompt and lualine. Copying and selecting work as usual.

![foxbox in Rex: the prompt on the left, Neovim with foxline on the right](../../docs/img/foxbox.png)

## Requirements

- A terminal with the [kitty graphics protocol](https://sw.kovidgoyal.net/kitty/graphics-protocol/) that reports its size in pixels:
  - [Ghostty](https://ghostty.org);
  - [kitty](https://sw.kovidgoyal.net/kitty/);
  - a terminal built on libghostty, such as Rex.

  Not inside tmux or screen, which drop the images. Other terminals are not tested. Some implement only part of the protocol (Konsole, for example); foxbox places its images under the cell backgrounds, which they may not do, so it stays off there.
- `python3`: the standard library only, so the one that comes with macOS or a Linux distribution is enough.
- For the prompt: zsh and Starship. foxbox is a zsh plugin: fish and bash are not supported. For the status line: Neovim 0.12 and lualine, in any shell.
- A Nerd Font for the icons in the bundled prompt.

## foxbox: the prompt

1. Copy this folder, for example to `~/.config/zsh/foxbox`. From a clone of the Foxberry repository, it is `themes/foxbox`.
2. Source the plugin at the end of `~/.zshrc`, after Starship:

   ```zsh
   eval "$(starship init zsh)"
   source ~/.config/zsh/foxbox/foxbox.plugin.zsh
   ```

   Copying the folder is not enough: the `foxbox` command exists only after zsh reads the plugin.
3. Open a new tab in a supported terminal, running zsh, and turn foxbox on:

   ```zsh
   foxbox on       # here and in new shells
   foxbox off      # back to your usual prompt
   foxbox doctor   # what works and what does not
   ```

If something does not work:

- **`foxbox: command not found`:** zsh has not read the plugin. Check the `source` line, and that the tab runs zsh (`echo $0`), not another shell.
- **`foxbox: needs a terminal with the kitty graphics protocol`:** the terminal is not one of the supported ones, or you are inside tmux. `foxbox doctor` shows what foxbox found.

foxbox keeps your own Starship config. While it is on, it points `STARSHIP_CONFIG` at its own prompt; `foxbox off` sets it back.

### Configure

All settings are optional `zstyle`s:

```zsh
zstyle ':foxbox:' terminals ghostty kitty rex         # where to run: $TERM_PROGRAM values (kitty also by $TERM)
zstyle ':foxbox:' starship-config ~/my-box.toml       # your own prompt for the box
zstyle ':foxbox:' palettes my_dark my_light           # its palette names for the two variants
zstyle ':foxbox:light' paper '#F3F5F9'                # box colors: paper, border, shadow, shadow-alpha
zstyle ':foxbox:dark'  paper '#3B4252'
```

The variant comes from `$FOXBOX_VARIANT`, else `$NORD_VARIANT`, else `light`. `FOXBOX_FORCE=1` skips the terminal check, for trying another terminal: export it before the `source` line, so that new shells see it too.

A prompt for the box follows two rules:

- **No backgrounds.** The box is the background.
- **Margins.** The first line starts and ends with two spaces: one column of margin and one inside the box.

The bundled `starship.toml` is an example.

## foxline: the status line

Copy `nvim/lua/` into `~/.config/nvim/lua/`. With lazy.nvim (LazyVim, for example), `lua/plugins/foxline.lua` adds the `:Foxline` command and turns foxline on at startup in a supported terminal; elsewhere it stays quiet.

foxline uses foxbox's `render.py`. It looks next to itself, as in this folder, and then in `~/.config/zsh/foxbox`. If you keep foxbox elsewhere, point to it:

```lua
vim.g.foxbox_dir = "~/path/to/foxbox"
```

```vim
:Foxline on       " also: off, toggle
:Foxline debug    " what foxline sees: terminal, tty, render.py, backgrounds on the status line
```

**What foxline changes while it is on.** `:Foxline off` gives all of it back.

- **lualine:** colored text with no backgrounds and no separators, with a column of margin at both ends.
- **`laststatus = 3`:** one status line for the whole window.
- **Backgrounds removed:** `StatusLine`, `StatusLineNC`, Trouble's status line groups and `NoiceCmdline`. Any background in the status line hides the box, even one in the terminal's own color.
- **noice:** its bottom command line (LazyVim's `bottom_search`, or `cmdline.view = "cmdline"`) lines up with lualine's text. It goes on the command line row when there is one, else over the status line. This touches noice internals. If a noice update breaks it, the line simply stays at the left edge.

The colorscheme must have a transparent background (`Normal` with no `bg`), or the box lies hidden under it.

**The shadow.**

- **With a command line** (`cmdheight` ≥ 1): the shadow lies on it, in every terminal.
- **With `cmdheight = 0`:** the shadow hangs into the window padding below the last row. Give it room with `window-padding-y = 5,12` in Ghostty.
- **In kitty and Rex with `cmdheight = 0`:** no shadow. kitty clips images to the cell grid, and Rex clips them to the pane.

noice sets `cmdheight` to 0 when it takes over the messages. To keep the command line row for the shadow, and still have noice's command line in it, use this in noice's options (lazy.nvim):

```lua
{ "folke/noice.nvim", opts = { cmdline = { view = "cmdline" }, messages = { enabled = false } } }
```

## How it works

`render.py` draws the images at the real cell size in pixels:

- the left cap;
- the middle, as wide as the window;
- the right cap;
- the shadow, as wide as the box.

They are sent once and then only placed. A placement takes no room and does not move the cursor, so the text is laid out exactly as without the box.

Some details that matter:

- **Layers.** The box lies under the cell backgrounds (`z < -1073741824`), so a cell with any background hides it. The shadow lies under the text only (`z = -1`).
- **No scaling.** Every piece is drawn at its final size. Terminals scale images with linear filtering, and a 1 px middle stretched over the line would darken toward its ends.
- **Image ids.** Sending an image under an id the terminal already holds replaces it and deletes all its placements. That would strip the boxes from earlier prompts. So each window width has its own middle and shadow ids, and the prompt sends an image again only after `clear`, `reset` or Ctrl-L have wiped it.
- **One terminal, two clients.** foxline's ids are foxbox's plus an offset (`--id-offset`), so the two never take each other's images.
- **Neovim.** The Neovim server has no terminal of its own, so foxline finds the TUI's terminal device and writes there. It writes a moment after Neovim's redraw, in one `write()` call. (`nvim_ui_send` would be the clean way, but the TUI drops these sequences.)

To look at the images without a terminal:

```sh
python3 render.py --cell 18x40 --cols 100 --png /tmp/foxbox
```

`./check.sh` runs the checks that need no terminal.

## Limits

- After a resize, the box fits the new width at the next prompt; earlier prompts keep their width.
- A change of the variant or of the font size sends new caps, so earlier prompts lose their boxes.
- The prompt box covers the first prompt line and the shadow the second. A one-line or three-line prompt needs changes.
- foxline follows `cmdheight` changes, but not a status line other than the global one (`laststatus = 3`).
- Tested in Ghostty, kitty and Rex on macOS.
