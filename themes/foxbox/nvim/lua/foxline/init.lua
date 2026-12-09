-- foxline: lualine in a rounded box with a soft shadow, like the foxbox prompt and the windows in
-- the Foxberry showcase. The terminal draws the box with the kitty graphics protocol (Ghostty,
-- kitty, Rex); lualine prints its text over it, with no backgrounds. The images come from foxbox's
-- render.py. Part of Foxberry, MIT license.
--
--   :Foxline on | off | toggle | debug
--
-- Configuration (optional): vim.g.foxbox_dir, the folder with render.py. By default foxline looks
-- next to itself (as in the Foxberry repo: foxbox/nvim/lua/foxline → foxbox/) and in
-- ~/.config/zsh/foxbox.
--
-- How it works. With laststatus = 3 there is one status line, on a known row, as wide as the
-- terminal. The box lies on it, under the cell backgrounds. The shadow lies on the command line
-- below, under its text; with cmdheight = 0 it hangs from the status line into the window padding
-- (Ghostty draws there; kitty and Rex clip images to the cell grid, so there is no shadow there).
--
-- Neovim does not know about the images, and some redraws clear the screen and the images with
-- it, so every draw sends the images again and places them. Sending an image under an id the
-- terminal holds replaces it, and the placement id (p=1) makes a new placement replace the old
-- one, so nothing piles up.
--
-- The images go straight to the terminal device of the TUI. (nvim_ui_send would keep them in
-- order with Neovim's drawing, but the TUI drops these sequences.) To stay out of the middle of
-- Neovim's own output, foxline writes a moment after the event, once the redraw is out, and all of
-- it in one write() call.
local M = {}

local OFFSET = 0x00100000 -- foxbox's image ids + this, so the prompt in the same terminal keeps its images
local LEFT, RIGHT = 0x0F0B0001 + OFFSET, 0x0F0B0002 + OFFSET
local UNDER = -1073741825 -- z under the cell backgrounds; the shadow on the command line uses -1, under the text

-- the text on the box: colored, bold for the mode, as in the foxbox prompt
local COLORS = {
  light = {
    normal = "#5374B3", insert = "#36816F", visual = "#A3586F",
    replace = "#B35D3A", command = "#8A5F86", b = "#2E3440", c = "#6A7488",
  },
  dark = {
    normal = "#88C0D0", insert = "#A3BE8C", visual = "#C68B9D",
    replace = "#D08770", command = "#B48EAD", b = "#D8DEE9", c = "#AEB7C6",
  },
}

-- highlight groups that must lose their background while foxline is on (see clear_backgrounds)
local OWN_GROUPS = { "^StatusLine$", "^StatusLineNC$", "^TroubleStatusline", "^NoiceCmdline$" }

local state = {
  on = false,
  lualine = nil, -- lualine's config from before, to give back
  hl = nil, -- highlight groups from before, by name
  noice = nil, -- noice option tables from before
  noice_count = 0,
  tty = nil,
  ch = nil, -- the cell height in pixels
  mid = nil, -- image ids of the middle and the shadow for the current width
  shadow = nil,
  files = {}, -- transmissions read from render.py's cache, by path
  last = nil, -- the last run of render.py, for :Foxline debug
}

-- ── Terminal ──────────────────────────────────────────────────────────────────

local function supported()
  if vim.env.TMUX or (vim.env.TERM or ""):match("^screen") then
    return false -- they do not pass the images through
  end
  local tp = vim.env.TERM_PROGRAM or ""
  return tp == "ghostty" or tp == "rex" -- Rex is built on libghostty
    or vim.env.KITTY_WINDOW_ID ~= nil or vim.env.TERM == "xterm-kitty"
    or vim.env.FOXBOX_FORCE ~= nil
end

-- kitty does not draw images outside the cell grid, and Rex keeps them inside the pane (panes sit
-- side by side), so a shadow cannot hang below the last row there; Ghostty draws into the padding
local function clips_to_grid()
  return vim.env.KITTY_WINDOW_ID ~= nil or vim.env.TERM == "xterm-kitty" or vim.env.TERM_PROGRAM == "rex"
end

-- The terminal device. Since Neovim 0.10 the server, which runs this code, is a child of the TUI
-- process and has no terminal of its own; the TUI has it. (Asking the terminal for the cell size
-- with CSI 16 t does not work: TermResponse passes only DA1, OSC, DCS and APC replies.)
local function tty()
  if state.tty == nil then
    state.tty = "/dev/tty"
    for _, pid in ipairs({ vim.uv.os_getppid(), vim.uv.os_getpid() }) do
      local r = vim.system({ "ps", "-o", "tty=", "-p", tostring(pid) }, { text = true }):wait()
      local t = vim.trim(r.stdout or "")
      if r.code == 0 and t ~= "" and t ~= "?" and t ~= "??" then
        state.tty = "/dev/" .. t
        break
      end
    end
  end
  return state.tty
end

local function send(s)
  local fd = vim.uv.fs_open(tty(), "w", 0)
  if fd then
    vim.uv.fs_write(fd, s)
    vim.uv.fs_close(fd)
  end
end

-- ── Images ────────────────────────────────────────────────────────────────────

local function render_py()
  local here = debug.getinfo(1, "S").source:sub(2) -- …/foxbox/nvim/lua/foxline/init.lua
  local candidates = {} -- built up, not written as one table: a nil in it would end ipairs there
  if vim.g.foxbox_dir then
    table.insert(candidates, vim.fs.joinpath(vim.fn.expand(vim.g.foxbox_dir), "render.py"))
  end
  table.insert(candidates, vim.fs.normalize(vim.fs.joinpath(vim.fs.dirname(here), "../../../render.py")))
  table.insert(candidates, vim.fn.expand("~/.config/zsh/foxbox/render.py"))
  for _, path in ipairs(candidates) do
    if vim.uv.fs_stat(path) then
      return path
    end
  end
  return nil
end

local function variant()
  return vim.o.background == "light" and "light" or "dark"
end

-- run render.py (it caches the images); calls back with (base file, mid file, mid id, shadow id)
local function render(cb)
  local script = render_py()
  if not script then
    vim.notify("foxline: render.py not found; set vim.g.foxbox_dir to the foxbox folder", vim.log.levels.ERROR)
    M.off()
    return
  end
  local cmd = { "python3", script, "--variant", variant(), "--id-offset", tostring(OFFSET), "--tty", tty() }
  vim.system(cmd, { text = true }, vim.schedule_wrap(function(r)
    state.last = { cmd = table.concat(cmd, " "), code = r.code, stdout = r.stdout, stderr = r.stderr }
    if r.code ~= 0 then
      vim.notify("foxline: render.py failed (" .. r.code .. "): " .. vim.trim(r.stderr or "")
        .. "; see :Foxline debug", vim.log.levels.ERROR)
      M.off()
      return
    end
    local f = vim.split(vim.trim(r.stdout), " ") -- base-key base-file mid-key mid-file mid-id shadow-id
    state.ch = tonumber(f[1]:match("%d+x(%d+)")) -- the key is variant-WxH-…
    cb(f[2], f[4], tonumber(f[5]), tonumber(f[6]))
  end))
end

local function read(path)
  if not state.files[path] then
    local f = io.open(path, "rb")
    if not f then
      return nil
    end
    state.files[path] = f:read("*a")
    f:close()
  end
  return state.files[path]
end

-- the box on the status line and the shadow below it; the cursor ends where it began
local function placement(mid, shadow)
  local cols, row = vim.o.columns, vim.o.lines - vim.o.cmdheight -- the status line, 1-based
  local w = cols - 2 -- a free column at each side of the box
  if w < 12 then
    return ""
  end
  local p = "\27_Ga=p,i=%d,p=1,c=%d,r=1,z=%d,C=1,q=2\27\\"
  local at = "\27[%d;%dH"
  local s = "\0277"
    .. at:format(row, 2) .. p:format(LEFT, 1, UNDER)
    .. at:format(row, 3) .. p:format(mid, w - 2, UNDER)
    .. at:format(row, cols - 1) .. p:format(RIGHT, 1, UNDER)
  if vim.o.cmdheight > 0 then
    s = s .. at:format(row + 1, 2) .. p:format(shadow, w, -1)
  elseif state.ch and not clips_to_grid() then
    -- into the window padding: at its own size in pixels, moved down by all but one pixel of the
    -- cell (Y), and under the box, which hides the pixel they share
    s = s .. at:format(row, 2)
      .. ("\27_Ga=p,i=%d,p=1,Y=%d,z=%d,C=1,q=2\27\\"):format(shadow, state.ch - 1, UNDER - 1)
  end
  return s .. "\0278"
end

local function forget(id) -- delete an image and free its data
  return id and ("\27_Ga=d,d=I,i=%d,q=2\27\\"):format(id) or ""
end

-- ── Backgrounds ───────────────────────────────────────────────────────────────

-- The status line must have no background at all. lualine's groups with bg = NONE inherit the
-- background of StatusLine, and a cell with any background, even the terminal's own color, hides
-- what lies under the cell backgrounds. Components that make their own groups copy a section's
-- background when they make them (Trouble's symbols, made lazily), so this runs at every draw.
-- The first colors of every group are kept, to give back on :Foxline off.
local function clear_backgrounds()
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    for _, pat in ipairs(OWN_GROUPS) do
      if name:match(pat) then
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        if hl.bg then
          state.hl = state.hl or {}
          state.hl[name] = state.hl[name] or vim.deepcopy(hl)
          hl.bg = nil
          vim.api.nvim_set_hl(0, name, hl)
        end
        break
      end
    end
  end
end

local function restore_backgrounds()
  for name, hl in pairs(state.hl or {}) do
    vim.api.nvim_set_hl(0, name, hl)
  end
  state.hl = nil
end

-- ── noice ─────────────────────────────────────────────────────────────────────

-- noice shows its bottom command line (LazyVim's bottom_search preset, or cmdline.view = "cmdline")
-- from the first column, which is the margin left of the box: foxline moves it in line with
-- lualine's text, on the command line row when there is one. noice makes its views once, at setup, and rebuilds a view's
-- options from a copy it keeps in the view, so the config, the views and their copies all change.
-- These are noice internals, so every step is guarded; at worst the search line stays where it
-- was. (Without foxline's help: views = { cmdline = { position = { col = 2 } } } in noice's opts.)
local function noice_tables()
  local out = {}
  local ok, config = pcall(require, "noice.config")
  if ok and type(config.options) == "table" and type(config.options.views) == "table"
    and type(config.options.views.cmdline) == "table" then
    table.insert(out, { opts = config.options.views.cmdline })
  end
  local okr, router = pcall(require, "noice.message.router")
  for _, route in ipairs(okr and type(router._routes) == "table" and router._routes or {}) do
    local v = route.view
    if type(v) == "table" and type(v._opts) == "table" and v._opts.view == "cmdline" then
      table.insert(out, { opts = v._opts, view = v })
      if type(v._view_opts) == "table" then
        table.insert(out, { opts = v._view_opts })
      end
    end
  end
  return out
end

local function noice_relayout(tables)
  for _, t in ipairs(tables) do
    if t.view and t.view._nui then
      pcall(t.view.update_layout, t.view)
    end
  end
end

local function noice_fit()
  local tables = noice_tables()
  state.noice = state.noice or {}
  for _, t in ipairs(tables) do
    state.noice[t.opts] = state.noice[t.opts]
      or { position = vim.deepcopy(t.opts.position), size = vim.deepcopy(t.opts.size) }
    -- with a command line below the status line, on the command line (noice's "100%" is the
    -- bottom of the editor area, which ends at the status line); else over the status line
    local row = vim.o.cmdheight > 0 and vim.o.lines - 1 or "100%"
    t.opts.position = vim.tbl_extend("force", t.opts.position or {}, { row = row, col = 2 })
    t.opts.size = vim.tbl_extend("force", t.opts.size or {}, { width = math.max(vim.o.columns - 4, 1) })
  end
  state.noice_count = #tables
  noice_relayout(tables)
end

local function noice_restore()
  for opts, first in pairs(state.noice or {}) do
    opts.position, opts.size = first.position, first.size
  end
  noice_relayout(noice_tables())
  state.noice = nil
end

-- ── lualine ───────────────────────────────────────────────────────────────────

local function theme()
  local c = COLORS[variant()]
  -- z (the clock, at the right end) is given its own quiet color; left out, lualine would mirror
  -- a, and the clock would change color with the mode
  local function mode(color)
    return {
      a = { fg = color, bg = "NONE", gui = "bold" },
      b = { fg = c.b, bg = "NONE" },
      c = { fg = c.c, bg = "NONE" },
      z = { fg = c.c, bg = "NONE" },
    }
  end
  return {
    normal = mode(c.normal), insert = mode(c.insert), visual = mode(c.visual),
    replace = mode(c.replace), command = mode(c.command), inactive = mode(c.c),
  }
end

-- lualine with no backgrounds, no separators, and a column of margin inside the box at both ends
local function lualine_on()
  local lualine = require("lualine")
  state.lualine = vim.deepcopy(lualine.get_config())
  local cfg = vim.deepcopy(state.lualine)
  cfg.options.theme = theme()
  cfg.options.section_separators = { left = "", right = "" }
  cfg.options.component_separators = { left = "", right = "" }
  cfg.options.globalstatus = true
  local margin = { function() return " " end, padding = 0 }
  cfg.sections.lualine_a = cfg.sections.lualine_a or {}
  cfg.sections.lualine_z = cfg.sections.lualine_z or {}
  table.insert(cfg.sections.lualine_a, 1, margin)
  table.insert(cfg.sections.lualine_z, margin)
  lualine.setup(cfg)
end

local function lualine_off()
  if state.lualine then
    require("lualine").setup(state.lualine)
    state.lualine = nil
  end
end

-- ── Drawing ───────────────────────────────────────────────────────────────────

local pending = false

function M.draw()
  if not state.on or pending then
    return
  end
  pending = true -- events close together give one draw
  vim.defer_fn(function() -- after the redraw those events cause
    pending = false
    clear_backgrounds()
    noice_fit() -- its width follows the window
    render(function(base, midfile, mid, shadow)
      if not state.on then
        return
      end
      local out = ""
      if state.mid and state.mid ~= mid then -- a new width: free the old middle and shadow
        out = forget(state.mid) .. forget(state.shadow)
      end
      state.mid, state.shadow = mid, shadow
      local a, b = read(base), read(midfile)
      if a and b then
        send(out .. a .. b .. placement(mid, shadow))
      end
    end)
  end, 30)
end

-- ── Commands ──────────────────────────────────────────────────────────────────

local group = vim.api.nvim_create_augroup("foxline", { clear = true })

-- opts.quiet: say nothing where the terminal cannot draw the box (at startup)
function M.on(opts)
  if state.on then
    return
  end
  if not supported() then
    if not (opts and opts.quiet) then
      vim.notify("foxline: needs Ghostty, kitty or Rex, outside tmux", vim.log.levels.WARN)
    end
    return
  end
  if not package.loaded["lualine"] then
    if not (opts and opts.quiet) then
      vim.notify("foxline: lualine is not loaded", vim.log.levels.WARN)
    end
    return
  end
  if vim.api.nvim_get_hl(0, { name = "Normal" }).bg then
    vim.notify("foxline: Normal has a background, so the box would hide under it; use a transparent colorscheme",
      vim.log.levels.WARN)
  end
  state.on = true
  vim.o.laststatus = 3
  clear_backgrounds()
  noice_fit()
  lualine_on()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      state.hl = nil -- the new scheme's colors are the ones to give back
      clear_backgrounds()
    end,
  })
  -- events after which the screen may have been redrawn, moved or cleared
  vim.api.nvim_create_autocmd({ "VimResized", "VimResume", "FocusGained", "ColorScheme", "ModeChanged",
    "CmdlineLeave", "TabEnter", "TermLeave", "ShellCmdPost" }, { group = group, callback = M.draw })
  vim.api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "background",
    callback = function() -- light or dark: new text colors and new images
      local cfg = require("lualine").get_config()
      cfg.options.theme = theme()
      require("lualine").setup(cfg)
      M.draw()
    end,
  })
  -- the status line moves with cmdheight, and the shadow's place with it
  vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = "cmdheight", callback = M.draw })
  vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = M.off })
  M.draw()
