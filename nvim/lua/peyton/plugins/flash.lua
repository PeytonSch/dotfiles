-- Label-based jumps, standing in for IntelliJ AceJump / ideavim easymotion.
-- ideavim: `s` -> AceAction
return {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
        modes = {
            -- leave f/t/F/T and / search behaving like stock vim
            char = { enabled = false },
            search = { enabled = false },
        },
    },
    keys = {
        { "s", function() require("flash").jump() end, mode = "n", desc = "Jump (AceJump)" },
    },
}
