local augroup = vim.api.nvim_create_augroup
local utils = require("utils")
local buf_map = utils.buf_map

-- Neovim 0.11 lsp autocomplete, etc
-- vim.api.nvim_create_autocmd("LspAttach", {
-- 	callback = function(args)
-- 		local client = vim.lsp.get_client_by_id(args.data.client_id)
-- 		if not client then
-- 			return
-- 		end
-- 		---@diagnostic disable-next-line: missing-parameter
-- 		if client:supports_method("textDocument/formatting") then
-- 			-- Format the damn thing on save
-- 			vim.api.nvim_create_autocmd("BufWritePre", {
-- 				buffer = args.buf,
-- 				callback = function()
-- 					vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
-- 				end,
-- 			})
-- 		end
-- 		if client:supports_method("textDocument/completion") then
-- 			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = false })
-- 			vim.cmd("highlight @comment gui=italic cterm=italic")
-- 		end
-- 	end,
-- })
--
-- -- not autocmd but find a place for this later
-- vim.diagnostic.config({
-- 	-- virtual_text = true,
-- 	-- float = true,
-- })

-- autocmds from gale
vim.api.nvim_create_autocmd("Filetype", {
    desc = "Prevent <Tab>/<S-Tab> from switching specific buffers.",
    pattern = {
        "codecompanion",
        "lazy",
        "qf",
        "dbout",
        "dbui",
        "help",
    },
    group = augroup("PreventBufferSwap", { clear = true }),
    callback = function(event)
        local lhs_list = { "<Tab>", "<S-Tab>" }
        buf_map(event.buf, "n", lhs_list, "<nop>")
    end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
    desc = "Prevent auto-comment on new line.",
    pattern = "*",
    group = augroup("NoNewLineComment", { clear = true }),
    command = [[
    setlocal formatoptions-=c formatoptions-=r formatoptions-=o
  ]],
})

vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight on yank.",
    group = augroup("HighlightOnYank", { clear = true }),
    callback = function()
        vim.highlight.on_yank({ higroup = "YankVisual", timeout = 200, on_visual = true })
    end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
    desc = "Remove trailing whitespaces on save.",
    group = augroup("TrimWhitespaceOnSave", { clear = true }),
    command = [[ %s/\s\+$//e ]],
})
-- end from gale

-- Ensure a global (Mason) prettier only for projects that DON'T ship their own
-- prettier config. Projects with a prettier config are assumed to provide their
-- own project-local prettier (which conform.nvim prefers), so installing a
-- global one would risk version drift / different formatting.
do
    -- keep in sync with the prettier filetypes in lua/plugins/lang/conform.lua
    local prettier_fts = {
        "css",
        "scss",
        "html",
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
    }

    local prettier_config_files = {
        ".prettierrc",
        ".prettierrc.json",
        ".prettierrc.json5",
        ".prettierrc.yml",
        ".prettierrc.yaml",
        ".prettierrc.toml",
        ".prettierrc.js",
        ".prettierrc.cjs",
        ".prettierrc.mjs",
        ".prettierrc.ts",
        "prettier.config.js",
        "prettier.config.cjs",
        "prettier.config.mjs",
        "prettier.config.ts",
    }

    -- cache the verdict per project root so we scan each project only once
    local checked_roots = {}

    local function project_has_prettier(dir)
        -- a dedicated prettier config file anywhere up the tree
        if #vim.fs.find(prettier_config_files, { path = dir, upward = true, type = "file" }) > 0 then
            return true
        end
        -- a "prettier" key in the nearest package.json
        local pkg = vim.fs.find("package.json", { path = dir, upward = true, type = "file" })[1]
        if pkg then
            local ok, data = pcall(function()
                return vim.json.decode(table.concat(vim.fn.readfile(pkg), "\n"))
            end)
            if ok and type(data) == "table" and data.prettier ~= nil then
                return true
            end
        end
        return false
    end

    local function ensure_global_prettier()
        local ok, registry = pcall(require, "mason-registry")
        if not ok then
            return
        end
        registry.refresh(function()
            local found, pkg = pcall(registry.get_package, "prettier")
            if found and not pkg:is_installed() then
                vim.schedule(function()
                    vim.notify("No project prettier config found; installing prettier via Mason", vim.log.levels.INFO)
                end)
                pkg:install()
            end
        end)
    end

    vim.api.nvim_create_autocmd("FileType", {
        desc = "Install a global prettier when the project has no prettier config.",
        pattern = prettier_fts,
        group = augroup("EnsureGlobalPrettier", { clear = true }),
        callback = function(args)
            local fname = vim.api.nvim_buf_get_name(args.buf)
            if fname == "" then
                return
            end
            local dir = vim.fs.dirname(fname)
            local root = vim.fs.root(args.buf, { "package.json", ".git" }) or dir
            if checked_roots[root] ~= nil then
                return
            end
            local has_config = project_has_prettier(dir)
            checked_roots[root] = has_config
            if not has_config then
                ensure_global_prettier()
            end
        end,
    })
end

-- NvimTree
-- vim.api.nvim_create_autocmd("BufWinEnter", {
--   desc = "Add numbers to NvimTree",
--   -- group = augroup("NvimTree", { clear = true }),
--   command = [[ setlocal rnu ]],
-- })

-- Dadbod
-- vim.api.nvim_create_autocmd("FileType", {
--   desc = "Automatically unfold query results",
--   pattern = { "dbout" },
--   callback = function()
--     vim.opt.foldenable = false
--   end,
-- })
