return {
    "github/copilot.vim",
    {
        "nickjvandyke/opencode.nvim",
        -- version = "*", -- Latest stable release
        dependencies = {
            { "akinsho/toggleterm.nvim", version = "*", opts = { size = function() return math.floor(vim.o.columns * 0.4) end } },
            {
                -- `snacks.nvim` integration is recommended, but optional
                ---@module "snacks" <- Loads `snacks.nvim` types for configuration intellisense
                "folke/snacks.nvim",
                optional = true,
                opts = {
                    input = {}, -- Enhances `ask()`
                    picker = { -- Enhances `select()`
                        actions = {
                            opencode_send = function(...) return require("opencode").snacks_picker_send(...) end,
                        },
                        win = {
                            input = {
                                keys = {
                                    ["<a-a>"] = { "opencode_send", mode = { "n", "i" } },
                                },
                            },
                        },
                    },
                },
            },
        },
        config = function()
            local oc_buf = nil
            local prev_win = nil
            local function toggle_opencode()
                if oc_buf and vim.api.nvim_buf_is_valid(oc_buf) then
                    local wins = vim.fn.win_findbuf(oc_buf)
                    if #wins > 0 then
                        if vim.api.nvim_get_current_win() == wins[1] then
                            if prev_win and vim.api.nvim_win_is_valid(prev_win) and prev_win ~= wins[1] then
                                vim.cmd("stopinsert")
                                vim.api.nvim_set_current_win(prev_win)
                            end
                        else
                            prev_win = vim.api.nvim_get_current_win()
                            vim.api.nvim_set_current_win(wins[1])
                            vim.cmd("startinsert")
                        end
                        return
                    end
                    prev_win = vim.api.nvim_get_current_win()
                    vim.cmd("topleft vsplit")
                    vim.api.nvim_win_set_buf(0, oc_buf)
                else
                    prev_win = vim.api.nvim_get_current_win()
                    vim.cmd("topleft vsplit")
                    vim.cmd("terminal opencode")
                    oc_buf = vim.api.nvim_get_current_buf()
                    vim.bo[oc_buf].bufhidden = "hide"
                    vim.api.nvim_create_autocmd("TermClose", {
                        buffer = oc_buf,
                        callback = function()
                            local b = oc_buf
                            oc_buf = nil
                            vim.schedule(function()
                                if vim.api.nvim_buf_is_valid(b) then vim.api.nvim_buf_delete(b, { force = true }) end
                            end)
                        end,
                    })
                end
                vim.cmd("vertical resize " .. math.floor(vim.o.columns * 0.4))
                vim.cmd("startinsert")
            end

            ---@type opencode.Opts
            vim.g.opencode_opts = {}

            vim.o.autoread = true -- Required for `opts.events.reload`

            -- Recommended/example keymaps
            vim.keymap.set({ "n", "x" }, "<C-a>", function() require("opencode").ask("@this: ", { submit = true }) end, { desc = "Ask opencode…" })
            vim.keymap.set({ "n", "x" }, "<C-x>", function() require("opencode").select() end,                          { desc = "Execute opencode action…" })
            vim.keymap.set({ "n", "t" }, "<C-.>", toggle_opencode,                                                       { desc = "Toggle opencode terminal" })

            vim.keymap.set({ "n", "t" }, "<M-.>", toggle_opencode, { desc = "Toggle opencode terminal" })

            vim.keymap.set({ "n", "x" }, "go",  function() return require("opencode").operator("@this ") end,        { desc = "Add range to opencode", expr = true })
            vim.keymap.set("n",          "goo", function() return require("opencode").operator("@this ") .. "_" end, { desc = "Add line to opencode", expr = true })

            vim.keymap.set("n", "<S-C-u>", function() require("opencode").command("session.half.page.up") end,   { desc = "Scroll opencode up" })
            vim.keymap.set("n", "<S-C-d>", function() require("opencode").command("session.half.page.down") end, { desc = "Scroll opencode down" })

            -- You may want these if you use the opinionated `<C-a>` and `<C-x>` keymaps above — otherwise consider `<leader>o…` (and remove terminal mode from the `toggle` keymap)
            vim.keymap.set("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
            vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement under cursor", noremap = true })
        end,
    },
}
