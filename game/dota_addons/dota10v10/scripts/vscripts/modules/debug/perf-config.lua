--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local PERF_HOSTNAME = "windy10v10ai-perf-auto"
local function loadConfig(self)
    local perfServer = IsDedicatedServer() and Convars:GetStr("hostname") == PERF_HOSTNAME
    if not IsInToolsMode() and not perfServer then
        return nil
    end
    local requireFn = _G.require
    local ok, result = pcall(requireFn, "perf_auto_config")
    return ok and result or nil
end
____exports.PERF_CONFIG = loadConfig(nil)
--- 开发调试或自动性能测试中：打开调试日志、采样与快速开局。
____exports.IS_DEBUG_RUN = IsInToolsMode() or ____exports.PERF_CONFIG ~= nil
return ____exports
