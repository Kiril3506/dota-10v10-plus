LinkLuaModifier("modifier_goju_domain_expansion","abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_goju_domain_expansion_debuff","abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_domain_expansion_full_charge", "abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gojo_domain_full_thinker", "abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gojo_domain_full_thinker_out", "abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_gojo_domain_full_thinker_in", "abilities/heroes/gojo/gojo_d.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_goju_vision","abilities/heroes/gojo/gojo_q.lua", LUA_MODIFIER_MOTION_NONE)

goju_domain_expansion = goju_domain_expansion or class({})

local hTABLE_ABILITIES1 = {
        "goju_red_orb",
        "goju_blue_orb",
        "goju_infinite_void",
        "goju_remove_blindfold",
        "goju_domain_expansion",
        "goju_hollow_purple_test",  
    }

function goju_domain_expansion:Spawn()
    if not IsServer() then return end
    self:SetActivated(false)
end

function goju_domain_expansion:OnOwnerSpawned()
    if not IsServer() then return end
    self:GetCaster():RemoveModifierByName("modifier_goju_domain_expansion")
    self:GetCaster():RemoveModifierByName("modifier_goju_hollow_purple_active")
end

function goju_domain_expansion:GetAOERadius()
    return self:GetCaster():HasModifier("modifier_goju_infinite_void") and self:GetCaster():HasScepter() and self:GetSpecialValueFor("blast_radius") or self:GetSpecialValueFor("radius")
end

function goju_domain_expansion:GetAbilityTextureName()
    local hCaster = self:GetCaster()
    if hCaster:HasScepter() and (hCaster:HasModifier("modifier_goju_infinite_void") or hCaster:HasModifier("modifier_domain_expansion_full_charge") or self.nFullDomain == 1) then
        return "gojo/gojo_domain_expansion_full" 
    end
    return self.BaseClass.GetAbilityTextureName(self)
end

function goju_domain_expansion:OnSpellStart()
    if not IsServer() then return end
    local hCaster = self:GetCaster()
    if hCaster:HasModifier("modifier_goju_infinite_void") and hCaster:HasScepter() then
        self:EndCooldown()
        self:StartCooldown(self:GetSpecialValueFor("full_domain_cooldown") * self:GetCaster():GetCooldownReduction())
        local goju_hollow_purple_test = self:GetCaster():FindAbilityByName("goju_hollow_purple_test")
        if goju_hollow_purple_test then
            goju_hollow_purple_test:StartCooldown(self:GetSpecialValueFor("full_domain_cooldown") * self:GetCaster():GetCooldownReduction())
        end
        return self:CastFullDomain()
    end
    self:CastPartialDomain()
end

function goju_domain_expansion:CastPartialDomain()
    local hCaster = self:GetCaster()
    local fDuration = 8.0 -- Hardcoded, changing will break ability
    hCaster:AddNewModifier(hCaster, self, "modifier_goju_domain_expansion", { duration = fDuration })
    hCaster:AddNewModifier(hCaster, self, "modifier_goju_vision", { duration = fDuration })
    local goju_hollow_purple_test = self:GetCaster():FindAbilityByName("goju_hollow_purple_test")
    if goju_hollow_purple_test then
        goju_hollow_purple_test:StartCooldown(self:GetCooldown(-1) * hCaster:GetCooldownReduction())
    end
end

function goju_domain_expansion:CastFullDomain()
    local hCaster = self:GetCaster()
    self.nFullDomain = 1
    goju_domain_expansion_full:OnSpellStart(self)
end

modifier_goju_domain_expansion = modifier_goju_domain_expansion or class({})
function modifier_goju_domain_expansion:IsHidden() return false end
function modifier_goju_domain_expansion:IsPurgeable() return false end
function modifier_goju_domain_expansion:IsPurgeException() return false end
function modifier_goju_domain_expansion:RemoveOnDeath() return true end
function modifier_goju_domain_expansion:IsAura() return true end

