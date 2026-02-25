local M = {}

local emacs = require("dcs.emacs_utils")
local commands = require("dcs.dcs_commands")
local highlight = require("dcs.highlight")
local info = require("dcs.info")
local errors = require("dcs.errors")
local struct_edit = require("dcs.struct_edit")
local inspect = require("dcs.inspect")
local extents = require("dcs.term_extents")
local lookup_sym = require("dcs.lookup_sym")

local function with_buffer(buffer, fun)
    return function(...)
        fun(buffer, ...)
    end
end

---Create an environment for the Lisp evaluator.
---Some of these symbols are likely unnecessary.
---@param buffer integer
---@return table
function M.base_env(buffer)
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
        ["list"] = emacs.list,
        ["cons"] = emacs.cons,
        ["car"] = emacs.car,
        ["cdr"] = emacs.cdr,
        ["cadr"] = emacs.cadr,
        ["message"] = emacs.message,
        ["dcs-mode-noop"] = commands.dcs_noop,
        ["dcs-mode-comment"] = commands.dcs_comment,
        ["progn"] = function(...)
            local arg = { ... }
            return arg[#arg] -- LISP is strict
        end,

        ["dcs-mode-highlight-comment"] = with_buffer(buffer, highlight.highlight_comment),
        ["dcs-mode-highlight-keyword"] = with_buffer(buffer, highlight.highlight_keyword),
        ["dcs-mode-highlight-error"] = with_buffer(buffer, highlight.highlight_error),
        ["dcs-finish-set-navigation-focus"] = with_buffer(buffer, highlight.finish_set_navigation_focus),

        ["dcs-info-at-point"] = info.info_at_point,

        ["dcs-mode-root-error"] = with_buffer(buffer, errors.root_error),
        ["dcs-mode-undefined-sym"] = with_buffer(buffer, errors.undefined_sym),
        ["dcs-mode-variance-error"] = with_buffer(buffer, errors.variance_error),
        ["dcs-mode-arity-error"] = with_buffer(buffer, errors.arity_error),
        ["dcs-mode-type-error"] = with_buffer(buffer, errors.type_error),
        ["dcs-mode-import-error"] = with_buffer(buffer, errors.import_error),
        ["dcs-mode-parsing-error"] = errors.parsing_error,

        ["dcs-mode-finish-init"] = with_buffer(buffer, struct_edit.finish_init),

        ["dcs-mode-inspect"] = inspect.inspect,

        ["dcs-mode-set-current-extents"] = extents.set_current_extents,

        ["dcs-mode-jump-to-pos-in-file"] = lookup_sym.jump_to_pos_in_file,
    }
end

return M
