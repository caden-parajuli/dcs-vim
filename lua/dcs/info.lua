local M = {}

local highlight = require("dcs.highlight")
local emacs = require("dcs.emacs_utils")

function M.show_type_info()
    local process = require("dcs.process")

    if highlight.point_in_navigation_focusp() then
        local sp, ep = highlight.extent_of_navigation_focus()
        process.send(string.format("type-info %d %d", sp, ep))
    else
        highlight.clear_navigation_focus(0, "(dcs-info-at-point)")
    end
end

function M.info_at_point()
    require("dcs.process").send("info " .. tostring(emacs.point()))
end

return M
