LinkLuaModifier( "modifier_ability_fort_telekinesis", "abilities/ability_fort_telekinesis.lua", LUA_MODIFIER_MOTION_BOTH )

ability_fort_telekinesis = class({})

-- function ability_fort_telekinesis:GetCooldown()
--     return 10
-- end

function ability_fort_telekinesis:Spawn()
    if not IsServer() then return end
    self:SetHidden(true)
    self:SetLevel(1)
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            Timers:CreateTimer(FrameTime(),function()
                if not ent:IsInvulnerable() then
                    self:SetHidden(false)
                    return
                end
                return FrameTime()
            end)
        end
    end
end

function ability_fort_telekinesis:OnSpellStart()
    local fort
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    for _,ent in pairs(ents) do
        if ent:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            fort = ent
            break
        end
    end

	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), fort:GetAbsOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        unit:AddNewModifier(self:GetCaster(), self, "modifier_ability_fort_telekinesis", {duration = 3})
    end
    self:GetCaster():EmitSound("Hero_Rubick.Telekinesis.Cast")
end

modifier_ability_fort_telekinesis = class({})
function modifier_ability_fort_telekinesis:IsHidden() return false end
function modifier_ability_fort_telekinesis:IsDebuff() return true end
function modifier_ability_fort_telekinesis:IsPurgable() return true end
function modifier_ability_fort_telekinesis:IsPurgeException() return false end
function modifier_ability_fort_telekinesis:IsStunDebuff() return true end
function modifier_ability_fort_telekinesis:RemoveOnDeath() return true end
function modifier_ability_fort_telekinesis:DestroyOnExpire() return true end

function modifier_ability_fort_telekinesis:OnCreated()
    if not IsServer() then return end
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_rubick/rubick_telekinesis.vpcf", PATTACH_CUSTOMORIGIN, caster)
    ParticleManager:SetParticleControlEnt(pfx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(pfx, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(pfx, 2, Vector(3,0,0))
    self:AddParticle(pfx, false, false, 1, false, false)
    self:GetParent():EmitSound("Hero_Rubick.Telekinesis.Target")

    self.final_loc = self:GetParent():GetAbsOrigin()
    self.parent = self:GetParent()
    self.z_height = 0
    self.duration = self:GetDuration()
    self.lift_animation = 0.3
    self.fall_animation = 0.3
    self.current_time = 0


    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
    end

    if not self:ApplyVerticalMotionController() then
        self:Destroy()
    end
end

function modifier_ability_fort_telekinesis:EndTransition()
	if IsServer() then
		if self.transition_end_commenced then
			return nil
		end

		self.transition_end_commenced = true

		local caster = self:GetCaster()
		local parent = self:GetParent()
		local ability = self:GetAbility()

		-- Set the thrown unit on the ground
		FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)

		-- Remove the stun/root modifier
		parent:RemoveModifierByName("modifier_ability_fort_telekinesis_stun")
		parent:RemoveModifierByName("modifier_ability_fort_telekinesis_root")

		local parent_pos = parent:GetAbsOrigin()

		-- Ability properties
		local ability = self:GetAbility()
		local impact_radius = 0
		GridNav:DestroyTreesAroundPoint(parent_pos, impact_radius, true)

		-- Parameters
		local damage = 0
		local impact_stun_duration = 0
		local impact_radius = 0

		parent:StopSound("Hero_Rubick.Telekinesis.Target")
		parent:EmitSound("Hero_Rubick.Telekinesis.Target.Land")

		-- Play impact particle
		local landing_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_rubick/rubick_telekinesis_land.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
		ParticleManager:SetParticleControl(landing_pfx, 0, parent_pos)
		ParticleManager:SetParticleControl(landing_pfx, 1, parent_pos)
		ParticleManager:ReleaseParticleIndex(landing_pfx)

		-- Deal damage and stun to enemies
		local enemies = FindUnitsInRadius(caster:GetTeamNumber(), parent_pos, nil, impact_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
		for _,enemy in ipairs(enemies) do
			if enemy ~= parent then
				enemy:AddNewModifier(caster, ability, "modifier_stunned", {duration = impact_stun_duration * (1 - enemy:GetStatusResistance())})
			end
			ApplyDamage({attacker = caster, victim = enemy, ability = ability, damage = damage, damage_type = ability:GetAbilityDamageType()})
		end
		if #enemies > 0 and self.is_ally then
			parent:EmitSound("Hero_Rubick.Telekinesis.Target.Stun")
		elseif #enemies > 1 and not self.is_ally then
			parent:EmitSound("Hero_Rubick.Telekinesis.Target.Stun")
		end
	end
end

function modifier_ability_fort_telekinesis:UpdateVerticalMotion(unit, dt)
	if IsServer() then
		self.current_time = self.current_time + dt

		local max_height = 200
		-- Check if it shall lift up
		if self.current_time <= self.lift_animation  then
			self.z_height = self.z_height + ((dt / self.lift_animation) * max_height)
			unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0,0,self.z_height))
		elseif self.current_time > (self.duration - self.fall_animation) then
			self.z_height = self.z_height - ((dt / self.fall_animation) * max_height)
			if self.z_height < 0 then self.z_height = 0 end
			unit:SetAbsOrigin(GetGroundPosition(unit:GetAbsOrigin(), unit) + Vector(0,0,self.z_height))
		else
			max_height = self.z_height
		end

		if self.current_time >= self.duration then
			self:EndTransition()
			self:Destroy()
		end
	end
end

function modifier_ability_fort_telekinesis:UpdateHorizontalMotion(unit, dt)
	if IsServer() then

		self.distance = self.distance or 0
		if (self.current_time > (self.duration - self.fall_animation)) then
			if self.changed_target then
				local frames_to_end = math.ceil((self.duration - self.current_time) / dt)
				self.distance = (unit:GetAbsOrigin() - self.final_loc):Length2D() / frames_to_end
				self.changed_target = false
			end
			if (self.current_time + dt) >= self.duration then
				unit:SetAbsOrigin(self.final_loc)
				self:EndTransition()
			else
				unit:SetAbsOrigin( unit:GetAbsOrigin() + ((self.final_loc - unit:GetAbsOrigin()):Normalized() * self.distance))
			end
		end
	end
end

function modifier_ability_fort_telekinesis:DeclareFunctions()
	return {
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_ability_fort_telekinesis:GetOverrideAnimation()
	return ACT_DOTA_FLAIL
end

function modifier_ability_fort_telekinesis:CheckState()
	return {
        [MODIFIER_STATE_STUNNED] = true
    }
end