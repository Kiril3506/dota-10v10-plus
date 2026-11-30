LinkLuaModifier("modifier_item_six_eyes_active","abilities/heroes/gojo/gojo_s.lua", LUA_MODIFIER_MOTION_NONE)

goju_remove_blindfold = goju_remove_blindfold or class({})

local SOUND = true

function goju_remove_blindfold:OnInventoryContentsChanged()
    if self:GetCaster():HasScepter() and SOUND then
        EmitSoundOn("Gojo.delirious", self:GetCaster())
        SOUND = false
    end
end

function goju_remove_blindfold:OnHeroCalculateStatBonus()
    self:OnInventoryContentsChanged()
end

function goju_remove_blindfold:OnSpellStart()
    if not IsServer() then return end
    local hCaster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    if not hCaster:HasModifier("modifier_item_six_eyes_active") then
        hCaster:AddNewModifier(hCaster, self, "modifier_item_six_eyes_active", {duration = duration})
    end
    self:EndCooldown()
    self:SetActivated(false)
end

modifier_item_six_eyes_active = modifier_item_six_eyes_active or class({})
function modifier_item_six_eyes_active:IsHidden() return false end
function modifier_item_six_eyes_active:RemoveOnDeath() return true end
function modifier_item_six_eyes_active:IsDebuff() return false end
function modifier_item_six_eyes_active:IsPurgable() return false end
function modifier_item_six_eyes_active:RemoveOnDeath() return not self:GetCaster():HasTalent("special_bonus_unique_gojo_5") end

function modifier_item_six_eyes_active:CheckState()
    local func = {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
    return not self.bIsActive and func
end

function modifier_item_six_eyes_active:OnCreated(hTable)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    if self.parent:IsNull() then self:Destroy() return end
    self.ability:EndCooldown()
    self.parent:StartGesture(ACT_DOTA_TINKER_REARM2)
    self.parent:SetBodygroupByName("eye_area", 1)    
    EmitSoundOn("Gojo.six_eyes", self.parent)

    local goju_domain_expansion = self.caster:FindAbilityByName("goju_domain_expansion")
    if goju_domain_expansion and not goju_domain_expansion:IsActivated() then
        goju_domain_expansion:SetActivated(true)
    end
        
    local particle_cast = "particles/gojo/dimension/six_eyes_buff.vpcf"
    local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_POINT_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControlEnt( effect_cast, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "ATTACH_EYEOFLIE1", Vector(0,0,0), true)
    ParticleManager:SetParticleControlEnt( effect_cast, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "ATTACH_EYEOFLIE2", Vector(0,0,0), true)
    self:AddParticle(effect_cast, false, false, -1, false, false)

    self:StartIntervalThink(1.0)
end

function modifier_item_six_eyes_active:OnIntervalThink()
    if not IsServer() then return end
    self.bIsActive = true
    self:StartIntervalThink(-1)
end

function modifier_item_six_eyes_active:OnDestroy()
    if not IsServer() then return end
    self.bIsActive = false
    self.parent:SetBodygroupByName("eye_area", 0)
    self.ability:StartCooldown(self.ability:GetCooldown(-1) * self.parent:GetCooldownReduction())
    local goju_domain_expansion = self.caster:FindAbilityByName("goju_domain_expansion")
    if goju_domain_expansion and goju_domain_expansion:IsActivated() then
        goju_domain_expansion:SetActivated(false)
    end
    self.ability:SetActivated(true)
    self.ability:StartCooldown(self.ability:GetCooldown(-1) * self.caster:GetCooldownReduction())
end