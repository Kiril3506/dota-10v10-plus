LinkLuaModifier("modifier_kirito_mark", "abilities/heroes/kirito/kirito_mark.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_mark_damage", "abilities/heroes/kirito/kirito_mark.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_mark_handler", "abilities/heroes/kirito/kirito_mark.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_mark_effect", "abilities/heroes/kirito/kirito_mark.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_mark_bkb", "abilities/heroes/kirito/kirito_mark.lua", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE)

kirito_mark = class({})

function kirito_mark:Precache(context)
    if self:GetCaster() and self:GetCaster():IsIllusion() then return end
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_parry.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_sai_ultimate_crit.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_vulnerable_marker.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_vulnerable_marker_alt.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom_stack.vpcf", context )
    PrecacheResource( "particle", "particles/kirito/kirito_mark_active__crit.vpcf", context )
end

function kirito_mark:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function kirito_mark:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function kirito_mark:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function kirito_mark:GetIntrinsicModifierName()
    if not self:GetCaster() or self:GetCaster():IsIllusion() then return end
    return "modifier_kirito_mark_handler"
end

function kirito_mark:OnSpellStart()
    if not IsServer() then return end
    local point = self:GetCursorPosition()
    if point == self:GetCaster():GetAbsOrigin() then
        point = point + self:GetCaster():GetForwardVector()
    end
    local parry_duration = self:GetSpecialValueFor("parry_duration")
    local shard_duration = self:GetSpecialValueFor("shard_duration")
    local direction = (point - self:GetCaster():GetAbsOrigin())
    direction.z = 0
    direction = direction:Normalized()
    self:GetCaster():SetForwardVector(direction)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_kirito_mark", {duration = parry_duration})
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_kirito_mark_bkb", {duration = shard_duration})
end

function kirito_mark:ParryEffect(target)
    local parry_stun_duration = self:GetSpecialValueFor("parry_stun_duration")
    target:EmitSound("Hero_Kez.Parry.Sai.Block")
    target:AddNewModifier(self:GetCaster(), self, "modifier_bashed", {duration = parry_stun_duration * (1 - target:GetStatusResistance())})
end

