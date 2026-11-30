--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____base64url = require("utils.base64url")
local base64UrlEncode = ____base64url.base64UrlEncode
describe(
    nil,
    "base64UrlEncode",
    function()
        it:each({
            {"empty string", "", ""},
            {"1 byte remainder", "a", "YQ"},
            {"2 byte remainder", "ab", "YWI"},
            {"exact multiple of 3", "abc", "YWJj"},
            {"longer text", "hello world!", "aGVsbG8gd29ybGQh"},
            {"non-ASCII 3-byte char", "ä¸­", "5Lit"},
            {"non-ASCII mixed with ASCII", "ä¸­â a", "5Lit4pyTIGE"}
        })(
            nil,
            "%s",
            function(____, _, input, expected)
                expect(
                    nil,
                    base64UrlEncode(nil, input)
                ):toBe(expected)
            end
        )
        it(
            nil,
            "uses url-safe alphabet without padding",
            function()
                expect(
                    nil,
                    base64UrlEncode(nil, "ûÿþ")
                ):toBe("-__-")
                expect(
                    nil,
                    base64UrlEncode(nil, "ÿ")
                ):toBe("_w")
            end
        )
    end
)
return ____exports
