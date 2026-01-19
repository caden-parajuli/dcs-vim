-- Neovim comes with LPeg. Vim may or may not have it.
if vim.lpeg ~= nil or pcall(require, "lpeg") then
    return require("dcs.lisp.parser.with_lpeg")
else
    return require("dcs.lisp.parser.freestanding")
end

