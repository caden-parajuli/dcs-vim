local M = {}

local consts = require("dcs.consts")
local debug = require("dcs.debug")
local parser = require("dcs.lisp").parser

--- @type vim.SystemObj
M._process = nil

--- Determine the full command with arguments to run the dcs backend
local function backend_cmd()
    local config = require("dcs.config").config

    local cmd = { config.backend }
    if config.log then
        cmd[2] = "--log"
    end

    if not config.use_indexing then
        cmd[#cmd + 1] = "--no-indexing"
    end

    return cmd
end

--- Buffer for reading messages
local message_queue = {}

local function process_answer(buffer, evaluator)
    --- Process an answer received from the backend
    ---@param err string?
    ---@param ans string?
    return function(err, ans)
        if err ~= nil then
            vim.notify(err, vim.log.levels.ERROR)
        end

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
                debug.debug_notify("Recieved message: " .. message)

                vim.schedule(function()
                    evaluator.eval(buffer, M._process, parser.parse(message))
                end)

                message_queue = { next_message }
            end
        end
    end
end


--- Start or restart the backend process for a dcs buffer
---@param buffer integer
function M.start_process(buffer)
    local config = require("dcs.config").config

    if config.backend == nil then
        vim.notify("Must configure the backend variable", vim.log.levels.INFO)
        return
    end

    if M._process ~= nil then
        vim.notify("Restarting dcs backend", vim.log.levels.INFO)
        M._process:kill('sigterm')
        M._process = nil
        require("dcs.struct_edit").free_edit(true)
    end

    local evaluator = require("dcs.lisp.eval")

    M._process = vim.system(backend_cmd(), {
        text = true,
        stdin = true,
        stdout = process_answer(buffer, evaluator),
        detach = false,
    })

    vim.api.nvim_create_autocmd("VimLeavePre", {
        desc = "Kill dcs process on exit",
        callback = function()
            M.kill()
        end
    })
    vim.api.nvim_create_autocmd("BufDelete", {
        desc = "Kill dcs process on buffer deletion",
        buffer = buffer,
        callback = function()
            M.kill()
            vim.notify("killed")
        end
    })
end

function M.kill()
    if M._process then
        M._process:kill("sigterm")
        M._process = nil
    end
end

--- Send a message to the backend
---@param msg string
function M.send(msg)
    if M._process ~= nil then
        debug.debug_notify("Sending the following to backend: " .. msg)
        M._process:write(msg .. consts.dcs_command_delimiter)
    end
end


return M
