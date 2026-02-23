local M = {}

local shared = require("dcs.keymap.shared")

function M.setup()
    shared.setup()

    vim.keymap.set({ "n", "v" }, "<localleader>cl", "<Plug>StructEdit")
    vim.keymap.set({ "n", "v" }, "<localleader>q", "<Plug>FreeEdit")
    vim.keymap.set({ "n", "v" }, "<localleader>1", "<CMD>only<CR>")
    vim.keymap.set({ "n", "v" }, "<localleader>z", "<Plug>StartProcess")
    vim.keymap.set({ "n", "v" }, "<localleader>e", "<CMD>copen<CR>")
    vim.keymap.set({ "n", "v" }, "<localleader>i", "<Plug>ShowTypeInfo")
    vim.keymap.set({ "n", "v" }, "<localleader>v", "<Plug>Eval")
    vim.keymap.set({ "n", "v" }, "<localleader>.", "<Plug>LookupSym")
    vim.keymap.set({ "n", "v" }, "<localleader>s", "<Plug>NextAnchorStart")
    vim.keymap.set({ "n", "v" }, "<localleader>d", "<Plug>NextAnchorEnd")
    vim.keymap.set({ "n", "v" }, "<localleader>c", "<Plug>ClearNavigation")
    vim.keymap.set({ "n", "v" }, "<localleader>r", "<Plug>ReenterStructEdit")
    vim.keymap.set({ "n", "v" }, "<localleader>D", "<Plug>DumpInternal")

    vim.keymap.set("i", "\\o", "<Plug>InsertOmega")
    vim.keymap.set("i", "\\g", "<Plug>InsertGamma")
    vim.keymap.set("i", "\\r", "<Plug>InsertArrow")
    vim.keymap.set("i", "\\a", "<Plug>InsertFatArrow")
    vim.keymap.set("i", "\\l", "<Plug>InsertLambda")
    vim.keymap.set("i", "\\d", "<Plug>InsertDelta")
    vim.keymap.set("i", "\\s", "<Plug>InsertSigma")
    vim.keymap.set("i", "\\t", "<Plug>InsertTau")
    vim.keymap.set("i", "\\e", "<Plug>InsertEpsilon")
    vim.keymap.set("i", "\\i", "<Plug>InsertIota")
    vim.keymap.set("i", "\\L", "<Plug>InsertLike")
end

return M
