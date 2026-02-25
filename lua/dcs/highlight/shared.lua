local M = {}

--- Computes the extmark extents.
--- Extmarks use a different position scheme since they are between characters
---@param buffer integer
---@param start_offset integer
---@param end_offset integer
---@return integer start_lnum
---@return integer start_col
---@return integer end_lnum
---@return integer end_col
function M.get_ext(buffer, start_offset, end_offset)
    local emacs = require("dcs.emacs_utils")
    local start_lnum, start_col = emacs.offset_to_line_col(buffer, start_offset)
    local end_lnum, end_col = emacs.offset_to_line_col(buffer, end_offset)

    return start_lnum - 1, start_col - 1, end_lnum - 1, end_col
end

return M
