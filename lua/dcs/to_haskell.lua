local M = {}

local process = require("dcs.process")

function M.to_haskell(output_dir)
    process.send("to-haskell " .. output_dir)
end

return M
