LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned_purge", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_silenced", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_pyramide_wires_thinker", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_wires_damage", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )

pyramide_wires = class({})

function pyramide_wires:Precache(context)
    PrecacheResource("model", "models/pyramide/pyramide.vmdl", context)
    local particle_list = 
    {
        "particles/pyramide/pyramide_persona_rupture.vpcf",
        "particles/pyramide/ability_wire_thinker.vpcf",
        "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture.vpcf",
        "particles/pyramide/pyramide_effect_picture.vpcf",
        "particles/pyramide/box_effect.vpcf",
        "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf",
        "particles/pyramide/fog_fx_aghanim.vpcf",
        "particles/pyramide/explosion_aghanim.vpcf",
        "particles/econ/items/wraith_king/wraith_king_arcana/wk_arc_weapon_blur_critical.vpcf",
        "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf",
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function pyramide_wires:GetCooldown(level)
    local caster = self:GetCaster()
    local cooldown = self.BaseClass.GetCooldown(self, level)
    
    if caster then
        local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_2")
        if talent and talent:GetLevel() > 0 then
            cooldown = cooldown + talent:GetSpecialValueFor("value")
        end
    end

    return cooldown
end

function pyramide_wires:OnSpellStart()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local origin = caster:GetAbsOrigin()
    local point = self:GetCursorPosition()
    
    if point == origin then
        point = origin + caster:GetForwardVector()
    end
    
    local direction = (point - origin)
    direction.z = 0
    direction = direction:Normalized()
    
    local interval = self:GetSpecialValueFor("vine_spawn_interval")
    if interval <= 0 then interval = 100 end
    local count = math.floor(1500 / interval)
    local creation_time = self:GetSpecialValueFor("creation_interval")
    local duration = self:GetSpecialValueFor("vines_duration")
    local team = caster:GetTeamNumber()

    caster:EmitSound("pyramide_wires_cast")

    local directions = { direction }
    if caster:HasModifier("modifier_item_aghanims_shard") then
        table.insert(directions, RotatePosition(Vector(0,0,0), QAngle(0, -10, 0), direction))
        table.insert(directions, RotatePosition(Vector(0,0,0), QAngle(0, 10, 0), direction))
    end

    for d_idx, dir in ipairs(directions) do
        for i = 1, count do
            Timers:CreateTimer(i * creation_time, function()
                if not IsValidEntity(caster) or not IsValidEntity(self) then return end
                local next_point = GetGroundPosition(origin + dir * (interval * i), nil)
                local thinker = CreateModifierThinker(caster, self, "modifier_pyramide_wires_thinker", { duration = duration }, next_point, team, false)
                if d_idx == 1 and thinker then
                    thinker:EmitSound("pyramide_wires_spawn")
                end
            end)
        end
    end
end

--------------------------------------------------------------------------------
-- Тинкер проволоки через нативную Ауру (0 лагов, 0 лишних вызовов в кадр)
--------------------------------------------------------------------------------
modifier_pyramide_wires_thinker = class({})

function modifier_pyramide_wires_thinker:IsHidden() return true end
function modifier_pyramide_wires_thinker:IsPurgable() return false end
function modifier_pyramide_wires_thinker:IsPurgeException() return false end

function modifier_pyramide_wires_thinker:OnCreated()
    local ability = self:GetAbility()
    self.debuff_duration = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("debuff_duration") or 0.5
    if self.debuff_duration <= 0 then self.debuff_duration = 0.5 end

    if not IsServer() then return end
    local parent = self:GetParent()
    self.wire_particle = ParticleManager:CreateParticle("particles/pyramide/ability_wire_thinker.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.wire_particle, 0, parent:GetAbsOrigin())
    self:AddParticle(self.wire_particle, false, false, -1, false, false)
end

function modifier_pyramide_wires_thinker:IsAura() return true end
function modifier_pyramide_wires_thinker:GetModifierAura() return "modifier_pyramide_wires_damage" end
function modifier_pyramide_wires_thinker:GetAuraRadius() return 135 end
function modifier_pyramide_wires_thinker:GetAuraDuration() return self.debuff_duration or 0.5 end
function modifier_pyramide_wires_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_pyramide_wires_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_pyramide_wires_thinker:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end

--------------------------------------------------------------------------------
-- Модификатор урона и замедления от проволоки
--------------------------------------------------------------------------------
modifier_pyramide_wires_damage = class({})

function modifier_pyramide_wires_damage:IsPurgable() return true end
function modifier_pyramide_wires_damage:IsPurgeException() return false end

function modifier_pyramide_wires_damage:OnCreated()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    self.damage_per_second = ability:GetSpecialValueFor("damage_per_second")
    self.base_stack_damage = ability:GetSpecialValueFor("damage")
    self.movement_slow     = ability:GetSpecialValueFor("movement_slow_base")
    self.max_slow          = ability:GetSpecialValueFor("movement_slow_bonus")
    self.interval          = 0.25

    if not IsServer() then return end

    self:SetStackCount(self.movement_slow)
    self:StartIntervalThink(self.interval)
end

function modifier_pyramide_wires_damage:OnIntervalThink()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    
    if not ability or ability:IsNull() or not caster or caster:IsNull() then return end

    local damage = self.damage_per_second
    local modifier_damage = parent:FindModifierByName("modifier_pyramide_fault_stack")

    if modifier_damage then
        local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_3")
        local talent_bonus = (talent and talent:GetLevel() > 0) and talent:GetSpecialValueFor("value") or 0
        damage = damage + (self.base_stack_damage + talent_bonus) * modifier_damage:GetStackCount()
    end

    ApplyDamage({ 
        victim = parent, 
        damage = damage * self.interval, 
        damage_type = DAMAGE_TYPE_MAGICAL, 
        attacker = caster, 
        ability = ability 
    })
end

function modifier_pyramide_wires_damage:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_UNIT_MOVED
    }
end

function modifier_pyramide_wires_damage:OnUnitMoved( params )
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    if not self.max_slow or self:GetStackCount() >= self.max_slow then return end
    self:IncrementStackCount()
end

function modifier_pyramide_wires_damage:GetModifierMoveSpeedBonus_Percentage()
    return -self:GetStackCount()
end

function modifier_pyramide_wires_damage:GetEffectName()
    return "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture.vpcf"
end

--------------------------------------------------------------------------------
-- Второй скилл: pyramide_sud
--------------------------------------------------------------------------------
LinkLuaModifier( "modifier_pyramide_sud_debuff", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_sud", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_sud_thinker", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )

pyramide_sud = class({})

function pyramide_sud:GetCastRange(vLocation, hTarget)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local bonus = 0
    
    if caster then
        local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_4")
        if talent and talent:GetLevel() > 0 then
            bonus = talent:GetSpecialValueFor("value")
        end
    end

    return radius + bonus
end

function pyramide_sud:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_4")
    local talent_bonus = (talent and talent:GetLevel() > 0) and talent:GetSpecialValueFor("value") or 0
    
    local radius = self:GetSpecialValueFor("radius") + talent_bonus
    local duration_in = self:GetSpecialValueFor("duration_in")
    
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(), 
        caster:GetAbsOrigin(), 
        nil, 
        radius, 
        DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 
        FIND_ANY_ORDER, 
        false
    )

    for _, enemy in ipairs(enemies) do
        enemy:AddNewModifier(caster, self, "modifier_pyramide_sud", {duration = duration_in})
    end

    local particle = ParticleManager:CreateParticle("particles/pyramide/pyramide_effect_picture.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, caster:GetAbsOrigin())
    
    caster:EmitSound("pyramide_box")

    Timers:CreateTimer(duration_in, function()
        if particle then
            ParticleManager:DestroyParticle(particle, false)
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end)

    Timers:CreateTimer(duration_in + 2, function()
        if caster and not caster:IsNull() then
            caster:StopSound("pyramide_box")
        end
    end)
end

modifier_pyramide_sud_thinker = class({})

function modifier_pyramide_sud_thinker:IsHidden() return true end
function modifier_pyramide_sud_thinker:IsPurgable() return false end
function modifier_pyramide_sud_thinker:RemoveOnDeath() return false end

function modifier_pyramide_sud_thinker:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

modifier_pyramide_sud = class({})

function modifier_pyramide_sud:IsPurgable() return true end
function modifier_pyramide_sud:IsMotionController() return true end
function modifier_pyramide_sud:GetMotionControllerPriority() return DOTA_MOTION_CONTROLLER_PRIORITY_MEDIUM end

function modifier_pyramide_sud:OnCreated(params)
    if not IsServer() then return end

    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()

    self.duration = params.duration or 1
    self.lift_animation = 0.2
    self.z_height = 0
    self.fall_animation = 0.3
    self.current_time = 0
    self.final_loc = parent:GetAbsOrigin()
    self.damage_interval = 0.2
    self.damage_per_stack = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("damage") or 0

    self:StartIntervalThink(self.damage_interval)

    self.box = CreateUnitByName("npc_dota_companion", self.final_loc, true, nil, nil, caster:GetTeamNumber())
    self.box:SetModel("models/pyramide/pyramide_box.vmdl")
    self.box:SetOriginalModel("models/pyramide/pyramide_box.vmdl")
    self.box:AddNewModifier(caster, ability, "modifier_pyramide_sud_thinker", {})

    self.particle = ParticleManager:CreateParticle("particles/pyramide/box_effect.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(self.particle, 0, self.final_loc)
    ParticleManager:SetParticleControl(self.particle, 2, Vector(self.duration, self.duration, self.duration))
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_pyramide_sud:OnIntervalThink()
    if not IsServer() then return end
    
    local target = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end
    
    local modifier_fault = target:FindModifierByName("modifier_pyramide_fault_stack")
    local stack_count = modifier_fault and modifier_fault:GetStackCount() or 0
    local total_damage = self.damage_per_stack * stack_count
    
    if total_damage > 0 then
        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = total_damage * self.damage_interval,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = ability
        })
    end
