vim.opt.completeopt = 'popup,menuone,noinsert'
vim.o.pumheight = 5
vim.o.pumborder = 'none'
vim.o.complete = 'o,F,.,w'
vim.opt.shortmess:append('c') -- hide "match 1 of 5" and other completion messages

-- File source ("F" flag)
local file_dir = ''

function _G.FileComplete(findstart, base)
  if findstart == 1 then
    local line = vim.api.nvim_get_current_line():sub(1, vim.fn.col('.') - 1)
    local dir = line:match('[%w%._%-~/]*$'):match('^(.*/)')
    if not dir then return -3 end -- not a path: skip this source
    file_dir = dir
    return #line - #line:match('[^/]*$')
  end
  return vim.tbl_map(function(path)
    return { word = path:sub(#file_dir + 1), menu = '[File]' }
  end, vim.fn.getcompletion(file_dir .. base, 'file'))
end

vim.o.completefunc = 'v:lua.FileComplete'

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('native-completion', { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
    end
  end,
})

vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then return '<C-n>' end
  local before = vim.api.nvim_get_current_line():sub(1, vim.fn.col('.') - 1)
  return before:match('^%s*$') and '<Tab>' or '<C-n>'
end, { expr = true, desc = 'Next completion item, or trigger completion' })

vim.keymap.set('i', '<S-Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' 
end, { expr = true, desc = 'Previous completion item' })

vim.keymap.set('i', '<CR>', function()
  local selected = vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1
  return selected and '<C-y>' or '<CR>'
end, { expr = true, desc = 'Accept completion item or new line' })
