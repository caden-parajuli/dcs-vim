local M = {}

local emacs = require("dcs.emacs_utils")

function M.buffer_name()
    return table.concat {
        "[dcs-inspect-",
        emacs.buffer_file_name(),
        "]"
    }
end

function M.buffer()
    local name = M.buffer_name()
    local number = vim.fn.bufnr(name, true)
    return number
end

function M.toggle_buffer()
    local buffer = M.buffer()
    local window = vim.fn.bufwinid(buffer)

    if window == -1 then
        -- No window associated with inspect buffer
        vim.fn.execute("setlocal splitbelow")
        vim.fn.execute(string.format("sview +b%d", buffer))
    else
        vim.fn.execute(string.format("close %d", window))
    end
end

function M.inspect(str)
    local start_win = vim.fn.win_getid()
    local buffer = M.buffer()
    vim.fn.bufload(buffer)

    local window = vim.fn.bufwinid(buffer)

    if window == -1 then
        vim.fn.execute("setlocal splitbelow")
        vim.fn.execute(string.format("sview +b%d", buffer))

        window = vim.fn.bufwinid(buffer)
        vim.fn.win_gotoid(start_win)
    end

    vim.fn.win_execute(window, "1,$d")

    -- Insert in buffer
    vim.g.dcs_inspect_str = str
    vim.fn.win_execute(window, "put =g:dcs_inspect_str")
    vim.fn.win_execute(window, "setlocal nomodified")

    local numlines = vim.fn.getbufinfo(buffer)[1].linecount
    vim.fn.win_execute(window, string.format("resize %d", numlines + 1))
end

return M
