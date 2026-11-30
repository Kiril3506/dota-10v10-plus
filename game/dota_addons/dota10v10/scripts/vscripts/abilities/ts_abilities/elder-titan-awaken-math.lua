--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
function ____exports.shouldRestoreAwakenWrapper(self, state)
    return state.waitingForReturn and state.returnHidden
end
function ____exports.shouldTrackPendingSpiritReturn(self, returnHidden)
    return not returnHidden
end
return ____exports
