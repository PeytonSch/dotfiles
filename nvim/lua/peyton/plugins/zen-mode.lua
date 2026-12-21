-- ideavim <leader>D "Display options": zen and distraction-free modes
return {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    opts = {},
    keys = {
        { "<leader>Dz", function() require("zen-mode").toggle() end, desc = "Toggle Zen mode" },
        {
            "<leader>Dd",
            function() require("zen-mode").toggle({ window = { width = 1 } }) end,
            desc = "Toggle distraction-free mode",
        },
    },
}