end

function M.off()
  if not state.on then
    return
  end
  state.on = false
  vim.api.nvim_clear_autocmds({ group = group })
  send(forget(LEFT) .. forget(RIGHT) .. forget(state.mid) .. forget(state.shadow))
  state.mid, state.shadow = nil, nil
  restore_backgrounds()
  noice_restore()
  lualine_off()
end

-- what foxline sees: the first thing to ask for in a bug report
function M.debug()
  local row, cols = vim.o.lines - vim.o.cmdheight, vim.o.columns
  local lines = {
    "on:        " .. tostring(state.on),
    "terminal:  TERM_PROGRAM=" .. tostring(vim.env.TERM_PROGRAM) .. " TERM=" .. tostring(vim.env.TERM)
      .. (supported() and " (supported)" or " (not supported)"),
    "tty:       " .. tty(),
    "render.py: " .. tostring(render_py()),
    "window:    " .. cols .. "x" .. vim.o.lines .. " cells, cmdheight=" .. vim.o.cmdheight
      .. ", laststatus=" .. vim.o.laststatus,
    "images:    middle " .. tostring(state.mid) .. ", shadow " .. tostring(state.shadow),
    "noice:     " .. state.noice_count .. " option tables moved into the box",
  }
  -- a cell of the status line with a background hides the box
  local colored = {}
  for col = 0, cols - 1 do
    local ok, cell = pcall(vim.api.nvim__inspect_cell, 1, row - 1, col)
    local attrs = ok and type(cell) == "table" and cell[2] or {}
    local bg = attrs.background or attrs.bg
    if bg then
      colored[#colored + 1] = ("%d:#%06X"):format(col + 1, bg)
    end
  end
  table.insert(lines, "backgrounds on the status line: "
    .. (#colored == 0 and "none (good)" or table.concat(vim.list_slice(colored, 1, 8), " ")
      .. (#colored > 8 and (" … " .. #colored .. " cells") or "")))
  if state.last then
    vim.list_extend(lines, { "last render: exit " .. state.last.code, "  " .. state.last.cmd,
      "  " .. vim.trim(state.last.stdout or ""), "  " .. vim.trim(state.last.stderr or "") })
  end
  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "foxline" })
end

function M.command(arg)
  if arg == "on" then
    M.on()
  elseif arg == "off" then
    M.off()
  elseif arg == "debug" then
    M.debug()
  elseif arg == "" or arg == "toggle" then
    if state.on then M.off() else M.on() end
  else
    vim.notify("usage: :Foxline on | off | toggle | debug", vim.log.levels.WARN)
  end
end

return M