end

function modifier_pyramide_sud:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    local parent = self:GetParent()
    if ability and not ability:IsNull() then
        local duration = ability:GetSpecialValueFor("duration_out")
        parent:AddNewModifier(self:GetCaster(), ability, "modifier_pyramide_sud_debuff", {duration = duration})
    end
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), false)
    if self.box and not self.box:IsNull() then
        UTIL_Remove(self.box)
    end
end

function modifier_pyramide_sud:VerticalMotion(unit, dt)
    if not IsServer() then return end
    self.current_time = self.current_time + dt

    local max_height = 300
    if self.current_time <= self.lift_animation then
        self.z_height = self.z_height + ((dt / self.lift_animation) * max_height)
        unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0, 0, self.z_height))
    elseif self.current_time > (self.duration - self.fall_animation) then
        self.z_height = math.max(0, self.z_height - ((dt / self.fall_animation) * max_height))
        unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0, 0, self.z_height))
    end

    if self.current_time >= self.duration and not self:IsNull() then
        self:Destroy()
    end
end

function modifier_pyramide_sud:HorizontalMotion(unit, dt)
    if not IsServer() then return end
    self.distance = self.distance or 0
    if self.current_time > (self.duration - self.fall_animation) then
        if self.changed_target then
            local frames_to_end = math.ceil((self.duration - self.current_time) / dt)
            self.distance = (unit:GetAbsOrigin() - self.final_loc):Length2D() / math.max(1, frames_to_end)
            self.changed_target = false
        end
        if (self.current_time + dt) >= self.duration then
            unit:SetAbsOrigin(self.final_loc)
        else
            unit:SetAbsOrigin(unit:GetAbsOrigin() + ((self.final_loc - unit:GetAbsOrigin()):Normalized() * self.distance))
        end
    end
