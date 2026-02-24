local M = {}

local emacs = require("dcs.emacs_utils")
local highlight = require("dcs.highlight")

---List of errors we received from the backend the previous time we loaded the file (excluding parse errors and root errors)
local errors = {}
local num_errors = 0

---Print an error message about a parsing problem
---@param phase string
---@param pos integer
function M.parsing_error(phase, pos)
    emacs.message(phase .. " error")
    emacs.goto_char(pos)
end

---Given an error, record it in `errors'.
---@param buffer integer
---@param brief_msg string
---@param start_pos integer
---@param end_pos integer
---@param details string|nil
function M.record_error(buffer, brief_msg, start_pos, end_pos, details)
    local start_lnum, start_col = emacs.offset_to_line_col(buffer, start_pos)
    local end_lnum, end_col = emacs.offset_to_line_col(buffer, end_pos)

    local text = brief_msg
    if details ~= nil then
        text = text .. ":\n" .. details
    end

    num_errors = num_errors + 1
    errors[num_errors] = {
        bufnr = buffer,
        text = text,
        lnum = start_lnum,
        col = start_col,
        end_lnum = end_lnum,
        end_col = end_col,
        start_pos = start_pos,
        end_pos = end_pos,
    }
end

function M.unanchored_error(buffer, msg)
    num_errors = num_errors + 1
    errors[num_errors] = {
        bufnr = buffer,
        text = msg,
    }
end

---Highlight an undefined symbol at the given location.
function M.undefined_sym(buffer, start_pos, end_pos, var)
    M.record_error(buffer, var .. " undefined", start_pos, end_pos, nil)
    highlight.highlight_error(buffer, start_pos, end_pos)
end

---Highlight an illegal use of a datatype in its own definition, at the given extent.
function M.variance_error(buffer, start_pos, end_pos, msg)
    M.record_error(buffer, "Datatype variance issue", start_pos, end_pos, msg)
    highlight.highlight_error(buffer, start_pos, end_pos)
end

---Highlight a kinding error at the given location.
function M.arity_error(buffer, start_pos, end_pos, msg)
    M.record_error(buffer, "Arity error for type expression", start_pos, end_pos, msg)
    highlight.highlight_error(buffer, start_pos, end_pos)
end

---Highlight a typing error at the given location.
function M.type_error(buffer, start_pos, end_pos, msg)
    M.record_error(buffer, "Type error", start_pos, end_pos, msg)
    highlight.highlight_error(buffer, start_pos, end_pos)
end

---Highlight an error related to importing files, at the given location.
function M.import_error(buffer, start_pos, end_pos, msg)
    M.record_error(buffer, "Import error", start_pos, end_pos, msg)
    highlight.highlight_error(buffer, start_pos, end_pos)
end

function M.root_error(buffer, msg)
    M.unanchored_error(buffer, msg)
end

---Clear any errors received from the backend the previous time we loaded the file.
function M.clear_errors()
    errors = {}
    num_errors = 0
end

function M.highlight_errors()
    for i = 1, num_errors do
        highlight.highlight_error(0, errors[i].start_pos, errors[i].end_pos)
    end
end


local populate_quickfix
if vim.api ~= nil then
    populate_quickfix = function ()
        vim.fn.setqflist(errors, "r")
    end
else
    populate_quickfix = function ()
        local qf_errors = {}
        for i=1,num_errors do
            qf_errors[i] = vim.dict(errors[i])
        end

        vim.fn.setqflist(vim.list(qf_errors), "r")
    end
end


local function sort_errors()
    table.sort(errors, function (e1, e2)
        return e1.start_pos == nil or e1.start_pos < e2.start_pos
    end)
end

---If there were errors the last time we loaded the file, set up the quickfix list with these
function M.create_error_buffer()
    sort_errors()
    populate_quickfix()

    if num_errors > 1 then
        vim.fn.execute("copen")
    end
end


return M
