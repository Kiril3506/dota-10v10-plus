LinkLuaModifier("modifier_golovach_r", "abilities/heroes/golovach/golovach_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_r_slow", "abilities/heroes/golovach/golovach_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua.lua", LUA_MODIFIER_MOTION_BOTH )

golovach_r = class({})

function golovach_r:Precache(context)
    PrecacheResource("particle", "particles/golovach/golovach_r_roar.vpcf", context)
end

function golovach_r:GetCastRange(level)
    return self:GetSpecialValueFor("knockback_radius")
end

function golovach_r:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function golovach_r:GetManaCost(level)
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_golovach_r") then
        return 0
    end
    return self.BaseClass.GetManaCost(self, level)
end

function golovach_r:GetBehavior()
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_golovach_r") then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + DOTA_ABILITY_BEHAVIOR_UNRESTRICTED
    end
    return DOTA_ABILITY_BEHAVIOR_NO_TARGET
end

function golovach_r:OnAbilityPhaseStart()
    if not IsServer() then return end
    EmitGlobalSound("golovach_r")
    self.particle = ParticleManager:CreateParticle("particles/golovach/golovach_r_roar.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(self.particle, 0, self:GetCaster():GetAbsOrigin())
    ParticleManager:SetParticleControl(self.particle, 9, self:GetCaster():GetForwardVector())
    return true
end

function golovach_r:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    StopGlobalSound("golovach_r")
    ParticleManager:DestroyParticle(self.particle, false)
end

function golovach_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_golovach_r") then
        caster:RemoveModifierByName("modifier_golovach_r")
        return
    end
    local duration = self:GetSpecialValueFor("duration")
    local radius = self:GetSpecialValueFor("radius")
    local knockback_radius = self:GetSpecialValueFor("knockback_radius")
    local knockback = self:GetSpecialValueFor("knockback")
    local slow_duration = self:GetSpecialValueFor("slow_duration")
    local enemies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, knockback_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in ipairs(enemies) do 
        local direction = (enemy:GetAbsOrigin() - caster:GetAbsOrigin()):Normalized()
        local lenght = (enemy:GetAbsOrigin() - caster:GetAbsOrigin()):Length2D()
        enemy:AddNewModifier(caster, self, "modifier_golovach_r_slow", {duration = slow_duration})
        enemy:AddNewModifier(caster, self, "modifier_generic_knockback_lua", {duration = 0.8, distance = knockback - lenght, height = 275, direction_x = direction.x, direction_y = direction.y})
    end
    self.closest = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_CLOSEST, false)
    if #self.closest > 0 then
        caster:AddNewModifier(caster, self, "modifier_golovach_r", {duration = duration})
        local golovach_e = caster:FindAbilityByName("golovach_e")
        if golovach_e and golovach_e:GetLevel() >= 1 then
            if caster:HasScepter() then
                caster:AddNewModifier(caster, golovach_e, "modifier_golovach_e_buff", {})
            end
        end
        self:EndCooldown()
    end
end

modifier_golovach_r = class({})
function modifier_golovach_r:IsHidden() return false end
function modifier_golovach_r:IsPurgable() return false end

function modifier_golovach_r:OnCreated()
    if not IsServer() then return end
    self.target = self:GetAbility().closest[1]
    if not self.target then self:Destroy() return end
    self:GetCaster():SetRenderColor(255, 0, 0)
    local order =
    {
        UnitIndex = self:GetParent():entindex(),
        OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
        TargetIndex = self.target:entindex()
    }
    ExecuteOrderFromTable(order)
    self:GetParent():MoveToTargetToAttack(self.target)
    self:StartIntervalThink(FrameTime())
end

function modifier_golovach_r:OnDestroy()
   if not IsServer() then return end
    self:GetParent():Interrupt()
    self:GetParent():SetForceAttackTarget(nil)
    self:GetParent():SetForceAttackTargetAlly(nil)
    self:GetParent():Stop()
    self:GetParent():SetRenderColor(255, 255, 255)
    self:GetParent():RemoveModifierByName("modifier_golovach_e_buff")
    self:GetAbility():UseResources(false, false, false, true)

end

function modifier_golovach_r:OnIntervalThink()
    if not IsServer() then return end
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self.target:GetAbsOrigin(), 100, 0.1, false)
    if self.target == nil or not self.target:IsAlive() or self.target:HasModifier("modifier_fountain_passive_invul") or ( self.target:IsInvisible() and not self:GetParent():CanEntityBeSeenByMyTeam(self.target) ) then
        self:Destroy()
    else
        self:GetParent():MoveToTargetToAttack(self.target)
    end
end

function modifier_golovach_r:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE,
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
    }
    return funcs
end

function modifier_golovach_r:GetModifierIncomingDamage_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("incoming_damage")
end

function modifier_golovach_r:GetBonusDayVision( params )
    return -9999999
end

function modifier_golovach_r:GetBonusNightVision( params )
    return -9999999
end

function modifier_golovach_r:GetModifierMoveSpeed_Absolute( params )
    return 1000
end

function modifier_golovach_r:CheckState()
    local state = 
    {
        [MODIFIER_STATE_IGNORING_MOVE_AND_ATTACK_ORDERS] = true,
        [MODIFIER_STATE_FAKE_ALLY] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_MUTED] = true,
    }
    return state
end

modifier_golovach_r_slow = class({})
function modifier_golovach_r_slow:IsHidden() return false end
function modifier_golovach_r_slow:IsPurgable() return true end

function modifier_golovach_r_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_golovach_r_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow")
end