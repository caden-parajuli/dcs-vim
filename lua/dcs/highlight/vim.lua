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
---@field textprop integer

local current_error_focus = nil
---@class (exact) NavigationFocus
local current_navigation_focus = nil
---@class (exact) NavigationFocus
local new_navigation_focus = nil

--- Computes textprop extents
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

    return start_lnum, start_col, end_lnum, end_col + 1
end

function M.setup(buffer)
    vim.command("hi default link DcsComment Comment")
    vim.command("hi default link DcsKeyword Keyword")
    vim.command("hi default link DcsError Error")
    vim.command("hi default DcsNavigationFocus guifg=#cdcd00 ctermfg=yellow")
    vim.command("hi default link DcsFocusedError DcsError")
    vim.command("hi default DcsFocusedError term=underline")

    local comment_color = vim.g.dcs_comment_color
    local keyword_color = vim.g.dcs_keyword_color
    local error_color = vim.g.dcs_error_color
    local navigation_color = vim.g.dcs_navigation_color

    if comment_color then
        vim.command(string.format("hi DcsComment guifg=%s ctermfg=%s", comment_color, comment_color))
    end
    if keyword_color then
        vim.command(string.format("hi DcsKeyword guifg=%s ctermfg=%s", keyword_color, keyword_color))
    end
    if navigation_color then
        vim.command(string.format("hi DcsNavigationFocus guifg=%s ctermfg=%s", navigation_color, navigation_color))
    end
    if error_color then
        vim.command(string.format("hi DcsError guifg=%s ctermfg=%s", error_color, error_color))
    end

    vim.fn.prop_type_add("dcs_comment_closed", vim.dict{ highlight = "DcsComment" })
    vim.fn.prop_type_add("dcs_comment_open_right", vim.dict{ highlight = "DcsComment", end_incl = true })
    vim.fn.prop_type_add("dcs_comment_open_left", vim.dict{ highlight = "DcsComment", start_incl = true })
    vim.fn.prop_type_add("dcs_keyword", vim.dict{ highlight = "DcsKeyword" })
    vim.fn.prop_type_add("dcs_error", vim.dict{ highlight = "DcsError" })
    vim.fn.prop_type_add("dcs_focused_error", vim.dict{ highlight = "DcsFocusedError" })
    vim.fn.prop_type_add("dcs_navigation_focus", vim.dict{ highlight = "DcsNavigationFocus" })
end


function M.log_highlight(kind, startpos, endpos)
    debug.debug_notify(string.format("highlight %s %d-%d in %s", kind, startpos, endpos, vim.fn.expand("%")))
end

function M.rehighlight(callback)
    local message = table.concat{"rehighlight ", tostring(emacs.point()), " ", callback}
    require("dcs.process").send(message)
end


---@param buffer integer
function M.clear_highlights(buffer)
    local end_line = vim.fn.line("$")
    vim.fn.prop_clear(1, end_line)
end

---@param start_offset integer
---@param end_offset integer
function M.highlight_keyword(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    vim.fn.prop_add(start_lnum, start_col, vim.dict{
        type = "dcs_keyword",
        end_lnum = end_lnum,
        end_col = end_col,
        bufnum = buffer,
    })
end

---@param buffer integer
---@param kind string
---@param start_offset integer
---@param end_offset integer
function M.highlight_comment(buffer, kind, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    local cases = {
        ["closed"] = function()
            vim.fn.prop_add(start_lnum, start_col, vim.dict{
                type = "dcs_comment_closed",
                end_lnum = end_lnum,
                end_col = end_col,
                bufnum = buffer,
            })
        end,
        ["open-right"] = function()
            vim.fn.prop_add(start_lnum, start_col, vim.dict{
                type = "dcs_comment_open_right",
                end_lnum = end_lnum,
                end_col = end_col,
                bufnum = buffer,
            })
        end,
        ["open-left"] = function()
            vim.fn.prop_add(start_lnum, start_col, vim.dict{
                type = "dcs_comment_open_left",
                end_lnum = end_lnum,
                end_col = end_col,
                bufnum = buffer,
            })
        end,
    }

    cases[kind]()
end

--#region Error Highlighting

---@param buffer integer
---@param start_offset integer
---@param end_offset integer
function M.highlight_error(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    vim.fn.prop_add(start_lnum, start_col, vim.dict{
        type = "dcs_error",
        end_lnum = end_lnum,
        end_col = end_col,
        bufnum = buffer,
    })
end

---@param buffer integer
---@param start_offset integer
---@param end_offset integer
function M.set_error_focus(buffer, start_offset, end_offset)
    local start_lnum, start_col, end_lnum, end_col = get_ext(buffer, start_offset, end_offset)

    current_error_focus = vim.fn.prop_add(start_lnum, start_col, vim.dict{
        type = "dcs_focused_error",
        end_lnum = end_lnum,
        end_col = end_col,
        bufnum = buffer,
    })
end

---@param buffer integer
function M.clear_error_focus(buffer)
    if current_error_focus then
        vim.fn.prop_remove(vim.dict{
            id = current_error_focus,
            bufnr = buffer,
        })
        current_error_focus = nil
    end
end

--#endregion
--#region Navigation focus

---Clear the navigation focus if there is one, without rehighlighting.
---@param buffer integer
function M.clear_navigation_focus_no_rehighlighting(buffer)
    if not buffer or buffer == 0 then
        buffer = emacs.current_buffer()
    end

    if current_navigation_focus then
        vim.fn.prop_remove(vim.dict{
            id = current_error_focus,
            bufnr = buffer,
        })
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
    vim.fn.prop_add(current_navigation_focus.start_lnum, current_navigation_focus.start_col, vim.dict{
        type = "dcs_navigation_focus",
        end_lnum = current_navigation_focus.end_lnum,
        end_col = current_navigation_focus.end_col,
        bufnum = buffer,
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
