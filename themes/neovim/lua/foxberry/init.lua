-- Foxberry for gbprod/nord.nvim, which only ships a dark variant.
-- Active when 'background' is light; with a dark background nord.nvim stays as is,
-- apart from the status line, which takes the color of the flat lualine bar, the frames of the
-- floating windows and the cursor colors.
-- Setup: see the Neovim section in README.md.
-- Part of Foxberry, a light Nord theme. MIT license; see LICENSE and THIRD_PARTY_NOTICES.md.

local M = {}

M.FG = {
  ["#8FBCBB"] = "#36816F", -- nord7
  ["#88C0D0"] = "#287F92", -- nord8
  ["#81A1C1"] = "#5374B3", -- nord9
  ["#5E81AC"] = "#3F79A8", -- nord10
  ["#BF616A"] = "#BE525A", -- nord11
  ["#D08770"] = "#B15E37", -- nord12
  ["#EBCB8B"] = "#967044", -- nord13
  ["#A3BE8C"] = "#4E8044", -- nord14
  ["#B48EAD"] = "#986393", -- nord15
  ["#D8DEE9"] = "#3B4252",
  ["#E5E9F0"] = "#3B4252",
  ["#ECEFF4"] = "#2E3440",
  ["#BFC5D2"] = "#3B4252", -- markdown text
  ["#616E88"] = "#6A7488", -- comments
  ["#707D96"] = "#6A7488",
  ["#4C566A"] = "#8E97A8", -- line numbers, dimmed
  ["#434C5E"] = "#C9D0DC", -- indent guides
  ["#3B4252"] = "#C9D0DC",
  ["#2E3440"] = "#ECEFF4", -- text in the background color (e.g. ~ past the end of the buffer)
}

-- Contrast variant: the same hue and OKLCH chroma, lightness lowered to 5:1 on #EFF2F6
M.CONTRAST = {
  ["#36816F"] = "#277362", -- nord7
  ["#287F92"] = "#147184", -- nord8
  ["#5374B3"] = "#4667A4", -- nord9
  ["#3F79A8"] = "#316B9A", -- nord10
  ["#BE525A"] = "#AE444D", -- nord11
  ["#B15E37"] = "#A25029", -- nord12
  ["#967044"] = "#866035", -- nord13
  ["#4E8044"] = "#417338", -- nord14
  ["#986393"] = "#895685", -- nord15
  ["#6A7488"] = "#5E677B", -- comments
}

M.BG = {
  ["#2E3440"] = "#ECEFF4",
  ["#3B4252"] = "#E5E9F0",
  ["#434C5E"] = "#D8DEE9",
  ["#4C566A"] = "#C9D0DC",
  ["#D8DEE9"] = "#C9D0DC",
  ["#E5E9F0"] = "#C9D0DC",
  ["#ECEFF4"] = "#4C566A",
}

-- Nord accents as backgrounds: the pastel stays, text on it is dark
local ACCENTS = {}
for _, h in ipairs({ "#8FBCBB", "#88C0D0", "#81A1C1", "#5E81AC", "#BF616A", "#D08770", "#EBCB8B", "#A3BE8C", "#B48EAD" }) do
  ACCENTS[h] = true
end
local POLAR = { ["#2E3440"] = true, ["#3B4252"] = true, ["#434C5E"] = true, ["#4C566A"] = true }
local BADGE_FG = "#2E3440"

local function norm(c)
  return type(c) == "string" and c:sub(1, 1) == "#" and c:upper() or nil
end

function M.is_light()
  return vim.o.background == "light"
end

-- Light text color for a Nord color, with the contrast variant applied when enabled
local function text(c)
  local t = M.FG[c] or c
  local on = vim.g.foxberry_contrast
  if on and on ~= 0 then -- 0 from Vimscript (:let g:foxberry_contrast = 0) means off
    return M.CONTRAST[t] or t
  end
  return t
end

-- Text color for the current background (for your own highlight groups)
function M.fg(c)
  if not M.is_light() then
    return c
  end
  local n = norm(c)
  return n and text(n) or c
end

local function convert(hl)
  if hl.link then
    return hl
  end
  local fg, bg = norm(hl.fg), norm(hl.bg)
  local out = vim.deepcopy(hl)
  if hl.reverse then
    -- reverse: fg is drawn as the background (stays pastel), bg as the text
    if fg then
      out.fg = M.BG[fg] or fg
    end
    if bg then
      out.bg = POLAR[bg] and BADGE_FG or text(bg)
    elseif fg and ACCENTS[fg] then
      -- without bg the text becomes the terminal background, i.e. light on pastel
      out.bg = BADGE_FG
    end
  else
    if fg then
      out.fg = (bg and ACCENTS[bg] and POLAR[fg]) and BADGE_FG or text(fg)
    end
    if bg then
      out.bg = M.BG[bg] or bg
    end
  end
  local sp = norm(hl.sp)
  if sp then
    out.sp = text(sp)
  end
  return out
