-- Keybinds ported from ../../.ideavimrc so IntelliJ, Neovim and Emacs share the
-- same muscle memory. Sections follow the order of .ideavimrc.
--
-- Bindings that belong to a lazy-loaded plugin live in that plugin's spec instead,
-- so lazy.nvim doesn't overwrite them when the plugin loads:
--   s                      flash.lua        (AceJump)
--   <leader>j / <leader>u  multicursor.lua  (clone caret below / above)
--   <leader>D{z,d}         zen-mode.lua     (zen / distraction-free)
--   <leader>b*, <leader>i, <C-t>  graple.lua (bookmarks)
--   <leader>d*             debugger.lua, debugger-ui.lua
--   <leader>go             after/ftplugin/java.lua (super method, jdtls only)
--
-- Already matching before this file existed: <C-d>/<C-u> + zz, n/N + zzzv,
-- visual J/K to move lines (set.lua), jk -> <Esc> (better-escape.lua),
-- <C-h/j/k/l> pane navigation (vim-tmux-navigator), K hover.

local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true })
end

local function telescope(picker, opts)
    return function() require("telescope.builtin")[picker](opts or {}) end
end

local function live_grep()
    require("telescope").extensions.live_grep_args.live_grep_args()
end

local function listed_buffers()
    return vim.tbl_filter(function(b)
        return vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted
    end, vim.api.nvim_list_bufs())
end

-- Delete every listed buffer for which keep(buf) is false. Modified buffers are left open.
local function close_buffers(keep)
    local skipped = 0
    for _, b in ipairs(listed_buffers()) do
        if not keep(b) then
            if vim.bo[b].modified then
                skipped = skipped + 1
            else
                pcall(vim.api.nvim_buf_delete, b, {})
            end
        end
    end
    if skipped > 0 then
        vim.notify(skipped .. " modified buffer(s) left open", vim.log.levels.WARN)
    end
end

-- ------------
-- General
-- ------------

map("n", "<leader>v", "<C-v>", "Visual block mode")

-- ------------
-- Fuzzier
-- ------------

-- FuzzyMover: move the current file somewhere else
local function move_current_file()
    local old = vim.api.nvim_buf_get_name(0)
    if old == "" then
        return vim.notify("This buffer has no file", vim.log.levels.WARN)
    end
    vim.ui.input({ prompt = "Move file to: ", default = old, completion = "file" }, function(new)
        if not new or new == "" or new == old then return end
        new = vim.fn.fnamemodify(vim.fn.expand(new), ":p")
        if vim.fn.isdirectory(new) == 1 then
            new = new:gsub("[/\\]$", "") .. "/" .. vim.fn.fnamemodify(old, ":t")
        end
        if vim.bo.modified then vim.cmd.write() end
        vim.fn.mkdir(vim.fn.fnamemodify(new, ":h"), "p")
        if vim.fn.rename(old, new) ~= 0 then
            return vim.notify("Could not move " .. old .. " to " .. new, vim.log.levels.ERROR)
        end
        local buf = vim.api.nvim_get_current_buf()
        vim.cmd.edit(vim.fn.fnameescape(new))
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end)
end

map("n", "<leader>ff", telescope("find_files"), "Find file")
map("n", "<leader>fm", move_current_file, "Move file")
map("n", "<leader>fv", telescope("git_files"), "Find git file")
map("n", "<leader>fg", live_grep, "Grep in project")

-- previous / next tab (buffer)
map("n", "<C-p>", "<cmd>bprevious<cr>", "Previous buffer")
map("n", "<C-n>", "<cmd>bnext<cr>", "Next buffer")

-- ------------
-- Window commands
-- ------------

-- MoveEditorToOppositeTabGroup: show this buffer in the other split, and the
-- previous buffer here.
local function move_buffer_to_other_window()
    local buf = vim.api.nvim_get_current_buf()
    if #vim.api.nvim_tabpage_list_wins(0) == 1 then
        vim.cmd("vsplit")
        vim.cmd("wincmd p")
    end
    vim.cmd("silent! bprevious")
    vim.cmd("wincmd w")
    vim.api.nvim_set_current_buf(buf)
