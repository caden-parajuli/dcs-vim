if vim.api then
    return
end

local M = {}

M.group = vim.fn.execute("augroup dcs")

---@param user_config table|nil
function M.setup(user_config)
    M.user_config = user_config

    local setft_acmd = vim.dict({
        event = vim.list({ "BufRead", "BufNewFile" }),
        group = "dcs",
        pattern = "*.dcs",
        cmd = "setfiletype dcs",
    })

    local ft_acmd = vim.dict({
        event = "FileType",
        group = "dcs",
        pattern = "dcs",
        cmd = "lua require(\"dcs.init_vim\").on_file()",
    })

    vim.fn.autocmd_add(vim.list({ setft_acmd, ft_acmd }))
end

function M.on_file()
    require("dcs.config").setup_config(M.user_config)

    local buffer = tonumber(vim.fn.bufname(vim.fn.expand("<afile>")), 10)

    vim.b.commentstring = "-- %s"

    require("dcs.process").start_process(buffer)
    require("dcs.commands").setup(buffer)
    require("dcs.keymap").setup()
    require("dcs.highlight").setup(buffer)
end

M.setup()

return M
