-- Foxberry theme for yatline.yazi.
-- Part of Foxberry, a light Nord theme. MIT license; see LICENSE and THIRD_PARTY_NOTICES.md.

-- Accents darkened to >= 4.5:1 on the light background (Foxberry palette).
-- Flat, as the Starship prompt and lualine: both bars are one strip of Starship's paper, one step
-- lighter than the terminal background #E5E9F0, with no separators. The mode colors the text of
-- section A (normal blue, select foxberry, unset orange), as the mode does in lualine.
local c = {
	paper = "#F3F5F9",
	mode = { normal = "#5374B3", select = "#A3586F", un_set = "#B35D3A" },
	style_b = { bg = "#F3F5F9", fg = "#2E3440" },
	style_c = { bg = "#F3F5F9", fg = "#6A7488" },
	green = "#4E8044",
	yellow = "#967044",
	red = "#BE525A",
	cyan = "#287F92",
	blue = "#5E81AC",
	purple = "#986393",
	perm_sep = "#8E97A8",
	-- the top bar is text only, with no paper: the tab in the mode color, the rest grey, the date too
	-- (#2E3440 was too strong for a line that is read only now and then)
	header_b = { fg = "#6A7488" },
	header_c = { fg = "#6A7488" },
}

-- true while the top bar is drawn (init.lua), so section A leaves out the paper there
local top = false

-- Section A of the flat bar. yatline colors section A by mode through its background only: before
-- each draw it sets style_a.bg to bg_mode[mode]. Here bg_mode holds the mode names, so that write
-- only records the mode, and reading gives the paper as bg and the mode color as fg.
local function flat_style_a(c)
	local mode = "normal"
	return setmetatable({ bg_mode = { normal = "normal", select = "select", un_set = "un_set" } }, {
		__index = function(_, k)
			if k == "bg" then
				return not top and c.paper or nil
			elseif k == "fg" then
				return c.mode[mode] or c.mode.normal
			end
		end,
		__newindex = function(t, k, v)
			if k == "bg" then
				mode = v
			else
				rawset(t, k, v)
			end
		end,
	})
end

return {
	setup = function()
		return {
			section_separator = { open = "", close = "" },
			part_separator = { open = "", close = "" },
			inverse_separator = { open = "", close = "" },

			-- section A: the mode as colored text on the bar
			style_a = flat_style_a(c),
			style_b = c.style_b,
			style_c = c.style_c,

			permissions_t_fg = c.green,
			permissions_r_fg = c.yellow,
			permissions_w_fg = c.red,
			permissions_x_fg = c.cyan,
			permissions_s_fg = c.perm_sep,

			selected = { icon = "󰻭", fg = c.yellow },
			copied = { icon = "", fg = c.green },
			cut = { icon = "", fg = c.red },

			files = { icon = "", fg = c.blue },
			filtereds = { icon = "", fg = c.purple },

			total = { icon = "󰮍", fg = c.yellow },
			success = { icon = "", fg = c.green },
			failed = { icon = "", fg = c.red },
		}
	end,

	-- Section B and C styles for the top bar
	header_styles = function()
		return c.header_b, c.header_c
	end,

	-- Called by init.lua around the top bar's redraw
	set_top = function(on)
		top = on
	end,
}