end

-- on_colors: called before the groups are built. utils.darken blends a color with
-- #2E3440 (e.g. diagnostic backgrounds); here it has to blend with #ECEFF4.
local orig_darken
function M.on_colors()
  local u = require("nord.utils")
  orig_darken = orig_darken or u.darken
  if M.is_light() then
    u.darken = function(hex, amount, bg)
      return u.blend(hex, bg or "#ECEFF4", amount)
    end
  else
    u.darken = orig_darken
  end
end

-- :terminal palette, the same as Ghostty Foxberry
local TERM = {
  "#3B4252", "#BE525A", "#4E8044", "#967044", "#5374B3", "#986393", "#287F92", "#6A7488",
  "#4C566A", "#DA656D", "#619756", "#AD8455", "#658ACD", "#B077AB", "#489784", "#8E97A8",
}

-- lualine, flat: one bar as the Starship prompt, the mode as bold colored text and no badges.
-- The default lualine theme in Foxberry; pair it with empty separators (see README.md). With
-- LazyVim a plain opts table is merged into its lualine options, so its components stay.
local FLAT = {
  light = {
    bar = "#F3F5F9", -- Starship's paper: one step lighter than the terminal #E5E9F0
    normal = "#5374B3", insert = "#36816F", visual = "#A3586F",
    replace = "#B35D3A", command = "#8A5F86", b = "#2E3440", c = "#6A7488",
  },
  dark = {
    bar = "#3B4252", -- Nord's own status line background
    normal = "#88C0D0", insert = "#A3BE8C", visual = "#C68B9D",
    replace = "#D08770", command = "#B48EAD", b = "#D8DEE9", c = "#AEB7C6",
  },
}

-- the status line in the color of the flat lualine bar (lualine_flat_theme), light and dark. Cells
-- drawn in the plain StatusLine group showed as a grey box in the bar: trouble's symbols in
-- LazyVim's lualine end every piece with %*, which falls back to StatusLine.
local function flat_statusline(highlights, bar)
  for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
    highlights[group] = vim.tbl_extend("force", highlights[group] or {}, { bg = bar })
  end
end

-- floating windows (hover, completion, noice, lazy): a plain thin frame on the editor background,
-- as a window of the desk slides, instead of a darker filled box; the selected row of a menu in
-- pale foxberry, as the selection. The frame shape is the editor's: vim.o.winborder = "rounded".
local FLOATS = {
  light = { text = "#3B4252", border = "#8E97A8", title = "#6A7488", sel = { bg = "#D9BEC6", fg = "#2E3440" } },
  dark = { text = "#D8DEE9", border = "#707D96", title = "#8B95A8", sel = { bg = "#64505F", fg = "#ECEFF4" } },
}

local function floats(highlights, c)
  -- the editor background, or none with a transparent color scheme
  local bg = highlights.Normal and highlights.Normal.bg or "NONE"
  for _, group in ipairs({ "NormalFloat", "Pmenu" }) do
    highlights[group] = { fg = c.text, bg = bg }
  end
  for _, group in ipairs({ "FloatBorder", "NoiceCmdlinePopupBorder", "BlinkCmpMenuBorder", "BlinkCmpDocBorder" }) do
    highlights[group] = { fg = c.border, bg = bg }
  end
  for _, group in ipairs({ "FloatTitle", "NoiceCmdlinePopupTitle" }) do
    highlights[group] = { fg = c.title, bg = bg }
  end
  for _, group in ipairs({ "PmenuSel", "BlinkCmpMenuSelection" }) do
    highlights[group] = vim.deepcopy(c.sel)
  end
end

-- the cursor in the color of the mode, as the mode in the flat lualine: groups for 'guicursor'
-- (see README.md). Neovim sends the color to the terminal (OSC 12); the character under the cursor
-- keeps the terminal's cursor-text, light #F8F9FB in the light theme, so the light colors are the
-- text shades of the accents.
local CURSORS = {
  light = { Normal = "#5374B3", Visual = "#A35E75", Insert = "#36816F", Replace = "#B15E37", Command = "#986393" },
  dark = { Normal = "#81A1C1", Visual = "#C68B9D", Insert = "#8FBCBB", Replace = "#D08770", Command = "#B48EAD" },
}

local function cursors(highlights, c)
  for mode, color in pairs(c) do
    highlights["FoxberryCursor" .. mode] = { bg = color }
  end
end

