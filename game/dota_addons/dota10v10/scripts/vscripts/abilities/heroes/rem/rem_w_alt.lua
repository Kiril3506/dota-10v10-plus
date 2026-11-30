LinkLuaModifier( "modifier_rem_w_alt", "abilities/heroes/rem/rem_w_alt.lua", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_rem_w_alt_activate", "abilities/heroes/rem/rem_w_alt.lua", LUA_MODIFIER_MOTION_HORIZONTAL )
LinkLuaModifier( "modifier_birzha_stunned_purge", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

rem_w_alt = class({})

function rem_w_alt:Precache(context)
    local particle_list = {
        "particles/units/heroes/hero_rattletrap/rattletrap_hookshot.vpcf",
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function rem_w_alt:GetCastRange(location, target)
    return self:GetSpecialValueFor("cast_range")
end

function rem_w_alt:OnAbilityPhaseStart()
    if not IsServer() then return end
        self:GetCaster():StartGesture(ACT_DOTA_CAST_ABILITY_2)
    return true
end

function rem_w_alt:CastFilterResultTarget(target)
    if target == self:GetCaster() then
        return UF_FAIL_CUSTOM
    end
    if target:IsMagicImmune() and not self:GetCaster():HasTalent("special_bonus_unique_rem_5") then
        return UF_FAIL_MAGIC_IMMUNE_ENEMY
    end
    return UF_SUCCESS
end

function rem_w_alt:GetCustomCastErrorTarget(target)
    if target == self:GetCaster() then
        return "#dota_hud_error_cant_cast_on_self"
    end
end

function rem_w_alt:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local caster_origin = caster:GetAbsOrigin()
    local target_origin = target:GetAbsOrigin()
    local speed = self:GetSpecialValueFor("speed")
    local hookshot_duration = ((self:GetSpecialValueFor("cast_range") + self:GetCaster():GetCastRangeBonus()) / self:GetSpecialValueFor("speed")) * 2
    if target:TriggerSpellAbsorb(self) then return end
    local tracking_proj = {
        EffectName = "",
        Ability = self,
        iMoveSpeed = speed,
        Source = caster,
        Target = target,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
        bDodgeable = false
    }
    self.projectile = ProjectileManager:CreateTrackingProjectile(tracking_proj)
    local rem_q_alt = caster:FindAbilityByName("rem_q_alt")
    rem_q_alt:SetActivated(false)
    caster:AddNewModifier(caster, self, "modifier_rem_w_alt_activate", {duration = 1.5})
    caster:EmitSound("Hero_Rattletrap.Hookshot.Fire")
    self.hookshot_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/rattletrap_hookshot.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControlEnt(self.hookshot_particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_attack1", caster:GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(self.hookshot_particle, 1, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(self.hookshot_particle, 2, Vector(speed, 0, 0))
    ParticleManager:SetParticleControl(self.hookshot_particle, 3, Vector(hookshot_duration, 0, 0))
end

function rem_w_alt:OnProjectileHit(hTarget, vLocation)
    if not IsServer() then return end
    if hTarget then
        if not hTarget:IsAlive() then return end
        self:GetCaster():StopSound("Hero_Rattletrap.Hookshot.Fire")
        if hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() and hTarget:IsMagicImmune() and not self:GetCaster():HasTalent("special_bonus_unique_rem_5") then
            ParticleManager:DestroyParticle(self.hookshot_particle, false)
            local rem_q_alt = self:GetCaster():FindAbilityByName("rem_q_alt")
            rem_q_alt:SetActivated(true)
            return 
        end
        hTarget:EmitSound("Hero_Rattletrap.Hookshot.Impact")
        hTarget:AddNewModifier(self:GetCaster(), self, "modifier_rem_w_alt", {})
    end
end

modifier_rem_w_alt = class({})
function modifier_rem_w_alt:IsPurgable() return false end
function modifier_rem_w_alt:IsHidden() return true end

function modifier_rem_w_alt:OnCreated(params)
    if not IsServer() then return end
    self.enemies_hit = {}
    self:GetParent():EmitSound("Hero_Rattletrap.Hookshot.Retract")
    self:StartIntervalThink(FrameTime())
    if self:ApplyHorizontalMotionController() == false then 
        if not self:IsNull() then
            self:Destroy()
        end
        return
    end
end

function modifier_rem_w_alt:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local stun_radius = ability:GetSpecialValueFor("stun_radius")
    local damage = ability:GetSpecialValueFor("damage")
    local stun_duration = ability:GetSpecialValueFor("stun_duration")
    local flag = DOTA_UNIT_TARGET_FLAG_NONE
    local distance = GetDistance(caster, self:GetParent())
    if distance >= 1200 then 
        self:Destroy()
    end
    if caster:HasTalent("special_bonus_unique_rem_5") then 
        flag = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    end
    local units = FindUnitsInRadius(caster:GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, stun_radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, flag, FIND_ANY_ORDER, false)
    for _, unit in pairs(units) do
        if unit:GetTeamNumber() ~= caster:GetTeamNumber() then
            if unit ~= self:GetParent() then
                if not self.enemies_hit[unit:GetEntityIndex()] then
                    local damageTable = {
                        victim = unit,
                        damage = damage,
                        damage_type = DAMAGE_TYPE_PHYSICAL,
                        damage_flags = DOTA_DAMAGE_FLAG_NONE,
                        attacker = caster,
                        ability  = ability
                    }
                    ApplyDamage(damageTable)
                    self.enemies_hit[unit:GetEntityIndex()] = true
                    unit:AddNewModifier(caster, ability, "modifier_birzha_stunned_purge", {duration = stun_duration})
                    if caster:HasScepter() then
                        unit:AddNewModifier(caster, ability, "modifier_rem_w_alt", {})
                    end
                end
            end
        end
    end
end

function modifier_rem_w_alt:UpdateHorizontalMotion( me, dt )
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local speed = ability:GetSpecialValueFor("speed")
    local unit_location = me:GetOrigin()
    local vector_distance = caster:GetOrigin() - unit_location
    local distance = (vector_distance):Length2D()
    local direction = (vector_distance):Normalized()
    me:SetOrigin(unit_location + direction * speed * dt)
    if distance <= ability:GetSpecialValueFor("latch_radius") then
        if not self:IsNull() then
            self:Destroy()
        end
    end
end

function modifier_rem_w_alt:OnHorizontalMotionInterrupted()
    if not self:IsNull() then
        self:Destroy()
    end
end

function modifier_rem_w_alt:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local damage = ability:GetSpecialValueFor("damage")
    local stun_duration = ability:GetSpecialValueFor("stun_duration")
    parent:RemoveHorizontalMotionController( self )
    parent:StopSound("Hero_Rattletrap.Hookshot.Retract")
    parent:EmitSound("Hero_Rattletrap.Hookshot.Damage")
    if caster:HasScepter() then
        local cooldown_reduction = ability:GetSpecialValueFor("scepter_cooldown_reduction")
        for i = 0, caster:GetAbilityCount()-1 do
        local current_ability = caster:GetAbilityByIndex(i)
            if current_ability and not current_ability:IsAttributeBonus() and not current_ability:IsCooldownReady() then
                local cooldown = current_ability:GetCooldownTime()
                print(cooldown)
                current_ability:EndCooldown()
                current_ability:StartCooldown(cooldown - cooldown_reduction)
            end
        end
    end
    local rem_q_alt = caster:FindAbilityByName("rem_q_alt")
    rem_q_alt:SetActivated(true)
    if parent:GetTeamNumber() ~= caster:GetTeamNumber() then
        if parent:IsMagicImmune() and not self:GetCaster():HasTalent("special_bonus_unique_rem_5") then return end
        local damageTable = {
            victim = parent,
            damage = damage,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            damage_flags = DOTA_DAMAGE_FLAG_NONE,
            attacker = caster,
            ability  = ability
        }
        ApplyDamage(damageTable)
        parent:AddNewModifier(caster, ability, "modifier_birzha_stunned_purge", {duration = stun_duration})
    end
end

function modifier_rem_w_alt:CheckState()
    return {[MODIFIER_STATE_STUNNED] = true}
end

function modifier_rem_w_alt:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION
    }
    return funcs
end

function modifier_rem_w_alt:GetOverrideAnimation()
    return ACT_DOTA_RATTLETRAP_HOOKSHOT_LOOP
end

modifier_rem_w_alt_activate = class({})
function modifier_rem_w_alt_activate:IsHidden() return true end
function modifier_rem_w_alt_activate:IsPurgable() return false end

function modifier_rem_w_alt_activate:OnDestroy()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local rem_q_alt = caster:FindAbilityByName("rem_q_alt")
    if not rem_q_alt:IsActivated() then 
        rem_q_alt:SetActivated(false)
    end
end