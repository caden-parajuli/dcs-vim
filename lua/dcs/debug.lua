local M = {}

function M.debug_notify(msg)
    if require("dcs.config").config.debug then
        if vim.notify ~= nil then
            vim.notify(msg, vim.log.levels.DEBUG, { title = "DCS Debug" })
        else
            print(msg)
        end
    end
end

return M
