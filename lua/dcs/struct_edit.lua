local M = {}

local emacs = require("dcs.emacs_utils")
local errors = require("dcs.errors")

--- Helper command to exit structured editing mode before any change to the buffer
function M.exit_struct_edit_before_change(_, _)
    M.free_edit()
end

function M.try_send_init()
    vim.fn.execute("w")
    require("dcs.process").send("init " .. emacs.buffer_file_name())
end

function M.struct_edit()
    emacs.message("Entering structured editing")
    --- @todo this stuff
    --   (dcs-mode-update-modeline t)
    require("dcs.highlight").clear_highlights(0)
    --   (dcs-mode-clear-errors)
    M.try_send_init()
    --   (use-local-map dcs-mode-struct-edit-map)
    --   (add-hook 'before-change-functions
    --             #'dcs-mode-exit-struct-edit-before-change
    --             nil t))
end

function M.finish_init()
    errors.create_error_buffer()
end

---dcs, begin free editing
function M.free_edit(suppress_message)
    if not suppress_message then
        emacs.message("Resuming free editing")
    end
    --   (dcs-mode-update-modeline nil)
    --   (use-local-map dcs-mode-free-edit-map)
    --   (remove-hook 'before-change-functions
    --                #'dcs-mode-exit-struct-edit-before-change)
    require("dcs.highlight").clear_error_focus(0)
    require("dcs.highlight").clear_navigation_focus_no_rehighlighting(0)
end

-- (defun dcs-mode-update-modeline(is-struct-edit)
--   "Helper function to update the modeline depending on whether we are in structured editing mode or free editing mode"
--   (setq mode-name (if is-struct-edit "dcs!" "dcs"))
--   (force-mode-line-update))
--

return M