function M.on_highlights(highlights)
  if not M.is_light() then
    flat_statusline(highlights, FLAT.dark.bar)
    floats(highlights, FLOATS.dark)
    cursors(highlights, CURSORS.dark)
    return
  end
  for group, hl in pairs(highlights) do
    highlights[group] = convert(hl)
  end
  flat_statusline(highlights, FLAT.light.bar)
  floats(highlights, FLOATS.light)
  cursors(highlights, CURSORS.light)
  -- selection: pale foxberry with dark text, as in the terminal themes. The syntax colors
  -- would drop to 2.7:1 on it, so the text turns #2E3440 (7.2:1).
  highlights.Visual = { bg = "#D9BEC6", fg = "#2E3440" }
  highlights.VisualNOS = { link = "Visual" }
  for i, c in ipairs(TERM) do
    vim.g["terminal_color_" .. (i - 1)] = c
  end
end

-- lualine: the same tints as the Starship segments, dark text
function M.lualine_theme()
  if not M.is_light() then
    return require("lualine.themes.nord")
  end
  -- the terminal background is #E5E9F0, so sections are one step darker to keep the whole bar visible
  local b = { fg = "#3B4252", bg = "#C9D0DC" }
  local c = { fg = "#4C566A", bg = "#D8DEE9" }
  local function mode(bg, fg)
    return { a = { fg = fg or BADGE_FG, bg = bg, gui = "bold" }, b = b, c = c }
  end
  return {
    normal = mode("#ACD3DE"),
    -- insert: a white nord4 badge in dark Nord; here its mirror, a dark one (grey #C9D0DC blended into section b)
    insert = mode("#4C566A", "#ECEFF4"),
    -- visual: foxberry (nord7 in dark Nord, but its pastel #B6D3D2 was almost equal to normal #ACD3DE)
    visual = mode("#DEC0CC"),
    replace = mode("#E5C4A1"),
    command = mode("#CAB0C6"),
    inactive = {
      a = { fg = "#6A7488", bg = "#D8DEE9" },
      b = { fg = "#6A7488", bg = "#D8DEE9" },
      c = { fg = "#6A7488", bg = "#D8DEE9" },
    },
  }
end

function M.lualine_flat_theme()
  local c = FLAT[M.is_light() and "light" or "dark"]
  -- z (the right end) is set too: left out, lualine mirrors a, and it would change color with the mode
  local function mode(color)
    return {
      a = { fg = color, bg = c.bar, gui = "bold" },
      b = { fg = c.b, bg = c.bar },
      c = { fg = c.c, bg = c.bar },
      z = { fg = c.c, bg = c.bar },
    }
  end
  return {
    normal = mode(c.normal), insert = mode(c.insert), visual = mode(c.visual),
    replace = mode(c.replace), command = mode(c.command), inactive = mode(c.c),
  }
end

-- bufferline as text only, as the top bar of yazi: no bar and no tab backgrounds, the current
-- buffer bold in the normal mode blue of the flat lualine, the others grey. Tabs as blocks are left
-- to the terminal (kitty), so the two rows never look alike. Separators and the side indicator take
-- the background color. Pass it as a function, so bufferline asks again after a colorscheme or
-- background change:
--   opts = { highlights = function(d) return require("foxberry").bufferline_highlights(d) end }
local BUFFERLINE = {
  light = {
    bar = "#E5E9F0", sel = "#E5E9F0", active = "#5374B3", inactive = "#6A7488",
    modified = "#967044", error = "#BE525A", warning = "#967044", info = "#5374B3", hint = "#287F92",
  },
  dark = {
    bar = "#2E3440", sel = "#2E3440", active = "#88C0D0", inactive = "#AEB7C6",
    modified = "#EBCB8B", error = "#BF616A", warning = "#EBCB8B", info = "#81A1C1", hint = "#88C0D0",
  },
}

function M.bufferline_highlights(defaults)
  local c = BUFFERLINE[M.is_light() and "light" or "dark"]
  local out = {}
  for name in pairs(defaults and defaults.highlights or {}) do
    local selected = name:match("_selected$") ~= nil
    local bg = selected and c.sel or c.bar
    local hl = { bg = bg, fg = selected and c.active or c.inactive, bold = false, italic = false }
    if name:match("separator") or name:match("^indicator") then
      hl.fg = bg -- no visible separator or side bar: the color change is the edge
    elseif name:match("^modified") then
      hl.fg = c.modified
    elseif name:match("_diagnostic") and (name:match("^error") or name:match("^warning") or name:match("^info") or name:match("^hint")) then
      hl.fg = c[name:match("^(%a+)")] -- the icon and count; the name keeps its own color below
    elseif name:match("^pick") then
      hl.fg, hl.bold = c.error, true
    elseif name:match("^duplicate") then
      hl.fg, hl.italic = c.inactive, true
    elseif name:match("^close_button") then
      hl.fg = c.inactive
    elseif selected then
      hl.bold = true -- buffer, numbers and diagnostic names of the current buffer
    end
    out[name] = hl
  end
  out.fill = { bg = c.bar }
  return out
end

return M
