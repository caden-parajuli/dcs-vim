local M = {}

local debug_logs = {}

function M.debug_notify(msg)
    if vim.g.dcs_debug then
        if vim.notify ~= nil then
            vim.notify(msg, vim.log.levels.DEBUG, { title = "DCS Debug" })
        elseif vim.fn.popup_notification ~= nil then
            vim.fn.popup_notification(msg, vim.dict({ pos = "topright", col = vim.eval("&columns") - 1, maxwidth = 80 }))
        else
            print(msg)
        end
    end
    debug_logs[#debug_logs + 1] = msg
end

--- Prints all recorded debug messages.
--- Has the nice benefit of making them visible from :messages, if they weren't already.
function M.print_debug_logs()
    print(table.concat(debug_logs, "\n"))
end

return M
