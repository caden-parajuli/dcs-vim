local M = {}

local env = require("dcs.lisp.env")
local pp = require("dcs.lisp.pp")

function M.setup(buffer, process)
    M.process = process
    M.env = env.base_env(buffer, M.process)
    M.setup = function() end
end

function M.eval(buffer, process, t)
    M.setup(buffer, process)

    if t == nil then
        return nil
    elseif type(t) == "number" or type(t) == "string" then
        return t
    elseif t.t == "Symbol" then
        return M.env[t.value]
    elseif t.t == "Pair" then
        return {
            M.eval(buffer, process, t[1]),
            M.eval(buffer, process, t[2])
        }
    elseif t.t == "Call" then
        local f = M.eval(buffer, process, t[1])

        local args = {}
        for i, arg in ipairs(t) do
            if i > 1 then
                args[i - 1] = M.eval(buffer, process, arg)
            end
        end

        if f == nil then
            require("dcs.emacs_utils").message(string.format("Function not defined: %s", pp.pPrint(t[1])))
            return nil
        end

        return f(unpack(args))
    end
end

return M
