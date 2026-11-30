local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerModifier = ____dota_ts_adapter.registerModifier
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ATTACK_LANDED_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.ATTACK_LANDED_LISTENER_MODIFIER
local DAMAGE_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.DAMAGE_LISTENER_MODIFIER
local MODIFIER_ADDED_LISTENER_MODIFIER = ____modifier_2Devent_2Dhub.MODIFIER_ADDED_LISTENER_MODIFIER
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
--- 全场唯一的各类事件监听，挂在隐藏的 thinker 上，收到事件交给分发中心
____exports.modifier_damage_event_listener = __TS__Class()
local modifier_damage_event_listener = ____exports.modifier_damage_event_listener
modifier_damage_event_listener.name = "modifier_damage_event_listener"
__TS__ClassExtends(modifier_damage_event_listener, BaseModifier)
function modifier_damage_event_listener.prototype.IsHidden(self)
    return true
end
function modifier_damage_event_listener.prototype.IsPurgable(self)
    return false
end
function modifier_damage_event_listener.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end
function modifier_damage_event_listener.prototype.OnTakeDamage(self, event)
    ModifierEventHub:DispatchDamage(event)
end
modifier_damage_event_listener = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/modifier-event/modifier-event-listener", DAMAGE_LISTENER_MODIFIER)},
    modifier_damage_event_listener
)
____exports.modifier_damage_event_listener = modifier_damage_event_listener
____exports.modifier_modifier_added_event_listener = __TS__Class()
local modifier_modifier_added_event_listener = ____exports.modifier_modifier_added_event_listener
modifier_modifier_added_event_listener.name = "modifier_modifier_added_event_listener"
__TS__ClassExtends(modifier_modifier_added_event_listener, BaseModifier)
function modifier_modifier_added_event_listener.prototype.IsHidden(self)
    return true
end
function modifier_modifier_added_event_listener.prototype.IsPurgable(self)
    return false
end
function modifier_modifier_added_event_listener.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_MODIFIER_ADDED}
end
function modifier_modifier_added_event_listener.prototype.OnModifierAdded(self, event)
    ModifierEventHub:DispatchModifierAdded(event)
end
modifier_modifier_added_event_listener = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/modifier-event/modifier-event-listener", MODIFIER_ADDED_LISTENER_MODIFIER)},
    modifier_modifier_added_event_listener
)
____exports.modifier_modifier_added_event_listener = modifier_modifier_added_event_listener
____exports.modifier_attack_landed_event_listener = __TS__Class()
local modifier_attack_landed_event_listener = ____exports.modifier_attack_landed_event_listener
modifier_attack_landed_event_listener.name = "modifier_attack_landed_event_listener"
__TS__ClassExtends(modifier_attack_landed_event_listener, BaseModifier)
function modifier_attack_landed_event_listener.prototype.IsHidden(self)
    return true
end
function modifier_attack_landed_event_listener.prototype.IsPurgable(self)
    return false
end
function modifier_attack_landed_event_listener.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end
function modifier_attack_landed_event_listener.prototype.OnAttackLanded(self, event)
    ModifierEventHub:DispatchAttackLanded(event)
end
modifier_attack_landed_event_listener = __TS__DecorateLegacy(
    {registerModifier(nil, "modules/modifier-event/modifier-event-listener", ATTACK_LANDED_LISTENER_MODIFIER)},
    modifier_attack_landed_event_listener
)
____exports.modifier_attack_landed_event_listener = modifier_attack_landed_event_listener
return ____exports