end

function modifier_pyramide_sud:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

modifier_pyramide_sud_debuff = class({})

function modifier_pyramide_sud_debuff:IsPurgable() return true end

function modifier_pyramide_sud_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE }
end

function modifier_pyramide_sud_debuff:GetModifierMoveSpeed_Absolute()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("movespeed")
end

--------------------------------------------------------------------------------
-- Пассивка: pyramide_passive
--------------------------------------------------------------------------------
LinkLuaModifier( "modifier_pyramide_passive", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )

pyramide_passive = class({})

function pyramide_passive:GetIntrinsicModifierName()
    return "modifier_pyramide_passive"
end

if IsServer() then
    function pyramide_passive:OnOwnerSpawned()
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
    
    function pyramide_passive:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function pyramide_passive:GetBehavior()
    return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function pyramide_passive:GetCooldown(level) return 0 end
function pyramide_passive:GetManaCost(level) return 0 end

modifier_pyramide_passive = class({})

function modifier_pyramide_passive:IsHidden() return true end
function modifier_pyramide_passive:IsPurgable() return false end

function modifier_pyramide_passive:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_FIXED_ATTACK_RATE,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
        MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_EVENT_ON_MODIFIER_ADDED,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL
    }
end

function modifier_pyramide_passive:GetModifierPreAttack_CriticalStrike( params )
    if not IsServer() then return end

    local caster = self:GetCaster()
    local parent = self:GetParent()

    local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_7")
    if not (talent and talent:GetLevel() > 0) then return end

    if params.target:IsWard() then return end
    if parent:IsIllusion() or parent:PassivesDisabled() then return end

    return talent:GetSpecialValueFor("value")
end

function modifier_pyramide_passive:GetModifierProcAttack_BonusDamage_Physical( params )
    if not IsServer() then return end

    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local target = params.target
    if not ability or ability:IsNull() then return 0 end

    local damage = ability:GetSpecialValueFor("bonus_damage")

    local modifier_damage = target:FindModifierByName("modifier_pyramide_fault_stack")
    if modifier_damage then
        damage = damage * modifier_damage:GetStackCount()
    end

    return damage
