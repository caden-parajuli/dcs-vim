if vim.api then
    return require("dcs.process.neovim")
end

return require("dcs.process.vim")
