vim.o.autoread = true

-- soft-wrap prose at word boundaries instead of mid-word; wrapped
-- continuation lines keep the indent of their list item/quote
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    -- ftplugin adds "l", which skips auto-wrap on lines already longer than
    -- textwidth; notes predating textwidth=80 are mostly such lines
    vim.opt_local.formatoptions:remove("l")

    -- never hard-wrap markdown table rows: a "|" line is always wider than
    -- textwidth, so auto-wrap would split the row and break the table
    local buf = vim.api.nvim_get_current_buf()
    local prose_tw = vim.go.textwidth
    vim.api.nvim_create_autocmd({ "InsertEnter", "CursorMovedI" }, {
      group = vim.api.nvim_create_augroup("md_table_no_hardwrap_" .. buf, { clear = true }),
      buffer = buf,
      callback = function()
        local in_table = vim.api.nvim_get_current_line():match("^%s*|") ~= nil
        vim.bo[buf].textwidth = in_table and 0 or prose_tw
      end,
    })
  end,
})
-- python's indent script skips brackets inside comments/strings via a legacy
-- syntax check (runtime/autoload/python.vim searchpairpos + synstack). treesitter
-- highlighting sets syntax to "", so that check goes blind and an unbalanced "("
-- in a comment reads as a real open bracket: every line below it indents to that
-- bracket's column. Loading the regex syntax restores the check; the treesitter
-- highlighter still wins on screen, it draws in a higher-priority namespace.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.bo.syntax = "python"
  end,
})
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  command = "if mode() != 'c' | checktime | endif",
  pattern = "*",
})

-- tmux clears on-screen Kitty images when a pane loses focus (see
-- tmux.conf pane-focus-out hook) to stop them ghosting into other
-- windows/panes. Re-render image/pdf buffers on refocus so they come back.
vim.api.nvim_create_autocmd("FocusGained", {
  callback = function()
    local ok, image = pcall(require, "snacks.image")
    if ok and image.supports_file(vim.api.nvim_buf_get_name(0)) then
      vim.cmd("edit")
    end
  end,
})
