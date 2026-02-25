local M = {}

function M.debug_notify(msg)
    if vim.g.dcs_debug then
        if vim.notify ~= nil then
            vim.notify(msg, vim.log.levels.DEBUG, { title = "DCS Debug" })
        else
            print(msg)
        end
    end
end

return M
