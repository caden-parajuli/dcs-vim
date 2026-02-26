local M = {}

local consts = require("dcs.consts")
local debug = require("dcs.debug")

local job = nil
local channel = nil

--- Determine the full command with arguments to run the dcs backend
function M.backend_cmd()
    local cmd = { vim.g.dcs_backend }
    if vim.g.dcs_log then
        cmd[2] = "--log"
    end

    if not vim.g.dcs_use_indexing then
        cmd[#cmd + 1] = "--no-indexing"
    end

    return cmd
    -- return { "/home/caden/test/ocaml/stdin.exe" }
end

--- Buffer for reading messages
local message_queue = {}

function M.process_answer(buffer)
    local evaluator = require("dcs.lisp.eval")
    local parser = require("dcs.lisp").parser

    --- Process an answer received from the backend
    ---@param channel integer
    ---@param ans string?
    return function(channel, ans)
        if ans ~= nil then
            local delim_pos, _ = ans:find("%$")

            if delim_pos == nil then
                table.insert(message_queue, ans)
            else
                -- This is the end of the message
                local message_tail = ans:sub(0, delim_pos - 1)
                local next_message = ans:sub(delim_pos + 1)

                table.insert(message_queue, message_tail)

                local message = table.concat(message_queue)
                debug.debug_notify("Received message: " .. message)

                vim.fn.timer_start(0, function ()
                    evaluator.eval(buffer, parser.parse(message))
                end)

                message_queue = { next_message }
            end
        end
    end
end

--- Start or restart the backend process for a dcs buffer
---@param buffer integer
function M.start_process(buffer)
    if vim.g.dcs_backend == nil then
        print("Must configure the backend variable")
        return
    end

    if buffer == nil then
        buffer = require("dcs.emacs_utils").current_buffer()
    end

    if job ~= nil then
        print("Restarting dcs backend")
        M.kill()
        require("dcs.struct_edit").free_edit(true)
    end

    -- job = vim.fn.job_start(vim.list(backend_cmd()), vim.dict({
    -- job = vim.fn.job_start("/home/caden/collaboration/chronolog_env/dcs-new/backend/dist/dcs", vim.dict({
    --     mode = "raw",
    --     out_cb = process_answer(buffer),
    --     err_io = "null",
    --     noblock = true,
    --     stoponexit = "term",
    -- }))
    vim.fn.execute(string.format([[
        let s:cb = luaeval('require("dcs.process").process_answer(%d)')
        let s:job = job_start(luaeval("vim.list(require('dcs.process').backend_cmd())"),
                              { "mode": "raw", "err_io": "null", "noblock": 1, "stoponexit": "term", "out_cb": s:cb })
        let g:_dcs_channel = job_getchannel(s:job)
    ]], buffer))

    local acmd = vim.dict({
        event = "BufDelete",
        group = "dcs",
        bufnr = buffer,
        cmd = "lua require(\"dcs.process\").kill()",
    })
    vim.fn.autocmd_add(vim.list({ acmd }))

    for _, root in vim.g.dcs_root_list() do
        M.send("add-root " .. root)
    end
end

function M.kill()
    vim.fn.execute([[
        call job_stop(s:job)
        unlet s:job
        unlet g:_dcs_channel
        unlet s:cb
    ]])
end

--- Send a message to the backend
---@param msg string
function M.send(msg)
    debug.debug_notify("Sending the following to backend: " .. msg)
    local msg_str = msg .. consts.dcs_command_delimiter
    M._msg_blob = vim.blob(msg_str)
    vim.fn.execute([[
        if exists('g:_dcs_channel')
            call ch_sendraw(g:_dcs_channel, luaeval("require('dcs.process')._msg_blob"))
        else
            call luaeval("require('dcs.debug').debug_notify('No channel')")
        endif
    ]])
end

return M
