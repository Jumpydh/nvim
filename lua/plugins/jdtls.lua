return {
    "mfussenegger/nvim-jdtls",
    dependencies = { "folke/which-key.nvim" },
    ft = "java",
    opts = function()
        local cmd = { vim.fn.exepath("jdtls") }
        local root_markers = { ".git", "pom.xml" }
        return {
            root_dir = function(path)
                return vim.fs.root(path, root_markers)
            end,

            -- How to find the project name for a given root dir.
            project_name = function(root_dir)
                return root_dir and vim.fs.basename(root_dir)
            end,

            -- Where are the config and workspace dirs for a project?
            jdtls_config_dir = function(project_name)
                return vim.fn.stdpath("cache") .. "/jdtls/" .. project_name .. "/config"
            end,
            jdtls_workspace_dir = function(project_name)
                return vim.fn.stdpath("cache") .. "/jdtls/" .. project_name .. "/workspace"
            end,

            -- How to run jdtls. This can be overridden to a full java command-line
            -- if the Python wrapper script doesn't suffice.
            cmd = cmd,
            full_cmd = function(opts)
                local fname = vim.api.nvim_buf_get_name(0)
                local root_dir = opts.root_dir(fname)
                local project_name = opts.project_name(root_dir)
                local full = vim.deepcopy(opts.cmd)
                if project_name then
                    vim.list_extend(full, {
                        "-configuration",
                        opts.jdtls_config_dir(project_name),
                        "-data",
                        opts.jdtls_workspace_dir(project_name),
                    })
                end
                return full
            end,

            -- These depend on nvim-dap, but can additionally be disabled by setting false here.
            dap = { hotcodereplace = "auto", config_overrides = {} },
            -- Can set this to false to disable main class scan, which is a performance killer for large project
            dap_main = {},
            test = true,
            settings = {
                java = {
                    configuration = {
                        runtimes = (function()
                            local java = vim.fn.exepath("java")
                            if java == "" then
                                return {}
                            end
                            local home = vim.fn.fnamemodify(vim.uv.fs_realpath(java), ":h:h")
                            local release = vim.fn.system({ java, "-XshowSettings:properties", "-version" })
                            local version = release:match("java%.specification%.version = (%d+)") or "25"
                            return { { name = "JavaSE-" .. version, path = home, default = true } }
                        end)(),
                    },
                    inlayHints = {
                        parameterNames = {
                            enabled = "all",
                        },
                    },
                },
            },
        }
    end,
    config = function(_, opts)
        -- Find the extra bundles that should be passed on the jdtls command-line
        -- if nvim-dap is enabled with java debug/test.
        local debug_jars = vim.fn.glob(
            "/nix/store/*-vscode-extension-vscjava-vscode-java-debug-*/share/vscode/extensions/vscjava.vscode-java-debug/server/com.microsoft.java.debug.plugin-*.jar",
            true,
            true
        )
        local bundles = {} ---@type string[]
        if #debug_jars > 0 then
            table.insert(bundles, debug_jars[#debug_jars])
        else
            vim.notify("java-debug plugin jar not found", vim.log.levels.WARN)
        end
        -- TODO Bundle java-test

        local function extend_or_override(config, custom, ...)
            if type(custom) == "function" then
                config = custom(config, ...) or config
            elseif custom then
                config = vim.tbl_deep_extend("force", config, custom) --[[@as table]]
            end
            return config
        end

        local function attach_jdtls()
            local fname = vim.api.nvim_buf_get_name(0)

            -- Configuration can be augmented and overridden by opts.jdtls
            local config = extend_or_override({
                cmd = opts.full_cmd(opts),
                root_dir = opts.root_dir(fname),
                init_options = {
                    bundles = bundles,
                    java = {
                        import = {
                            gradle = {
                                enabled = false,
                            },
                            maven = {
                                enabled = true,
                            },
                        },
                    },
                },
                settings = opts.settings,
            }, opts.jdtls)

            -- Existing server will be reused if the root_dir matches.
            require("jdtls").start_or_attach(config)
            -- not need to require("jdtls.setup").add_commands(), start automatically adds commands
        end

        -- Attach the jdtls for each java buffer. HOWEVER, this plugin loads
        -- depending on filetype, so this autocmd doesn't run for the first file.
        -- For that, we call directly below.
        vim.api.nvim_create_autocmd("FileType", {
            pattern = "java",
            callback = attach_jdtls,
        })

        -- Setup keymap and dap after the lsp is fully attached.
        -- https://github.com/mfussenegger/nvim-jdtls#nvim-dap-configuration
        -- https://neovim.io/doc/user/lsp.html#LspAttach
        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                if client and client.name == "jdtls" then
                    local wk = require("which-key")
                    wk.add({
                        {
                            mode = "n",
                            buffer = args.buf,
                            { "<leader>cx",  group = "extract" },
                            { "<leader>cxv", require("jdtls").extract_variable_all, desc = "Extract Variable" },
                            { "<leader>cxc", require("jdtls").extract_constant,     desc = "Extract Constant" },
                            { "<leader>cgs", require("jdtls").super_implementation, desc = "Goto Super" },
                            { "<leader>cgS", require("jdtls.tests").goto_subjects,  desc = "Goto Subjects" },
                            { "<leader>co",  require("jdtls").organize_imports,     desc = "Organize Imports" },
                        },
                    })
                    wk.add({
                        {
                            mode = "x",
                            buffer = args.buf,
                            { "<leader>cx", group = "extract" },
                            {
                                "<leader>cxm",
                                [[<ESC><CMD>lua require('jdtls').extract_method(true)<CR>]],
                                desc = "Extract Method",
                            },
                            {
                                "<leader>cxv",
                                [[<ESC><CMD>lua require('jdtls').extract_variable_all(true)<CR>]],
                                desc = "Extract Variable",
                            },
                            {
                                "<leader>cxc",
                                [[<ESC><CMD>lua require('jdtls').extract_constant(true)<CR>]],
                                desc = "Extract Constant",
                            },
                        },
                    })

                    require("jdtls").setup_dap(opts.dap)
                    if opts.dap_main then
                        require("jdtls.dap").setup_dap_main_class_configs(opts.dap_main)
                    end

                    -- User can set additional keymaps in opts.on_attach
                    if opts.on_attach then
                        opts.on_attach(args)
                    end
                end
            end,
        })

        -- Avoid race condition by calling attach the first time, since the autocmd won't fire.
        attach_jdtls()
    end,
}
