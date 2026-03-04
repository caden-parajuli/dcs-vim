local M = {}

local debug_logs = {}

function M.force_debug_notify(msg)
    if vim.notify ~= nil then
        -- Neovim
        vim.notify(msg, vim.log.levels.DEBUG, { title = "DCS Debug" })
    elseif vim.fn.popup_notification ~= nil then
        -- Vim
        local columns = vim.eval("&columns")
        vim.fn.popup_notification(
            msg,
            vim.dict({
                pos = "topright",
                col = columns - 1,
                maxwidth = math.floor(columns / 2),
            })
        )
    else
        print(msg)
    end
    debug_logs[#debug_logs + 1] = msg
end

function M.debug_notify(msg)
    if vim.g.dcs_debug then
        M.force_debug_notify(msg)
    else
        debug_logs[#debug_logs + 1] = msg
    end
end

--- Prints all recorded debug messages.
--- Has the nice benefit of making them visible from :messages, if they weren't already.
function M.print_debug_logs()
    print(table.concat(debug_logs, "\n"))
end

return M
