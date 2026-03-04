-- This file is only loaded by Neovim
local M = {}

-- Neovim doesn't have these functions, it converts automatically
local function id(x)
    return x
end
vim.dict = id
vim.list = id

M.group = vim.api.nvim_create_augroup("dcs", {})
M.namespace = vim.api.nvim_create_namespace("dcs")

---@param user_config table|nil
function M.setup(user_config)
    require("dcs.config").setup_config(user_config)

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

    require("dcs.process").start_process(ev_args.buf)

    require("dcs.commands").setup(ev_args.buf)
    require("dcs.keymap").setup()
    require("dcs.highlight").setup(ev_args.buf)
end

return M
