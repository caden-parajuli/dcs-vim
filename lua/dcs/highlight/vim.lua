local M = {}

local debug = require("dcs.debug")
local emacs = require("dcs.emacs_utils")

local namespace = vim.api.nvim_create_namespace("dcs")

local current_error_focus = nil

---@class (exact) NavigationFocus
local current_navigation_focus = nil
---@class (exact) NavigationFocus
local new_navigation_focus = nil


function M.log_highlight(kind, startpos, endpos)
    debug.debug_notify(string.format("highlight %s %d %d in %s", kind, startpos, endpos, vim.fn.expand("%")))
end

function M.rehighlight(callback)
    require("dcs.process").send(table.concat{"rehighlight ", tostring(emacs.point()), " ", callback})
end

--- @todo Implement Vim version of all of this with text properties


-- ---Clear the navigation focus if there is one, requesting the backend to issue the callback, given as a string.
-- ---@param buffer integer
-- ---@param callback string
-- function M.clear_navigation_focus(buffer, callback)
--     M.clear_navigation_focus_no_rehighlighting(buffer)
--
--     M.rehighlight(callback)
-- end

-- ---Clear the navigation focus if there is one, with no callback for the backend to issue.
-- ---@param buffer integer
-- function M.clear_navigation_focus_no_continuation(buffer)
--     M.clear_navigation_focus(buffer, "(dcs-mode-noop)")
-- end

-- ---@param buffer integer
-- function M.set_navigation_focus(buffer, start_pos, end_pos)
--     if start_pos > end_pos then
--         M.set_navigation_focus(buffer, end_pos, start_pos)
--     end
--
--     local start_lnum, start_col, end_lnum, end_col = get_ext(start_pos, end_pos)
--     new_navigation_focus = {
--         start_offset = start_pos,
--         start_lnum = start_lnum,
--         start_col = start_col,
--         end_offset = end_pos,
--         end_lnum = end_lnum,
--         end_col = end_col,
--     }
--     M.clear_navigation_focus(buffer, "(dcs-finish-set-navigation-focus)")
-- end

---Return t/nil depending on whether or not point is in the extent under navigation focus.
---@return boolean
function M.point_in_navigation_focusp()
    if current_navigation_focus == nil then
        return false
    end

    local sp = current_navigation_focus.start_offset
    local ep = current_navigation_focus.end_offset
    local point = emacs.point()
    return point >= sp and point <= ep
end

---@return integer|nil start_offset
---@return integer|nil end_offset
function M.extent_of_navigation_focus()
    if current_navigation_focus then
        return current_navigation_focus.start_offset, current_navigation_focus.end_offset
    end
end

--#endregion

return M
