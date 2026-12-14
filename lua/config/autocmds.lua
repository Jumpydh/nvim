-- Autocommands for ordinary Neovim (not VSCode).

require 'nvim-treesitter'.install { 'lua', 'html', 'angular', 'typescript', 'javascript', 'json', 'java' }
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'lua', 'html', 'angular', 'typescript', 'javascript', 'htmlangular', 'json', 'java' },
    callback = function()
        -- syntax highlighting, provided by Neovim
        vim.treesitter.start()
        -- indentation, provided by nvim-treesitter
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "floggraph",
    callback = function()
        vim.keymap.set("n", "<CR>", function()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
                local buf = vim.api.nvim_win_get_buf(win)
                if vim.bo[buf].filetype == 'git' then
                    vim.api.nvim_win_close(win, false)
                    return
                end
                if vim.bo[buf].filetype == 'fugitive' then
                    vim.api.nvim_win_close(win, false)
                end
            end
            vim.cmd("execute 'Flogsplitcommit' |q|wincmd t| setlocal foldmethod=syntax")
        end, { buffer = true, silent = true, desc = "Flog Refresh" })
    end,
})
