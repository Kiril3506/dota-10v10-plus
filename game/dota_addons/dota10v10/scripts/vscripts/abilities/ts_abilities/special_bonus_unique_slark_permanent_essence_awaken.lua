local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ESSENCE_SHIFT_COUNTER = "modifier_slark_essence_shift_debuff_counter"
local ESSENCE_SHIFT_DEBUFF = "modifier_slark_essence_shift_debuff"
local ESSENCE_SHIFT_ICON = "slark_essence_shift"
local MIN_BASE_ATTRIBUTE = 1
local GAIN_POPUP_PARTICLE = "particles/msg_fx/msg_gold.vpcf"
____exports.SpecialBonusUniqueSlarkPermanentEssenceAwaken = __TS__Class()
local SpecialBonusUniqueSlarkPermanentEssenceAwaken = ____exports.SpecialBonusUniqueSlarkPermanentEssenceAwaken
SpecialBonusUniqueSlarkPermanentEssenceAwaken.name = "SpecialBonusUniqueSlarkPermanentEssenceAwaken"
__TS__ClassExtends(SpecialBonusUniqueSlarkPermanentEssenceAwaken, BaseAbility)
function SpecialBonusUniqueSlarkPermanentEssenceAwaken.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_slark_permanent_essence_awaken.name
end
SpecialBonusUniqueSlarkPermanentEssenceAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_slark_permanent_essence_awaken")},
    SpecialBonusUniqueSlarkPermanentEssenceAwaken
)
____exports.SpecialBonusUniqueSlarkPermanentEssenceAwaken = SpecialBonusUniqueSlarkPermanentEssenceAwaken
--- 斯拉克 精华侵蚀觉醒：亲手击杀被能量转移偷过属性的英雄时，把偷取量按比例转成双方的永久基础属性变化。
____exports.modifier_special_bonus_unique_slark_permanent_essence_awaken = __TS__Class()
local modifier_special_bonus_unique_slark_permanent_essence_awaken = ____exports.modifier_special_bonus_unique_slark_permanent_essence_awaken
modifier_special_bonus_unique_slark_permanent_essence_awaken.name = "modifier_special_bonus_unique_slark_permanent_essence_awaken"
__TS__ClassExtends(modifier_special_bonus_unique_slark_permanent_essence_awaken, BaseModifier)
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.GetTexture(self)
    return ESSENCE_SHIFT_ICON
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_DEATH, MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.OnDeath(self, event)
    if not IsServer() then
        return
    end
    local slark = self:GetParent()
    local victim = event.unit
    if not victim or victim:IsNull() or not victim:IsRealHero() or victim:IsIllusion() or victim:GetTeamNumber() == slark:GetTeamNumber() or event.attacker ~= slark or slark:IsIllusion() or slark:PassivesDisabled() or victim:IsReincarnating() then
        return
    end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or ability:GetLevel() <= 0 or not ability:IsActivated() then
        return
    end
    local stolenAttributes = self:getEssenceShiftStatLoss(victim, slark)
    if stolenAttributes <= 0 then
        return
    end
    local stealPct = ability:GetSpecialValueFor("permanent_steal_pct")
    local amount = math.max(
        1,
        math.floor(stolenAttributes * stealPct / 100)
    )
    self:drainBaseAttributes(victim, amount)
    self:gainBaseAttributes(slark, amount)
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.OnTooltip(self)
    return self:GetStackCount()
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.getEssenceShiftStatLoss(self, victim, slark)
    local statLoss = 0
    for ____, modifier in ipairs(victim:FindAllModifiersByName(ESSENCE_SHIFT_COUNTER)) do
        do
            if modifier:IsNull() or not self:isModifierFromSlark(modifier, slark) then
                goto __continue15
            end
            statLoss = math.max(
                statLoss,
                modifier:GetStackCount()
            )
        end
        ::__continue15::
    end
    if statLoss > 0 then
        return statLoss
    end
    for ____, modifier in ipairs(victim:FindAllModifiersByName(ESSENCE_SHIFT_DEBUFF)) do
        do
            if modifier:IsNull() or not self:isModifierFromSlark(modifier, slark) then
                goto __continue19
            end
            statLoss = statLoss + math.max(
                modifier:GetStackCount(),
                1
            )
        end
        ::__continue19::
    end
    return statLoss
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.isModifierFromSlark(self, modifier, slark)
    local slarkIndex = slark:GetEntityIndex()
    local caster = modifier:GetCaster()
    if caster and not caster:IsNull() and caster:GetEntityIndex() == slarkIndex then
        return true
    end
    local sourceAbility = modifier:GetAbility()
    if not sourceAbility or sourceAbility:IsNull() then
        return false
    end
    local abilityCaster = sourceAbility:GetCaster()
    return not not abilityCaster and not abilityCaster:IsNull() and abilityCaster:GetEntityIndex() == slarkIndex
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.drainBaseAttributes(self, victim, amount)
    local strength = self:drainableAmount(
        victim:GetBaseStrength(),
        amount
    )
    if strength > 0 then
        victim:ModifyStrength(-strength)
    end
    local agility = self:drainableAmount(
        victim:GetBaseAgility(),
        amount
    )
    if agility > 0 then
        victim:ModifyAgility(-agility)
    end
    local intellect = self:drainableAmount(
        victim:GetBaseIntellect(),
        amount
    )
    if intellect > 0 then
        victim:ModifyIntellect(-intellect)
    end
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.drainableAmount(self, baseAttribute, amount)
    return math.max(
        0,
        math.min(amount, baseAttribute - MIN_BASE_ATTRIBUTE)
    )
end
function modifier_special_bonus_unique_slark_permanent_essence_awaken.prototype.gainBaseAttributes(self, slark, amount)
    slark:ModifyStrength(amount)
    slark:ModifyAgility(amount)
    slark:ModifyIntellect(amount)
    self:SetStackCount(self:GetStackCount() + amount)
    PopupNumbers(
        slark,
        GAIN_POPUP_PARTICLE,
        Vector(208, 0, 255),
        2,
        amount,
        POPUP_SYMBOL_PRE_PLUS
    )
end
modifier_special_bonus_unique_slark_permanent_essence_awaken = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_slark_permanent_essence_awaken")},
    modifier_special_bonus_unique_slark_permanent_essence_awaken
)
____exports.modifier_special_bonus_unique_slark_permanent_essence_awaken = modifier_special_bonus_unique_slark_permanent_essence_awaken
return ____exports
