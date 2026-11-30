local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____unit_2Dhandler_2Dregistry = require("modules.modifier-event.unit-handler-registry")
local UnitHandlerRegistry = ____unit_2Dhandler_2Dregistry.UnitHandlerRegistry
--- 全场共用的 modifier 事件监听：引擎会对场上每个声明了全局事件的 modifier 各回调一次，
-- 持有者越多开销成倍增长，所以全场只挂一个监听、按事件里的单位查表分发
____exports.DAMAGE_LISTENER_MODIFIER = "modifier_damage_event_listener"
____exports.MODIFIER_ADDED_LISTENER_MODIFIER = "modifier_modifier_added_event_listener"
____exports.ATTACK_LANDED_LISTENER_MODIFIER = "modifier_attack_landed_event_listener"
local MIN_DISPATCH_DAMAGE = 20
--- 一个隐藏监听 modifier，可被多条通道共用，所有通道都空了才移除
local SharedListener = __TS__Class()
SharedListener.name = "SharedListener"
function SharedListener.prototype.____constructor(self, listenerModifier)
    self.listenerModifier = listenerModifier
    self.users = 0
end
function SharedListener.prototype.Acquire(self)
    self.users = self.users + 1
    self:Ensure()
end
function SharedListener.prototype.Release(self)
    self.users = self.users - 1
    if self.users > 0 or self.listener == nil then
        return
    end
    if not self.listener:IsNull() then
        UTIL_Remove(self.listener)
    end
    self.listener = nil
end
function SharedListener.prototype.Ensure(self)
    if self.listener ~= nil and not self.listener:IsNull() then
        return
    end
    self.listener = CreateModifierThinker(
        nil,
        nil,
        self.listenerModifier,
        nil,
        Vector(0, 0, 0),
        DOTA_TEAM_NOTEAM,
        false
    )
end
--- 一种全局事件：一张按单位的登记表，监听由 SharedListener 按需创建
local EventChannel = __TS__Class()
EventChannel.name = "EventChannel"
function EventChannel.prototype.____constructor(self, listener, unitOf, accept)
    self.listener = listener
    self.unitOf = unitOf
    self.accept = accept
    self.registry = __TS__New(UnitHandlerRegistry)
end
function EventChannel.prototype.Register(self, unit, owner, handler)
    local wasEmpty = self.registry:IsEmpty()
    self.registry:Add(
        unit:entindex(),
        owner,
        handler
    )
    if wasEmpty then
        self.listener:Acquire()
    else
        self.listener:Ensure()
    end
end
function EventChannel.prototype.Unregister(self, unit, owner)
    local wasEmpty = self.registry:IsEmpty()
    self.registry:Remove(
        unit:entindex(),
        owner
    )
    if not wasEmpty and self.registry:IsEmpty() then
        self.listener:Release()
    end
end
function EventChannel.prototype.Dispatch(self, event)
    if self.accept ~= nil and not self.accept(event) then
        return
    end
    local unit = self.unitOf(event)
    if unit == nil then
        return
    end
    self.registry:Dispatch(
        unit:entindex(),
        event
    )
end
local damageListener = __TS__New(SharedListener, ____exports.DAMAGE_LISTENER_MODIFIER)
local function acceptDamage(event)
    return event.damage >= MIN_DISPATCH_DAMAGE
end
____exports.ModifierEventHub = __TS__Class()
local ModifierEventHub = ____exports.ModifierEventHub
ModifierEventHub.name = "ModifierEventHub"
function ModifierEventHub.prototype.____constructor(self)
end
function ModifierEventHub.RegisterDamageByAttacker(self, attacker, owner, handler)
    self.damageByAttacker:Register(attacker, owner, handler)
end
function ModifierEventHub.UnregisterDamageByAttacker(self, attacker, owner)
    self.damageByAttacker:Unregister(attacker, owner)
end
function ModifierEventHub.RegisterDamageByVictim(self, victim, owner, handler)
    self.damageByVictim:Register(victim, owner, handler)
end
function ModifierEventHub.UnregisterDamageByVictim(self, victim, owner)
    self.damageByVictim:Unregister(victim, owner)
end
function ModifierEventHub.DispatchDamage(self, event)
    self.damageByAttacker:Dispatch(event)
    self.damageByVictim:Dispatch(event)
end
function ModifierEventHub.RegisterAttackLandedByAttacker(self, attacker, owner, handler)
    self.attackLandedByAttacker:Register(attacker, owner, handler)
end
function ModifierEventHub.UnregisterAttackLandedByAttacker(self, attacker, owner)
    self.attackLandedByAttacker:Unregister(attacker, owner)
end
function ModifierEventHub.DispatchAttackLanded(self, event)
    self.attackLandedByAttacker:Dispatch(event)
end
function ModifierEventHub.RegisterModifierAdded(self, unit, owner, handler)
    self.modifierAddedByUnit:Register(unit, owner, handler)
end
function ModifierEventHub.UnregisterModifierAdded(self, unit, owner)
    self.modifierAddedByUnit:Unregister(unit, owner)
end
function ModifierEventHub.DispatchModifierAdded(self, event)
    self.modifierAddedByUnit:Dispatch(event)
end
ModifierEventHub.damageByAttacker = __TS__New(
    EventChannel,
    damageListener,
    function(event) return event.attacker end,
    acceptDamage
)
ModifierEventHub.damageByVictim = __TS__New(
    EventChannel,
    damageListener,
    function(event) return event.unit end,
    acceptDamage
)
ModifierEventHub.attackLandedByAttacker = __TS__New(
    EventChannel,
    __TS__New(SharedListener, ____exports.ATTACK_LANDED_LISTENER_MODIFIER),
    function(event) return event.attacker end
)
ModifierEventHub.modifierAddedByUnit = __TS__New(
    EventChannel,
    __TS__New(SharedListener, ____exports.MODIFIER_ADDED_LISTENER_MODIFIER),
    function(event) return event.unit end
)
_G.ModifierEventRegisterDamageByAttacker = function(attacker, owner, handler) return ____exports.ModifierEventHub:RegisterDamageByAttacker(attacker, owner, handler) end
_G.ModifierEventUnregisterDamageByAttacker = function(attacker, owner) return ____exports.ModifierEventHub:UnregisterDamageByAttacker(attacker, owner) end
_G.ModifierEventRegisterModifierAdded = function(unit, owner, handler) return ____exports.ModifierEventHub:RegisterModifierAdded(unit, owner, handler) end
_G.ModifierEventUnregisterModifierAdded = function(unit, owner) return ____exports.ModifierEventHub:UnregisterModifierAdded(unit, owner) end
return ____exports
