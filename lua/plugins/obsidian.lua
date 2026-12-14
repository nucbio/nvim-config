-- Vault location comes from $OBSIDIAN_VAULT_DIR (set per machine, outside this repo).
-- Without it, an "auto" workspace is used: the nearest parent dir containing
-- `.obsidian` (any vault), else the current file's directory (plain markdown).
local workspaces = {}

local vault = os.getenv 'OBSIDIAN_VAULT_DIR'
if vault and vault ~= '' and vim.uv.fs_stat(vault) then
  table.insert(workspaces, {
    name = 'vault',
    path = vault,
    overrides = {
      notes_subdir = 'notes',
      new_notes_location = 'notes_subdir',
    },
  })
end

table.insert(workspaces, {
  name = 'auto',
  path = function()
    local buf = vim.api.nvim_buf_get_name(0)
    return vim.fs.root(0, '.obsidian') or (buf ~= '' and vim.fs.dirname(buf)) or vim.uv.cwd()
  end,
  overrides = {
    notes_subdir = vim.NIL,
    new_notes_location = 'current_dir',
    templates = { folder = vim.NIL },
  },
})

return {
  "epwalsh/obsidian.nvim",
  version = "*",  -- recommended, use latest release instead of latest commit
  lazy = true,
  ft = "markdown",
  -- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
  -- event = {
  --   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
  --   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
  --   -- refer to `:h file-pattern` for more examples
  --   "BufReadPre path/to/my-vault/*.md",
  --   "BufNewFile path/to/my-vault/*.md",
  -- },
  dependencies = {
    -- Required.
    "nvim-lua/plenary.nvim",
    -- see below for full list of optional dependencies 👇
  },
  opts = {
    workspaces = workspaces,
    
    disable_frontmatter = true,
    
    -- Templates configuration
    templates = {
      folder = "templates",
      date_format = "%Y-%m-%d",
      time_format = "%H:%M",
    },
    
    -- Frontmatter configuration (prevent default yaml config)
    -- note_frontmatter_func = function(note)
    --   return note.frontmatter or {}
    -- end,

    ui = {
      enable = true,
    },
    
    follow_url_func = function(url)
      vim.fn.jobstart({"xdg-open", url})
    end,
    
    completion = {
      -- Set to false to disable completion.
      nvim_cmp = true,
      -- Trigger completion at 2 chars.
      min_chars = 2,
    },
    
    mappings = {
      -- Overrides the 'gf' mapping to work on markdown/wiki links within your vault.
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true },
      },
      -- Toggle check-boxes.
      ["<leader>ch"] = {
        action = function()
          return require("obsidian").util.toggle_checkbox()
        end,
        opts = { buffer = true },
      },
      -- Smart action depending on context, either follow link or toggle checkbox.
      ["<cr>"] = {
        action = function()
          return require("obsidian").util.smart_action()
        end,
        opts = { buffer = true, expr = true },
      },    
    },
  },
}

