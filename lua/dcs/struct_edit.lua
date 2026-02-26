local M = {}

local emacs = require("dcs.emacs_utils")
local errors = require("dcs.errors")

M.in_struct_edit = false
M.edit_autocmd = nil

function M.try_send_init()
    vim.fn.execute("w")
    require("dcs.process").send("init " .. emacs.buffer_file_name())
end

function M.struct_edit()
    local current_buffer = emacs.current_buffer()
    emacs.message("Entering structured editing")
    require("dcs.highlight").clear_highlights(0)
    require("dcs.errors").clear_errors()
    M.try_send_init()

    if vim.api and M.edit_autocmd == nil then
        -- Neovim
        M.edit_autocmd = vim.api.nvim_create_autocmd(
            { "TextChanged", "TextChangedI", "TextChangedP" },
            {
                buffer = current_buffer,
                desc = "Enter free edit mode on buffer change",
                group = "dcs",
                callback = function(_)
                    M.free_edit(true)
                    M.edit_autocmd = nil
                    return true
                end
            }
        )
    elseif M.edit_autocmd == nil then
        -- Vim
        M.edit_autocmd = vim.dict({
            event = vim.list({ "TextChanged", "TextChangedI", "TextChangedP" }),
            group = "dcs_free",
            bufnr = current_buffer,
            cmd = "Dcs freeEdit",
            once = true
        })
        vim.fn.autocmd_add(vim.list({ M.edit_autocmd }))
    end
end

function M.finish_init()
    M.in_struct_edit = true
    errors.create_error_buffer()
end

--- begin free editing
function M.free_edit(suppress_message)
    if not suppress_message then
        emacs.message("Resuming free editing")
    end
    M.in_struct_edit = false

    if M.edit_autocmd then
        if vim.api then
            -- Neovim
            vim.api.nvim_del_autocmd(M.edit_autocmd)
        else
            -- Vim
            vim.fn.autocmd_delete(vim.list{
                vim.dict{group = "dcs_free"}
            })
        end

        M.edit_autocmd = nil
    end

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
