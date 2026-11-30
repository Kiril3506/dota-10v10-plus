LinkLuaModifier("modifier_invoker_power_word_buff", "abilities/invoker/invoker_power_word_lua/invoker_power_word_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_power_word_debuff", "abilities/invoker/invoker_power_word_lua/invoker_power_word_lua.lua", LUA_MODIFIER_MOTION_NONE)


invoker_power_word_lua = class({})

function invoker_power_word_lua:CastFilterResultTarget(target)
    return UF_SUCCESS
end

function invoker_power_word_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then return end
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    local armor = self:GetLevelSpecialValueFor("armor_bonus", quas_level - 1)
    local magresist = self:GetLevelSpecialValueFor("magresist_bonus_pct", quas_level - 1)
    local duration = self:GetSpecialValueFor("duration")

    if target:GetTeamNumber() == caster:GetTeamNumber() then
        target:AddNewModifier(caster, self, "modifier_invoker_power_word_buff", {duration = duration})
    else
        target:AddNewModifier(caster, self, "modifier_invoker_power_word_debuff", {duration = duration})
    end
    target:EmitSound("Hero_OgreMagi.Bloodlust.Target")
end

-- ====== MODIFIER BUFF ======
modifier_invoker_power_word_buff = class({})

function modifier_invoker_power_word_buff:IsHidden() return false end
function modifier_invoker_power_word_buff:IsBuff() return true end
function modifier_invoker_power_word_buff:IsPurgable() return true end
function modifier_invoker_power_word_buff:GetTexture() return "witch_doctor_maledict" end
function modifier_invoker_power_word_buff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_invoker_power_word_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_invoker_power_word_buff:GetModifierPhysicalArmorBonus()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if not ability or not parent then return 0 end
    local caster = ability:GetCaster()
    if not caster then return 0 end
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    return ability:GetLevelSpecialValueFor("armor_bonus", quas_level - 1) or 0
end

function modifier_invoker_power_word_buff:GetModifierMagicalResistanceBonus()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if not ability or not parent then return 0 end
    local caster = ability:GetCaster()
    if not caster then return 0 end
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    return ability:GetLevelSpecialValueFor("magresist_bonus_pct", quas_level - 1) or 0
end

-- ====== MODIFIER DEBUFF ======
modifier_invoker_power_word_debuff = class({})

function modifier_invoker_power_word_debuff:IsHidden() return false end
function modifier_invoker_power_word_debuff:IsDebuff() return true end
function modifier_invoker_power_word_debuff:IsPurgable() return true end
function modifier_invoker_power_word_debuff:GetTexture() return "witch_doctor_maledict" end
function modifier_invoker_power_word_debuff:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_invoker_power_word_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_invoker_power_word_debuff:GetModifierPhysicalArmorBonus()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if not ability or not parent then return 0 end
    local caster = ability:GetCaster()
    if not caster then return 0 end
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    return -(ability:GetLevelSpecialValueFor("armor_bonus", quas_level - 1) or 0)
end

function modifier_invoker_power_word_debuff:GetModifierMagicalResistanceBonus()
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if not ability or not parent then return 0 end
    local caster = ability:GetCaster()
    if not caster then return 0 end
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    return -(ability:GetLevelSpecialValueFor("magresist_bonus_pct", quas_level - 1) or 0)
end