end

function modifier_pyramide_passive:GetModifierIncomingDamage_Percentage()
    if self:GetParent():PassivesDisabled() then return 0 end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("damage_resist")
end

function modifier_pyramide_passive:GetModifierMoveSpeed_Absolute()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or not caster or caster:IsNull() then return 0 end

    local movespeed = ability:GetSpecialValueFor("movespeed")

    return movespeed
end

function modifier_pyramide_passive:GetModifierTurnRate_Percentage()
    local ability = self:GetAbility()
    local caster = self:GetCaster()
    if not ability or ability:IsNull() or not caster or caster:IsNull() then return 0 end

    local base_turn = ability:GetSpecialValueFor("rotate_speed")
    
    return base_turn
end

function modifier_pyramide_passive:GetModifierFixedAttackRate()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() or not caster or caster:IsNull() then return 0 end

    local bat_value = ability:GetSpecialValueFor("bat_speed")

    return bat_value
end

function modifier_pyramide_passive:OnAttackLanded( params )
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.target:IsWard() or params.target:IsBuilding() or params.target == params.attacker or params.attacker:IsIllusion() then return end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local cleave = ability:GetSpecialValueFor("cleave_damage") / 100
    
    DoCleaveAttack( params.attacker, params.target, ability, (params.original_damage * cleave), 150, 360, 650, "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf" ) 
end

function modifier_pyramide_passive:OnModifierAdded( params )
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    local buff = params.added_buff
    if buff and not buff:IsNull() then
        local name = buff:GetName()
        if name == "modifier_item_forcestaff_active" or name == "modifier_rune_haste_birzha" then
            buff:Destroy()
        end
    end
end

--------------------------------------------------------------------------------
-- Аура вины: pyramide_fault (без FrameTime-костылей!)
--------------------------------------------------------------------------------
LinkLuaModifier( "modifier_pyramide_fault", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_fault_radius", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_fault_stack", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_pyramide_fault_stack_bb", "abilities/heroes/pyramide", LUA_MODIFIER_MOTION_NONE )

pyramide_fault = class({})

function pyramide_fault:GetIntrinsicModifierName()
    return "modifier_pyramide_fault"
end

modifier_pyramide_fault = class({})

function modifier_pyramide_fault:IsHidden() return true end
function modifier_pyramide_fault:IsPurgable() return false end
function modifier_pyramide_fault:IsAura() return true end
function modifier_pyramide_fault:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_pyramide_fault:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_pyramide_fault:GetModifierAura() return "modifier_pyramide_fault_radius" end

function modifier_pyramide_fault:GetAuraRadius()
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end
    return ability:GetSpecialValueFor("radius")
end

modifier_pyramide_fault_radius = class({})

function modifier_pyramide_fault_radius:IsHidden() return true end

function modifier_pyramide_fault_radius:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1.0)
end

function modifier_pyramide_fault_radius:OnIntervalThink()
    if not IsServer() then return end
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local parent = self:GetParent()
    local caster = self:GetCaster()
    local max_charges = ability:GetSpecialValueFor("charges")
    local duration = ability:GetSpecialValueFor("duration")

    local stack_mod = parent:FindModifierByName("modifier_pyramide_fault_stack")
    if stack_mod and stack_mod:GetStackCount() >= max_charges then return end

    parent:AddNewModifier(caster, ability, "modifier_pyramide_fault_stack", {duration = duration})
    parent:AddNewModifier(caster, ability, "modifier_pyramide_fault_stack_bb", {duration = duration})
end

modifier_pyramide_fault_stack = class({})

function modifier_pyramide_fault_stack:IsPurgable() return false end

function modifier_pyramide_fault_stack:OnCreated()
    local ability = self:GetAbility()
    self.damage_reduced = (ability and not ability:IsNull()) and ability:GetSpecialValueFor("damage_reduced") or 0
end

function modifier_pyramide_fault_stack:OnRefresh()
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.damage_reduced = ability:GetSpecialValueFor("damage_reduced")
    end
end

function modifier_pyramide_fault_stack:DeclareFunctions()
    return { MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE }
end

function modifier_pyramide_fault_stack:GetModifierDamageOutgoing_Percentage()
    return -self:GetStackCount() * (self.damage_reduced or 0)
end

modifier_pyramide_fault_stack_bb = class({})