function kirito_mark:AttackBashed(target, parry, damage, damage_type)
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local parry_stun_duration = self:GetSpecialValueFor("parry_stun_duration")
    local crit_pct = self:GetSpecialValueFor("crit_damage")
    if crit_pct <= 0 then crit_pct = 150 end

    local bonus_damage = damage * (crit_pct / 100)
    local total_crit = damage + bonus_damage

    if parry then
        stun_duration = stun_duration + parry_stun_duration
    end
    target:AddNewModifier(self:GetCaster(), self, "modifier_bashed", {duration = stun_duration * (1 - target:GetStatusResistance())})

    if not parry then 
        local damageTable = {
            victim = target,
            attacker = self:GetCaster(),
            damage = bonus_damage,
            damage_type = damage_type,
            damage_flags = DOTA_DAMAGE_FLAG_NONE,
            ability = self
        }
        ApplyDamage(damageTable)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, target, total_crit, nil)
        local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_CUSTOMORIGIN, target )
        ParticleManager:SetParticleControlEnt( nFXIndex, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true )
        ParticleManager:SetParticleControl( nFXIndex, 1, target:GetOrigin() )
        ParticleManager:SetParticleControlForward( nFXIndex, 1, self:GetCaster():GetForwardVector() )
        ParticleManager:SetParticleControlEnt( nFXIndex, 10, target, PATTACH_ABSORIGIN_FOLLOW, nil, target:GetOrigin(), true )
        ParticleManager:ReleaseParticleIndex( nFXIndex )
        target:EmitSound("Hero_PhantomAssassin.CoupDeGrace")
    end

    local coup_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_kez/kez_sai_ultimate_crit.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(coup_pfx, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(coup_pfx, 1, target:GetAbsOrigin())
    local line = (target:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()):Normalized()
    ParticleManager:SetParticleControlTransformForward( coup_pfx, 1, target:GetOrigin(), -line )
    ParticleManager:ReleaseParticleIndex(coup_pfx)
    target:EmitSound("Hero_Kez.Sai.Crit")
end

function kirito_mark:AddTargetMark(target, full_chance)
    local vuln_duration = self:GetSpecialValueFor("vuln_duration")
    local stacks = self:GetSpecialValueFor("stacks_count")
    local chance = 100
    if not full_chance then
        chance = self:GetSpecialValueFor("sai_proc_vuln_chance")
    end
    if RollPseudoRandomPercentage(chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, self:GetCaster()) then
        local mod = target:FindModifierByName("modifier_kirito_mark_effect")
        if not mod then 
            target:AddNewModifier(self:GetCaster(), self, "modifier_kirito_mark_effect", {duration = vuln_duration * (1 - target:GetStatusResistance())})
        else
            mod:ForceRefresh()
            if mod:GetStackCount() == self:GetSpecialValueFor("stacks_count") then
                target:EmitSound("Hero_Kez.Sai.Proc")
            end
        end
    end
end

modifier_kirito_mark = class({})
function modifier_kirito_mark:IsPurgable() return true end
function modifier_kirito_mark:IsPurgeException() return true end

function modifier_kirito_mark:OnCreated()
    self.speed_penalty = self:GetAbility():GetSpecialValueFor("speed_penalty")
    if not IsServer() then return end
    self:GetParent():EmitSound("Hero_Kez.Parry.Sai.Cast")
    local position = self:GetParent():GetAbsOrigin() + self:GetParent():GetForwardVector() * 100
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_kez/kez_parry.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(particle, 1, position + Vector(0,0,50))
    self.interrupt = false
    self.particle = particle
    self.targets = {}
    self:AddParticle(particle, false, false, -1, false, false)
    self:GetParent():SwapAbilities("kirito_mark", "kirito_mark_cancel", false, true)
    local ability = self:GetParent():FindAbilityByName("kirito_mark_cancel")
    if ability then
        ability:UseResources(false, false, false, true)
    end
    self:StartIntervalThink(FrameTime())
    self:GetCaster():StartGesture(ACT_DOTA_RUN)
end

function modifier_kirito_mark:OnIntervalThink()
    if not IsServer() then return end
    if self.particle then
        local position = self:GetParent():GetAbsOrigin() + self:GetParent():GetForwardVector() * 100
        ParticleManager:SetParticleControl(self.particle, 1, position + Vector(0,0,50))
    end
end

function modifier_kirito_mark:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SwapAbilities("kirito_mark_cancel", "kirito_mark", false, true)
    if self.interrupt then return end
    
    local length = self:GetAbility():GetSpecialValueFor("attack_length")
    local cone_angle = self:GetAbility():GetSpecialValueFor("cone_angle")
    local half_angle = math.rad(cone_angle / 2)
    local cos_half = math.cos(half_angle)

    local units = FindUnitsInRadius(self:GetParent():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, length, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false)
    for k, unit in ipairs(units) do 
        local caster = self:GetParent()
        local forward = caster:GetForwardVector()
        local origin = caster:GetAbsOrigin()
        local direction = (unit:GetAbsOrigin() - origin):Normalized()
        local dot = forward:Dot(direction)

        if dot >= cos_half then
            local range = self:GetAbility():GetSpecialValueFor("knockback_range")
            local speed = 1200
            local direction = unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()
            local length = direction:Length2D()
            direction.z = 0
            direction = direction:Normalized()

            local mod = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_mark_damage", {})
            self:GetParent():PerformAttack(unit, true, true, true, true, false, false, true)
            if mod and not mod:IsNull() then
                mod:Destroy()
            end
            unit:AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_birzha_stunned", {duration = range/speed})
            unit:AddNewModifier( self:GetCaster(), self:GetAbility(), "modifier_generic_knockback_lua", {
                direction_x = direction.x, 
                direction_y = direction.y, 
                distance = range, 
                duration = range/speed, 
            })
            local kirito_falcon_rush = caster:FindAbilityByName("kirito_falcon_rush")
            if kirito_falcon_rush and kirito_falcon_rush:GetLevel() >= 1 then 
                if caster:HasModifier("modifier_kirito_falcon_rush") then 
                    unit:AddNewModifier(caster, kirito_falcon_rush, "modifier_kirito_falcon_rush_clone", {})
                end
            end
        end
    end
    local particle = ParticleManager:CreateParticle("particles/kirito/kirito_mark_active__crit.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(particle, 1, Vector(2, 17, 1))
    ParticleManager:SetParticleControl(particle, 2, self:GetCaster():GetAbsOrigin())
    self:GetCaster():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_4)
    self:GetCaster():FadeGesture(ACT_DOTA_IDLE)
    self:GetCaster():FadeGesture(ACT_DOTA_RUN)
    self:GetCaster():EmitSound("Hero_Sven.Layer.GodsStrength")
    self:GetCaster():EmitSound("Hero_Kez.RaptorDance.Katana.Slash")
end

function modifier_kirito_mark:DeclareFunctions()
    return 
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_DISABLE_TURNING,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_AVOID_DAMAGE,
        MODIFIER_EVENT_ON_ORDER,
    }
