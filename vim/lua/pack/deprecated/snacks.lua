vim.pack.add({ "https://github.com/folke/snacks.nvim" })

local bg = require("utils").bg
local fg = require("utils").fg
local colors = require("catppuccin.palettes").get_palette "frappe"

bg("SnacksPicker", colors.mantle)
bg("SnacksPickerBorder", colors.mantle)
fg("SnacksPickerBorder", colors.mantle)

fg("SnacksPickerDir", colors.text)

require("snacks").setup({
  picker = {
    prompt = "󰘍 ",
    main = {
      current = true,
    },
    hidden = true,
    actions = {
      -- Open files with a relative path instead of absolute.
      -- files/grep/git/smart sources all attach an absolute item.cwd,
      -- which the default jump action joins with item.file before
      -- calling bufadd(), so buffers end up with an absolute name.
      -- Splits/vsplits/tabs/drop all indirect through "confirm" too
      -- (see actions.lua M.split/M.vsplit/...), so this one override
      -- covers all of them for every source.
      confirm = function(picker, item, action)
        for _, it in ipairs(picker:selected({ fallback = true })) do
          if it.cwd and it.file then
            it._path = nil
            it.cwd = nil
          end
        end
        return require("snacks.picker.actions").jump(picker, item, action)
      end,
      switch_to_buffers = function(picker, _)
        local pattern = picker.input.filter.pattern
        picker:close()
        Snacks.picker.buffers({ pattern = pattern })
      end,
      switch_to_files = function(picker, _)
        local pattern = picker.input.filter.pattern
        picker:close()
        Snacks.picker.files({ pattern = pattern })
      end,
      switch_to_smart = function(picker, _)
        local pattern = picker.input.filter.pattern
        picker:close()
        Snacks.picker.smart({ pattern = pattern })
      end,
      open_explorer = function(picker, item)
        picker:close()
        local dir = picker:dir()
        require('oil').open(dir)
        -- vim.schedule(function()
        --   require('oil').open(dir_path)
        -- end)
      end,
      paste_path = function(picker)
        local item = picker:current()
        if not item then return end

        local path = item.file or item.text
        if path then
          picker:close()
          vim.api.nvim_put({ path }, "c", true, true)
        end
      end,
      git_show_file = function(picker, item)
        picker:close()
        if item and item.commit then
          vim.cmd("Git show " .. item.commit .. ":%")
        end
      end,
    },
    sources = {
      files = {
        layout = {
          preview = false,
        },
        win = {
          input = {
            keys = {
              ["<c-;>"] = { "switch_to_buffers", mode = { "n", "i" } },
            },
          },
        }
      },
      smart = {
        -- prompt = "Files> ",
        layout = {
          preview = false,
        },
        win = {
          input = {
            keys = {
              ["<c-;>"] = { "switch_to_buffers", mode = { "n", "i" } },
            },
          },
        }
      },
      buffers = {
        finder = "buffers",
        format = "buffer",
        current = false,
        sort_lastused = true,
        layout = {
          preview = "main",
        },
        win = {
          input = {
            keys = {
              ["<c-x>"] = { "bufdelete", mode = { "n", "i" } },
              ["<c-;>"] = { "switch_to_files", mode = { "n", "i" } },
            },
          },
        },
      },
      lsp_implementations = {
        layout = {
          preview = "main",
        },
      },
      grep = {
        layout = {
          preview = "main",
        }
      },
      command_history = {
        layout = {
          preset = "ivy",
          preview = false,
        }
      },
      commands = {
        layout = {
          preview = false,
        }
      },
      git_log_file = {
        -- finder = "git_log",
        -- format = "git_log",
        -- preview = "git_show",
        -- current_file = true,
        -- follow = true,
        -- confirm = "git_show_file",
        -- sort = { fields = { "score:desc", "idx" } },
        win = {
          input = {
            keys = {
              ["<c-s>"] = { "bufdelete", mode = { "n", "i" } },
              ["<c-;>"] = { "switch_to_files", mode = { "n", "i" } },
            },
          },
        },
      },
    },
    ui_select = false,
    layout = {
      preview = true,
      preset = "ivy",
    },
    icons = {
      files = {
        enabled = false,
      }
    },
    layouts = {
      -- Still ivy, just because some other plugins using select
      select = {
        layout = {
          box = "vertical",
          backdrop = false,
          row = -2,
          width = 0,
          min_height = 1,
          max_height = 17,
          border = "top",
          title = "{title} {live} {flags}",
          title_pos = "left",
          { win = "input", height = 1, border = "none" },
          {
            box = "horizontal",
            { win = "list",    border = "none" },
            { win = "preview", title = "{preview}", width = 0.5, border = "left" },
          },
        },
      },
      ivy = {
        layout = {
          box = "vertical",
          backdrop = false,
          row = -2,
          width = 0,
          min_height = 1,
          max_height = 17,
          border = "top",
          title = "{title} {live} {flags}",
          title_pos = "left",
          { win = "input", height = 1, border = "none" },
          {
            box = "horizontal",
            { win = "list",    border = "none" },
            { win = "preview", title = "{preview}", width = 0.5, border = "left" },
          },
        },
      }
    },
    win = {
      -- input window
      input = {
        keys = {
          ["<Esc>"] = { "close", mode = { "n", "i" } },
          ["<c-g>"] = { "close", mode = { "n", "i" } },
          ["<c-l>"] = { "toggle_live", mode = { "i", "n" } },
          ["<c-e>"] = { "open_explorer", mode = { "n", "i" } },
          ["<a-p>"] = { "paste_path", mode = { "n", "i" } },
        },
      },
    },
    formatters = {
      file = {
        truncate = 80, -- truncate the file path to (roughly) this length
      },
    },
  },
  -- Terminal
  terminal = {
    win = {
      opts = {
        -- interactive = false,
        auto_close = false,
        auto_insert = false,
        start_insert = false,
      },
      bo = {
        filetype = "snacks_terminal",
      },
      wo = {},
      keys = {
        gq = "hide",
        -- gf = function(self)
        --   local f = vim.fn.findfile(vim.fn.expand("<cfile>"), "**")
        --   if f == "" then
        --     Snacks.notify.warn("No file under cursor")
        --   else
        --     self:hide()
        --     vim.schedule(function()
        --       vim.cmd("e " .. f)
        --     end)
        --   end
        -- end,
      },
    }
  }
})

