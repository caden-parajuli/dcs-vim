local M = {}

M.config = {
    backend = nil,
    root_list = {},
    debug = false,
    log = false,
    use_indexing = true,
    -- comment_color = nil,
    -- keyword_color = nil,
    -- error_color = nil,
    -- navigation_color = nil,
    comment_color = "#a0522d",    -- sienna
    keyword_color = "#32cd32",    -- lime green
    error_color = "#ffa500",      -- orange
    navigation_color = "#cdcd00", -- yellow
}

local global_prefix = "dcs_"
local setup_done = false

local deepcopy = vim.deepcopy
local tbl_deep_extend = vim.tbl_deep_extend
local to_vim = function (x) return x end

-- Vim doesn't have these functions
if deepcopy == nil then
    -- Less powerful implementation than Neovim uses
    local function deepcopy_rec(orig)
        if type(orig) ~= "table" then
            return orig
        end

        local copy = {}
        for k,v in pairs(orig) do
            copy[k] = deepcopy_rec(v)
        end

        return copy
    end

    -- Not deep
    local function tbl_extend(behavior, orig, ext)
        for k,v in pairs(ext) do
            if behavior == "force" or orig[k] == nil then
                orig[k] = v
            end
        end
        return orig
    end

    local function to_vim_no_dict(x)
        if type(x) == "table" then
            return vim.list(x)
        end

        return x
    end

    deepcopy = deepcopy_rec
    tbl_deep_extend = tbl_extend
    to_vim = to_vim_no_dict
end

function M.check_type(name, val, ref, allow_nil)
    if type(val) == ref or (ref == 'callable' and vim.is_callable(val)) or (allow_nil and val == nil)
    then
        return
    end
    M.error(string.format('`%s` should be %s, not %s', name, ref, type(val)))
end

function M.setup_config(user_config)
    if not setup_done then
        M.check_type('config', user_config, 'table', true)
        M.config = tbl_deep_extend('force', deepcopy(M.config), user_config or {})
        setup_done = true
    end

    for k,v in pairs(M.config) do
        local g_k = global_prefix .. k
        if vim.g[g_k] ~= nil then
            M.config[k] = vim.g[g_k]
        else
            vim.g[g_k] = to_vim(v)
        end
    end

    return M.config
end

function M.register_root(root)
    table.insert(M.config.root_list, root)

    if vim.g.dcs_root_list ~= nil then
        table.insert(vim.g.dcs_root_list, root)
    end
end

return M
