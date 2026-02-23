local M = {}

local emacs = require("dcs.emacs_utils")
local errors = require("dcs.errors")

M.in_struct_edit = false

function M.try_send_init()
    vim.fn.execute("w")
    require("dcs.process").send("init " .. emacs.buffer_file_name())
end

function M.struct_edit()
    emacs.message("Entering structured editing")
    require("dcs.highlight").clear_highlights(0)
    require("dcs.errors").clear_errors()
    M.try_send_init()

    --- @todo use an autocmd to switch to free edit on BufModified
end

function M.finish_init()
    M.in_struct_edit = true
    errors.create_error_buffer()
end

---dcs, begin free editing
function M.free_edit(suppress_message)
    if not suppress_message then
        emacs.message("Resuming free editing")
    end
    M.in_struct_edit = false

    --- @todo remove the autocmd

    require("dcs.highlight").clear_error_focus(0)
    require("dcs.highlight").clear_navigation_focus_no_rehighlighting(0)
end

function M.toggle_struct_edit()
    if M.in_struct_edit then
        M.free_edit(false)
    else
        M.struct_edit()
    end
end


return M
