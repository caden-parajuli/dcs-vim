local emacs = require("dcs.emacs_utils")
local term_extents = require("dcs.term_extents")
local struct_edit = require("dcs.struct_edit")
local dcs_commands = require("dcs.dcs_commands")
local lookup_sym = require("dcs.lookup_sym")
local info = require("dcs.info")
local highlight = require("dcs.highlight")

local M = {}

---@param f function
---@return function
local function only_in_struct_edit(f)
    return function()
        if struct_edit.in_struct_edit then f() else emacs.message("Command must be run in struct edit mode") end
    end
end

local function to_haskell_interactive(outdir)
    if outdir == nil then
        outdir = vim.fn.input("Output directory: ", vim.fn.getcwd() .. "/", "dir")
    end

    require("dcs.to_haskell").to_haskell(outdir)
end

M.commands = {
    -- Process
    ["startProcess"] = function() require("dcs.process").start_process(emacs.current_buffer()) end,

    -- Struct edit
    ["structEdit"] = struct_edit.struct_edit,
    ["toggleStructEdit"] = struct_edit.toggle_struct_edit,
    ["freeEdit"] = only_in_struct_edit(struct_edit.free_edit),

    -- Extents
    ["clearExtents"] = term_extents.clear_current_extents,
    ["nextAnchorStart"] = only_in_struct_edit(term_extents.next_extent_anchor_start),
    ["nextAnchorEnd"] = only_in_struct_edit(term_extents.next_extent_anchor_end),
    ["clearNavigation"] = only_in_struct_edit(highlight.clear_navigation_focus_no_continuation),

    -- Errors
    ["selectErrorBuffer"] = function()
        require("dcs.errors").highlight_errors()
        vim.fn.execute("copen")
    end,
    ["nextError"] = function() vim.fn.execute("cnext") end,
    ["prevError"] = function() vim.fn.execute("cprev") end,

    ["typeInfo"] = only_in_struct_edit(info.show_type_info),
    ["lookupSym"] = only_in_struct_edit(lookup_sym.lookup_sym_at_point),

    ["toHaskell"] = only_in_struct_edit(to_haskell_interactive),
    ["eval"] = only_in_struct_edit(dcs_commands.eval),
    ["dump"] = dcs_commands.dump_internal_info,
    ["printDebugLogs"] = require("dcs.debug").print_debug_logs,
}

return M
