return {
    'tpope/vim-fugitive',
    'lewis6991/gitsigns.nvim',
    {
        "rbong/vim-flog",
        lazy = true,
        cmd = { "Flog", "Flogsplit", "Floggit" },
        dependencies = {
            "tpope/vim-fugitive",
        },
    },
}
