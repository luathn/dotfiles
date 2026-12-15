vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- General
vim.opt.undofile = true
vim.schedule(function() vim.opt.clipboard = 'unnamedplus' end)
vim.o.splitbelow = true
vim.o.splitright = true

-- UI
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.opt.scrolloff = 5
vim.opt.breakindent = true
vim.o.fillchars = "eob: "
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Indent
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.softtabstop = 2

-- Search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Folding
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldtext = [[substitute(getline(v:foldstart),'\t',repeat(' ',&tabstop),'g').'...'.trim(getline(v:foldend))]]
vim.o.foldenable = false

-- Autocmds
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "ruby" },
  callback = function()
    vim.keymap.set("n", "<leader>rr", ":sp | term ruby %<CR>", { buffer = 0 })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go" },
  callback = function()
    vim.keymap.set("n", "<leader>rr", ":sp | term go run %<CR>", { buffer = 0 })
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})

if vim.fn.has("nvim-0.13") == 1 then
  vim.api.nvim_create_autocmd("TextPutPost", {
    callback = function() vim.hl.hl_op({}) end,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "qf" },
  command = [[nnoremap <buffer> q :cclose<CR>:lclose<CR>]]
})

require("keymaps")
require("completion")
require("llm")

-- Plugins
vim.pack.add({ "https://github.com/nvim-lua/plenary.nvim" })

vim.pack.add({ "https://github.com/catppuccin/nvim" })
require("catppuccin").setup({ no_italic = true })
vim.cmd.colorscheme("catppuccin-frappe")

-- Editor
require("pack.treesitter")
require("pack.mini_surround")
require("pack.undotree")
require("pack.lsp")

-- Git
vim.cmd("packadd nvim.difftool")
require("pack.diffview")
require("pack.neogit")
require("pack.mini_git")

-- Navigation
require("pack.oil")
require("pack.grug_far")

-- Tools
require("pack.vim_test")
require("pack.dap")
require("pack.claudecode")

-- Test
require("pack.nvimtico")
