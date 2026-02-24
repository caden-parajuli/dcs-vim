local M = {}

-- Neovim doesn't have these functions, it converts automatically
if vim.api then
    local function id(x)
        return x
    end
    vim.dict = id
    vim.list = id
end

if vim.cmd == nil then
    vim.cmd = vim.command
end

M.config = require("dcs.config")
M.emacs = require("dcs.emacs_utils")
M.process = require("dcs.process")
M.struct_edit = require("dcs.struct_edit").struct_edit
M.highlight = require("dcs.highlight")

M.group = vim.api.nvim_create_augroup("dcs", {})
M.namespace = vim.api.nvim_create_namespace("dcs")

---@param user_config table|nil
function M.setup(user_config)
    M.config.setup_config(user_config)

    vim.filetype.add({
        extension = {
            dcs = "dcs",
        },
    })
    vim.api.nvim_create_autocmd("FileType", {
        pattern = "dcs",
        group = M.group,
        callback = M.on_file,
    })
end

---@param ev_args vim.api.keyset.create_autocmd.callback_args
function M.on_file(ev_args)
    vim.bo.commentstring = "-- %s"

    M.process.start_process(ev_args.buf)

    require("dcs.commands").setup(ev_args.buf)
    require("dcs.keymap").setup()
end

M.eval = require("dcs.lisp.eval").eval

return M
