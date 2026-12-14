-- Config used only when running inside VSCode via the vscode-neovim extension.
local M = {}

local keymap = vim.api.nvim_set_keymap

local opts = { silent = true }

if pcall(require, 'vscode.notify') then
    vim.notify = require('vscode').notify
end

-- NOTE: this is very IMPORTANT! Setting cmdheight = 0 (what I use in normal
-- nvim sessions) causes command outputs to popup the VSCode bottom panel,
-- creating annoying experience. Set cmdheight = 1 to prevent this behavior and
-- maintain a smoother workflow.
vim.o.cmdheight = 1

M.my_vscode = vim.api.nvim_create_augroup('MyVSCode', {})

vim.filetype.add {
    pattern = {
        ['.*%.ipynb.*'] = 'python',
        -- uses lua pattern matching
        -- rather than naive matching
    },
}

local function notify(cmd)
    return string.format("<cmd>lua require'vscode'.action('%s')<CR>", cmd)
end

vim.wo.relativenumber = true

-- search/find related keymaps
keymap('n', '<Leader>ps', notify 'workbench.action.findInFiles', opts)  -- use ripgrep to search files
keymap('n', '<Leader>pc', notify 'workbench.action.showCommands', opts) -- find commands
keymap('n', '<Leader>pf', notify 'workbench.action.quickOpen', opts)    -- find files

-- switch focus keymaps
keymap('n', '<Leader>pv', notify 'workbench.files.action.showActiveFileInExplorer', opts) -- switch to sidebar

keymap('n', '<C-h>', [[gT]], opts)
keymap('n', '<C-l>', [[gt]], opts)

keymap('n', '<Leader>f', notify 'editor.action.formatDocument', opts)

return M
