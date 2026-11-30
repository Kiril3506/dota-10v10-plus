LinkLuaModifier("modifier_kirito_spear", "abilities/heroes/kirito/kirito_spear.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_spear_stand", "abilities/heroes/kirito/kirito_spear.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_spear_enemy", "abilities/heroes/kirito/kirito_spear.lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE)

kirito_spear = class({})

function kirito_spear:Precache(context)
    PrecacheResource("particle", "particles/kirito/kirito_spear_onslaughtcharge_active.vpcf", context)
    PrecacheResource("particle", "particles/kirito/kirito_spear_pulverizehit.vpcf", context)
end

function kirito_spear:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function kirito_spear:GetCastRange(location, target)
    if IsClient() then
        return self:GetSpecialValueFor("range")
    end
    return self.BaseClass.GetCastRange(self, location, target)
end

function kirito_spear:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function kirito_spear:OnAbilityPhaseStart()
    return self:GetCaster():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
end

function kirito_spear:OnAbilityPhaseInterrupted()
    return self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
end

function kirito_spear:OnSpellStart()
    if not IsServer() then return end
    self.enemies = {}
    local range = self:GetSpecialValueFor("range")
    local point = self:GetCursorPosition()
    local speed = 2000
    if point == self:GetCaster():GetAbsOrigin() then
        point = point + self:GetCaster():GetForwardVector()
    end
    local direction = point - self:GetCaster():GetAbsOrigin()
    local length = direction:Length2D()
    direction.z = 0
    direction = direction:Normalized()
    local distance = math.min(length, range)

    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_kirito_spear", {duration = distance/speed, enemies = self.enemies})
    self:GetCaster():AddNewModifier(
        self:GetCaster(),
        self,
        "modifier_generic_knockback_lua",
        {
            direction_x = direction.x,
            direction_y = direction.y,
            distance = distance,
            duration = distance/speed,
        }
    )

    EmitSoundOn("kirito_q", self:GetCaster())
    EmitSoundOn("Hero_PhantomLancer.Concord.Layer", self:GetCaster())
end

function kirito_spear:Smash()
    local caster = self:GetCaster()
    local damage = self:GetSpecialValueFor("damage")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local radius = self:GetSpecialValueFor("radius")
    local distance = self:GetSpecialValueFor("distance")
    local point = caster:GetAbsOrigin() + (caster:GetForwardVector() * distance)

    if self.enemies and #self.enemies >= 1 then
        for _, enemy in ipairs(self.enemies) do
            local mod = enemy:FindModifierByName("modifier_kirito_spear_enemy")
            if mod then
                mod:Destroy()
            end
            FindClearSpaceForUnit(enemy, point + RandomVector(50), false)
        end
    end

    local units = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false)
    for _, enemy in ipairs(units) do
        local damageTable = {
            attacker = caster,
            victim = enemy, 
            damage = damage, 
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        }
        ApplyDamage(damageTable)
        enemy:AddNewModifier(caster, self, "modifier_birzha_stunned", {duration = stun_duration})
    end
    GridNav:DestroyTreesAroundPoint(point, radius, false)
    self:PlayEffects1()
end

