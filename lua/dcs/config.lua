local M = {}

M.config = {
    backend = nil,
    root_list = {},
    debug = false,
    log = false,
    use_indexing = true,
    comment_color = "#a0522d",    -- sienna
    keyword_color = "#32cd32",    -- lime green
    error_color = "#ffa500",      -- orange
    navigation_color = "#cdcd00", -- yellow
}

function M.check_type(name, val, ref, allow_nil)
    if type(val) == ref or (ref == 'callable' and vim.is_callable(val)) or (allow_nil and val == nil)
    then
        return
    end
    M.error(string.format('`%s` should be %s, not %s', name, ref, type(val)))
end

function M.setup_config(user_config)
    M.check_type('config', user_config, 'table', true)
    M.config = vim.tbl_deep_extend('force', vim.deepcopy(M.config), user_config or {})

    return M.config
end

function M.register_root(root)
    table.insert(M.config.root_list, root)
end

return M
