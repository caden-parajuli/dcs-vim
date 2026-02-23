local M = {}

--- Do nothing; used for when the backend has nothing to report
function M.dcs_noop() end

--- Do nothing; used to include info for debugging the backend
function M.dcs_comment(_) end

--- Request the backend to dump internal type-checking info to a . file in current directory
function M.dump_internal_info()
    require("dcs.process").send("dump .dcs-dump.txt")
end

return M
