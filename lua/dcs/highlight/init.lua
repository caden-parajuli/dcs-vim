if vim.api then
    -- We are in Neovim
    return require("dcs.highlight.neovim")
end

return require("dcs.highlight.vim")
