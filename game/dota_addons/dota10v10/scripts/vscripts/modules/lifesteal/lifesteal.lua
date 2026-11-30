local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ATTACK_CREEP_FACTOR = 0.6
local SPELL_CREEP_FACTOR = 0.2
local PARTICLE_INTERVAL = 0.3
local byUnit = __TS__New(Map)
local function canLifestealFrom(self, target)
    return not target:IsBuilding() and not target:IsOther() and not target:IsWard() and not target:IsCourier()
end
local function heal(self, entry, amount, event, isSpell)
    if amount <= 0 then
        return
    end
    local owner = entry.unit
    owner:HealWithParams(
        amount,
        event.inflictor or ({}),
        true,
        true,
        owner,
        isSpell
    )
    local now = GameRules:GetGameTime()
    if now - entry.particleAt < PARTICLE_INTERVAL then
        return
    end
    entry.particleAt = now
    local particle = ParticleManager:CreateParticle(isSpell and "particles/items3_fx/octarine_core_lifesteal.vpcf" or "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, owner)
    ParticleManager:ReleaseParticleIndex(particle)
end
local function onDamage(self, entry, event)
    local owner = entry.unit
    local target = event.unit
    if target:GetTeam() == owner:GetTeam() then
        return
    end
    local flags = event.damage_flags
    if bit.band(
        flags,
        bit.bor(DOTA_DAMAGE_FLAG_REFLECTION, DOTA_DAMAGE_FLAG_HPLOSS)
    ) ~= 0 then
        return
    end
    if event.inflictor == nil and event.damage_type == DAMAGE_TYPE_PHYSICAL then
        if entry.attack <= 0 then
            return
        end
        if bit.band(flags, DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK) ~= 0 then
            return
        end
        if not canLifestealFrom(nil, target) then
            return
        end
        local factor = target:IsHero() and 1 or ATTACK_CREEP_FACTOR
        heal(
            nil,
            entry,
            event.damage * entry.attack * factor / 100,
            event,
            false
        )
        return
    end
    if entry.spell <= 0 or event.damage_type == DAMAGE_TYPE_PURE then
        return
    end
    if bit.band(flags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) ~= 0 then
        return
    end
    if target:IsIllusion() or not canLifestealFrom(nil, target) then
        return
    end
    local factor = target:IsHero() and 1 or SPELL_CREEP_FACTOR
    heal(
        nil,
        entry,
        event.damage * entry.spell * factor / 100,
        event,
        true
    )
end
local function recompute(self, entry)
    local attack = 0
    local spell = 0
    local stale = {}
    for ____, ____value in __TS__Iterator(entry.sources) do
        local source = ____value[1]
        local rates = ____value[2]
        do
            if source:IsNull() then
                stale[#stale + 1] = source
                goto __continue17
            end
            attack = attack + rates.attack
            spell = spell + rates.spell
        end
        ::__continue17::
    end
    __TS__ArrayForEach(
        stale,
        function(____, source) return entry.sources:delete(source) end
    )
    entry.attack = attack
    entry.spell = spell
end
local function release(self, unitIndex, entry)
    byUnit:delete(unitIndex)
    if not entry.unit:IsNull() then
        ModifierEventHub:UnregisterDamageByAttacker(entry.unit, entry)
    end
end
____exports.Lifesteal = __TS__Class()
local Lifesteal = ____exports.Lifesteal
Lifesteal.name = "Lifesteal"
function Lifesteal.prototype.____constructor(self)
end
function Lifesteal.Set(self, unit, source, attack, spell)
    local unitIndex = unit:entindex()
    local entry = byUnit:get(unitIndex)
    if entry == nil then
        local created = {
            unit = unit,
            sources = __TS__New(Map),
            attack = 0,
            spell = 0,
            particleAt = -PARTICLE_INTERVAL
        }
        ModifierEventHub:RegisterDamageByAttacker(
            unit,
            created,
            function(event) return onDamage(nil, created, event) end
        )
        byUnit:set(unitIndex, created)
        entry = created
    end
    entry.sources:set(source, {attack = attack, spell = spell})
    recompute(nil, entry)
end
function Lifesteal.Remove(self, unit, source)
    local unitIndex = unit:entindex()
    local entry = byUnit:get(unitIndex)
    if entry == nil then
        return
    end
    entry.sources:delete(source)
    recompute(nil, entry)
    if entry.sources.size == 0 then
        release(nil, unitIndex, entry)
    end
end
function Lifesteal.Get(self, unit)
    local entry = byUnit:get(unit:entindex())
    return {attack = entry and entry.attack or 0, spell = entry and entry.spell or 0}
end
return ____exports
