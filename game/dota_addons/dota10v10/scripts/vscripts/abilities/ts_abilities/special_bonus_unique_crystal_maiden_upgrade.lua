local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____unit_2Dhelper = require("modules.helper.unit-helper")
local IsEnemyTeam = ____unit_2Dhelper.IsEnemyTeam
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____awaken_2Dmagic_2Dimmunity = require("abilities.ts_abilities.shared.awaken-magic-immunity")
local applyAwakenMagicImmunity = ____awaken_2Dmagic_2Dimmunity.applyAwakenMagicImmunity
--- 水晶室女 极寒领域-觉醒：引导期间获得技能免疫，并附带一次指向性技能免疫。
-- 引导时长远超真 BKB 上限，故收回时只 Destroy 本次拿到的句柄，不能凭剩余时间判断（会误删真 BKB）。
____exports.SpecialBonusUniqueCrystalMaidenUpgrade = __TS__Class()
local SpecialBonusUniqueCrystalMaidenUpgrade = ____exports.SpecialBonusUniqueCrystalMaidenUpgrade
SpecialBonusUniqueCrystalMaidenUpgrade.name = "SpecialBonusUniqueCrystalMaidenUpgrade"
__TS__ClassExtends(SpecialBonusUniqueCrystalMaidenUpgrade, BaseAbility)
function SpecialBonusUniqueCrystalMaidenUpgrade.prototype.GetIntrinsicModifierName(self)
    return "modifier_special_bonus_unique_crystal_maiden_upgrade"
end
SpecialBonusUniqueCrystalMaidenUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_crystal_maiden_upgrade")},
    SpecialBonusUniqueCrystalMaidenUpgrade
)
____exports.SpecialBonusUniqueCrystalMaidenUpgrade = SpecialBonusUniqueCrystalMaidenUpgrade
____exports.modifier_special_bonus_unique_crystal_maiden_upgrade = __TS__Class()
local modifier_special_bonus_unique_crystal_maiden_upgrade = ____exports.modifier_special_bonus_unique_crystal_maiden_upgrade
modifier_special_bonus_unique_crystal_maiden_upgrade.name = "modifier_special_bonus_unique_crystal_maiden_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_crystal_maiden_upgrade, BaseModifier)
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST, MODIFIER_EVENT_ON_ABILITY_END_CHANNEL}
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    if not self:isOwnFreezingField(event) then
        return
    end
    local ability = self:GetAbility()
    if not ability then
        return
    end
    local duration = event.ability:GetChannelTime()
    if duration <= 0 then
        return
    end
    local parent = self:GetParent()
    self.immunity = applyAwakenMagicImmunity(nil, parent, ability, duration)
    parent:AddNewModifier(parent, ability, ____exports.modifier_special_bonus_unique_crystal_maiden_upgrade_shield.name, {duration = duration})
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.OnAbilityEndChannel(self, event)
    if not IsServer() then
        return
    end
    if not self:isOwnFreezingField(event) then
        return
    end
    local immunity = self.immunity
    self.immunity = nil
    if not immunity or immunity:IsNull() then
        return
    end
    immunity:Destroy()
end
function modifier_special_bonus_unique_crystal_maiden_upgrade.prototype.isOwnFreezingField(self, event)
    return event.unit == self:GetParent() and event.ability:GetAbilityName() == "crystal_maiden_freezing_field"
end
modifier_special_bonus_unique_crystal_maiden_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_crystal_maiden_upgrade")},
    modifier_special_bonus_unique_crystal_maiden_upgrade
)
____exports.modifier_special_bonus_unique_crystal_maiden_upgrade = modifier_special_bonus_unique_crystal_maiden_upgrade
____exports.modifier_special_bonus_unique_crystal_maiden_upgrade_shield = __TS__Class()
local modifier_special_bonus_unique_crystal_maiden_upgrade_shield = ____exports.modifier_special_bonus_unique_crystal_maiden_upgrade_shield
modifier_special_bonus_unique_crystal_maiden_upgrade_shield.name = "modifier_special_bonus_unique_crystal_maiden_upgrade_shield"
__TS__ClassExtends(modifier_special_bonus_unique_crystal_maiden_upgrade_shield, BaseModifier)
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.IsDebuff(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.GetTexture(self)
    return "item_sphere"
end
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_ABSORB_SPELL}
end
function modifier_special_bonus_unique_crystal_maiden_upgrade_shield.prototype.GetAbsorbSpell(self, event)
    if not IsServer() then
        return 0
    end
    local parent = self:GetParent()
    if not IsEnemyTeam(
        nil,
        event.ability:GetCaster(),
        parent
    ) then
        return 0
    end
    local particle = ParticleManager:CreateParticle("particles/items_fx/immunity_sphere.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(particle)
    parent:EmitSound("DOTA_Item.LinkensSphere.Activate")
    self:Destroy()
    return 1
end
modifier_special_bonus_unique_crystal_maiden_upgrade_shield = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_crystal_maiden_upgrade")},
    modifier_special_bonus_unique_crystal_maiden_upgrade_shield
)
____exports.modifier_special_bonus_unique_crystal_maiden_upgrade_shield = modifier_special_bonus_unique_crystal_maiden_upgrade_shield
return ____exports
