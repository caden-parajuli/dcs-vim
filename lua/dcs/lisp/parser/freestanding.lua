local M = {}

local open = 1
local close = 2
local dot = 3
local symbol = 4
local num = 5
local str = 6
local error = 7

local pp = {
    [open] = "OPEN",
    [close] = "CLOSE",
    [dot] = "DOT",
    [symbol] = "SYMBOL",
    [num] = "NUM",
    [str] = "STR",
    [error] = "ERROR",
}

local open_byte = string.byte("(")
local close_byte = string.byte(")")
local dot_byte = string.byte(".")
local quote_byte = string.byte("\"")
local backslash_byte = string.byte("\\")
local minus_byte = string.byte("-")

local escapes = {
    [string.byte("\"")] = "\"",
    [string.byte("b")] = "\b",
    [string.byte("t")] = "\t",
    [string.byte("n")] = "\n",
    [string.byte("v")] = "\v",
    [string.byte("f")] = "\f",
    [string.byte("r")] = "\r",
    [string.byte("e")] = "\x1b",
    [string.byte("s")] = " ",
    [string.byte("\\")] = "\\",
    [string.byte("d")] = "\x7f",
}

local digit_bytes = {
    [string.byte("0")] = true,
    [string.byte("1")] = true,
    [string.byte("2")] = true,
    [string.byte("3")] = true,
    [string.byte("4")] = true,
    [string.byte("5")] = true,
    [string.byte("6")] = true,
    [string.byte("7")] = true,
    [string.byte("8")] = true,
    [string.byte("9")] = true,
}

local non_space = "%S"
local symbol_pattern = "([%a%-%_%+%/%*%=%<%>][%w%_%-%+%/%*%=%<%>]*)"

--- Returns the type of the token, and its
--- value if it is a potentially multi-byte token
---@param expr string
---@return fun(): integer|nil, string|integer|nil
local function token_iter(expr)
    local pos = expr:find(non_space)

    local len = string.len(expr)

    -- Assumes the character at pos is not a space
    return function()
        if pos == nil or pos > len then
            return
        end

        local byte = expr:byte(pos, pos)
        if byte == open_byte then
            pos = expr:find(non_space, pos + 1)
            return open
        elseif byte == close_byte then
            pos = expr:find(non_space, pos + 1)
            return close
        elseif byte == dot_byte then
            pos = expr:find(non_space, pos + 1)
            return dot
        elseif byte == quote_byte then
            pos = pos + 1

            -- Process escapes
            -- It's more efficient if we collect the string
            -- in parts then table.concat them together
            local quote_parts = {}
            local part_start = pos
            while pos <= len do
                byte = expr:byte(pos, pos)
                if byte == backslash_byte then
                    -- Save what we have so far
                    table.insert(quote_parts, expr:sub(part_start, pos - 1))

                    -- Process escape sequence
                    pos = pos + 1
                    if pos > len then return error end

                    local escaped = escapes[expr:byte(pos, pos)]
                    -- Ignore unsupported escape sequences
                    if escaped ~= nil then
                        table.insert(quote_parts, escaped)
                    end

                    pos = pos + 1
                    part_start = pos
                elseif byte == quote_byte then
                    table.insert(quote_parts, expr:sub(part_start, pos - 1))
                    local escaped_str = table.concat(quote_parts)

                    pos = expr:find(non_space, pos + 1)
                    return str, escaped_str
                else
                    pos = pos + 1
                end
            end
        elseif digit_bytes[byte] or (
                digit_bytes[byte] == minus_byte
                and pos + 1 < len
                and digit_bytes[expr:byte(pos + 1, pos + 1)]) then
            local _, num_end, num_val = expr:find("(-?%d+)", pos)
            pos = expr:find(non_space, num_end + 1)

            return num, tonumber(num_val)
        else
            -- We assume this is a symbol.
            local symbol_start, symbol_end, symbol_val = expr:find(symbol_pattern, pos)
            if symbol_start ~= pos then
                return error
            end

            pos = expr:find(non_space, symbol_end + 1)
            return symbol, symbol_val
        end
    end
end

---@generic T
---@param base_iter fun(): T
---@return fun(): T next
---@return fun(n: integer): T next
local function peekable(base_iter)
    local buffer = {}
    local front = 1
    local back = 0

    local function next()
        if front > back then
            return base_iter()
        else
            local value = buffer[front]
            buffer[front] = nil
            front = front + 1
            return unpack(value)
        end
    end

    local function peek(n)
        local n_unbuffered = n - (back - front + 1)
        for _ = 1, n_unbuffered do
            back = back + 1
            buffer[back] = { base_iter() }
        end

        return unpack(buffer[back])
    end

    return next, peek
end

---@param expr string
---@return table
function M.parse(expr)
    local next, peek = peekable(token_iter(expr))

    local function sexp()
        local next_type, next_val = next()

        if next_type == open then
            local peeked = peek(1)
            if peeked == close then
                return { t = "Call" }
            end

            local first_item = sexp()

            if peek(1) == dot then
                next()
                local second_item = sexp()
                local pair_close = next()
                if pair_close ~= close then
                    return {
                        t = "Error",
                        value = "Bad Pair syntax",
                    }
                end
                return {
                    t = "Pair",
                    [1] = first_item,
                    [2] = second_item
                }
            end

            -- This must be a list (Call)
            local items = { t = "Call", [1] = first_item }
            while peek(1) ~= close do
                items[#items + 1] = sexp()
            end
            -- Ignore the close
            next()

            return items
        elseif next_type == str then
            assert(next_val ~= nil, "expected string token, got nil")
            return next_val
        elseif next_type == num then
            assert(next_val ~= nil, "expected num token, got nil")
            return next_val
        elseif next_type == symbol then
            return { t = "Symbol", value = next_val }
        elseif next_type == error then
            return { t = "Error", value = "Lexing Error" }
        else
            return { t = "Error", value = "Parse Error, incomplete expression" }
        end
    end

    return sexp()
end

return M
