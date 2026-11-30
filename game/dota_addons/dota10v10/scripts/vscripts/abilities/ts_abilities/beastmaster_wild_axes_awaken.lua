local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local NATIVE_WILD_AXES = "beastmaster_wild_axes"
--- 兽王 野性之斧-觉醒：占原技能槽位提供自动施法开关，弹道与伤害仍由隐藏保留的原生技能负责。
-- autocast 开启后，施法距离内有敌方单位就朝最远的敌方英雄投斧，没有英雄时改朝最远的敌方单位。
____exports.BeastmasterWildAxesAwaken = __TS__Class()
local BeastmasterWildAxesAwaken = ____exports.BeastmasterWildAxesAwaken
BeastmasterWildAxesAwaken.name = "BeastmasterWildAxesAwaken"
__TS__ClassExtends(BeastmasterWildAxesAwaken, AutoCastAbility)
function BeastmasterWildAxesAwaken.prototype.getThinkInterval(self)
    return 1
end
function BeastmasterWildAxesAwaken.prototype.OnUpgrade(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function BeastmasterWildAxesAwaken.prototype.OnOwnerSpawned(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function BeastmasterWildAxesAwaken.prototype.OnSpellStart(self)
    if not IsServer() then
        return
    end
    self:castNativeAt(self:GetCursorPosition())
end
function BeastmasterWildAxesAwaken.prototype.OnAutoCastThink(self, caster)
    if not self:IsFullyCastable() then
        return
    end
    local range = getFullCastRange(nil, caster, self)
    local enemies = findEnemiesInRange(nil, caster, range, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC)
    local heroes = __TS__ArrayFilter(
        enemies,
        function(____, enemy) return enemy:IsHero() end
    )
    local target = heroes[#heroes] or enemies[#enemies]
    if target == nil then
        return
    end
    self:UseResources(true, false, false, true)
    self:castNativeAt(target:GetAbsOrigin())
end
function BeastmasterWildAxesAwaken.prototype.getNativeAbility(self)
    return self:GetCaster():FindAbilityByName(NATIVE_WILD_AXES)
end
function BeastmasterWildAxesAwaken.prototype.ensureNativeAbility(self)
    local caster = self:GetCaster()
    local native = self:getNativeAbility() or caster:AddAbility(NATIVE_WILD_AXES)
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
function BeastmasterWildAxesAwaken.prototype.castNativeAt(self, location)
    local native = self:ensureNativeAbility()
    if native == nil then
        return
    end
    self:GetCaster():SetCursorPosition(location)
    native:OnSpellStart()
    local throwDuration = self:GetSpecialValueFor("min_throw_duration")
    if self:GetCooldownTimeRemaining() < throwDuration then
        self:StartCooldown(throwDuration)
    end
end
BeastmasterWildAxesAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "beastmaster_wild_axes_awaken")},
    BeastmasterWildAxesAwaken
)
____exports.BeastmasterWildAxesAwaken = BeastmasterWildAxesAwaken
return ____exports
