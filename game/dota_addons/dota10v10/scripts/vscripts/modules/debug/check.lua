--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 实机检查脚本的断言辅助：每项输出一行 `[check] PASS/FAIL`，由 `npm run dota:check` 汇总判定。
local function format(value)
    return type(value) == "number" and tostring(math.floor(value * 100 + 0.5) / 100) or tostring(value)
end
--- 比较实际值与预期值，数值可带容差。
function ____exports.expect(name, actual, expected, tolerance)
    if tolerance == nil then
        tolerance = 0
    end
    local ____temp_0
    if type(actual) == "number" and type(expected) == "number" then
        ____temp_0 = math.abs(actual - expected) <= tolerance
    else
        ____temp_0 = actual == expected
    end
    local pass = ____temp_0
    local suffix = tolerance > 0 and " tolerance=" .. format(tolerance) or ""
    print(((((((("[check] " .. (pass and "PASS" or "FAIL")) .. " ") .. name) .. " actual=") .. format(actual)) .. " expected=") .. format(expected)) .. suffix)
    return pass
end
--- 所有检查项输出完毕；命令看不到这一行就判失败。
function ____exports.done()
    print("[check] DONE")
end
return ____exports
