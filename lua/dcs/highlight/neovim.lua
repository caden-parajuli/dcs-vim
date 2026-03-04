local M = {}

local debug = require("dcs.debug")
local emacs = require("dcs.emacs_utils")

---@class (exact) NavigationFocus
---@field start_offset integer
---@field start_lnum integer
---@field start_col integer
---@field end_offset integer
---@field end_lnum integer
---@field end_col integer
---@field extmark integer

local namespace = vim.api.nvim_create_namespace("dcs")

local current_error_focus = nil
---@class (exact) NavigationFocus
local current_navigation_focus = nil
---@class (e"dcs.process.process"ionFocus
local new_navigation_focus = nil

--- Computes the extmark extents.
--- Extmarks use a different position scheme since they are between characters
---@param buffer integer
---@param start_offset integer
---@param end_offset integer
---@return integer start_lnum
---@return integer start_col
---@return integer end_lnum
---@return integer end_col
local function get_ext(buffer, start_offset, end_offset)
    local start_lnum, start_col = emacs.offset_to_line_col(buffer, start_offset)
    local end_lnum, end_col = emacs.offset_to_line_col(buffer, end_offset)

    return start_lnum - 1, start_col - 1, end_lnum - 1, end_col
end

function M.setup(buffer)
    vim.api.nvim_set_hl_ns(namespace)

    local comment_color = vim.g.dcs_comment_color
    local keyword_color = vim.g.dcs_keyword_color
    local error_color = vim.g.dcs_error_color
    local navigation_color = vim.g.dcs_navigation_color

    if comment_color then
        vim.api.nvim_set_hl(namespace, "DcsComment", { fg = comment_color })
    end
    if keyword_color then
        vim.api.nvim_set_hl(namespace, "DcsKeyword", { fg = keyword_color })
    end
    if navigation_color then
        vim.api.nvim_set_hl(namespace, "DcsNavigationFocus", { fg = navigation_color })
    end
    if error_color then
        vim.api.nvim_set_hl(namespace, "DcsError", { fg = error_color })
        vim.api.nvim_set_hl(namespace, "DcsFocusedError", { fg = error_color, underline = true })
    end

    vim.api.nvim_set_hl(namespace, "DcsComment", { default = true, link = "Comment" })
    vim.api.nvim_set_hl(namespace, "DcsKeyword", { default = true, link = "Keyword" })
    vim.api.nvim_set_hl(namespace, "DcsError", { default = true, link = "Error" })
    vim.api.nvim_set_hl(namespace, "DcsNavigationFocus", { default = true, fg = "#cdcd00" })

    local error_hl = vim.api.nvim_get_hl(0, { name = "Error" })
    vim.api.nvim_set_hl(namespace, "DcsFocusedError", { default = true, standout = true, fg = error_hl.fg, bg = error_hl.bg })
end

function M.log_highlight(kind, startpos, endpos)
    debug.debug_notify(string.format("highlight %s %d %d in %s", kind, startpos, endpos, vim.fn.expand("%")))
end

function M.rehighlight(callback)
    require("dcs.process").send(table.concat { "rehighlight ", tostring(emacs.point()), " ", callback })
end

---@param buffer integer
function M.clear_highlights(buffer)
    vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
end

---@param start_offset integer
---@param end_offset integer
function M.highlight_keyword(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
        end_line = end_lnum,
        end_col = end_col,
        hl_group = "DcsKeyword",
    })
    vim.api.nvim_set_hl_ns(namespace)
end

---@param buffer integer
---@param kind string
---@param start_offset integer
---@param end_offset integer
function M.highlight_comment(buffer, kind, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    local cases = {
        ["closed"] = function()
            vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
                end_line = end_lnum,
                end_col = end_col,
                hl_group = "DcsComment",
            })
        end,
        ["open-right"] = function()
            vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
                end_col = end_col,
                end_right_gravity = true,
                hl_group = "DcsComment",
            })
        end,
        ["open-left"] = function()
            vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
                end_col = end_col,
                right_gravity = false,
                hl_group = "DcsComment",
            })
        end
    }

    return cases[kind]()
end

--#region Error Highlighting

---@param buffer integer
---@param start_offset integer
---@param end_offset integer
function M.highlight_error(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
        end_line = end_lnum,
        end_col = end_col,
        hl_group = "DcsError",
    })
end

---@param buffer integer
---@param start_offset integer
---@param end_offset integer
function M.set_error_focus(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    current_error_focus = vim.api.nvim_buf_set_extmark(buffer, namespace, start_lnum, start_col, {
        end_line = end_lnum,
        end_col = end_col,
        hl_group = "DcsFocusedError",
    })
end

---@param buffer integer
function M.clear_error_focus(buffer)
    if current_error_focus then
        vim.api.nvim_buf_del_extmark(buffer, namespace, current_error_focus)
        current_error_focus = nil
    end
end

--#endregion
--#region Navigation focus

---Clear the navigation focus if there is one, without rehighlighting.
---@param buffer integer
function M.clear_navigation_focus_no_rehighlighting(buffer)
    if not buffer then
        buffer = 0
    end
    if current_navigation_focus then
        vim.api.nvim_buf_del_extmark(buffer, namespace, current_navigation_focus.extmark)
        current_error_focus = nil
    end
end

---Clear the navigation focus if there is one, requesting the backend to issue the callback, given as a string.
---@param buffer integer
---@param callback string
function M.clear_navigation_focus(buffer, callback)
    M.clear_navigation_focus_no_rehighlighting(buffer)

    M.rehighlight(callback)
end

---Clear the navigation focus if there is one, with no callback for the backend to issue.
---@param buffer integer
function M.clear_navigation_focus_no_continuation(buffer)
    M.clear_navigation_focus(buffer, "(dcs-mode-noop)")
end

---@param buffer integer
function M.set_navigation_focus(buffer, start_pos, end_pos)
    if start_pos > end_pos then
        M.set_navigation_focus(buffer, end_pos, start_pos)
    end

    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_pos, end_pos)
    new_navigation_focus = {
        start_offset = start_pos,
        start_lnum = start_lnum,
        start_col = start_col,
        end_offset = end_pos,
        end_lnum = end_lnum,
        end_col = end_col
    }
    M.clear_navigation_focus(buffer, "(dcs-finish-set-navigation-focus)")
end

---Will be issued by backend to complete processing after rehighlighting is done
---@param buffer any
function M.finish_set_navigation_focus(buffer)
    debug.debug_notify("entering dcs-finish-set-navigation-focus with buffer " .. vim.fn.bufname(buffer))
    require("dcs.errors").highlight_errors()
    current_navigation_focus = new_navigation_focus

    if current_navigation_focus == nil then
        return
    end
    current_navigation_focus.extmark = vim.api.nvim_buf_set_extmark(buffer, namespace,
        current_navigation_focus.start_lnum, current_navigation_focus.start_col, {
            end_line = current_navigation_focus.end_lnum,
            end_col = current_navigation_focus.end_col,
            --- @todo fix the hl_group
            hl_group = "DcsNavigationFocus",
        })
end

---Return true/false depending on whether or not point is in the extent under navigation focus.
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
