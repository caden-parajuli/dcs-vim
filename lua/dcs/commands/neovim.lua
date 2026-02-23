local shared = require("dcs.commands.shared")

local M = {}

local function complete(ArgLead, CmdLine, CursorPos)
    local commands = {}
    local n = 1
    for k,v in pairs(shared.commands) do
        commands[n] = k
        n = n + 1
    end
    return commands
end

function M.setup()
    vim.api.nvim_create_user_command("Dcs", shared.handler, { nargs = 1, complete = complete })
end

return M
