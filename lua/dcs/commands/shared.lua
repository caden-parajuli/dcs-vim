local emacs = require("dcs.emacs_utils")
local term_extents = require("dcs.term_extents")
local struct_edit = require("dcs.struct_edit")

local M = {}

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
    ["freeEdit"] = struct_edit.free_edit,

    -- Extents
    ["clearExtents"] = term_extents.clear_current_extents,
    ["nextExtentAnchorStart"] = term_extents.next_extent_anchor_start,
    ["nextExtentAnchorEnd"] = term_extents.next_extent_anchor_end,

    -- Errors
    ["selectErrorBuffer"] = function()
        require("dcs.errors").highlight_errors()
        vim.fn.execute("copen")
    end,
    ["nextError"] = function() vim.fn.execute("cnext") end,
    ["prevError"] = function() vim.fn.execute("cprev") end,

    ["toHaskell"] = to_haskell_interactive,
    ["lookupSym"] = require("dcs.lookup_sym").lookup_sym_at_point,
    ["eval"] = require("dcs.dcs_commands").eval,
    ["dump"] = require("dcs.dcs_commands").dump_internal_info,
}

---@param opts vim.api.keyset.create_user_command.command_args
function M.handler(opts)
    local command = opts.fargs[1]
    if command ~= nil then
        local f = M.commands[command]
        if f ~= nil then
            return f()
        end
    end
end

return M
