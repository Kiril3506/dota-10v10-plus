LinkLuaModifier( "modifier_rem_q_alt", "abilities/heroes/rem/rem_q_alt.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_rem_q_alt_buff", "abilities/heroes/rem/rem_q_alt.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_rem_q_alt_turn", "abilities/heroes/rem/rem_q_alt.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned_purge", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

rem_q_alt = class({})

function rem_q_alt:Precache(context)
    PrecacheResource("model", "models/update_heroes/rem/rem.vmdl", context)
    local particle_list = 
    {
        "particles/econ/items/earthshaker/egteam_set/hero_earthshaker_egset/earthshaker_echoslam_start_egset.vpcf",
        "particles/units/heroes/hero_visage/visage_familiar_base_attack.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function rem_q_alt:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function rem_q_alt:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function rem_q_alt:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_rem_q_alt_buff", {x=point.x, y=point.y, z=point.z})
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_rem_q_alt_turn", {})
    EmitSoundOn("rem_q", self:GetCaster())
    EmitSoundOn("Hero_Batrider.Firefly.Cast", self:GetCaster())
    local rem_w_alt = self:GetCaster():FindAbilityByName("rem_w_alt")
    rem_w_alt:SetActivated(false)
end

modifier_rem_q_alt_buff = class({})
function modifier_rem_q_alt_buff:IsHidden() return true end

function modifier_rem_q_alt_buff:OnCreated(kv)
    if not IsServer() then return end
    self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_1)
    self.point = Vector(kv.x,kv.y,kv.z)
    local casterLoc = self:GetCaster():GetAbsOrigin()
    self.position = self:GetCaster():GetAbsOrigin()
    local speed = 1800
    local destroy_radius = 100
    local intervals_per_second = speed / destroy_radius
    self.forwardVec = ( self.point - casterLoc ):Normalized()
    self:StartIntervalThink(FrameTime())
end

function modifier_rem_q_alt_buff:OnIntervalThink()
    if not IsServer() then return end
    self.position = self.position + self.forwardVec * ( 1800 / 18 )
    self:GetParent():SetAbsOrigin(self.position)
    if ( self.point - self.position ):Length2D() <= 1800 / 18 then
        if not self:IsNull() then
            self:Destroy()
        end
    end
end

function modifier_rem_q_alt_buff:CheckState()
    local funcs = 
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
    return funcs
end

function modifier_rem_q_alt_buff:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_rem_q_alt", {duration = 0.4})
end

modifier_rem_q_alt = class({})
function modifier_rem_q_alt:IsHidden() return true end

function modifier_rem_q_alt:OnDestroy()
    if not IsServer() then return end
    local mod = self:GetCaster():FindModifierByName("modifier_rem_q_alt_turn")
    if mod and not mod:IsNull() then 
        mod:Destroy()
    end
    FindClearSpaceForUnit( self:GetParent(), self:GetParent():GetAbsOrigin(), true )
    EmitSoundOn("Hero_EarthShaker.EchoSlam", self:GetCaster())
    local stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration") + self:GetCaster():FindTalentValue("special_bonus_birzha_rem_3")
    local radius = self:GetAbility():GetSpecialValueFor("radius")
    local damage = self:GetAbility():GetSpecialValueFor("damage")
    local damage_factor = self:GetAbility():GetSpecialValueFor("damage_factor") * self:GetCaster():GetAverageTrueAttackDamage(nil) / 100
    local bashpoint = self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * 450
    bashpoint = GetGroundPosition(bashpoint, self:GetCaster())
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), bashpoint, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for i,enemy in ipairs(units) do
        ApplyDamage({victim = enemy, attacker = self:GetCaster(), ability = self:GetAbility(), damage = damage + damage_factor, damage_type = DAMAGE_TYPE_PHYSICAL})
        enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_birzha_stunned_purge", {duration = stun_duration * (1-enemy:GetStatusResistance()) })
    end
    local rem_w_alt = self:GetCaster():FindAbilityByName("rem_w_alt")
    rem_w_alt:SetActivated(true)
    local particle = ParticleManager:CreateParticle("particles/econ/items/earthshaker/egteam_set/hero_earthshaker_egset/earthshaker_echoslam_start_egset.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 0, Vector(bashpoint.x,bashpoint.y,bashpoint.z))
    ParticleManager:SetParticleControl(particle, 1, Vector(250,250,bashpoint.z))
    ParticleManager:SetParticleControl(particle, 2, Vector(bashpoint.x,bashpoint.y,bashpoint.z))
end

modifier_rem_q_alt_turn = class({})
function modifier_rem_q_alt_turn:IsHidden() return true end
function modifier_rem_q_alt_turn:IsPurgable() return false end

function modifier_rem_q_alt_turn:DeclareFunctions()
    return {MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE}
end

function modifier_rem_q_alt_turn:GetModifierTurnRate_Percentage()
    return self:GetAbility():GetSpecialValueFor("turn_rate_slow")
end