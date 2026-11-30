LinkLuaModifier( "modifier_ability_leader_smoke", "abilities/ability_leader_smoke.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_smoke = class({})

function ability_leader_smoke:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

function ability_leader_smoke:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

-- function ability_leader_smoke:GetCooldown()
--     return 300
-- end

function ability_leader_smoke:OnSpellStart()
	CreateModifierThinker(self:GetCaster(), self, "modifier_ability_leader_smoke", {duration = 1}, self:GetCursorPosition(), self:GetCaster():GetTeamNumber(), false)
end

modifier_ability_leader_smoke = class({})
function modifier_ability_leader_smoke:IsHidden() return true end
function modifier_ability_leader_smoke:IsDebuff() return false end
function modifier_ability_leader_smoke:IsPurgable() return false end
function modifier_ability_leader_smoke:IsPurgeException() return false end
function modifier_ability_leader_smoke:IsStunDebuff() return false end
function modifier_ability_leader_smoke:RemoveOnDeath() return true end
function modifier_ability_leader_smoke:DestroyOnExpire() return true end

function modifier_ability_leader_smoke:OnCreated()
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_smokebomb.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pcf, 1, Vector(300,300,300))
    ParticleManager:DestroyParticle(pcf, false)
    ParticleManager:ReleaseParticleIndex(pcf)
    self:GetParent():EmitSound("DOTA_Item.SmokeOfDeceit.Activate")
    local particle = ParticleManager:CreateParticle("particles/items2_fx/smoke_of_deceit.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    ParticleManager:SetParticleControl(particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(particle, 1, Vector(300, 1, 300))
    ParticleManager:ReleaseParticleIndex(particle)
    local visibility_radius = self:GetAbility():GetSpecialValueFor("visibility_radius")
    local bonus_movement_speed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_smoke_of_deceit", {duration = self:GetAbility():GetSpecialValueFor("duration"), bonus_movement_speed = bonus_movement_speed, visibility_radius = visibility_radius, secondary_application_radius = 0})
    end
end

-- function modifier_ability_leader_smoke:IsAura() return true end
-- function modifier_ability_leader_smoke:GetModifierAura() return "modifier_smoke_of_deceit" end
-- function modifier_ability_leader_smoke:GetAuraRadius() return 300 end
-- function modifier_ability_leader_smoke:GetAuraDuration() return self:GetAbility():GetSpecialValueFor("duration") end
-- function modifier_ability_leader_smoke:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
-- function modifier_ability_leader_smoke:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
-- function modifier_ability_leader_smoke:GetAuraSearchFlags() return 0 end