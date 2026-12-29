local COPILOT_ENABLED = os.getenv "DISABLE_COPILOT" == nil and not vim.g.vscode
local default_oil_columns = {
  "permissions",
  "size",
  "mtime",
  {
    "icon",
    default_file = require("astroui").get_icon "DefaultFile",
    directory = require("astroui").get_icon "FolderClosed",
  },
}
local oil_detail_view = true
-- Inner multiplexer first: tmux or zellij may itself be running inside WezTerm
local MUX_BACKENDS = {
  { env = "TMUX", repo = "smart-splits-nvim/backend-tmux", module = "smart-splits-backend-tmux" },
  { env = "ZELLIJ", repo = "smart-splits-nvim/backend-zellij-lua", module = "smart-splits-backend-zellij-lua" },
  { env = "WEZTERM_PANE", repo = "smart-splits-nvim/backend-wezterm", module = "smart-splits-backend-wezterm" },
}
local mux_dependencies, mux_modules = {}, {}
for _, mux in ipairs(MUX_BACKENDS) do
  local active = os.getenv(mux.env) ~= nil
  table.insert(mux_dependencies, { mux.repo, cond = active })
  -- Naming a backend that is not loaded raises an error, so list only the active ones
  if active then table.insert(mux_modules, mux.module) end
end

