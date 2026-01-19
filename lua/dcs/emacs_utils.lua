local M = {}

M.message = vim.notify

function M.point()
    return vim.fn.wordcount().cursor_chars
end

function M.goto_char(pos)
    local lnum, col = M.offset_to_line_col(pos)
    vim.fn.cursor(lnum, col)
end

function M.current_buffer()
    return vim.fn.bufnr("%")
end

function M.buffer_file_name()
    return vim.fn.expand("%")
end

--- @todo may not be fully accurate *on* multi-byte chars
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

function M.offset_to_line_col(offset)
    ---@diagnostic disable-next-line: param-type-mismatch
    local lines = vim.fn.getbufline("%", 1, "$")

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

return M
