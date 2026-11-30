vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-treesitter/nvim-treesitter-context",
  "https://github.com/Wansmer/treesj",
})

local parsers = {
  "ruby",
  "typescript",
  "javascript",
  "markdown",
  "markdown_inline",
  "lua",
  "html",
  "go",
  "commonlisp",
}
require('nvim-treesitter').install(parsers)

local function treesitter_try_attach(buf, language)
  -- check if parser exists and load it
  if not vim.treesitter.language.add(language) then return end
  -- enables syntax highlighting and other treesitter features
  vim.treesitter.start(buf, language)

  -- enables treesitter based indentation
  vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

    if vim.tbl_contains(installed_parsers, language) then
      -- enable the parser if it is installed
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      -- if a parser is available in `nvim-treesitter` auto install it, and enable it after the installation is done
      require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
    else
      -- try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
      treesitter_try_attach(buf, language)
    end
  end,
})

require 'treesitter-context'.setup({
  multiline_threshold = 1,
})

require('treesj').setup({
  use_default_keymaps = false,
  max_join_length = 2000,
})


-- Treesitter selection
vim.keymap.set("x", "<cr>", "<cmd>lua require('vim.treesitter._select').select_parent(vim.v.count1)<cr>")
vim.keymap.set("x", "<bs>", "<cmd>lua require('vim.treesitter._select').select_child(vim.v.count1)<cr>")

-- Treesj
vim.keymap.set("n", "gS", function() require("treesj").toggle() end, { desc = "Toggle [S]plit/Join" })
vim.keymap.set("n", "gs", function() require("treesj").toggle() end, { desc = "Toggle [s]plit/join" })
