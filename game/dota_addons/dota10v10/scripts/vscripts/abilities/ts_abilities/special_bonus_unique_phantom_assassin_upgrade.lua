local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____awaken_2Dmagic_2Dimmunity = require("abilities.ts_abilities.shared.awaken-magic-immunity")
local applyAwakenMagicImmunity = ____awaken_2Dmagic_2Dimmunity.applyAwakenMagicImmunity
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local modifier_autocast_think = ____auto_2Dcast_2Dability.modifier_autocast_think
local willReflect = ____auto_2Dcast_2Dability.willReflect
local NATIVE_DAGGER = "phantom_assassin_stifling_dagger"
local PHANTOM_STRIKE = "phantom_assassin_phantom_strike"
--- 幻影刺客 窒碍短匕-觉醒：占原技能槽位提供自动施法开关，投掷效果由隐藏保留的原生技能负责；
-- 施放短匕或幻影突袭后获得短暂魔法免疫。键名带 special_bonus_ 前缀，供短匕弹道速度的觉醒加成引用。
-- autocast 开启后，对射程内随机一名敌方英雄投掷，会反弹指向性技能的目标不投。
____exports.SpecialBonusUniquePhantomAssassinUpgrade = __TS__Class()
local SpecialBonusUniquePhantomAssassinUpgrade = ____exports.SpecialBonusUniquePhantomAssassinUpgrade
SpecialBonusUniquePhantomAssassinUpgrade.name = "SpecialBonusUniquePhantomAssassinUpgrade"
__TS__ClassExtends(SpecialBonusUniquePhantomAssassinUpgrade, AutoCastAbility)
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_phantom_assassin_upgrade.name
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.OnUpgrade(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.OnOwnerSpawned(self)
    if not IsServer() then
        return
    end
    self:ensureNativeAbility()
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.OnSpellStart(self)
    if not IsServer() then
        return
    end
    local target = self:GetCursorTarget()
    if target == nil then
        return
    end
    if willReflect(nil, target) then
        local nativeDagger = self:ensureNativeAbility()
        if nativeDagger ~= nil then
            target:TriggerSpellReflect(nativeDagger)
        end
        return
    end
    self:throwDagger(target)
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.OnAutoCastThink(self, caster)
    if not self:IsFullyCastable() then
        return
    end
    local candidates = __TS__ArrayFilter(
        findEnemiesInRange(
            nil,
            caster,
            getFullCastRange(nil, caster, self),
            1,
            131072 + 8192
        ),
        function(____, enemy) return not willReflect(nil, enemy) end
    )
    if #candidates == 0 then
        return
    end
    local target = candidates[RandomInt(0, #candidates - 1) + 1]
    self:UseResources(true, false, false, true)
    self:throwDagger(target)
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.grantMagicImmunity(self, durationKey, playSound)
    if playSound == nil then
        playSound = true
    end
    applyAwakenMagicImmunity(
        nil,
        self:GetCaster(),
        self,
        self:GetSpecialValueFor(durationKey),
        playSound
    )
end
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.ensureNativeAbility(self)
    local caster = self:GetCaster()
    local native = caster:FindAbilityByName(NATIVE_DAGGER) or caster:AddAbility(NATIVE_DAGGER)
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
function SpecialBonusUniquePhantomAssassinUpgrade.prototype.throwDagger(self, target)
    local native = self:ensureNativeAbility()
    if native == nil then
        return
    end
    self:GetCaster():SetCursorCastTarget(target)
    native:OnSpellStart()
    self:grantMagicImmunity("dagger_immune_duration", false)
end
SpecialBonusUniquePhantomAssassinUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_phantom_assassin_upgrade")},
    SpecialBonusUniquePhantomAssassinUpgrade
)
____exports.SpecialBonusUniquePhantomAssassinUpgrade = SpecialBonusUniquePhantomAssassinUpgrade
--- 觉醒的 intrinsic：继承共享的 autocast 思考，额外监听幻影突袭真正释放后给自己魔法免疫。
____exports.modifier_special_bonus_unique_phantom_assassin_upgrade = __TS__Class()
local modifier_special_bonus_unique_phantom_assassin_upgrade = ____exports.modifier_special_bonus_unique_phantom_assassin_upgrade
modifier_special_bonus_unique_phantom_assassin_upgrade.name = "modifier_special_bonus_unique_phantom_assassin_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_phantom_assassin_upgrade, modifier_autocast_think)
function modifier_special_bonus_unique_phantom_assassin_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_special_bonus_unique_phantom_assassin_upgrade.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    if event.unit ~= self:GetParent() then
        return
    end
    if event.ability:GetAbilityName() ~= PHANTOM_STRIKE then
        return
    end
    local awaken = self:GetAbility()
    if awaken ~= nil then
        awaken:grantMagicImmunity("strike_immune_duration")
    end
end
modifier_special_bonus_unique_phantom_assassin_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_phantom_assassin_upgrade")},
    modifier_special_bonus_unique_phantom_assassin_upgrade
)
____exports.modifier_special_bonus_unique_phantom_assassin_upgrade = modifier_special_bonus_unique_phantom_assassin_upgrade
return ____exports
