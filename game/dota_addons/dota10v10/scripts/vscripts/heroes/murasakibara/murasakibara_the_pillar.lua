LinkLuaModifier("modifier_murasakibara_the_pillar", "heroes/murasakibara/murasakibara_the_pillar.lua", LUA_MODIFIER_MOTION_NONE)

murasakibara_the_pillar = class({})

if IsServer() then
    function murasakibara_the_pillar:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function murasakibara_the_pillar:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function murasakibara_the_pillar:GetIntrinsicModifierName()
    return "modifier_murasakibara_the_pillar"
end

--------------------------------------------------------------------------------
modifier_murasakibara_the_pillar = class({})

function modifier_murasakibara_the_pillar:IsHidden() return true end
function modifier_murasakibara_the_pillar:RemoveOnDeath() return false end

function modifier_murasakibara_the_pillar:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_DIRECT_PLAYER,
        MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
    }
end

function modifier_murasakibara_the_pillar:GetModifierMagicalResistanceDirectPlayer()
    local parent = self:GetParent()
    local str = parent:GetStrength()
    return str * self:GetAbility():GetSpecialValueFor("mag_res_per_str")
end

function modifier_murasakibara_the_pillar:GetModifierExtraHealthBonus()
    local parent = self:GetParent()
    local str = parent:GetStrength()
    return str * self:GetAbility():GetSpecialValueFor("extra_hp_per_str")
end

function modifier_murasakibara_the_pillar:CheckState()
    local parent = self:GetParent()
    local threshold = self:GetAbility():GetSpecialValueFor("hp_threshold_pct")
    
    if parent:GetHealthPercent() >= threshold then
        return {
            [MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
        }
    end
    return {}
end

function modifier_murasakibara_the_pillar:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_murasakibara_the_pillar:OnIntervalThink()
    local parent = self:GetParent()
    local threshold = self:GetAbility():GetSpecialValueFor("hp_threshold_pct")
    
    if parent:GetHealthPercent() >= threshold then
        if not self.pfx then
            self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_tree_linear_rocks.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:SetParticleControl(self.pfx, 1, Vector(100, 1, 1))
        end
    else
        if self.pfx then
            ParticleManager:DestroyParticle(self.pfx, false)
            ParticleManager:ReleaseParticleIndex(self.pfx)
            self.pfx = nil
        end
    end
end