local function read_zsh_history()
  local history_file = os.getenv("HOME") .. "/.zsh_history"
  local items = {}
  local idx = 1

  local file = io.open(history_file, "r")
  if not file then
    return items
  end

  for line in file:lines() do
    local cmd = line:match(";(.+)$")
    if cmd then
      table.insert(items, {
        idx = idx,
        score = idx,
        text = cmd,
        command = cmd,
      })
      idx = idx + 1
    end
  end

  file:close()
  return items
end

local function zsh_history_picker()
  local items = read_zsh_history()

  local format = function(item)
    local ret = {}
    ret[#ret + 1] = { "", "@string" }
    ret[#ret + 1] = { " " }
    ret[#ret + 1] = { item.text or "", "@file" }

    return ret
  end

  local confirm = function(picker, item)
    picker:close()
    if item then
      vim.schedule(function()
        vim.cmd("terminal")
        vim.cmd("startinsert")
        vim.api.nvim_put({ item.command }, "", false, true)
      end)
    end
  end

  return Snacks.picker.pick({
    items = items,
    format = format,
    confirm = confirm,
    preview = "preview",
  })
end

vim.keymap.set('n', '<Leader><CR>', zsh_history_picker, { desc = "Zsh History" })

-- Keymaps (same keys as nvimtico)
vim.keymap.set("n", "<leader><space>", function() Snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>,", function() Snacks.picker.buffers() end, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>sg", function() Snacks.picker.grep() end, { desc = "Grep" })
vim.keymap.set("n", "<leader>/", function() Snacks.picker.lines() end, { desc = "Buffer Lines" })
