vim.pack.add({ {
  src = 'https://github.com/nvim-mini/mini.pick',
  version = 'fda834789d64858c15e2a875770b3fca17c3d10c',
} })
vim.pack.add({ "https://github.com/nvim-mini/mini.extra" })

local win_config = function()
  local height = 18
  local width = vim.o.columns

  return {
    anchor = 'NW',
    height = height,
    width = width,
    row = vim.o.lines - height - 4,
    col = vim.o.columns - width,
  }
end

local toggle_switch_picker = function()
  local query = MiniPick.get_picker_query() or {}
  local current_picker = MiniPick.get_picker_opts().source.name
  local next_picker = string.lower(current_picker) == 'buffers' and { 'builtin', 'files' } or { 'registry', 'buffers' }
  MiniPick.stop()
  MiniPick[next_picker[1]][next_picker[2]]()
  local transfer_query = function() MiniPick.set_picker_query(query) end
  vim.api.nvim_create_autocmd('User', { pattern = 'MiniPickStart', once = true, callback = transfer_query })
end

local grep_files = function()
  local items = MiniPick.get_picker_matches().all or {}
  MiniPick.stop()
  MiniPick.builtin.grep_live({ globs = items })
end

local open_explorer = function()
  local current = (MiniPick.get_picker_matches() or {}).current
  if current == nil then return end
  local dir_path = vim.fn.fnamemodify(current, ":h")
  MiniPick.stop()

  vim.schedule(function()
    require('oil').open(dir_path)
  end)
end

local yank_path = function()
  local current = (MiniPick.get_picker_matches() or {}).current
  if current == nil then return end
  local path = current.name or current

  MiniPick.stop()
  vim.fn.setreg('*', path)
end

local make_home_end = function(direction)
  return function()
    local key = MiniPick.get_picker_opts().mappings['caret_' .. direction]
    local n = #MiniPick.get_picker_query()
    vim.api.nvim_input(string.rep(key, n))
  end
end

local pick = require('mini.pick')
pick.setup({
  source = { show = pick.default_show },
  window = {
    config = win_config,
    prompt_caret = '', -- Block caret is drawn below, so text does not shift
    prompt_prefix = ' ',
  },
  mappings = {
    caret_left     = '<C-b>',
    caret_right    = '<C-f>',
    move_start     = '', -- Free <C-g> for pick_stop
    choose_marked  = '<C-CR>',
    paste          = '<C-r>',
    stop           = '<esc>',
    scroll_left    = '<C-h>',
    scroll_down    = '<C-j>',
    scroll_up      = '<C-k>',
    scroll_right   = '<C-l>',
    -- toggle_info    = '<S-Tab>',
    -- toggle_preview = '<Tab>',
    explorer      = { char = '<C-e>', func = open_explorer },
    toggle_switch  = { char = "<C-;>", func = toggle_switch_picker },
    grep_files     = { char = '<C-o>', func = grep_files },
    pick_stop      = { char = '<C-g>', func = function() MiniPick.stop() end },
    yank_path      = { char = '<C-y>', func = yank_path },
    -- caret_home     = { char = '<C-a>', func = make_home_end('left') },
    -- caret_end      = { char = '<C-e>', func = make_home_end('right') },
  },
})

require('mini.extra').setup()

vim.ui.select = MiniPick.ui_select

