-- foxline: lualine in a rounded box with a shadow, like the foxbox prompt (lua/foxline/init.lua).
-- On at startup in Ghostty, kitty and Rex, quietly skipped elsewhere; :Foxline on | off | toggle |
-- debug. To remove: delete this file and lua/foxline/.
vim.api.nvim_create_user_command("Foxline", function(o)
  require("foxline").command(o.args)
end, {
  nargs = "?",
  complete = function() return { "on", "off", "toggle", "debug" } end,
  desc = "foxline: lualine in a box",
})

-- after the UI is up and the VeryLazy plugins (lualine, noice) are loaded; the short delay lets
-- them finish their own setup on the same event first
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    vim.defer_fn(function()
      require("foxline").on({ quiet = true })
    end, 50)
  end,
})

return {}
