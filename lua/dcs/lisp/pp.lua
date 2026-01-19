local M = {}

--- @return string
function M.pPrint(t)
    if type(t) == "number" then
        return tostring(t)

    elseif type(t) == "string" then
        return "\"" .. t .. "\""

    elseif t.t == "Symbol" then
        return t.value

    elseif t.t == "Pair" then
        return string.format("(%s . %s)", M.pPrint(t[1]), M.pPrint(t[2]))

    elseif t.t == "Call" then
        local fstr = "("

        local list = {}
        local list_len = #t
        for i, elem in ipairs(t) do
            list[i] = M.pPrint(elem)
            if i < list_len then
                fstr = fstr .. "%s "
            else
                fstr = fstr .. "%s)"
            end
        end

        return string.format(fstr, unpack(list))

    elseif t.t == "Error" then
        return string.format("ERR\"%s\"", t.value)
    else
        return "BadSyntaxConstruct"
    end
end

return M
