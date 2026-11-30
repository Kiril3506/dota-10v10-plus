local ____lualib = require("lualib_bundle")
local __TS__StringCharCodeAt = ____lualib.__TS__StringCharCodeAt
local __TS__StringCharAt = ____lualib.__TS__StringCharAt
local ____exports = {}
local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
--- 按字节做 base64url 编码，去掉尾部 `=` 填充。
-- Lua 的字符串本来就是字节序列，所以入参里的一个字符就是一个字节，不做 UTF-8 转换。
-- 不用位运算：LuaJIT 的 bit 库在 jest 里不存在，用算术保证两边行为一致。
function ____exports.base64UrlEncode(self, input)
    local parts = {}
    do
        local i = 0
        while i < #input do
            local hasSecond = i + 1 < #input
            local hasThird = i + 2 < #input
            local n = __TS__StringCharCodeAt(input, i) * 65536 + (hasSecond and __TS__StringCharCodeAt(input, i + 1) or 0) * 256 + (hasThird and __TS__StringCharCodeAt(input, i + 2) or 0)
            parts[#parts + 1] = __TS__StringCharAt(
                ALPHABET,
                math.floor(n / 262144)
            )
            parts[#parts + 1] = __TS__StringCharAt(
                ALPHABET,
                math.floor(n / 4096) % 64
            )
            if hasSecond then
                parts[#parts + 1] = __TS__StringCharAt(
                    ALPHABET,
                    math.floor(n / 64) % 64
                )
            end
            if hasThird then
                parts[#parts + 1] = __TS__StringCharAt(ALPHABET, n % 64)
            end
            i = i + 3
        end
    end
    return table.concat(parts, "")
end
return ____exports
