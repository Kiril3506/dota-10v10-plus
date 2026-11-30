local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
____exports.EnvironmentHelper = __TS__Class()
local EnvironmentHelper = ____exports.EnvironmentHelper
EnvironmentHelper.name = "EnvironmentHelper"
function EnvironmentHelper.prototype.____constructor(self)
end
function EnvironmentHelper.IsInvalidGameEnvironment(self)
    return not IsInToolsMode() and GameRules:IsCheatMode()
end
return ____exports
