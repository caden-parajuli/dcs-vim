local emacs = require("dcs.emacs_utils")

local M = {}

--- The position from which we initiate a symbol lookup
local start_pos_for_lookup = nil

--- The position we reached for a symbol lookup.
local end_pos_for_lookup = nil

--- Returns a pair of current buffer name and position in that buffer
local function cur_pos()
    return { emacs.buffer_file_name(), emacs.point() }
end

--- Invoke the backend to jump to the location where the symbol at the given position is introduced.
--- If there is no symbol at that position, an error is signaled
---@param pos number
local function lookup_sym(pos)
    start_pos_for_lookup = cur_pos()
    require("dcs.process").send("jump " .. tostring(pos))
end

--- Jump to the given location in a possibly different dcs file.
---@param filepos table|nil
function M.jump_to_pos_in_file(filepos)
    if filepos == nil then return end

    local file = filepos[1]
    local pos = filepos[2]

    if file == "α" then
        emacs.message("Built-in")
    end

    if emacs.buffer_file_name() ~= file then
        require("dcs.debug").debug_notify("reloading upon jump")

        emacs.find_file(file)
        require("dcs.struct_edit").struct_edit()
        emacs.goto_char(pos)

        end_pos_for_lookup = { file, pos }
    end

    emacs.goto_char(pos)
end

--- Jump to the location where the symbol at point is introduced.
--- If there is no symbol at that position, signal an error
function M.lookup_sym_at_point()
    local pos = cur_pos()

    if end_pos_for_lookup and end_pos_for_lookup[1] == pos[1] and end_pos_for_lookup[2] == pos[2] then
        end_pos_for_lookup = nil
        M.jump_to_pos_in_file(start_pos_for_lookup)

        -- This probably isn't necessary in Vim, but it doesn't hurt
        end_pos_for_lookup = nil
        start_pos_for_lookup = nil
    else
        lookup_sym(emacs.point())
    end
end

return M
