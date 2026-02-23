local M = {}

local struct_edit = require("dcs.struct_edit")
local info = require("dcs.info")
local dcs_commands = require("dcs.dcs_commands")
local highlight = require("dcs.highlight")
local extents = require("dcs.term_extents")
local emacs = require("dcs.emacs_utils")
local lookup_sym = require("dcs.lookup_sym")

if not vim.keymap then
    vim.keymap = {
        set = function(modes, from, to)
            if type(to) == "function" then
                -- todo
            end
            if type(modes) == "string" then
                vim.command(string.format("%snoremap %s %s", modes, from, to))
            else
                for _, mode in ipairs(modes) do
                    vim.command(string.format("%snoremap %s %s", mode, from, to))
                end
            end
        end
    }
end

---@param f function
---@return function
local function only_in_struct_edit(f)
    return function()
        if struct_edit.in_struct_edit then f() else emacs.message("Command must be run in struct edit mode") end
    end
end

function M.setup()
    vim.keymap.set({ "n", "v" }, "<Plug>StructEdit", struct_edit.toggle_struct_edit)
    vim.keymap.set({ "n", "v" }, "<Plug>ReenterStructEdit", only_in_struct_edit(struct_edit.struct_edit))
    vim.keymap.set({ "n", "v" }, "<Plug>StartProcess", function () require("dcs.process").start_process(emacs.current_buffer()) end)
    vim.keymap.set({ "n", "v" }, "<Plug>FreeEdit", only_in_struct_edit(struct_edit.free_edit))
    vim.keymap.set({ "n", "v" }, "<Plug>ShowTypeInfo", only_in_struct_edit(info.show_type_info))
    vim.keymap.set({ "n", "v" }, "<Plug>Eval", only_in_struct_edit(dcs_commands.eval))
    vim.keymap.set({ "n", "v" }, "<Plug>LookupSym", only_in_struct_edit(lookup_sym.lookup_sym_at_point))
    vim.keymap.set({ "n", "v" }, "<Plug>NextAnchorStart", only_in_struct_edit(extents.next_extent_anchor_start))
    vim.keymap.set({ "n", "v" }, "<Plug>NextAnchorEnd", only_in_struct_edit(extents.next_extent_anchor_end))
    vim.keymap.set({ "n", "v" }, "<Plug>ClearNavigation",
        only_in_struct_edit(highlight.clear_navigation_focus_no_continuation))
    vim.keymap.set({ "n", "v" }, "<Plug>DumpInternal", only_in_struct_edit(dcs_commands.dump_internal_info))


    vim.keymap.set("i", "<Plug>InsertOmega", "ω")
    vim.keymap.set("i", "<Plug>InsertGamma", "γ")
    vim.keymap.set("i", "<Plug>InsertArrow", "→")
    vim.keymap.set("i", "<Plug>InsertFatArrow", "⇒")
    vim.keymap.set("i", "<Plug>InsertLambda", "λ")
    vim.keymap.set("i", "<Plug>InsertDelta", "δ")
    vim.keymap.set("i", "<Plug>InsertSigma", "σ")
    vim.keymap.set("i", "<Plug>InsertTau", "τ")
    vim.keymap.set("i", "<Plug>InsertEpsilon", "ε")
    vim.keymap.set("i", "<Plug>InsertIota", "ι")
    vim.keymap.set("i", "<Plug>InsertLike", "⊲")
end

return M
