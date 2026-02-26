local M = {}

local struct_edit = require("dcs.struct_edit")
local info = require("dcs.info")
local dcs_commands = require("dcs.dcs_commands")
local highlight = require("dcs.highlight")
local extents = require("dcs.term_extents")
local emacs = require("dcs.emacs_utils")
local lookup_sym = require("dcs.lookup_sym")

local set = vim.keymap.set

---@param f function
---@return function
local function only_in_struct_edit(f)
    return function()
        if struct_edit.in_struct_edit then f() else emacs.message("Command must be run in struct edit mode") end
    end
end

local function plug_maps()
    set({ "n", "v" }, "<Plug>StructEdit", struct_edit.toggle_struct_edit)
    set({ "n", "v" }, "<Plug>ReenterStructEdit", only_in_struct_edit(struct_edit.struct_edit))
    set({ "n", "v" }, "<Plug>StartProcess", function () require("dcs.process").start_process(emacs.current_buffer()) end)
    set({ "n", "v" }, "<Plug>FreeEdit", only_in_struct_edit(struct_edit.free_edit))
    set({ "n", "v" }, "<Plug>TypeInfo", only_in_struct_edit(info.show_type_info))
    set({ "n", "v" }, "<Plug>Eval", only_in_struct_edit(dcs_commands.eval))
    set({ "n", "v" }, "<Plug>LookupSym", only_in_struct_edit(lookup_sym.lookup_sym_at_point))
    set({ "n", "v" }, "<Plug>NextAnchorStart", only_in_struct_edit(extents.next_extent_anchor_start))
    set({ "n", "v" }, "<Plug>NextAnchorEnd", only_in_struct_edit(extents.next_extent_anchor_end))
    set({ "n", "v" }, "<Plug>ClearNavigation", only_in_struct_edit(highlight.clear_navigation_focus_no_continuation))
    set({ "n", "v" }, "<Plug>DumpInternal", only_in_struct_edit(dcs_commands.dump_internal_info))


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
