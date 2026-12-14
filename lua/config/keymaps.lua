-- General keymaps for ordinary Neovim (not VSCode).

vim.keymap.set("n", "<A-j>", '<cmd>cnext<CR>', { silent = true })
vim.keymap.set("n", "<A-k>", '<cmd>cprev<CR>', { silent = true })

-- LSP keymaps
vim.keymap.set("n", "<leader>f", '<cmd>lua vim.lsp.buf.format()<CR>', { silent = true })
vim.keymap.set("n", "gd", '<cmd>lua vim.lsp.buf.definition()<CR>', { silent = true })
vim.keymap.set("n", "gi", '<cmd>lua vim.lsp.buf.implementation()<CR>', { silent = true })
vim.keymap.set("n", "gs", '<cmd>lua vim.lsp.buf.type_definition()<CR>', { silent = true })
vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, { silent = true })

-- Convenience
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("x", "<leader>p", [["_dP]])

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Prepopulate :q|edit with the real path of the file under the cursor in a
-- git diff/patch buffer (fugitive), so you can quickly jump to it.
vim.keymap.set("n", "<leader>k", function()
    local line = vim.api.nvim_get_current_line()

    -- Try to extract a path from common git diff formats
    local rel =
        line:match("^diff %-%-git a/(.-) b/") or
        line:match("^%+%+%+ b/(.+)") or
        line:match("^%-%-%- a/(.+)") or
        line:match("^rename to (.+)") or
        line:match("^rename from (.+)") or
        line:match("^%s*[%+%- ]+[%a%d_./%-]+%s*$") -- very loose fallback (optional)

    if not rel or rel == "" then
        vim.notify("No file path found on this line", vim.log.levels.WARN)
        return
    end

    -- Drop /dev/null, which appears for adds/deletes
    if rel == "/dev/null" then
        vim.notify("This hunk refers to /dev/null (no file to edit)", vim.log.levels.WARN)
        return
    end

    -- Determine git root for the *repo of this buffer*
    local root = vim.fn.FugitiveWorkTree()
    if not root or root == "" then
        -- fallback: try git directly from current cwd
        root = vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })[1]
    end
    if not root or root == "" then
        vim.notify("Could not determine git root", vim.log.levels.WARN)
        return
    end

    -- Ensure rel is really repo-relative (strip any leading ./ just in case)
    rel = rel:gsub("^%./", "")

    -- Use :lcd <root> so :edit <rel> resolves against git root even if your cwd isn't.
    vim.cmd(
        "lcd " .. vim.fn.fnameescape(root)
        .. " | q | edit " .. vim.fn.fnameescape(rel)
    )
end, { desc = "Prepopulate :q|edit with real path (fugitive)" })

-- Fugitive / Flog toggles
vim.keymap.set("n", "<leader>gb", "<cmd>Gitsigns blame<CR>", { silent = true })

vim.keymap.set('n', '<A-1>', function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == 'fugitive' then
            vim.api.nvim_win_close(win, false)
            return
        end
        if vim.bo[buf].filetype == 'git' then
            vim.api.nvim_win_close(win, false)
        end
        if vim.bo[buf].filetype == 'floggraph' then
            vim.api.nvim_win_close(win, false)
        end
    end
    vim.cmd('Git')
end, { desc = 'Toggle Fugitive' })

vim.keymap.set('n', '<A-2>', function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == 'floggraph' then
            vim.api.nvim_win_close(win, false)
            return
        end
        if vim.bo[buf].filetype == 'fugitive' then
            vim.api.nvim_win_close(win, false)
        end
        if vim.bo[buf].filetype == 'git' then
            vim.api.nvim_win_close(win, false)
        end
    end
    vim.cmd("Flogsplit")
end, { desc = 'Toggle Fugitive' })

-- DAP keymaps
vim.keymap.set('n', '<F5>', function() require('dap').continue() end)
vim.keymap.set('n', '<F10>', function() require('dap').step_over() end)
vim.keymap.set('n', '<F11>', function() require('dap').step_into() end)
vim.keymap.set('n', '<F12>', function() require('dap').step_out() end)
vim.keymap.set('n', '<Leader>b', function() require('dap').toggle_breakpoint() end)

local function choose_session()
    local dap = require('dap')
    local sessions = dap.sessions()
    local session_list = {}

    -- Gather all active sessions into a list
    for _, session in pairs(sessions) do
        table.insert(session_list, session)
    end

    if #session_list == 0 then
        print("No active debug sessions.")
        return
    end

    -- Prompt user to select a session
    vim.ui.select(session_list, {
        prompt = 'Select debug session:',
        format_item = function(session)
            return session.config.name or "Unnamed Session"
        end,
    }, function(selected_session)
        if selected_session then
            require('dap').set_session(selected_session)
            print("Switched to session: " .. (selected_session.config.name or "Unnamed"))
        end
    end)
end
vim.keymap.set('n', '<leader>ds', choose_session, { desc = "DAP: Choose Session" })

local function terminate_with_sigint()
    local dap = require('dap')
    local session = dap.session()

    -- If there's an active session with a known process ID (PID)
    if session and session.initialized then
        -- 'pid' location varies by adapter, but often found in session.config
        local pid = session.processId
        if pid then
            -- Send SIGINT via shell command
            vim.fn.system('kill -SIGINT ' .. pid)
        end
    end

    -- Fallback to standard termination to clean up the adapter
    dap.terminate()
end
vim.keymap.set('n', '<leader>dq', terminate_with_sigint)

-- nvim-dap-view
vim.keymap.set("n", "<A-8>", function() require('dap-view').toggle() end)

-- Telescope: git commits with a files-changed previewer, opening `:Git show` on select.
local builtin = require("telescope.builtin")
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local previewers = require("telescope.previewers")
local utils = require("telescope.utils")

local function get_sha(entry)
    local sha = entry and (entry.value or entry.commit or entry.sha)
    if type(sha) == "string" and sha ~= "" then
        return sha
    end
    local display = entry and (entry.ordinal or entry.display)
    if type(display) == "string" then
        return display:match("^([0-9a-fA-F]+)")
    end
end

-- Previewer: list filenames changed in the selected commit
local git_commit_files_previewer = previewers.new_buffer_previewer({
    title = "Commit files",
    define_preview = function(self, entry, _status)
        local sha = get_sha(entry)
        if not sha then return end

        -- File list for commit (include initial commit via --root)
        local lines = utils.get_os_command_output({
            "git", "--no-pager", "diff-tree",
            "--root", "--no-commit-id", "--name-only", "-r", sha,
        })

        if not lines or #lines == 0 then
            lines = { "(no files)" }
        end

        vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)

        -- Make it look like a simple list
        vim.bo[self.state.bufnr].buftype = "nofile"
        vim.bo[self.state.bufnr].swapfile = false
        vim.bo[self.state.bufnr].bufhidden = "wipe"
        vim.bo[self.state.bufnr].filetype = "TelescopeCommitFiles" -- cosmetic

        -- window-local options (optional)
        vim.wo[self.state.winid].wrap = false
        vim.wo[self.state.winid].number = false
        vim.wo[self.state.winid].relativenumber = false
        vim.wo[self.state.winid].foldenable = false
    end,
})

vim.keymap.set("n", "<leader>gc", function()
    builtin.git_commits({
        previewer = git_commit_files_previewer,

        attach_mappings = function(prompt_bufnr, _map)
            actions.select_default:replace(function()
                local entry = action_state.get_selected_entry()
                local sha = get_sha(entry)
                if not sha then
                    vim.notify("Could not determine commit SHA", vim.log.levels.WARN)
                    return
                end

                actions.close(prompt_bufnr)
                vim.cmd("Git show " .. vim.fn.fnameescape(sha) .. "| setlocal foldmethod=syntax")
            end)

            return true
        end,
    })
end, { desc = "Telescope: commits (preview filenames), open :Git show on select" })
