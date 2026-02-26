if vim.api then
    -- We are in Neovim
    return require("dcs.highlight.neovim")
end

-- We are in Vim
return require("dcs.highlight.vim")
