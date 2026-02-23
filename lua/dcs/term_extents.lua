local emacs = require("dcs.emacs_utils")
local highlight = require("dcs.highlight")

local M = {}

local default_extents = nil
-- local default_extents = {
--     which = nil,
--     startpos = nil,
--     index = nil,
--     endposs = {},
-- }

M.current_extents = default_extents

--- Clear the current term extents.
function M.clear_current_extents()
    M.current_extents = default_extents
end

--- Set the starting position of the currently displayed extent to be the given one, and allow user to cycle through the list of ending positions
--- Called by backend
function M.set_current_extents(startpos, endposs, which)
    M.current_extents = {
        which = which,
        startpos = startpos,
        index = 1,
        endposs = endposs,
    }

    M.show_next(which)
end

--- Request the extents for the term, anchored at the starting or ending position depending on which (should be string True or False).
function M.request_extents(pos, which)
    require("dcs.process").send(table.concat{
        "extents ",
        tostring(pos),
        " ",
        which
    })
end

--- Show the next of the current extents, requesting these from the backend if needed.
function M.show_next(which)
    if M.current_extents == default_extents then
        return M.request_extents(emacs.point(), which)
    end

    local whichp = M.current_extents.which
    local sp = M.current_extents.startpos
    local i = M.current_extents.index
    local eps = M.current_extents.endposs

    if eps == nil or eps[1] == nil then
        emacs.message("no extents")
    else
        local l = #eps
        local nexti = i + 1 <= l and i + 1 or 1
        local previ = i - 1 > 0 and i - 1 or l

        if emacs.point() ~= sp then
            -- point moved
            return M.request_extents(emacs.point(), which)
        end

        if which == whichp then
            -- same anchor type
            M.current_extents = {
                which = which,
                startpos = sp,
                index = nexti,
                endposs = eps,
            }
            return highlight.set_navigation_focus(emacs.current_buffer(), sp, eps[i])
        else
            -- different anchor type
            emacs.goto_char(eps[previ])
            return M.request_extents(emacs.point(), which)
        end
    end
end

function M.next_extent_anchor_start()
    M.show_next("True")
end

function M.next_extent_anchor_end()
    M.show_next("False")
end

return M
