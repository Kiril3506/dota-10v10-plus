LinkLuaModifier("modifier_gold_aura_custom", "heroes/hero_oracle/gold_aura_custom", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gold_aura_custom_effect", "heroes/hero_oracle/gold_aura_custom", LUA_MODIFIER_MOTION_NONE)

gold_aura_custom = class({})

function gold_aura_custom:GetIntrinsicModifierName()
    return "modifier_gold_aura_custom"
end

modifier_gold_aura_custom = class({
    IsHidden = function() return true end,
    IsPurgable = function() return false end,
    RemoveOnDeath = function() return false end,
    IsAura = function() return true end,
    GetModifierAura = function() return "modifier_gold_aura_custom_effect" end,
    GetAuraRadius = function(self) return self:GetAbility():GetSpecialValueFor("radius") end,
    GetAuraSearchTeam = function() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end,
    GetAuraSearchType = function() return DOTA_UNIT_TARGET_HERO end,
    GetAuraEntityReject = function() return false end
})

modifier_gold_aura_custom_effect = class({
    IsHidden = function() return false end,
    IsPurgable = function() return false end,
    RemoveOnDeath = function() return true end
})

function modifier_gold_aura_custom_effect:OnCreated()
    if not IsServer() then return end
    self.accumulated_gold = 0
    self:StartIntervalThink(1.0)
end

function modifier_gold_aura_custom_effect:OnIntervalThink()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local gpm = ability:GetSpecialValueFor("gpm")
    local gold_tick = gpm / 60

    if parent == caster then
        gold_tick = gold_tick * ability:GetSpecialValueFor("self_multiplier")
    end

    self.accumulated_gold = self.accumulated_gold + gold_tick
    local integer_gold = math.floor(self.accumulated_gold)

    if integer_gold >= 1 then
        parent:ModifyGold(integer_gold, false, DOTA_ModifyGold_Unspecified)
        self.accumulated_gold = self.accumulated_gold - integer_gold
    end
end