function kirito_spear:PlayEffects1()
    EmitSoundOn("Hero_PrimalBeast.Pulverize.Stun", self:GetCaster())
    self.particle = ParticleManager:CreateParticle("particles/kirito/kirito_spear_pulverizehit.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(self.particle, 0, self:GetCaster():GetAbsOrigin() + self:GetCaster():GetForwardVector() * self:GetSpecialValueFor("distance"))
    ParticleManager:SetParticleControl(self.particle, 1, Vector(self:GetSpecialValueFor("radius"), 0, 0))
    ParticleManager:ReleaseParticleIndex(self.particle)
end

modifier_kirito_spear = class({})

function modifier_kirito_spear:IsHidden() return true end 
function modifier_kirito_spear:IsPurgable() return false end

function modifier_kirito_spear:OnCreated(kv)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    self.enemies = kv.enemies
    self.duration = ability:GetSpecialValueFor("duration")
    self.lenght_sword = ability:GetSpecialValueFor("lenght_sword")
    self.width_sword = ability:GetSpecialValueFor("width_sword")

    self:StartIntervalThink(FrameTime())
    self.particle = ParticleManager:CreateParticle("particles/kirito/kirito_spear_onslaughtcharge_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent )
	ParticleManager:SetParticleControl(self.particle, 0, parent:GetAbsOrigin())
	self:AddParticle( self.particle, false, false, -1, false, false  )
end

function modifier_kirito_spear:OnDestroy()
    if not IsServer() then return end
    local kirito_spear = self:GetParent():FindAbilityByName("kirito_spear")
    if #kirito_spear.enemies ~= 0 then
        print(#kirito_spear.enemies)
        self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_spear_stand", {duration = self.duration})
    end
end

function modifier_kirito_spear:OnIntervalThink()
    if not IsServer() then return end
    local origin = self:GetParent():GetAbsOrigin()
    local kirito_spear = self:GetParent():FindAbilityByName("kirito_spear")
    local units = FindUnitsInLine(self:GetParent():GetTeamNumber(), origin + self:GetParent():GetForwardVector(), (origin + self:GetParent():GetForwardVector() * self.lenght_sword), self:GetParent(), self.width_sword, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES)
    for i, enemy in ipairs(units) do
        if not enemy:HasModifier("modifier_kirito_spear_enemy") then
            self:GetParent():PerformAttack(enemy, true, true, true, false, false, false, true)
            if self:GetCaster():HasScepter() then
                local ability = self:GetCaster():FindAbilityByName("kirito_mark")
                local mark_cooldown = self:GetAbility():GetSpecialValueFor("mark_cooldown")
                if ability and ability:GetLevel() > 0 then
                    local cooldown = ability:GetCooldownTimeRemaining()
                    if cooldown > mark_cooldown then
                        ability:EndCooldown()
                        ability:StartCooldown(cooldown - mark_cooldown)
                    else
                        ability:EndCooldown()
                    end
                end
            end
        end
        if enemy and enemy:IsAlive() and enemy:IsHero() then
            kirito_spear.enemies[i] = enemy
            enemy:AddNewModifier(self:GetCaster(), self.ability, "modifier_kirito_spear_enemy", {duration = self.duration})
        end
    end
end

modifier_kirito_spear_stand = class({})

function modifier_kirito_spear_stand:IsHidden() return false end
function modifier_kirito_spear_stand:IsPurgable() return false end
function modifier_kirito_spear_stand:IsPurgeException() return false end

function modifier_kirito_spear_stand:OnCreated(kv)
    if not IsServer() then return end
    self:GetParent():SwapAbilities("kirito_spear", "kirito_spear_release", false, true)
    self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_1)
    self:GetCaster():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
end

function modifier_kirito_spear_stand:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SwapAbilities("kirito_spear_release", "kirito_spear", false, true)
    self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
end

function modifier_kirito_spear_stand:CheckState()
	local state = {
		[MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_MUTED] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
	}
	return state
end

modifier_kirito_spear_enemy = class({})

function modifier_kirito_spear_enemy:IsPurgable() return false end
function modifier_kirito_spear_enemy:IsPurgeException() return false end
function modifier_kirito_spear_enemy:IsStunDebuff() return true end

function modifier_kirito_spear_enemy:OnCreated( kv )
	if not IsServer() then return end
    if not self:ApplyHorizontalMotionController() then self:Destroy() return end
    if not self:ApplyVerticalMotionController() then self:Destroy() return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self:SetPriority(DOTA_MOTION_CONTROLLER_PRIORITY_HIGHEST)
end

function modifier_kirito_spear_enemy:OnDestroy()
	if not IsServer() then return end
	self.parent:RemoveHorizontalMotionController(self)
    self.parent:RemoveVerticalMotionController(self)
end

function modifier_kirito_spear_enemy:UpdateHorizontalMotion( me, dt )
    if not IsServer() then return end
    if self.caster:IsNull() or (not self.caster:IsAlive()) then self:Destroy() return end
    local origin = me:GetAbsOrigin()
    local attach = self.caster:ScriptLookupAttachment("sword_attach1")
    local pos = self.caster:GetAttachmentOrigin(attach)
    me:SetAbsOrigin(pos)
    return
end

function modifier_kirito_spear_enemy:UpdateVerticalMotion(me, dt)
    if not IsServer() then return end
    local attach  = self.caster:ScriptLookupAttachment("sword_attach1")
    local origin  = self.caster:GetAttachmentOrigin(attach)
    local cur = me:GetAbsOrigin()
    cur.z = origin.z
    me:SetAbsOrigin(cur)
end

function modifier_kirito_spear_enemy:OnHorizontalMotionInterrupted()
	self:Destroy()
end

function modifier_kirito_spear_enemy:OnVerticalMotionInterrupted()
    self:Destroy() 
end

function modifier_kirito_spear_enemy:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
	return funcs
end

function modifier_kirito_spear_enemy:GetOverrideAnimation()
	return ACT_DOTA_FLAIL
end

function modifier_kirito_spear_enemy:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
	}
	return state
end

kirito_spear_release = class({})

function kirito_spear_release:OnAbilityPhaseStart()
    self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_2)
    self:GetCaster():StartGesture(ACT_DOTA_OVERRIDE_ABILITY_3)
    return
end

function kirito_spear_release:OnAbilityPhaseInterrupted()
    self:GetCaster():RemoveGesture(ACT_DOTA_OVERRIDE_ABILITY_3)
    return
end

function kirito_spear_release:OnSpellStart()
    if not IsServer() then return end
    local mod = self:GetCaster():FindModifierByName("modifier_kirito_spear_stand")
    local kirito_spear = self:GetCaster():FindAbilityByName("kirito_spear")
    kirito_spear:Smash()
    if not mod then return end
    mod:Destroy()
end