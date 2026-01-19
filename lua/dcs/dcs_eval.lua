local M = {}

local process = require("dcs.process")
local emacs = require("dcs.emacs_utils")

function M.eval()
    process.send("eval " .. tostring(emacs.point()))
end

return M
