local M = {}

local emacs = require("dcs.emacs_utils")
local commands = require("dcs.dcs_commands")
local highlight = require("dcs.highlight")
local info = require("dcs.info")
local errors = require("dcs.errors")
local struct_edit = require("dcs.struct_edit")

function M.base_env(buffer, process)
    return {
        ["+"] = function(a, b) return a + b end,
        ["-"] = function(a, b) return a - b end,
        ["*"] = function(a, b) return a * b end,
        ["/"] = function(a, b) return a / b end,
        ["<"] = function(a, b) return a < b end,
        [">"] = function(a, b) return a > b end,
        ["<="] = function(a, b) return a <= b end,
        [">="] = function(a, b) return a >= b end,
        ["="] = function(a, b) return a == b end,
        ["message"] = emacs.message,
        ["dcs-mode-noop"] = commands.dcs_noop,
        ["dcs-mode-comment"] = commands.dcs_comment,
        ["progn"] = function() return arg[#arg] end, -- LISP is strict

        ["dcs-mode-highlight-comment"] = function(kind, start, ending)
            highlight.highlight_comment(buffer, kind, start, ending)
        end,
        ["dcs-mode-highlight-keyword"] = highlight.highlight_keyword,
        ["dcs-mode-highlight-error"] = function(start, ending)
            highlight.highlight_error(buffer, start, ending)
        end,

        ["dcs-info-at-point"] = info.info_at_point,

        ["dcs-mode-root-error"] = errors.root_error,
        ["dcs-mode-undefined-sym"] = errors.undefined_sym,
        ["dcs-mode-variance-error"] = errors.variance_error,
        ["dcs-mode-arity-error"] = errors.arity_error,
        ["dcs-mode-type-error"] = errors.type_error,
        ["dcs-mode-import-error"] = errors.import_error,
        ["dcs-mode-finish-init"] = struct_edit.finish_init,
    }
end

return M
