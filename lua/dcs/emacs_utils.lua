local M = {}

if vim.notify ~= nil then
    -- M.message = vim.notify
    M.message = print
else
    M.message = print
end

function M.point()
    return vim.fn.wordcount().cursor_chars
end

function M.goto_char(pos)
    local lnum, col = M.offset_to_line_col(M.current_buffer(), pos)
    vim.fn.cursor(lnum, col)
end

function M.current_buffer()
    return vim.fn.bufnr("%")
end

function M.buffer_file_name()
    return vim.fn.expand("%")
end

function M.line_col_to_offset(lnum, c)
    ---@diagnostic disable-next-line: param-type-mismatch
    local lines = vim.fn.getbufline("%", 1, "$")
    local line_offset = 0
    for l, line in ipairs(lines) do
        local len = vim.fn.strcharlen(line)

        if l == lnum then
            local col_offset = vim.fn.charidx(line, c - 1) + 1

            return line_offset + col_offset
        end

        -- need + 1 for newline
        line_offset = line_offset + len + 1
    end

    return 0
end

function M.offset_to_line_col(buffer, offset)
    ---@diagnostic disable-next-line: param-type-mismatch
    local lines = vim.fn.getbufline(buffer, 1, "$")

    local line_offset = 0
    for l, line in ipairs(lines) do
        local len = vim.fn.strcharlen(line)

        if line_offset + len >= offset then
            local col_offset = offset - line_offset

            return l, vim.fn.byteidx(line, col_offset - 1) + 1
        end

        -- need + 1 for newline
        line_offset = line_offset + len + 1
    end

    return 0,0
end

function M.list(...)
    return {...}
end

if vim.api then
    function M.insert(str)
        vim.api.nvim_put(vim.split(str, "\n"), "l", false, false)
    end
else
    function M.insert(str)
        vim.g.dcs_insert_str = str
        vim.cmd("put =b:dcs_insert_str")
    end
end

return M
