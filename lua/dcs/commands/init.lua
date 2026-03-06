if vim.api then
    return require("dcs.commands.neovim")
end

return require("dcs.commands.vim")
