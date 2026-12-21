return {
    "cbochs/grapple.nvim",
    opts = {
        scope = "git", -- also try out "git_branch"
        icons = true,  -- setting to "true" requires "nvim-web-devicons"
        status = false,
        style = "basename",
    },
    config = function()
        require("grapple").setup(opts)
        require("telescope").load_extension("grapple")
    end,
    dependencies = {
        { "nvim-telescope/telescope.nvim" },
    },
    -- Grapple tags stand in for IntelliJ bookmarks, so the ideavim <leader>b
    -- "Bookmarks" group (and <leader>i / <C-t>) drive Grapple here.
    keys = {
        { "<leader>bb", "<cmd>Grapple toggle<cr>",                   desc = "Toggle bookmark (tag file)" },
        { "<leader>bB", "<cmd>Grapple toggle scope=global<cr>",      desc = "Tag a file globally" },
        { "<leader>bm", "<cmd>Grapple toggle_tags<cr>",              desc = "Bookmark menu" },
        { "<leader>bs", "<cmd>Grapple toggle_tags<cr>",              desc = "Show bookmarks" },
        { "<leader>bt", "<cmd>Telescope grapple tags<cr>",           desc = "Bookmarks (Telescope)" },
        { "<leader>i",  "<cmd>Grapple toggle_tags<cr>",              desc = "Show bookmarks" },
        { "<c-t>",      "<cmd>Grapple toggle_tags<cr>",              desc = "Show bookmarks" },
        { "<leader>ti", "<cmd>Telescope grapple tags<cr>",           desc = "Grapple tags menu" },
        { "<c-g>",      "<cmd>Grapple toggle_tags scope=global<cr>", desc = "Toggle tags menu" },
        {
            "<leader>be",
            function()
                vim.ui.input({ prompt = "Bookmark name: " }, function(name)
                    if name and name ~= "" then require("grapple").tag({ name = name }) end
                end)
            end,
            desc = "Edit (name) bookmark",
        },
        {
            "<leader>br",
            function()
                vim.ui.input({ prompt = "Bookmark name: " }, function(name)
                    if name and name ~= "" then require("grapple").tag({ name = name }) end
                end)
            end,
            desc = "Rename bookmark",
        },
        { "<leader>bp", "<cmd>Grapple cycle_tags prev<cr>",          desc = "Previous bookmark" },
        { "<leader>bn", "<cmd>Grapple cycle_tags next<cr>",          desc = "Next bookmark" },

        -- moved from <leader>j/h/k/l, which ideavim uses for cursors, history, docs and language
        { "<leader>1",  "<cmd>Grapple select index=1<cr>",           desc = "Select first tag" },
        { "<leader>2",  "<cmd>Grapple select index=2<cr>",           desc = "Select second tag" },
        { "<leader>3",  "<cmd>Grapple select index=3<cr>",           desc = "Select third tag" },
        { "<leader>4",  "<cmd>Grapple select index=4<cr>",           desc = "Select fourth tag" },

        { "<c-s-n>",    "<cmd>Grapple cycle_tags next<cr>",          desc = "Go to next tag" },
        { "<c-s-p>",    "<cmd>Grapple cycle_tags prev<cr>",          desc = "Go to previous tag" },
    },
    ---Additional window options for Grapple windows
    ---See :h nvim_open_win
    ---@type grapple.vim.win_opts
    win_opts = {
        -- Can be fractional
        width = 120,
        height = 100,
        row = 0.6,
        col = 0.6,

        relative = "editor",
        border = "single",
        focusable = false,
        style = "minimal",
        title_pos = "center",

        -- Custom: fallback title for Grapple windows
        title = "Grapple",

        -- Custom: adds padding around window title
        title_padding = " ",
    }
}
