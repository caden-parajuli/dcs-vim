local M = {}

M._callbacks = { n = 0 }

function M.set(modes, from, to)
    if type(to) == "function" then
        M._callbacks[M._callbacks.n + 1] = to
        M._callbacks.n = M._callbacks.n + 1
        to = string.format([[<CMD>lua require("dcs.keymap")._callbacks[%d]()<CR>]], M._callbacks.n)
    end
    if type(modes) == "string" then
        vim.command(string.format("%snoremap %s %s", modes, from, to))
    else
        --- @todo only do one map for {'n', 'v'}.
        for _, mode in ipairs(modes) do
            vim.command(string.format("%snoremap %s %s", mode, from, to))
        end
    end
end

return M