function modifier_goju_domain_expansion:CheckState()
    local state = { 
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
    return not self.bIsActive and state
end

function modifier_goju_domain_expansion:DeclareFunctions()
    local func = {
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BASE_OVERRIDE,
        MODIFIER_PROPERTY_BASEATTACK_BONUSDAMAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL
    }
    return func
end

function modifier_goju_domain_expansion:GetModifierMoveSpeedBonus_Percentage(keys)
    return self:GetAbility():GetSpecialValueFor("movespeed_bonus_perc")
end

function modifier_goju_domain_expansion:GetModifierAttackRangeOverride()
    return self:GetAbility():GetSpecialValueFor("attack_range")
end

function modifier_goju_domain_expansion:GetModifierBaseAttack_BonusDamage()
    return self:GetAbility():GetSpecialValueFor("base_damage_bonus")
end

function modifier_goju_domain_expansion:GetModifierSpellAmplify_Percentage()
    return self:GetAbility():GetSpecialValueFor("spell_amplify")
end

function modifier_goju_domain_expansion:GetModifierProcAttack_BonusDamage_Magical()
    return self:GetAbility():GetSpecialValueFor("attack_damage")
end

function modifier_goju_domain_expansion:GetActivityTranslationModifiers()
    return "gojo_domain"
end

function modifier_goju_domain_expansion:OnCreated(hTable)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.bIsActive = self.bIsActive or hTable.bIsActive
    self.bSwapped = self.bSwapped or hTable.bSwapped
    self.fDurationBuff = self.ability:GetSpecialValueFor("duration_buff")
    
    if not self.bSwapped then
        self.parent:SetAngles(self.parent:GetAngles().x, 270, self.parent:GetAngles().z)
        self.parent:SetAbsAngles(self.parent:GetAngles().x, 270, self.parent:GetAngles().z)
        self.parent:SetLocalAngles(self.parent:GetAngles().x, 270, self.parent:GetAngles().z)
        self.parent:StartGesture(ACT_DOTA_CAST_ABILITY_1)
        EmitGlobalSound("Gojo.domain_partial")
        Timers:CreateTimer(0.125, function()
            self.iEffect = ParticleManager:CreateParticle("particles/gojo/domain_expansion_partial/test.test.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
            ParticleManager:SetParticleShouldCheckFoW(self.iEffect, false)
            self:AddParticle(self.iEffect, false, true, -1, false, false)
        end)
        
        local fDamage = self.ability:GetSpecialValueFor("damage")
        self.hDamageTable =  {  
            victim       = nil,
            attacker     = self.parent,
            damage       = fDamage,
            damage_type  = self.ability:GetAbilityDamageType(),
            ability      = self.ability,
            --damage_flags = 0
        }
        
        -- Check and make sure Blue Redirect ability is not in the way
        local hAbilityBlue = self.caster:FindAbilityByName(hTABLE_ABILITIES1[2])
        if hAbilityBlue then
            if hAbilityBlue.hModifier then
                hAbilityBlue.hModifier:Destroy()
            end
        end
        
        self:StartIntervalThink(6.0)
        self.bSwapped = true
    else
        self.iEffect = ParticleManager:CreateParticle("particles/gojo/dimension/six_eyes_buff_hands.vpcf", PATTACH_POINT_FOLLOW, self.parent)
        self:AddParticle(self.iEffect, false, true, -1, false, false)
        self.parent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
    end
end

function modifier_goju_domain_expansion:OnIntervalThink()
    if not IsServer() then return end
    local enemies = FindUnitsInRadius( 
       self.parent:GetTeamNumber(),  -- int, your team number
       self.parent:GetOrigin(),  -- point, center point
       nil,  -- handle, cacheUnit. (not known)
       self.ability:GetSpecialValueFor("radius"),  -- float, radius. or use FIND_UNITS_EVERYWHERE
       self.ability:GetAbilityTargetTeam(),  -- int, team filter
       self.ability:GetAbilityTargetType(),  -- int, type filter
       self.ability:GetAbilityTargetFlags(),  -- int, flag filter
       FIND_ANY_ORDER,  -- int, order filter
       false  -- bool, can grow cache
    )
    for _, hEnemy in pairs(enemies) do
        if hEnemy and hEnemy ~= self.parent then
            hEnemy:AddNewModifier(self.parent, self.ability, "modifier_goju_domain_expansion_debuff", { duration = self.ability:GetSpecialValueFor("frozen_duration") })
            self.hDamageTable.victim = hEnemy
            ApplyDamage(self.hDamageTable)
        end
    end
    self:StartIntervalThink(-1)
end

function modifier_goju_domain_expansion:OnRefresh(hTable)
    self:OnCreated(hTable)
end

function modifier_goju_domain_expansion:OnDestroy()
    if not IsServer() then return end
    self.parent:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
    StopGlobalSound("Gojo.domain_partial")

    if self.parent and self.parent:IsAlive() and not self.bIsActive and self.bSwapped then
        local hModifier = self.parent:AddNewModifier(self.parent, self.ability, "modifier_goju_domain_expansion", { duration = self.fDurationBuff, bIsActive = 1, bSwapped = 1 })
        self.parent:RemoveGesture(ACT_DOTA_CAST_ABILITY_1)
        if self.iEffect then
            ParticleManager:DestroyParticle( self.iEffect, true )
            ParticleManager:ReleaseParticleIndex( self.iEffect ) 
        end
        return
    end

end

modifier_goju_domain_expansion_debuff = modifier_goju_domain_expansion_debuff or class({})
function modifier_goju_domain_expansion_debuff:IsHidden() return false end
function modifier_goju_domain_expansion_debuff:IsPurgeable() return false end
function modifier_goju_domain_expansion_debuff:RemoveOnDeath() return true end

function modifier_goju_domain_expansion_debuff:CheckState()
    local state = { 
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FROZEN]   = true,
    }
    return state
end

function modifier_goju_domain_expansion_debuff:OnCreated(hTable)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
end

function modifier_goju_domain_expansion_debuff:OnRefresh(hTable)
    self:OnCreated(hTable)
end

function modifier_goju_domain_expansion_debuff:OnDestroy()
end

goju_domain_expansion_full = goju_domain_expansion_full or class({})

function goju_domain_expansion_full:OnSpellStart(self)
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    local blast_radius = self:GetSpecialValueFor("blast_radius")
    local blast_speed = self:GetSpecialValueFor("blast_speed")
    local blast_duration = blast_radius / blast_speed

    local blast_pfx = ParticleManager:CreateParticle("particles/gojo/domain_expansion_cast.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControl(blast_pfx, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(blast_radius, blast_duration * 1.33, blast_speed))
    
    local targets_hit = {}
    local current_radius = 0
    local tick_interval = 0.1
    local elapsed_time = 0 
    
    caster:StartGesture(ACT_DOTA_MEDUSA_STONE_GAZE)
    caster:RemoveModifierByName("modifier_goju_infinite_void")

    Timers:CreateTimer(tick_interval, function()

        AddFOWViewer(caster:GetTeamNumber(), caster:GetAbsOrigin(), current_radius, 0.1, false)

        current_radius = current_radius + blast_speed * tick_interval
        elapsed_time = elapsed_time + tick_interval

        local nearby_units = FindUnitsInRadius( 
            caster:GetTeamNumber(), 
            caster:GetAbsOrigin(), 
            nil, 
            current_radius, 
            DOTA_UNIT_TARGET_TEAM_FRIENDLY + DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
            DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 
            FIND_ANY_ORDER, 
            false
        )

        for _, unit in pairs(nearby_units) do
            if not caster or not caster:IsAlive() then
                unit:RemoveModifierByName("modifier_domain_expansion_full_charge")
            end
        
            if not targets_hit[unit:entindex()] then
                local hit_pfx = ParticleManager:CreateParticle("particles/econ/events/newbloom_2015/shivas_guard_impact_nian2015.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
                ParticleManager:SetParticleControl(hit_pfx, 0, unit:GetAbsOrigin())
                ParticleManager:SetParticleControl(hit_pfx, 1, unit:GetAbsOrigin())
                ParticleManager:ReleaseParticleIndex(hit_pfx)

                unit:AddNewModifier(caster, self, "modifier_domain_expansion_full_charge", {duration = blast_duration - elapsed_time})
                caster:AddNewModifier(caster, self, "modifier_goju_domain_expansion", { duration = self:GetSpecialValueFor("duration_buff") + (blast_duration - elapsed_time), bIsActive = 1, bSwapped = 1 })

                targets_hit[unit:entindex()] = true
            end
        end
        
        if not caster or not caster:IsAlive() then
            if blast_pfx then
                ParticleManager:DestroyParticle(blast_pfx, true) 
                ParticleManager:ReleaseParticleIndex(blast_pfx)
            end
            self.nFullDomain = 0
            return nil
        end

        if current_radius < blast_radius then
            return tick_interval
        end
       
    end)

    Timers:CreateTimer(blast_duration - 0.6, function()
        CreateModifierThinker(caster, self, "modifier_gojo_domain_full_thinker", {duration = duration}, caster:GetAbsOrigin(), caster:GetTeamNumber(), false)
        if blast_pfx then
            ParticleManager:DestroyParticle(blast_pfx, true) 
            ParticleManager:ReleaseParticleIndex(blast_pfx)
        end
    end)

    EmitGlobalSound("Gojo.domain_full")
end

modifier_gojo_domain_full_thinker = modifier_gojo_domain_full_thinker or class({})
function modifier_gojo_domain_full_thinker:IsHidden() return true end
function modifier_gojo_domain_full_thinker:IsDebuff() return false end
function modifier_gojo_domain_full_thinker:IsPurgable() return false end
function modifier_gojo_domain_full_thinker:IsPurgeException() return false end
function modifier_gojo_domain_full_thinker:RemoveOnDeath() return true end

function modifier_gojo_domain_full_thinker:OnCreated()
    if not IsServer() then return end
    self:GetAbility().nFullDomain = 1
    self.radius = self:GetAbility():GetSpecialValueFor("blast_radius")
    print(self.radius)

    self.frametime = 0
    self.dmg_interval = 0.1
    
    self:GetCaster():RemoveGesture(ACT_DOTA_MEDUSA_STONE_GAZE)
    
    self.domain_expansion = ParticleManager:CreateParticle("particles/gojo/domain_expansion_main.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.domain_expansion, 0, self:GetParent():GetOrigin())
    ParticleManager:SetParticleControl(self.domain_expansion, 1, Vector(self.radius, self.radius, 0))
    ParticleManager:SetParticleShouldCheckFoW( self.domain_expansion, false )
                            
    EmitGlobalSound("Gojo.domain_full_finished")
    
    self:StartIntervalThink(0.01)
end

function modifier_gojo_domain_full_thinker:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster() or not self:GetCaster():IsAlive() or GetDistance(self:GetParent(), self:GetCaster()) > self.radius then
        return self:Destroy()
    end

    self.frametime = self.frametime + 0.01

    if self.frametime >= self.dmg_interval then
        self.frametime = 0

        local units = FindUnitsInRadius(
            self:GetParent():GetTeam(),
            self:GetParent():GetOrigin(), 
            nil, 
            self.radius, 
            DOTA_UNIT_TARGET_TEAM_FRIENDLY + DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
            DOTA_UNIT_TARGET_FLAG_NOT_MAGIC_IMMUNE_ALLIES, 
            0, 
            false
        )

        for _,unit in pairs(units) do
            if unit and unit ~= self:GetCaster() then
                self.damage = self:GetAbility():GetSpecialValueFor("full_damage") + (self:GetAbility():GetSpecialValueFor("full_int_to_damage") * unit:GetIntellect(false) / 100)
                local damage_table = {  
                    victim      = unit, 
                    attacker    = self:GetCaster(),
                    damage      = self.damage * 0.1, 
                    damage_type = self:GetAbility():GetAbilityDamageType(), 
                    ability     = self:GetAbility()
                }
                ApplyDamage(damage_table)
            end
        end
    end

    local units_resolve = FindUnitsInRadius(
        self:GetParent():GetTeam(),
        self:GetParent():GetAbsOrigin(), 
        nil, 
        99999, 
        DOTA_UNIT_TARGET_TEAM_FRIENDLY + DOTA_UNIT_TARGET_TEAM_ENEMY, 
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 
        DOTA_UNIT_TARGET_FLAG_NOT_MAGIC_IMMUNE_ALLIES, 
        0, 
        false
    ) 

    for _,unit in pairs(units_resolve) do
        if not unit or unit == self:GetCaster() then
            return nil
        end
        local distance = (self:GetParent():GetAbsOrigin() - unit:GetAbsOrigin()):Length2D()
        local special_duration = self:GetDuration() - self:GetElapsedTime()
        if distance > self.radius then
            if not unit:FindModifierByNameAndCaster("modifier_gojo_domain_full_thinker_out", self:GetParent()) and not unit:FindModifierByNameAndCaster("modifier_gojo_domain_full_thinker_in", self:GetParent()) then
                unit:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_gojo_domain_full_thinker_out", {duration = special_duration, radius = self.radius})
            end
        else
            if not unit:FindModifierByNameAndCaster("modifier_gojo_domain_full_thinker_in", self:GetParent()) and not unit:FindModifierByNameAndCaster("modifier_gojo_domain_full_thinker_out", self:GetParent()) then
                unit:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_gojo_domain_full_thinker_in", {duration = special_duration, radius = self.radius})
            end
        end
    end
    
end

function modifier_gojo_domain_full_thinker:OnDestroy()
    if not IsServer() then return end
    self:GetAbility().nFullDomain = 0
    if self.domain_expansion then
        ParticleManager:DestroyParticle(self.domain_expansion, false) 
        ParticleManager:ReleaseParticleIndex(self.domain_expansion)
    end
    self:GetCaster():RemoveGesture(ACT_DOTA_MEDUSA_STONE_GAZE)
    UTIL_Remove(self:GetParent())
end

modifier_gojo_domain_full_thinker_in = modifier_gojo_domain_full_thinker_in or class({})
function modifier_gojo_domain_full_thinker_in:IsHidden() return true end
function modifier_gojo_domain_full_thinker_in:IsDebuff() return true end
function modifier_gojo_domain_full_thinker_in:IsPurgable() return false end
function modifier_gojo_domain_full_thinker_in:IsPurgeException() return false end
function modifier_gojo_domain_full_thinker_in:RemoveOnDeath() return true end
function modifier_gojo_domain_full_thinker_in:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_gojo_domain_full_thinker_in:CheckState()
    local hState = {
        [MODIFIER_STATE_ROOTED]   = true,
        [MODIFIER_STATE_FROZEN]   = true,
    }
    return not self.bIsLocked and hState
end

function modifier_gojo_domain_full_thinker_in:OnCreated(params)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    
    self.bIsLocked = self.parent:FindAbilityByName("goju_domain_expansion")

    self.center = self:GetCaster():GetAbsOrigin()
    self.radius = params.radius - 50
    self.old_pos = self:GetParent():GetAbsOrigin()

    self:StartIntervalThink(0.01)
end

function modifier_gojo_domain_full_thinker_in:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster() then
        self:Destroy()
    end
    if self:GetParent():IsInvulnerable() or self:GetParent():IsMagicImmune() then
        self:Destroy()
    end

    local distance  = (self:GetParent():GetAbsOrigin() - self.center):Length2D()
    --local distance2 = GetDistance(self.caster, self.parent)
    
    --self.bCanMove = (self.caster == self.parent)
                    --or (distance2 <= 200 
                        --and self.parent:GetTeamNumber() == self.caster:GetTeamNumber())

    if distance > self.radius then
        local direction = (self:GetParent():GetAbsOrigin() - self.center):Normalized()
        self.old_pos = self.center + direction * self.radius

        self:GetParent():SetAbsOrigin(self.old_pos)
        --FindClearSpaceForUnit(self:GetParent(), self.old_pos, false)
    end
end

function modifier_gojo_domain_full_thinker_in:OnDestroy()
    if not IsServer() then return end
    if self.parent and not self.parent:IsNull() and self.parent:IsAlive() then
        self.parent:AddNewModifier(self.caster, self.ability, "modifier_phased", {duration = FrameTime()})
    end
end

modifier_gojo_domain_full_thinker_out = modifier_gojo_domain_full_thinker_out or class({})
function modifier_gojo_domain_full_thinker_out:IsHidden() return true end
function modifier_gojo_domain_full_thinker_out:IsDebuff() return true end
function modifier_gojo_domain_full_thinker_out:IsPurgable() return false end
function modifier_gojo_domain_full_thinker_out:IsPurgeException() return false end
function modifier_gojo_domain_full_thinker_out:RemoveOnDeath() return true end
function modifier_gojo_domain_full_thinker_out:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_gojo_domain_full_thinker_out:OnCreated(params)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    
    self.center = self:GetCaster():GetAbsOrigin()
    self.radius = params.radius + 75
    self.old_pos = self:GetParent():GetAbsOrigin()

    self:StartIntervalThink(0.01)
end

function modifier_gojo_domain_full_thinker_out:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster() then
        self:Destroy()
    end
    if self:GetParent():IsInvulnerable() or self:GetParent():IsMagicImmune() then
        self:Destroy()
    end

    local distance = (self:GetParent():GetAbsOrigin() - self.center):Length2D()

    if distance < self.radius then
        local direction = (self:GetParent():GetAbsOrigin() - self.center):Normalized()
        self.old_pos = self.center + direction * self.radius

        self:GetParent():SetAbsOrigin(self.old_pos)
        --FindClearSpaceForUnit(self:GetParent(), self.old_pos, false)
    end
end

function modifier_gojo_domain_full_thinker_out:OnDestroy()
    if not IsServer() then return end
    if self.parent and not self.parent:IsNull() and self.parent:IsAlive() then
        self.parent:AddNewModifier(self.caster, self.ability, "modifier_phased", {duration = FrameTime()})
    end
end

modifier_domain_expansion_full_charge = modifier_domain_expansion_full_charge or class({})
function modifier_domain_expansion_full_charge:IsHidden() return true end
function modifier_domain_expansion_full_charge:IsDebuff() return false end
function modifier_domain_expansion_full_charge:IsPurgable() return false end
function modifier_domain_expansion_full_charge:IsPurgeException() return false end
function modifier_domain_expansion_full_charge:RemoveOnDeath() return true end
function modifier_domain_expansion_full_charge:CheckState()
    local state = {
                    [MODIFIER_STATE_NO_HEALTH_BAR] = true,
                    [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
                    [MODIFIER_STATE_ROOTED] = true,
                }
    return state
end