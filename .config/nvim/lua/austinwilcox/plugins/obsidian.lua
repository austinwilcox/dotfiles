return {
  "epwalsh/obsidian.nvim",
  version = "*",
  ft = "markdown",
  lazy = true,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "hrsh7th/nvim-cmp",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    -- Vaults differ per machine; obsidian.nvim errors on a missing path, so
    -- only register the ones that exist here.
    local workspaces = vim.tbl_filter(function(ws)
      return vim.fn.isdirectory(vim.fn.expand(ws.path)) == 1
    end, {
      {
        name = "personal",
        path = "~/Zettelkasten-V2",
        overrides = {
          templates = { folder = "Templates" },
          daily_notes = { folder = "10-journals" },
        },
      },
      -- {
      --   name = "arbinger",
      --   path = "~/ArbingerObsidianVault",
      --   overrides = {
      --     templates = { folder = "Templates" },
      --     daily_notes = { folder = "Daily" },
      --   },
      -- },
      -- {
      --   name = "blog",
      --   path = "~/theaustinwilcox",
      --   overrides = {
      --     templates = { folder = "templates" },
      --     daily_notes = { folder = vim.NIL },
      --   },
      -- },
      -- {
      --   name = "blog-src",
      --   path = "~/Software/theAustinWilcox",
      --   overrides = {
      --     templates = { folder = "templates" },
      --     daily_notes = { folder = vim.NIL },
      --   },
      -- },
    })

    require("obsidian").setup({
      workspaces = workspaces,
      note_id_func = function(title)
        local suffix = ""
        if title ~= nil then
          suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
        else
          for _ = 1, 4 do
            suffix = suffix .. string.char(math.random(65, 90))
          end
        end
        return tostring(os.time()) .. "-" .. suffix
      end,
      daily_notes = {
        folder = "10-journals",
      },
      completion = {
        nvim_cmp = true,
        min_chars = 2,
      },
      mappings = {
        ["gf"] = {
          action = function()
            return require("obsidian").util.gf_passthrough()
          end,
          opts = { noremap = false, expr = true, buffer = true },
        },
        ["<leader>ch"] = {
          action = function()
            return require("obsidian").util.toggle_checkbox()
          end,
          opts = { buffer = true },
        },
        ["<cr>"] = {
          action = function()
            return require("obsidian").util.smart_action()
          end,
          opts = { buffer = true, expr = true },
        },
      },
      new_notes_location = "current_dir",
      templates = {
        folder = "Templates",
      },
      finder = "telescope.nvim",
      open_notes_in = "current",
      disable_frontmatter = true,
      ui = { enable = false },
    })
  end,
}