end

map("n", "<leader>wv", "<cmd>vsplit<cr>", "Split vertically")
map("n", "<leader>wh", "<cmd>split<cr>", "Split horizontally")
map("n", "<leader>wu", "<cmd>close<cr>", "Unsplit")
map("n", "<leader>wm", move_buffer_to_other_window, "Move buffer to other split")
map("n", "<leader>wb", "<C-o>", "Back")
map("n", "<leader>wf", "<C-i>", "Forward")

-- ------------
-- Tab (buffer) management
-- ------------

map("n", "<leader>tp", function()
    vim.b.pinned = not vim.b.pinned
    vim.notify(vim.b.pinned and "Pinned buffer" or "Unpinned buffer")
end, "Pin active tab")
for i = 1, 9 do
    map("n", "<leader>tg" .. i, function()
        local b = listed_buffers()[i]
        if b then vim.api.nvim_set_current_buf(b) end
    end, "Go to tab " .. i)
end
map("n", "<leader>tx", "<cmd>bdelete<cr>", "Close current tab")
map("n", "<leader>tX", function() close_buffers(function() return false end) end, "Close all tabs")
map("n", "<leader>tA", function()
    local cur = vim.api.nvim_get_current_buf()
    close_buffers(function(b) return b == cur end)
end, "Close all tabs but active")
map("n", "<leader>tP", function()
    close_buffers(function(b) return vim.b[b].pinned == true end)
end, "Close all unpinned tabs")

-- ------------
-- Display mode (zen / distraction-free are in zen-mode.lua)
-- ------------

map("n", "<leader>Df", function()
    if vim.g.neovide then
        vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen
    else
        vim.notify("Full screen is up to the terminal outside Neovide", vim.log.levels.INFO)
    end
end, "Toggle full screen")

-- ------------
-- Copy actions
-- ------------

