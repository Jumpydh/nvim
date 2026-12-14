return {
    filetypes = { 'html', 'htmlangular', 'typescript', 'typescriptreact' },
    init_options = {
        forceStrictTemplates = true,
    },
    cmd = {
        "ngserver",
        "--stdio",
        "--tsProbeLocations",
        "",
        "--ngProbeLocations",
        "",
        "--forceStrictTemplates", -- Force strict mode here
    },
    settings = {
        angular = {
            -- inlayHints = {
            --     eventParameterTypes = true,
            --     forLoopVariableTypes = true, -- Shows types in @for loops
            --     parameterNames = true,
            --     parameterTypes = true,
            -- },
        },
    },
}
