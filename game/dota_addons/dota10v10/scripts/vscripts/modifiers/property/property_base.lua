local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
____exports.PropertyBaseModifier = __TS__Class()
local PropertyBaseModifier = ____exports.PropertyBaseModifier
PropertyBaseModifier.name = "PropertyBaseModifier"
__TS__ClassExtends(PropertyBaseModifier, BaseModifier)
function PropertyBaseModifier.prototype.IsPurgable(self)
    return false
end
function PropertyBaseModifier.prototype.RemoveOnDeath(self)
    return false
end
function PropertyBaseModifier.prototype.IsHidden(self)
    return true
end
function PropertyBaseModifier.prototype.OnCreated(self, kv)
    if IsClient() then
        return
    end
    self.value = kv.value
    self:SetHasCustomTransmitterData(true)
end
function PropertyBaseModifier.prototype.AddCustomTransmitterData(self)
    return {value = self.value}
end
function PropertyBaseModifier.prototype.HandleCustomTransmitterData(self, data)
    self.value = data.value
end
return ____exports
