local shared = require("dcs.commands.shared")

local M = {}

function M.handler(args)
    local args_list = {}
    local n = 1
    for arg in string.gmatch(args, "[^%s]+") do
        args_list[n] = arg
        n = n + 1
    end

    local command = args_list[1]
    if command ~= nil then
        local f = shared.commands[command]
        if f ~= nil then
            f(unpack(args_list, 2))
        end
    end
end

function M.complete(ArgLead, CmdLine, CursorPos)
    local commands = {}
    local n = 1
    for k,v in pairs(shared.commands) do
        commands[n] = k
        n = n + 1
    end
    return table.concat(commands, "\n")
end

function M.setup(buffer)
    vim.fn.execute([[
        function DcsCommandComplete(ArgLead, CmdLine, CursorPos)
          return luaeval('require("dcs.commands").complete(_A.Arg, _A.Cmd, _A.Cursor)', {'Arg':a:ArgLead, 'Cmd':a:CmdLine, 'Cursor':a:CursorPos})
	      endfunction
        command -nargs=1 -bar -buffer -complete=custom,DcsCommandComplete Dcs lua require("dcs.commands").handler(vim.eval("'<args>'"))
    ]])
end

return M
