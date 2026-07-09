-- This file needs to have same structure as nvconfig.luagitsign
-- https://github-.com/NvChad/ui/blob/v2.5/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

M.nvdash = {
  load_on_startup = false,
}

M.base46 = {
  theme = "tokyonight",
  transparency = true,
  telescope = { style = "bordered" },
}

M.cmp = {
  completion = {
    autocomplete = false,
  },
}

M.ui = {
    -- cmp = {
    --     lspkind_text = true,
    --     style = "default", -- default/flat_light/flat_dark/atom/atom_colored
    --     format_colors = {
    --         tailwind = false,
    --     },
    -- },
    tabufline = {
        enabled = false,
    },

    statusline = {
        -- NvChad's default `lsp` module shows the first attached client (lowest
        -- id), which is usually eslint. Prefer a real language server (ts_ls)
        -- as the primary label, and treat linters like eslint as secondary.
        modules = {
            lsp = function()
                if not rawget(vim, "lsp") then
                    return ""
                end

                local stl = require("nvchad.stl.utils")
                local clients = vim.lsp.get_clients({ bufnr = stl.stbufnr() })
                if #clients == 0 then
                    return ""
                end

                -- clients that should never be shown as primary when another
                -- language server is also attached
                local secondary = { eslint = true }

                local primary
                for _, client in ipairs(clients) do
                    if client.name == "ts_ls" then
                        primary = client.name
                        break
                    end
                end

                if not primary then
                    for _, client in ipairs(clients) do
                        if not secondary[client.name] then
                            primary = client.name
                            break
                        end
                    end
                end

                primary = primary or clients[1].name

                local label = vim.o.columns > 100 and ("   LSP ~ " .. primary .. " ") or "   LSP "
                return "%#St_Lsp#" .. label
            end,
        },
    },
}

M.term = {
  winopts = { scl = "auto" },
  float = {
    width = 0.8,
    height = 0.5,
    row = 0.25,
    col = 0.1,
    border = "rounded",
    relative = "editor",
  },
  sizes = {
    vsp = 0.45,
    sp = 0.35,
  },
}

return M
