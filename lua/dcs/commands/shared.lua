local M = {}

local function to_haskell_interactive(outdir)
    if outdir == nil then
        outdir = vim.fn.input("Output directory: ", vim.fn.getcwd() .. "/", "dir")
    end

    require("dcs.to_haskell").to_haskell(outdir)
end

M.commands = {
    ["toHaskell"] = to_haskell_interactive,
    ["lookupSym"] = require("dcs.lookup_sym").lookup_sym_at_point,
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
