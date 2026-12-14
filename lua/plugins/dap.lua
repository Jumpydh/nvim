return {
    "mfussenegger/nvim-dap",
    {
        "igorlfs/nvim-dap-view",
        -- let the plugin lazy load itself
        dependencies = {
            "mfussenegger/nvim-dap",
        },
        lazy = false,
        ---@module 'dap-view'
        ---@type dapview.Config
        opts = {
            winbar = {
                show = true,
                sections = { "watches", "scopes", "exceptions", "breakpoints", "threads", "repl", "sessions", "console" },
            },
        }
    },
}
