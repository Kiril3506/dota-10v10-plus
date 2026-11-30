local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local willReflect = ____auto_2Dcast_2Dability.willReflect
local NATIVE_TRACK = "bounty_hunter_track"
local SHURIKEN_TOSS = "bounty_hunter_shuriken_toss"
local TRACK_MODIFIER = "modifier_bounty_hunter_track"
--- 赏金猎人 追踪术-觉醒：占原技能槽位提供自动施法开关，追踪效果仍由隐藏保留的原生技能负责，
-- 每次追踪后对目标补一发投掷飞镖。
____exports.BountyHunterTrackAwaken = __TS__Class()
local BountyHunterTrackAwaken = ____exports.BountyHunterTrackAwaken
BountyHunterTrackAwaken.name = "BountyHunterTrackAwaken"
__TS__ClassExtends(BountyHunterTrackAwaken, AutoCastAbility)
function BountyHunterTrackAwaken.prototype.OnUpgrade(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function BountyHunterTrackAwaken.prototype.OnOwnerSpawned(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function BountyHunterTrackAwaken.prototype.OnSpellStart(self)
    if not IsServer() then
        return
    end
    local target = self:GetCursorTarget()
    if target == nil or willReflect(nil, target) then
        return
    end
    self:trackTarget(target)
end
function BountyHunterTrackAwaken.prototype.OnAutoCastThink(self, caster)
    if not self:IsFullyCastable() then
        return
    end
    local enemies = findEnemiesInRange(
        nil,
        caster,
        getFullCastRange(nil, caster, self),
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS
    )
    local candidates = __TS__ArrayFilter(
        enemies,
        function(____, enemy) return not willReflect(nil, enemy) end
    )
    local target = __TS__ArrayFind(
        candidates,
        function(____, enemy) return not enemy:HasModifier(TRACK_MODIFIER) end
    ) or candidates[1]
    if target == nil then
        return
    end
    self:UseResources(true, false, false, true)
    self:trackTarget(target)
end
function BountyHunterTrackAwaken.prototype.ensureNativeAbility(self)
    local caster = self:GetCaster()
    local native = caster:FindAbilityByName(NATIVE_TRACK) or caster:AddAbility(NATIVE_TRACK)
    if native == nil then
        return nil
    end
    native:SetLevel(math.max(
        1,
        self:GetLevel()
    ))
    native:SetHidden(true)
    return native
end
function BountyHunterTrackAwaken.prototype.trackTarget(self, target)
    local native = self:ensureNativeAbility()
    if native == nil then
        return
    end
    self:GetCaster():SetCursorCastTarget(target)
    native:OnSpellStart()
    self:tossShuriken()
end
function BountyHunterTrackAwaken.prototype.tossShuriken(self)
    local caster = self:GetCaster()
    local shuriken = caster:FindAbilityByName(SHURIKEN_TOSS)
    if shuriken == nil or shuriken:GetLevel() < 1 then
        return
    end
    local manaCost = shuriken:GetManaCost(-1)
    if caster:GetMana() < manaCost then
        return
    end
    caster:SpendMana(manaCost, shuriken)
    shuriken:OnSpellStart()
end
BountyHunterTrackAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "bounty_hunter_track_awaken")},
    BountyHunterTrackAwaken
)
____exports.BountyHunterTrackAwaken = BountyHunterTrackAwaken
return ____exports
