if vim.g.vscode then
    require("vscode")
    return
end

-- ordinary Neovim
require("config.options")
require("config.lazy")

vim.cmd.colorscheme "catppuccin"

vim.api.nvim_set_hl(0, '@lsp.type.method.angular', { fg = '#E06C75' })

vim.lsp.enable {
    'lua_ls',
    'tsc',
    'angularls',
    'tailwindcss',
    'html',
    'nixd',
    'nil_ls',
    'jsonls',
}

require("config.keymaps")
require("config.autocmds")