-- -- Block caret: highlight the char under the caret instead of inserting a
-- -- caret char into the prompt. mini.pick has no option for this, so change
-- -- the prompt title when mini.pick sets it.
-- local set_caret_hl = function()
--   vim.api.nvim_set_hl(0, 'MiniPickPromptCaret', { reverse = true })
-- end
-- set_caret_hl()
-- vim.api.nvim_create_autocmd('ColorScheme', { callback = set_caret_hl })
--
-- local orig_win_set_config = vim.api.nvim_win_set_config
-- vim.api.nvim_win_set_config = function(win_id, config)
--   local title = type(config) == 'table' and config.title
--   local is_prompt = type(title) == 'table' and type(title[1]) == 'table' and title[1][2] == 'MiniPickPromptPrefix'
--   local state = is_prompt and MiniPick.get_picker_state() or nil
--   if state then
--     -- Remove the empty caret chunk
--     title = vim.tbl_filter(function(chunk) return chunk[2] ~= 'MiniPickPromptCaret' end, title)
--     local query = MiniPick.get_picker_query() or {}
--     if state.caret > #query or #title < 2 then
--       -- Caret at end of query: show block after the text
--       table.insert(title, { ' ', 'MiniPickPromptCaret' })
--     else
--       -- Caret inside query: last chunk is the text after the caret
--       local right = title[#title][1]
--       local first = vim.fn.strcharpart(right, 0, 1)
--       title[#title] = { first, 'MiniPickPromptCaret' }
--       local rest = vim.fn.strcharpart(right, 1)
--       if rest ~= '' then table.insert(title, { rest, 'MiniPickPrompt' }) end
--     end
--     config = vim.tbl_extend('force', config, { title = title })
--   end
--   return orig_win_set_config(win_id, config)
-- end

-- Sorted buffers. Line format is like the snacks.nvim buffer picker:
--   <bufnr> <flags> <name>
-- Flags: '%' current, '#' alternate, 'a' active, 'h' hidden, '+' modified.
local make_buffer_items = function()
  local cur_buf = vim.api.nvim_get_current_buf()
  local alt_buf = vim.fn.bufnr('#')

  local infos = vim.tbl_filter(function(info)
    return info.listed == 1 and info.name ~= ''
  end, vim.fn.getbufinfo())

  -- Most recently used first. Put the current buffer last, so the
  -- first item (the default selection) is the alternate buffer.
  table.sort(infos, function(a, b)
    if (a.bufnr == cur_buf) ~= (b.bufnr == cur_buf) then return b.bufnr == cur_buf end
    return a.lastused > b.lastused
  end)

  local nr_width = 1
  for _, info in ipairs(infos) do nr_width = math.max(nr_width, #tostring(info.bufnr)) end

  local items = {}
  for _, info in ipairs(infos) do
    local name = vim.fn.fnamemodify(vim.fs.normalize(info.name), ':.')
    local flags = (info.bufnr == cur_buf and '%' or info.bufnr == alt_buf and '#' or ' ')
        .. (info.hidden == 1 and 'h' or #info.windows > 0 and 'a' or ' ')
        .. (info.changed == 1 and '+' or ' ')
    table.insert(items, {
      bufnr = info.bufnr,
      name = name,
      text = string.format('%' .. nr_width .. 'd %s %s', info.bufnr, flags, name),
    })
  end
  return items
end

local wipeout_cur = function()
  local current = MiniPick.get_picker_matches().current
  if current == nil then return end
  local ok, err = pcall(vim.api.nvim_buf_delete, current.bufnr, {})
  if not ok then
    vim.notify(err, vim.log.levels.WARN)
    return
  end
  MiniPick.set_picker_items(make_buffer_items())
end

MiniPick.registry.sorted_buffers = function()
  return MiniPick.start({
    source = { items = make_buffer_items(), name = 'Buffers' },
    mappings = { wipeout = { char = '<C-d>', func = wipeout_cur } },
  })
end

-- Keymaps (same keys as nvimtico)
vim.keymap.set("n", "<leader><space>", "<cmd>Pick files<cr>", { desc = "Pick files" })
vim.keymap.set("n", "<leader>,", "<cmd>Pick sorted_buffers<cr>", { desc = "Pick buffers" })
vim.keymap.set("n", "<leader>sg", "<cmd>Pick grep_live<cr>", { desc = "Pick grep" })
vim.keymap.set("n", "<leader>/", "<cmd>Pick buf_lines scope='current'<cr>", { desc = "Pick lines" })