map("n", "<leader>ya", function()
    local path = vim.fn.expand("%:p")
    vim.fn.setreg("+", path)
    vim.notify("Copied " .. path)
end, "Copy absolute path")
map("n", "<leader>yy", function()
    local file = vim.fs.normalize(vim.fn.expand("%:p"))
    local root = vim.fs.normalize(vim.fs.root and vim.fs.root(0, ".git") or vim.fn.getcwd())
    local path = file
    if root and file:sub(1, #root) == root then
        path = file:sub(#root + 2)
    end
    vim.fn.setreg("+", path)
    vim.notify("Copied " .. path)
end, "Copy path from project root")

-- ------------
-- Tasks / tools
-- ------------

map("n", "<leader>Tii", "<cmd>Trouble diagnostics toggle win.position=right<cr>", "Inspect code (project diagnostics)")

-- ------------
-- Files
-- ------------

map("n", "<leader>fr", telescope("oldfiles"), "Recent files")
map("n", "<leader>fc", live_grep, "Find in files")
map("n", "<leader>fl", telescope("jumplist"), "Recent locations")
map("n", "<leader>fs", function()
    vim.cmd("enew")
    vim.bo.buftype = "nofile"
    vim.bo.bufhidden = "hide"
    vim.bo.swapfile = false
    vim.ui.input({ prompt = "Scratch filetype: " }, function(ft)
        if ft and ft ~= "" then vim.bo.filetype = ft end
    end)
end, "New scratch file")
map("n", "<leader>fe", "<cmd>NvimTreeToggle<cr>", "Toggle file tree")
map("n", "<leader>fo", "<cmd>Telescope file_browser path=%:p:h select_buffer=true<cr>", "Open file")
map("n", "<leader>fh", "<cmd>UndotreeToggle<cr>", "Local history (undo tree)")
map("n", "<leader>fi", "<cmd>NvimTreeFindFile<cr>", "Select file in tree")
map("n", "<leader>fp", "<cmd>GrugFar<cr>", "Replace in path")

-- ------------
-- Run and test
-- A small terminal runner standing in for IntelliJ run configurations.
-- ------------

local run = { buf = nil, job = nil, last = nil, test = nil }

local file_runners = {
    python = "python %s",
    lua = "nvim -l %s",
    javascript = "node %s",
    typescript = "npx tsx %s",
    sh = "bash %s",
    go = "go run %s",
    java = "java %s",
    haskell = "runghc %s",
    rust = "cargo run",
}

local function run_window()
    return run.buf and vim.api.nvim_buf_is_valid(run.buf) and vim.fn.bufwinid(run.buf) or -1
end

local function run_command(cmd)
    if not cmd or cmd == "" then return end
    run.last = cmd
    if run.job then pcall(vim.fn.jobstop, run.job) end
    local from = vim.api.nvim_get_current_win()
    local win = run_window()
    if win == -1 then
        vim.cmd("botright 15split")
    else
        vim.api.nvim_set_current_win(win)
    end
    local old = run.buf
    vim.cmd("enew")
    run.buf = vim.api.nvim_get_current_buf()
    local opts = { on_exit = function() run.job = nil end }
    if vim.fn.has("nvim-0.11") == 1 then
        opts.term = true
        run.job = vim.fn.jobstart(cmd, opts)
    else
        run.job = vim.fn.termopen(cmd, opts)
    end
    if old and old ~= run.buf and vim.api.nvim_buf_is_valid(old) then
        pcall(vim.api.nvim_buf_delete, old, { force = true })
    end
    if vim.api.nvim_win_is_valid(from) then vim.api.nvim_set_current_win(from) end
end

local function run_current_file()
    local ft = vim.bo.filetype
    local runner = file_runners[ft]
    if not runner then
        return vim.notify("No runner for filetype '" .. ft .. "'", vim.log.levels.WARN)
    end
    if vim.bo.modified then vim.cmd.write() end
    run_command(runner:format(vim.fn.shellescape(vim.fn.expand("%:p"))))
end

local function prompt_command()
    vim.ui.input({ prompt = "Run: ", default = run.last or "", completion = "shellcmd" }, run_command)
end

local function guess_test_command()
    local function has(f) return vim.fn.filereadable(f) == 1 end
    if has("gradlew") or has("gradlew.bat") then return "./gradlew test" end
    if has("pom.xml") then return "mvn test" end
    if has("package.json") then return "npm test" end
    if has("Cargo.toml") then return "cargo test" end
    if has("go.mod") then return "go test ./..." end
    if has("pyproject.toml") or has("pytest.ini") then return "pytest" end
    return ""
end

local function run_tests()
    vim.ui.input({ prompt = "Test command: ", default = run.test or guess_test_command(), completion = "shellcmd" },
        function(cmd)
            if cmd and cmd ~= "" then
                run.test = cmd
                run_command(cmd)
            end
        end)
end

local function rerun()
    if run.last then run_command(run.last) else prompt_command() end
end

local function stop()
    local ok, dap = pcall(require, "dap")
    if ok and dap.session() then
        dap.terminate()
    elseif run.job then
        vim.fn.jobstop(run.job)
    else
        vim.notify("Nothing is running")
    end
end

local function toggle_run_window()
    local win = run_window()
    if win ~= -1 then
        vim.api.nvim_win_close(win, false)
    elseif run.buf and vim.api.nvim_buf_is_valid(run.buf) then
        vim.cmd("botright 15split")
        vim.api.nvim_set_current_buf(run.buf)
        vim.cmd("wincmd p")
    else
        vim.notify("Nothing has run yet")
    end
end

local run_menu = {
    { "Run current file", run_current_file },
    { "Run command...", prompt_command },
    { "Run tests", run_tests },
    { "Rerun last", rerun },
    { "Stop", stop },
    { "Toggle run window", toggle_run_window },
}

map("n", "<leader>rm", function()
    vim.ui.select(run_menu, {
        prompt = "Run",
        format_item = function(item) return item[1] end,
    }, function(item)
        if item then item[2]() end
    end)
end, "Run menu")
map("n", "<leader>rn", run_current_file, "Run current file")
map("n", "<leader>rc", run_current_file, "Context run (current file)")
map("n", "<leader>rr", prompt_command, "Choose run command")
map("n", "<leader>rt", run_tests, "Run tests")
map("n", "<leader>rs", stop, "Stop")
map("n", "<leader>rC", rerun, "Rerun")
map("n", "<leader>rb", toggle_run_window, "Run output window")

-- ------------
-- Refactoring and editing (LSP)
-- ------------

local function code_action(kinds)
    return function()
        if kinds then
            vim.lsp.buf.code_action({ context = { only = kinds } })
        else
            vim.lsp.buf.code_action()
        end
    end
end

local function all_code_actions()
    local ok, tca = pcall(require, "tiny-code-action")
    if ok then tca.code_action() else vim.lsp.buf.code_action() end
end

local nx = { "n", "x" }
map(nx, "<leader>ll", code_action({ "refactor" }), "Refactor quick list")
map(nx, "<leader>lr", vim.lsp.buf.rename, "Rename")
map(nx, "<leader>lv", code_action({ "refactor.extract.variable" }), "Introduce variable")
map(nx, "<leader>li", code_action({ "refactor.inline" }), "Inline")
map(nx, "<leader>lf", code_action({ "refactor.extract.field" }), "Introduce field")
map(nx, "<leader>lm", code_action({ "refactor.extract.function", "refactor.extract.method" }), "Extract method")
map(nx, "<leader>lC", code_action({ "refactor.extract.constant" }), "Introduce constant")
map(nx, "<leader>lp", code_action({ "refactor.introduce.parameter" }), "Introduce parameter")
map(nx, "<leader>la", all_code_actions, "Show intention actions")
map(nx, "<leader>lR", function() require("conform").format({ lsp_format = "fallback" }) end, "Reformat code")
map(nx, "<leader>lI", "<cmd>Trouble diagnostics toggle filter.buf=0 win.position=right<cr>", "Inspect code (file)")
map(nx, "<leader>lG", code_action({ "source" }), "Generate")
map(nx, "<leader>lt", code_action({ "refactor" }), "Refactoring menu")

-- ------------
-- Bookmarks (most are Grapple, see graple.lua)
-- ------------

-- ToggleBookmarkWithMnemonic: vim marks are the mnemonic bookmarks, so plain `m` is left alone
map("n", "<leader>bf", function()
    local ok, c = pcall(vim.fn.getcharstr)
    if ok and c:match("^%a$") then vim.cmd("normal! m" .. c) end
end, "Set mnemonic bookmark (mark)")

-- ------------
-- Code navigation
-- ------------

local function next_diagnostic()
    if vim.diagnostic.jump then
        vim.diagnostic.jump({ count = 1, float = true })
    else
        vim.diagnostic.goto_next()
    end
end

map("n", "<leader>gd", telescope("lsp_definitions"), "Go to declaration")
map("n", "<leader>ge", next_diagnostic, "Go to next error")
map("n", "<leader>gD", vim.lsp.buf.type_definition, "Go to type declaration")
map("n", "<leader>gy", vim.lsp.buf.type_definition, "Go to type declaration")
map("n", "<leader>gi", vim.lsp.buf.implementation, "Go to implementation")
map("n", "<leader>k", vim.lsp.buf.hover, "Quick documentation")
map("n", "<leader>e", telescope("lsp_document_symbols"), "File structure")

-- ------------
-- Search
-- ------------

map("n", "<leader>sS", telescope("builtin", { include_extensions = true }), "Search everywhere")
map("n", "<leader>su", telescope("lsp_references"), "Find usages")
map("n", "<leader>sa", telescope("commands"), "Search action")
map("n", "<A-x>", telescope("commands"), "Search action")
map("n", "<leader>sc", telescope("lsp_dynamic_workspace_symbols", {
    symbols = { "class", "interface", "enum", "struct" },
}), "Search class")
map("n", "<leader>ss", telescope("lsp_dynamic_workspace_symbols"), "Search symbol")
map("n", "<leader>se", telescope("current_buffer_fuzzy_find"), "Find in file")
-- <leader>sf (find files) and <leader>st (search text) are in after/plugin/telescope.lua

-- ------------
-- Version control (fugitive / neogit)
-- ------------

map("n", "<leader>Gc", telescope("git_status"), "Show local changes")
map("n", "<leader>Gb", telescope("git_branches"), "Branches")
map("n", "<leader>Gf", "<cmd>Git fetch<cr>", "Fetch")
map("n", "<leader>Gp", "<cmd>Git push<cr>", "Push")
map("n", "<leader>Go", function()
    vim.fn.jobstart({ "gh", "pr", "view", "--web" }, {
        on_exit = function(_, code)
            if code ~= 0 then
                vim.schedule(function() vim.notify("gh pr view --web failed", vim.log.levels.WARN) end)
            end
        end,
    })
end, "Open pull request")
map("n", "<leader>Gm", "<cmd>Neogit<cr>", "Git menu")
map("n", "<leader>Gg", "<cmd>Git commit<cr>", "Commit")
map("n", "<leader>Ga", "<cmd>Git blame<cr>", "Annotate (blame)")
map("n", "<leader>Gt", "<cmd>Git<cr>", "Git status window")
map("n", "<leader>Gu", "<cmd>Git pull<cr>", "Update project (pull)")

-- ------------
-- History
-- ------------

local function git_history_for_selection()
    local s, e = vim.fn.line("v"), vim.fn.line(".")
    if s > e then s, e = e, s end
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    local ok, path = pcall(vim.fn.FugitivePath, vim.fn.expand("%:p"), "")
    if not ok or path == "" then path = vim.fn.expand("%") end
    vim.cmd(("Git log -L%d,%d:%s"):format(s, e, vim.fn.fnameescape(path)))
end

map("n", "<leader>hh", "<cmd>Gdiffsplit<cr>", "Compare with repository version")
map("n", "<leader>hf", telescope("git_bcommits"), "File history")
map("x", "<leader>hg", git_history_for_selection, "Git history for selection")
map("n", "<leader>hd", "<cmd>Git diff %<cr>", "Show diff")
map("n", "<leader>hl", "<cmd>UndotreeToggle<cr>", "Local history (undo tree)")
map("x", "<leader>hs", "<cmd>UndotreeToggle<cr>", "Local history (undo tree)")
map("n", "<leader>hr", "<cmd>changes<cr>", "Recent changes")
-- <leader>hu (undo tree) is in after/plugin/undo-tree.lua

-- ------------
-- which-key group names
-- ------------

local groups = {
    { "<leader>b", "Bookmarks" },
    { "<leader>d", "Debugging" },
    { "<leader>D", "Display" },
    { "<leader>f", "Files" },
    { "<leader>g", "Go to" },
    { "<leader>G", "Git" },
    { "<leader>h", "History" },
    { "<leader>l", "Language" },
    { "<leader>r", "Run" },
    { "<leader>s", "Search" },
    { "<leader>t", "Tabs / Telescope" },
    { "<leader>tg", "Go to tab" },
    { "<leader>T", "Tools" },
    { "<leader>w", "Windows" },
    { "<leader>y", "Copy path" },
}
local ok, wk = pcall(require, "which-key")
if ok then
    if wk.add then
        wk.add(vim.tbl_map(function(g) return { g[1], group = g[2], mode = { "n", "x" } } end, groups))
    else
        local spec = {}
        for _, g in ipairs(groups) do spec[g[1]] = { name = g[2] } end
        wk.register(spec)
    end
end