---@type LazySpec
return {

  -- Move and resize across Neovim splits and multiplexer panes
  {
    "smart-splits-nvim/smart-splits.nvim",
    -- Multiplexers forward keys only after the backend has announced Neovim
    lazy = false,
    dependencies = mux_dependencies,
    opts = { mux = { backend = #mux_modules > 0 and mux_modules or nil } },
  },

  -- customize dashboard options
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = table.concat({
            [[┌──────────────────────────────────────────────┐]],
            [[│                                              │]],
            [[│                            .-"""-.           │]],
            [[│         _                _/-=-.   \          │]],
            [[│        (_)              (_|a a/   |_         │]],
            [[│  __   ___ _ __ ___       / "  \   ,_)        │]],
            [[│  \ \ / / | '_ ` _ \ _    \`=' /__/           │]],
            [[│   \ V /| | | | | | / \_  .;--'  `-.          │]],
            [[│    \_/ |_|_| |_| |_\___)//      ,  \         │]],
            [[│                      \ \/;       \  \        │]],
            [[│                 (a very important monkey)    │]],
            [[│                                              │]],
            [[└──────────────────────────────────────────────┘]],
          }, "\n"),
        },
      },
    },
  },
  -- Nvim 0.13 changed the shape of `vim.opt.diffopt:get()`, so gitsigns 2.1.0
  -- derives `internal = false` and runs `git diff`, which difftastic breaks
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      diff_opts = { internal = true, algorithm = "histogram", indent_heuristic = true, linematch = 60 },
    },
  },
  -- GitHub Copilot (if allowed)
  {
    "github/copilot.vim",
    cond = COPILOT_ENABLED,
    build = ":Copilot auth",
    config = function()
      vim.g.copilot_filetypes = { markdown = true }
      vim.g.copilot_no_tab_map = true
      -- Accept suggestions with Ctrl+a
      vim.keymap.set("i", "<C-a>", 'copilot#Accept("")', {
        expr = true,
        replace_keycodes = false,
      })
    end,
  },
  ---@type LazySpec
  {
    "folke/sidekick.nvim",
    cond = COPILOT_ENABLED,
    specs = {
      {
        "AstroNvim/astrocore",
        ---@param opts AstroCoreOpts
        opts = function(_, opts)
          local maps = assert(opts.mappings)
          local prefix = "<Leader>a"

          -- Normal mode mappings
          maps.n[prefix] = { desc = require("astroui").get_icon("Sidekick", 1, true) .. "Sidekick" }
          maps.n[prefix .. "a"] = {
            function() require("sidekick.cli").toggle() end,
            desc = "Sidekick Toggle CLI",
          }
          maps.n[prefix .. "s"] = {
            function() require("sidekick.cli").select() end,
            desc = "Select CLI",
          }
          maps.n[prefix .. "d"] = {
            function() require("sidekick.cli").close() end,
            desc = "Detach a CLI Session",
          }
          maps.n[prefix .. "t"] = {
            function() require("sidekick.cli").send { msg = "{this}" } end,
            desc = "Send This",
          }
          maps.n[prefix .. "f"] = {
            function() require("sidekick.cli").send { msg = "{file}" } end,
            desc = "Send File",
          }
          maps.n[prefix .. "p"] = {
            function() require("sidekick.cli").prompt() end,
            desc = "Select Prompt",
          }

          maps.n[prefix .. "n"] = { desc = require("astroui").get_icon("SidekickBrain", 1, true) .. "NES" }
          maps.n[prefix .. "nt"] = {
            function() require("sidekick.nes").toggle() end,
            desc = "Toggle NES",
          }
          maps.n[prefix .. "ne"] = {
            function() require("sidekick.nes").enable() end,
            desc = "Enable NES",
          }
          maps.n[prefix .. "nd"] = {
            function() require("sidekick.nes").disable() end,
            desc = "Disable NES",
          }
          maps.n[prefix .. "nu"] = {
            function() require("sidekick.nes").update() end,
            desc = "Update Suggestions",
          }

          maps.n["<Tab>"] = {
            function()
              if not require("sidekick").nes_jump_or_apply() then return "<Tab>" end
            end,
            expr = true,
            desc = "Goto/Apply Next Edit Suggestion",
          }
          maps.n["<C-.>"] = {
            function() require("sidekick.cli").toggle {} end,
            desc = "Sidekick Toggle",
          }

          -- Visual mode mappings
          maps.x[prefix] = { desc = require("astroui").get_icon("Sidekick", 1, true) .. "Sidekick" }
          maps.x[prefix .. "t"] = {
            function() require("sidekick.cli").send { msg = "{this}" } end,
            desc = "Send This",
          }
          maps.x[prefix .. "v"] = {
            function() require("sidekick.cli").send { msg = "{selection}" } end,
            desc = "Send Visual Selection",
          }
          maps.x[prefix .. "p"] = {
            function() require("sidekick.cli").prompt {} end,
            desc = "Select Prompt",
          }
          maps.x["<C-.>"] = {
            function() require("sidekick.cli").toggle {} end,
            desc = "Sidekick Toggle",
          }

          -- Insert mode mappings
          maps.i["<C-.>"] = {
            function() require("sidekick.cli").toggle {} end,
            desc = "Sidekick Toggle",
          }

          -- Terminal mode mappings
          maps.t["<C-.>"] = {
            function() require("sidekick.cli").toggle {} end,
            desc = "Sidekick Toggle",
          }
        end,
      },
      { "AstroNvim/astroui", opts = { icons = { Sidekick = "", SidekickBrain = "󰧑" } } },
    },
    opts = {
      nes = {
        enabled = true, -- If the user doesn't have the copilot LSP running internally this gets set as false
      },
      cli = {
        mux = {
          enabled = true,
        },
      },
    },
  },
  -- Neotree does not hijack the directory open
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      filesystem = { hijack_netrw_behavior = "disabled" },
    },
  },
  -- Oil
  {
    "stevearc/oil.nvim",
    -- cmd = "Oil",
    lazy = false, -- May need to happen as a default file explorer
    dependencies = {
      {
        "AstroNvim/astrocore",
        opts = {
          mappings = {
            n = {
              ["<Leader>-"] = { function() require("oil").open() end, desc = "Open folder in Oil" },
            },
          },
          autocmds = {
            oil_settings = {
              {
                event = "FileType",
                desc = "Disable view saving for oil buffers",
                pattern = "oil",
                callback = function(args) vim.b[args.buf].view_activated = false end,
              },
              {
                event = "User",
                pattern = "OilActionsPost",
                desc = "Close buffers when files are deleted in Oil",
                callback = function(args)
                  if args.data.err then return end
                  for _, action in ipairs(args.data.actions) do
                    if action.type == "delete" then
                      local _, path = require("oil.util").parse_url(action.url)
                      local bufnr = vim.fn.bufnr(path)
                      if bufnr ~= -1 then require("astrocore.buffer").wipe(bufnr, true) end
                    end
                  end
                end,
              },
            },
          },
        },
      },
    },
    opts = {
      default_file_explorer = true,
      view_options = {
        show_hidden = true,
      },
      win_options = {
        signcolumn = "yes:2",
      },
      constrain_cursor = "name",
      keymaps = {
        ["gd"] = {
          desc = "Toggle file detail view",
          callback = function()
            oil_detail_view = not oil_detail_view
            if oil_detail_view then
              require("oil").set_columns(default_oil_columns)
            else
              require("oil").set_columns(default_oil_columns[4]) -- only icon
            end
          end,
        },
      },
      olumns = default_oil_columns,
    },
  },
  {
    "refractalize/oil-git-status.nvim",
    ft = "oil",
    opts = {
      show_ignored = true, -- show files that match gitignore with !!
      symbols = { -- customize the symbols that appear in the git status columns
        index = {
          ["!"] = "",
          ["?"] = "",
          ["A"] = "",
          ["C"] = "",
          ["D"] = "",
          ["M"] = "",
          ["R"] = "",
          ["T"] = "",
          ["U"] = "",
        },
        working_tree = {
          ["!"] = "",
          ["?"] = "",
          ["A"] = "",
          ["C"] = "",
          ["D"] = "",
          ["M"] = "",
          ["R"] = "",
          ["T"] = "",
          ["U"] = "",
        },
      },
    },
  },
  -- Lorem ipsum generator
  {
    "derektata/lorem.nvim",
    config = function()
      require("lorem").opts {
        debounce_ms = 300, -- default debounce time in milliseconds
      }
    end,
  },
  -- Automate activation of Python workspace venvs
  {
    "linux-cultist/venv-selector.nvim",
    ft = "python",
    opts = {
      options = {
        notify_user_on_venv_activation = true,
      },
    },
  },
  -- Follow symlinks automatically
  {
    "aymericbeaumet/vim-symlink",
    lazy = false,
  },
  -- Wezterm integration for Zen mode
  {
    "folke/snacks.nvim",
    opts = {
      zen = {
        wo = {
          number = false,
          relativenumber = false,
          signcolumn = "no",
          foldcolumn = "0",
          winbar = "",
          list = false,
          showbreak = "NONE",
        },
        win = {
          height = 0,
          width = 0.9,
          backdrop = {
            transparent = true,
            win = { wo = { winhighlight = "" } },
          },
        },
        toggles = { dim = false, diagnostics = false, inlay_hints = false },
        on_open = function(win)
          -- disable snacks indent
          vim.b[win.buf].snacks_indent_old = vim.b[win.buf].snacks_indent
          vim.b[win.buf].snacks_indent = false
          if vim.fn.exists "$WEZTERM_PANE" then
            local stdout = vim.loop.new_tty(1, false)
            if not stdout then return end
            stdout:write(
              ("\x1bPtmux;\x1b\x1b]1337;SetUserVar=%s=%s\b\x1b\\"):format(
                "ZEN_MODE",
                vim.fn.system({ "base64" }, tostring "+2")
              )
            )
          end
          vim.cmd "redraw"
        end,
        on_close = function(win)
          vim.b[win.buf].snacks_indent = vim.b[win.buf].snacks_indent_old
          if vim.fn.exists "$WEZTERM_PANE" then
            local stdout = vim.loop.new_tty(1, false)
            if not stdout then return end
            stdout:write(
              ("\x1bPtmux;\x1b\x1b]1337;SetUserVar=%s=%s\b\x1b\\"):format("ZEN_MODE", vim.fn.system({ "base64" }, "-1"))
            )
          end
          vim.cmd "redraw"
        end,
      },
    },
  },
  {
    "hat0uma/csvview.nvim",
    ---@module "csvview"
    ---@type CsvView.Options
    opts = {
      parser = { comments = { "#", "//" } },
      keymaps = {
        -- Text objects for selecting fields
        textobject_field_inner = { "if", mode = { "o", "x" } },
        textobject_field_outer = { "af", mode = { "o", "x" } },
        -- Excel-like navigation:
        -- Use <Tab> and <S-Tab> to move horizontally between fields.
        -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
        -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
        jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
        jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
        jump_next_row = { "<Enter>", mode = { "n", "v" } },
        jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
      },
    },
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
  },
  {
    "monaqa/dial.nvim",
    lazy = true,
    dependencies = {
      {
        "AstroNvim/astrocore",
        opts = {
          mappings = {
            v = {
              ["<C-a>"] = {
                function() return require("dial.map").manipulate("increment", "visual") end,
                desc = "Increment",
              },
              ["<C-x>"] = {
                function() return require("dial.map").manipulate("decrement", "visual") end,
                desc = "Decrement",
              },
            },
            x = {
              ["g<C-a>"] = {
                function() return require("dial.map").manipulate("increment", "gvisual") end,
                desc = "Increment",
              },
              ["g<C-x>"] = {
                function() return require("dial.map").manipulate("decrement", "gvisual") end,
                desc = "Decrement",
              },
            },
            n = {
              ["<C-a>"] = {
                function() return require("dial.map").manipulate("increment", "normal") end,
                desc = "Increment",
              },
              ["<C-x>"] = {
                function() return require("dial.map").manipulate("decrement", "normal") end,
                desc = "Decrement",
              },
              ["g<C-a>"] = {
                function() return require("dial.map").manipulate("increment", "gnormal") end,
                desc = "Increment",
              },
              ["g<C-x>"] = {
                function() return require("dial.map").manipulate("decrement", "gnormal") end,
                desc = "Decrement",
              },
            },
          },
        },
      },
    },
    config = function()
      local augend = require "dial.augend"
      require("dial.config").augends:register_group {
        default = {
          augend.integer.alias.decimal,
          augend.integer.alias.hex,
          augend.date.alias["%Y/%m/%d"],
          augend.constant.alias.bool,
          augend.semver.alias.semver,
          augend.date.new {
            pattern = "%B", -- titlecased month names
            default_kind = "day",
          },
          augend.constant.new {
            elements = {
              "january",
              "february",
              "march",
              "april",
              "may",
              "june",
              "july",
              "august",
              "september",
              "october",
              "november",
              "december",
            },
            word = true,
            cyclic = true,
          },
          augend.constant.new {
            elements = {
              "Monday",
              "Tuesday",
              "Wednesday",
              "Thursday",
              "Friday",
              "Saturday",
              "Sunday",
            },
            word = true,
            cyclic = true,
          },
          augend.constant.new {
            elements = {
              "monday",
              "tuesday",
              "wednesday",
              "thursday",
              "friday",
              "saturday",
              "sunday",
            },
            word = true,
            cyclic = true,
          },
        },
      }
    end,
  },
  {
    "stevearc/vim-arduino",
    cond = function() return vim.fn.findfile("sketch.yaml", vim.fn.getcwd() .. ";") ~= "" end,
    cmd = {
      "ArduinoAttach",
      "ArduinoVerify",
      "ArduinoUpload",
      "ArduinoUploadAndSerial",
      "ArduinoSerial",
      "ArduinoChooseBoard",
      "ArduinoChooseProgrammer",
    },
    init = function()
      local wk = require "which-key"
      wk.add {
        { "<leader>A", group = " Arduino" },
        { "<leader>Aa", [[<cmd>ArduinoAttach<CR>]], desc = "Attach to Arduino serial" },
        { "<leader>Av", [[<cmd>ArduinoVerify<CR>]], desc = "Verify Arduino sketch" },
        { "<leader>Au", [[<cmd>ArduinoUpload<CR>]], desc = "Upload Arduino sketch" },
        { "<leader>Aus", [[<cmd>ArduinoUploadAndSerial<CR>]], desc = "Upload Arduino sketch and open serial monitor" },
        { "<leader>As", [[<cmd>ArduinoSerial<CR>]], desc = "Open Arduino serial monitor" },
        { "<leader>Ab", [[<cmd>ArduinoChooseBoard<CR>]], desc = "Choose Arduino board" },
        { "<leader>Ap", [[<cmd>ArduinoChooseProgrammer<CR>]], desc = "Choose Arduino programmer" },
      }
    end,
  },
}
