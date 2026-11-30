--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ServerAddress = IsInToolsMode() and "http://" or (ONLINE_TEST_MODE and "http://" or "http://")
____exports.ServerAuthKey = IsInToolsMode() and "Invalid_NotDedicatedServer" or (ONLINE_TEST_MODE and GetDedicatedServerKeyV3("server") or GetDedicatedServerKeyV3("server"))
____exports.NoSignatureURLs = {"/api/v1/game/statistic/saveStatisticData"}
____exports.OpenAPI = {
    NETWORK_ACTIVITY_TIMEOUT = 10000,
    ABSOLUTE_TIMEOUT = 10000,
    BASE = ServerAddress,
    VERSION = "1.0.0",
    WITH_CREDENTIALS = false,
    CREDENTIALS = "include",
    TOKEN = nil,
    USERNAME = nil,
    PASSWORD = nil,
    HEADERS = nil,
    ENCODE_PATH = nil,
    AUTHKEY = ____exports.ServerAuthKey
}
return ____exports
