-- vim.keymap.set('n', '<S-Up>', '<Plug>(VM-Motion-k)', { remap = true })
-- vim.keymap.set('n', '<S-Down>', '<Plug>(VM-Motion-j)', { remap = true })
-- vim.keymap.set('n', '<S-Left>', '<Plug>(VM-Motion-h)', { remap = true })
-- vim.keymap.set('n', '<S-Right>', '<Plug>(VM-Motion-l)', { remap = true })
-- Restore Neovim's default Q behavior by deleting the upstream's override (Q is disabled in lua/config/keymap.lua)
pcall(vim.keymap.del, "n", "Q")

-- Clear multicursors and search highlights
local function set_esc_multicursor()
  local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
  vim.keymap.set("n", "<Esc>", function()
    local has_cursors = #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0
    if has_cursors then
      vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
    else
      vim.cmd.nohlsearch()
    end
  end, { desc = "Clear multicursors or search highlights" })
end

vim.api.nvim_create_autocmd("VimEnter", { callback = set_esc_multicursor })
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", callback = set_esc_multicursor })

-- Set 'Cltr+n' to select next word, space or symbol, and add multicursor
-- to include a word you are currently on 'Ctrl+n'
-- to exclude the word you are currently on 'n'
-- to move to previous word (exluding the word you are one) 'N'
vim.keymap.set("n", "<C-n>", function()
  local ns = vim.api.nvim_get_namespaces()["nvim.multicursor"]
  local has_cursors = ns and #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {}) > 0

  if not has_cursors then
    local line = vim.api.nvim_get_current_line()
    local col = vim.fn.col(".")
    -- Grab the full UTF-8 character at byte column `col` (handles ┃, emojis, etc.)
    local char = vim.fn.matchstr(line, "\\%" .. col .. "c.")
    if char == "" then
      return
    end

    local pattern
    if char:match("^[%w_]$") then
      vim.fn.search("\\<", "bc")
      local word = vim.fn.expand("<cword>")
      pattern = "\\<" .. vim.fn.escape(word, "\\/.*$^~[]") .. "\\>"
    else
      -- Prefix with \V (very nomagic) so any special or Unicode symbol matches literally
      pattern = "\\V" .. vim.fn.escape(char, "\\")
    end

    vim.fn.setreg("/", pattern)
    vim.opt.hlsearch = true
  end

  pcall(vim.cmd.normal, { "Qn", bang = true })
end, { desc = "Add multicursor on word/char under cursor and jump to next match" })
