-- ideavim: <leader>j / <leader>u clone the caret below / above (EditorCloneCaretBelow/Above).
-- <Esc> clears the extra cursors.
return {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    keys = {
        { "<leader>j", function() require("multicursor-nvim").lineAddCursor(1) end,  mode = { "n", "x" }, desc = "Add cursor below" },
        { "<leader>u", function() require("multicursor-nvim").lineAddCursor(-1) end, mode = { "n", "x" }, desc = "Add cursor above" },
    },
    config = function()
        local mc = require("multicursor-nvim")
        mc.setup()
        -- these only apply while there is more than one cursor
        mc.addKeymapLayer(function(layerSet)
            layerSet("n", "<esc>", function()
                if not mc.cursorsEnabled() then
                    mc.enableCursors()
                else
                    mc.clearCursors()
                end
            end)
        end)
    end,
}
