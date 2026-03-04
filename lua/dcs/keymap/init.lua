local M

if vim.api then
    M = require("dcs.keymap.neovim")
else
    M = require("dcs.keymap.vim")
end

local function setifno(...)
    local args = {...}

    local modes = args[1]
    if type(modes) == "table" then
        modes = table.concat(modes)
    end

    if vim.fn.hasmapto(args[3], modes) == 0 then
        M.set(...)
    end
end

local function plug_maps()
    M.set({ "n", "v" }, "<Plug>DcsStructEdit", "<CMD>Dcs toggleStructEdit<CR>")
    M.set({ "n", "v" }, "<Plug>DcsReenterStructEdit", "<CMD>Dcs structEdit<CR>")
    M.set({ "n", "v" }, "<Plug>DcsStartProcess", "<CMD>Dcs startProcess<CR>")
    M.set({ "n", "v" }, "<Plug>DcsFreeEdit", "<CMD>Dcs freeEdit<CR>")
    M.set({ "n", "v" }, "<Plug>DcsTypeInfo", "<CMD>Dcs typeInfo<CR>")
    M.set({ "n", "v" }, "<Plug>DcsEval", "<CMD>Dcs eval<CR>")
    M.set({ "n", "v" }, "<Plug>DcsLookupSym", "<CMD>Dcs lookupSym<CR>")
    M.set({ "n", "v" }, "<Plug>DcsNextAnchorStart", "<CMD>Dcs nextAnchorStart<CR>")
    M.set({ "n", "v" }, "<Plug>DcsNextAnchorEnd", "<CMD>Dcs nextAnchorEnd<CR>")
    M.set({ "n", "v" }, "<Plug>DcsClearNavigation", "<CMD>Dcs clearNavigation<CR>")
    M.set({ "n", "v" }, "<Plug>DcsDumpInternal", "<CMD>Dcs dump<CR>")


    M.set("i", "<Plug>DcsInsertOmega", "ω")
    M.set("i", "<Plug>DcsInsertGamma", "γ")
    M.set("i", "<Plug>DcsInsertArrow", "→")
    M.set("i", "<Plug>DcsInsertFatArrow", "⇒")
    M.set("i", "<Plug>DcsInsertLambda", "λ")
    M.set("i", "<Plug>DcsInsertDelta", "δ")
    M.set("i", "<Plug>DcsInsertSigma", "σ")
    M.set("i", "<Plug>DcsInsertTau", "τ")
    M.set("i", "<Plug>DcsInsertEpsilon", "ε")
    M.set("i", "<Plug>DcsInsertIota", "ι")
    M.set("i", "<Plug>DcsInsertLike", "⊲")
end

function M.setup()
    plug_maps()

    setifno({ "n", "v" }, "<localleader>cl", "<Plug>DcsStructEdit")
    setifno({ "n", "v" }, "<localleader>q", "<Plug>DcsFreeEdit")
    setifno({ "n", "v" }, "<localleader>1", "<CMD>only<CR>")
    setifno({ "n", "v" }, "<localleader>z", "<Plug>DcsStartProcess")
    setifno({ "n", "v" }, "<localleader>e", "<CMD>copen<CR>")
    setifno({ "n", "v" }, "<localleader>i", "<Plug>DcsTypeInfo")
    setifno({ "n", "v" }, "<localleader>v", "<Plug>DcsEval")
    setifno({ "n", "v" }, "<localleader>.", "<Plug>DcsLookupSym")
    setifno({ "n", "v" }, "<localleader>s", "<Plug>DcsNextAnchorStart")
    setifno({ "n", "v" }, "<localleader>d", "<Plug>DcsNextAnchorEnd")
    setifno({ "n", "v" }, "<localleader>c", "<Plug>DcsClearNavigation")
    setifno({ "n", "v" }, "<localleader>r", "<Plug>DcsReenterStructEdit")
    setifno({ "n", "v" }, "<localleader>D", "<Plug>DcsDumpInternal")

    setifno("i", "\\o", "<Plug>DcsInsertOmega")
    setifno("i", "\\g", "<Plug>DcsInsertGamma")
    setifno("i", "\\r", "<Plug>DcsInsertArrow")
    setifno("i", "\\a", "<Plug>DcsInsertFatArrow")
    setifno("i", "\\l", "<Plug>DcsInsertLambda")
    setifno("i", "\\d", "<Plug>DcsInsertDelta")
    setifno("i", "\\s", "<Plug>DcsInsertSigma")
    setifno("i", "\\t", "<Plug>DcsInsertTau")
    setifno("i", "\\e", "<Plug>DcsInsertEpsilon")
    setifno("i", "\\i", "<Plug>DcsInsertIota")
    setifno("i", "\\L", "<Plug>DcsInsertLike")
end


return M
