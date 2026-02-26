local M = {}

M._callbacks = { n = 0 }

local set = function(modes, from, to)
    if type(to) == "function" then
        M._callbacks[M._callbacks.n + 1] = to
        M._callbacks.n = M._callbacks.n + 1
        to = string.format([[<CMD>lua require("dcs.keymap")._callbacks[%d]()<CR>]], M._callbacks.n)
    end
    if type(modes) == "string" then
        vim.command(string.format("%snoremap %s %s", modes, from, to))
    else
        for _, mode in ipairs(modes) do
            vim.command(string.format("%snoremap %s %s", mode, from, to))
        end
    end
end

local function plug_maps()
    set({ "n", "v" }, "<Plug>StructEdit", "<CMD>Dcs toggleStructEdit<CR>")
    set({ "n", "v" }, "<Plug>ReenterStructEdit", "<CMD>Dcs structEdit<CR>")
    set({ "n", "v" }, "<Plug>StartProcess", "<CMD>Dcs startProcess<CR>")
    set({ "n", "v" }, "<Plug>FreeEdit", "<CMD>Dcs freeEdit<CR>")
    set({ "n", "v" }, "<Plug>TypeInfo", "<CMD>Dcs typeInfo<CR>")
    set({ "n", "v" }, "<Plug>Eval", "<CMD>Dcs eval<CR>")
    set({ "n", "v" }, "<Plug>LookupSym", "<CMD>Dcs lookupSym<CR>")
    set({ "n", "v" }, "<Plug>NextAnchorStart", "<CMD>Dcs nextAnchorStart<CR>")
    set({ "n", "v" }, "<Plug>NextAnchorEnd", "<CMD>Dcs nextAnchorEnd<CR>")
    set({ "n", "v" }, "<Plug>ClearNavigation", "<CMD>Dcs clearNavigation<CR>")
    set({ "n", "v" }, "<Plug>DumpInternal", "<CMD>Dcs dump<CR>")


    set("i", "<Plug>InsertOmega", "ω")
    set("i", "<Plug>InsertGamma", "γ")
    set("i", "<Plug>InsertArrow", "→")
    set("i", "<Plug>InsertFatArrow", "⇒")
    set("i", "<Plug>InsertLambda", "λ")
    set("i", "<Plug>InsertDelta", "δ")
    set("i", "<Plug>InsertSigma", "σ")
    set("i", "<Plug>InsertTau", "τ")
    set("i", "<Plug>InsertEpsilon", "ε")
    set("i", "<Plug>InsertIota", "ι")
    set("i", "<Plug>InsertLike", "⊲")
end

function M.setup()
    plug_maps()

    set({ "n", "v" }, "<localleader>cl", "<Plug>StructEdit")
    set({ "n", "v" }, "<localleader>q", "<Plug>FreeEdit")
    set({ "n", "v" }, "<localleader>1", "<CMD>only<CR>")
    set({ "n", "v" }, "<localleader>z", "<Plug>StartProcess")
    set({ "n", "v" }, "<localleader>e", "<CMD>copen<CR>")
    set({ "n", "v" }, "<localleader>i", "<Plug>TypeInfo")
    set({ "n", "v" }, "<localleader>v", "<Plug>Eval")
    set({ "n", "v" }, "<localleader>.", "<Plug>LookupSym")
    set({ "n", "v" }, "<localleader>s", "<Plug>NextAnchorStart")
    set({ "n", "v" }, "<localleader>d", "<Plug>NextAnchorEnd")
    set({ "n", "v" }, "<localleader>c", "<Plug>ClearNavigation")
    set({ "n", "v" }, "<localleader>r", "<Plug>ReenterStructEdit")
    set({ "n", "v" }, "<localleader>D", "<Plug>DumpInternal")

    set("i", "\\o", "<Plug>InsertOmega")
    set("i", "\\g", "<Plug>InsertGamma")
    set("i", "\\r", "<Plug>InsertArrow")
    set("i", "\\a", "<Plug>InsertFatArrow")
    set("i", "\\l", "<Plug>InsertLambda")
    set("i", "\\d", "<Plug>InsertDelta")
    set("i", "\\s", "<Plug>InsertSigma")
    set("i", "\\t", "<Plug>InsertTau")
    set("i", "\\e", "<Plug>InsertEpsilon")
    set("i", "\\i", "<Plug>InsertIota")
    set("i", "\\L", "<Plug>InsertLike")
end

return M