end

function modifier_kirito_mark:OnAbilityFullyCast(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if params.ability == nil then return end
    if params.ability == self:GetAbility() then return end
    self:Destroy()
end

function modifier_kirito_mark:OnOrder( params )
	if not IsServer() then return end
	if params.unit~=self:GetParent() then return end
    if params.order_type==DOTA_UNIT_ORDER_CAST_POSITION or params.order_type==DOTA_UNIT_ORDER_CAST_TARGET then
        self.interrupt = true
        self:Destroy()
	end
end

function modifier_kirito_mark:GetActivityTranslationModifiers()
    return "parry"
end

function modifier_kirito_mark:GetModifierDisableTurning()
    return 1
end

function modifier_kirito_mark:GetModifierMoveSpeedBonus_Percentage()
    return self.speed_penalty
end

function modifier_kirito_mark:CheckState()
    return
    {
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_kirito_mark:GetModifierAvoidDamage(params)
    if params.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return end
    local forwardVector = self:GetParent():GetForwardVector()
    local forwardAngle = math.deg(math.atan2(forwardVector.x, forwardVector.y))
    local reverseEnemyVector = (self:GetParent():GetAbsOrigin() - params.attacker:GetAbsOrigin()):Normalized()
    local reverseEnemyAngle = math.deg(math.atan2(reverseEnemyVector.x, reverseEnemyVector.y))
    local difference = math.abs(forwardAngle - reverseEnemyAngle)
    local vector = self:GetCaster():GetOrigin()-self:GetParent():GetOrigin()
    local center_angle = VectorToAngles( vector ).y
    local facing_angle = VectorToAngles( self:GetParent():GetForwardVector() ).y
    if (difference >= 120) and (difference <= 280) then
        if not self.targets[params.attacker:entindex()] and params.attacker:IsHero() then
            self.targets[params.attacker:entindex()] = true
            self:GetAbility():ParryEffect(params.attacker)
            self:GetAbility():AddTargetMark(params.attacker, true)
        end
        return 1
    end
end

modifier_kirito_mark_damage = class({})

function modifier_kirito_mark_damage:IsHidden() return true end 
function modifier_kirito_mark_damage:IsPurgable() return false end 

function modifier_kirito_mark_damage:DeclareFunctions()
    return {MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE}
end

function modifier_kirito_mark_damage:GetModifierDamageOutgoing_Percentage()
    return self:GetAbility():GetSpecialValueFor("damage_factor")
end

modifier_kirito_mark_handler = class({})
function modifier_kirito_mark_handler:IsHidden() return true end
function modifier_kirito_mark_handler:IsPurgable() return false end
function modifier_kirito_mark_handler:IsPurgeException() return false end
function modifier_kirito_mark_handler:RemoveOnDeath() return false end

function modifier_kirito_mark_handler:OnCreated()
    self.sai_proc_vuln_chance = self:GetAbility():GetSpecialValueFor("sai_proc_vuln_chance")
    self.vuln_slow = self:GetAbility():GetSpecialValueFor("vuln_slow")
    self.vuln_duration = self:GetAbility():GetSpecialValueFor("vuln_duration")
    self.parry_stun_duration = self:GetAbility():GetSpecialValueFor("parry_stun_duration")
    self.stacks = self:GetAbility():GetSpecialValueFor("stacks_count")
    self.is_mark_attack = false
end

function modifier_kirito_mark_handler:OnRefresh()
    self.sai_proc_vuln_chance = self:GetAbility():GetSpecialValueFor("sai_proc_vuln_chance")
    self.vuln_slow = self:GetAbility():GetSpecialValueFor("vuln_slow")
    self.vuln_duration = self:GetAbility():GetSpecialValueFor("vuln_duration")
    self.parry_stun_duration = self:GetAbility():GetSpecialValueFor("parry_stun_duration")
    self.stacks = self:GetAbility():GetSpecialValueFor("stacks_count")
end

function modifier_kirito_mark_handler:DeclareFunctions()
    return
    { 
        MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_kirito_mark_handler:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.inflictor == nil then return end
    if params.inflictor:IsItem() then return end
    if params.inflictor == self:GetAbility() then return end
    local modifier_kirito_mark_effect = params.unit:FindModifierByName("modifier_kirito_mark_effect")
    if modifier_kirito_mark_effect and modifier_kirito_mark_effect:GetStackCount() >= self.stacks then
        self:GetAbility():AttackBashed(params.unit, false, params.damage, params.damage_type)
        modifier_kirito_mark_effect:Destroy()
    end
end

function modifier_kirito_mark_handler:OnAttackStart(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    local modifier_kirito_mark_effect = params.target:FindModifierByName("modifier_kirito_mark_effect")
    if modifier_kirito_mark_effect and modifier_kirito_mark_effect:GetStackCount() >= self.stacks then
        self.is_mark_attack = true
    else
        self.is_mark_attack = false
    end
end

function modifier_kirito_mark_handler:CheckState()
    local state = {}
    if self.is_mark_attack then
        state = {[MODIFIER_STATE_CANNOT_MISS] = true}
    end
    return state
end

function modifier_kirito_mark_handler:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    local modifier_kirito_mark_effect = params.target:FindModifierByName("modifier_kirito_mark_effect")
    if modifier_kirito_mark_effect and modifier_kirito_mark_effect:GetStackCount() >= self.stacks then
        self:GetAbility():AttackBashed(params.target, false, params.damage, params.damage_type)
        modifier_kirito_mark_effect:Destroy()
    end
    self.is_mark_attack = false
    if RollPseudoRandomPercentage(self.sai_proc_vuln_chance, DOTA_PSEUDO_RANDOM_CUSTOM_GENERIC, self:GetCaster()) then
        self:GetAbility():AddTargetMark(params.target, true)
    end
end

kirito_mark_cancel = class({})

function kirito_mark_cancel:OnSpellStart()
    local modifier_kirito_mark = self:GetCaster():FindModifierByName("modifier_kirito_mark")
    if modifier_kirito_mark then
        modifier_kirito_mark:Destroy()
    end
end

modifier_kirito_mark_effect = class({})
function modifier_kirito_mark_effect:IsPurgable() return false end
function modifier_kirito_mark_effect:IsPurgeException() return false end

function modifier_kirito_mark_effect:OnCreated(params)
    self.vuln_slow = self:GetAbility():GetSpecialValueFor("vuln_slow")
    self.dmg_pct = self:GetAbility():GetSpecialValueFor("dmg_pct")
    if not IsServer() then return end
    self.parry = params.parry
    self:IncrementStackCount()
    local effect_name = "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom_stack.vpcf"
    self.particle = ParticleManager:CreateParticle(effect_name, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(self.particle, false, false, -1, false, true)
    ParticleManager:SetParticleControl(self.particle, 0, self:GetParent():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.particle, 1, Vector( 0, self:GetStackCount(), 0) )
end

function modifier_kirito_mark_effect:OnRefresh(params)
    self.vuln_slow = self:GetAbility():GetSpecialValueFor("vuln_slow")
    self.dmg_pct = self:GetAbility():GetSpecialValueFor("dmg_pct")
    if not IsServer() then return end
    self.parry = params.parry
    self:IncrementStackCount()
    if self.particle then
        ParticleManager:DestroyParticle(self.particle, true)
    end
    local effect_name = "particles/units/heroes/hero_silencer/silencer_glaives_of_wisdom_stack.vpcf"
    self.particle = ParticleManager:CreateParticle(effect_name, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(self.particle, false, false, -1, false, true)
    ParticleManager:SetParticleControl(self.particle, 1, Vector( 0, self:GetStackCount(), 0) )
    
end

function modifier_kirito_mark_effect:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
    }
end

function modifier_kirito_mark_effect:GetModifierMoveSpeedBonus_Percentage()
    return self.vuln_slow * self:GetStackCount()
end

function modifier_kirito_mark_effect:GetModifierIncomingDamage_Percentage(params)
    if params.attacker ~= self:GetCaster() then return end
    return self.dmg_pct * self:GetStackCount()
end

modifier_kirito_mark_bkb = class({})
function modifier_kirito_mark_bkb:IsPurgable() return false end
function modifier_kirito_mark_bkb:IsPurgeException() return false end
function modifier_kirito_mark_bkb:IsHidden() return true end
function modifier_kirito_mark_bkb:OnCreated()
    if not IsServer() then return end
        local particle = ParticleManager:CreateParticle( "particles/items_fx/black_king_bar_avatar.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
        self:AddParticle(particle, false, false, -1, false, false )
    return
end
function modifier_kirito_mark_bkb:CheckState()
    return {[MODIFIER_STATE_MAGIC_IMMUNE] = true}
end