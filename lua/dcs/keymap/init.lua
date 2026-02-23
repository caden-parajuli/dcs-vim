if vim.api then
    -- We are in Neovim
    return require("dcs.keymap.neovim")
end

return require("dcs.keymap.vim")
