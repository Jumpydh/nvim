return {

    -- Treesitter
    {
        'nvim-treesitter/nvim-treesitter',
        lazy = false,
        branch = "main",
        build = ':TSUpdate',
    },
    {
        'nvim-treesitter/nvim-treesitter-context',
        opts = function()
            return { mode = "cursor", max_lines = 3 }
        end,
    },
}
