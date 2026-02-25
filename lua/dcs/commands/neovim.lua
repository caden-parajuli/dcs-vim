local shared = require("dcs.commands.shared")

local M = {}

---@param opts vim.api.keyset.create_user_command.command_args
function M.handler(opts)
    local command = opts.fargs[1]
    if command ~= nil then
        local f = shared.commands[command]
        if f ~= nil then
            return f()
        end
    end
end

local function complete(ArgLead, CmdLine, CursorPos)
    local commands = {}
    local n = 1
    for k,v in pairs(shared.commands) do
        commands[n] = k
        n = n + 1
    end
    return commands
end

function M.setup(buffer)
    vim.api.nvim_buf_create_user_command(buffer, "Dcs", M.handler, { nargs = 1, complete = complete })
end

return M
