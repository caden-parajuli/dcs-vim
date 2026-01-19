local M = {}

local lpeg

-- Neovim comes with LPeg. Vim may or may not have it.
if vim.lpeg ~= nil then
    lpeg = vim.lpeg
elseif pcall(require, "lpeg") then
    lpeg = require("lpeg")
else
    return require("dcs.lisp.parser_freestanding")
end

local escapes = {
    ["\""] = "\"",
    ["n"] = "\n",
    ["\\"] = "\\",
    ["r"] = "\r",
    ["t"] = "\t",
    ["b"] = "\b",
    ["s"] = " ",
    ["v"] = "\v",
    ["f"] = "\f",
    ["e"] = "\x1b",
    ["d"] = "\x7f",
}

local EscapeSubs = lpeg.P(false)
for code, escape in pairs(escapes) do
    EscapeSubs = EscapeSubs + (lpeg.P("\\" .. code) / escape)
end

local Space = lpeg.S(" \n\t") ^ 0
local Digit = lpeg.R("09")
local Number = lpeg.C(lpeg.P "-" ^ -1 * lpeg.R("09") ^ 1) * Space
local Open = "(" * Space
local Close = ")" * Space
local Dot = "." * Space

local Letter = lpeg.R("az") + lpeg.R("AZ") + lpeg.S("-_+/*=<>")
local Symbol = lpeg.C(Letter * (Letter + Digit) ^ 0) * Space

local Quote = lpeg.P("\"")
local String = Quote * lpeg.Cs((EscapeSubs + (1 - Quote)) ^ 0) * Quote * Space

local makeSymbol = function(sym)
    return { t = "Symbol", value = sym }
end

local makePair = function(tree)
    tree.t = "Pair"
    return tree
end

local makeCall = function(tree)
    tree.t = "Call"
    return tree
end

local V = lpeg.V
local Sexp, Atom = V "Sexp", V "Atom"
local G = lpeg.P { "Sexp",
    Sexp =
        Atom
        + (lpeg.Ct(Open * Sexp * Dot * Sexp * Close) / makePair)
        + (lpeg.Ct(Open * Sexp ^ 1 * Close) / makeCall),
    Atom =
        String
        + (Symbol / makeSymbol)
        + (Number / tonumber),
}


--- @param expr string
function M.parse(expr)
    local ast = lpeg.match(G, expr)
    return ast
end

return M
