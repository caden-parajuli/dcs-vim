if vim.api then
    -- We are in Neovim
    return require("dcs.commands.neovim")
end

return require("dcs.commands.vim")
