return {
    "williamboman/mason.nvim",
    opts = {
        ui = {
            border = "rounded",
        },
        -- NOTE: these are mason.nvim *package* names (not nvim-lspconfig server
        -- names). mason-lspconfig is not installed, so no name translation
        -- happens. `qmlls` (Qt) and `dartls` (Dart SDK) are provided by the
        -- system, not Mason, so they are intentionally omitted here.
        ensure_installed = {
            "lua-language-server",
            "html-lsp",
            "css-lsp",
            "markdown-oxide",
            "some-sass-language-server",
            "eslint-lsp",
            "json-lsp",
            "sqlls",
            "typescript-language-server",
            "bash-language-server",
            "astro-language-server",
            -- formatters / linters used by conform.nvim
            "stylua",
            "jsonlint",
            -- prettier is installed on-demand (see lua/autocmds.lua): only when
            -- the current project doesn't ship its own prettier config, so a
            -- project-local prettier version is never shadowed by a global one.
        },
    },
}