function modifier_pyramide_fault_stack_bb:IsPurgable() return false end
function modifier_pyramide_fault_stack_bb:IsHidden() return true end
function modifier_pyramide_fault_stack_bb:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_pyramide_fault_stack_bb:OnCreated()
    if not IsServer() then return end
    local stack_mod = self:GetParent():FindModifierByName("modifier_pyramide_fault_stack")
    if stack_mod then
        stack_mod:IncrementStackCount()
    end
end

function modifier_pyramide_fault_stack_bb:OnDestroy()
    if not IsServer() then return end
    local stack_mod = self:GetParent():FindModifierByName("modifier_pyramide_fault_stack")
    if stack_mod then
        stack_mod:DecrementStackCount()
        if stack_mod:GetStackCount() <= 0 then
            stack_mod:Destroy()
        end
    end
end

--------------------------------------------------------------------------------
-- Ультимейт: pyramide_ultimate
--------------------------------------------------------------------------------
pyramide_ultimate = class({})

function pyramide_ultimate:GetCastRange(vLocation, hTarget)
    return self:GetCaster():Script_GetAttackRange()
end

function pyramide_ultimate:OnAbilityPhaseStart()
    local caster = self:GetCaster()
    caster:EmitSound("pyramide_ultimate_preattack")
    self.timer_pfx = Timers:CreateTimer(1 - FrameTime(), function()
        if not IsValidEntity(caster) then return end
        self.crit_pfx = ParticleManager:CreateParticle("particles/econ/items/wraith_king/wraith_king_arcana/wk_arc_weapon_blur_critical.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
        ParticleManager:SetParticleControl(self.crit_pfx, 0, caster:GetAbsOrigin())
        ParticleManager:SetParticleControl(self.crit_pfx, 1, Vector(1.4, 1.4, 1.4))
        ParticleManager:ReleaseParticleIndex(self.crit_pfx)
    end)
    return true
end

function pyramide_ultimate:OnAbilityPhaseInterrupted()
    if self.timer_pfx then
        Timers:RemoveTimer(self.timer_pfx)
        self.timer_pfx = nil
    end
    if self.crit_pfx then
        ParticleManager:DestroyParticle(self.crit_pfx, true)
        self.crit_pfx = nil
    end
    self:GetCaster():StopSound("pyramide_ultimate_preattack")
end

function pyramide_ultimate:OnSpellStart()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    
    if not target or target:TriggerSpellAbsorb(self) then return end

    local talent = caster:FindAbilityByName("special_bonus_birzha_pyramide_8")
    local talent_bonus = (talent and talent:GetLevel() > 0) and talent:GetSpecialValueFor("value") or 0

    local base_damage = self:GetSpecialValueFor("base_damage")
    
    local streak = 0
    local player_id = target:GetPlayerOwnerID()
    if player_id and player_id ~= -1 then
        streak = PlayerResource:GetStreak(player_id)
    end

    local streak_mult = self:GetSpecialValueFor("streak_damage") + talent_bonus
    local damage = base_damage + (streak_mult * streak)

    ApplyDamage({ 
        victim = target, 
        damage = damage, 
        damage_type = DAMAGE_TYPE_PURE, 
        attacker = caster, 
        ability = self 
    })

    caster:EmitSound("pyramide_ultimate_attack")
    target:EmitSound("pyramide_ultimate_attack_blood")

    local nFXIndex = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_CUSTOMORIGIN, nil)
    ParticleManager:SetParticleControlEnt(nFXIndex, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetOrigin(), true)
    ParticleManager:SetParticleControl(nFXIndex, 1, target:GetOrigin())
    ParticleManager:SetParticleControlForward(nFXIndex, 1, caster:GetForwardVector())
    ParticleManager:SetParticleControlEnt(nFXIndex, 10, target, PATTACH_ABSORIGIN_FOLLOW, nil, target:GetOrigin(), true)
    ParticleManager:ReleaseParticleIndex(nFXIndex)
end

---- Arcana
function pyramide_wires:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_pyramide_persona") then
        return "pyramide/wires_blood"
    end
    return "pyramide/wires"
end

function pyramide_sud:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_pyramide_persona") then
        return "pyramide/suds_blood"
    end
    return "pyramide/suds"
end

function pyramide_fault:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_pyramide_persona") then
        return "pyramide/fault_blood"
    end
    return "pyramide/fault"
end

function pyramide_passive:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_pyramide_persona") then
        return "pyramide/passive_blood"
    end
    return "pyramide/passive"
end

function pyramide_ultimate:GetAbilityTextureName()
    if self:GetCaster():HasModifier("modifier_pyramide_persona") then
        return "pyramide/ultimate_blood"
    end
    return "pyramide/ultimate"
end