pcall(require, "heroes/innates/innates_support")
innate_twinstrike = class({})
function innate_twinstrike:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_twinstrike:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_twinstrike:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_twinstrike", "heroes/innates/twinstrike", LUA_MODIFIER_MOTION_NONE)

function innate_twinstrike:GetIntrinsicModifierName()
	return "modifier_innate_twinstrike"
end





modifier_innate_twinstrike = class({})

function modifier_innate_twinstrike:IsHidden() return true end
function modifier_innate_twinstrike:IsDebuff() return false end
function modifier_innate_twinstrike:IsPurgable() return false end
function modifier_innate_twinstrike:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_twinstrike:OnCreated(keys)
	self.fake_attack_records = {}
	self.parent = self:GetParent()

	if IsServer() then self.base_projectile_name = self.base_projectile_name or self.parent:GetRangedProjectileName() end

	self:OnRefresh(keys)
end

function modifier_innate_twinstrike:OnRefresh(keys)
	if IsClient() then return end

	if not IsValidEntity(self.parent) then return end

	local ability = self:GetAbility()
	if (not ability) or ability:IsNull() then return end

	self.proc_chance = ability:GetSpecialValueFor("extra_attack_chance") or 0
	self.proc_delay = ability:GetSpecialValueFor("attack_delay") or 0
	self.additional_targets_chance = 0
	self.extra_attack_count = 0

	if ability:HasInnateUpgrade("tw_increased_chance") then
		self.proc_chance = self.proc_chance + ability:GetLevelSpecialValueFor("bonus_chance", 1)
	end

	if ability:HasInnateUpgrade("tw_extra_attacks") then
		self.extra_attack_count = ability:GetLevelSpecialValueFor("extra_attack_count", 1)
	end

	if ability:HasInnateUpgrade("tw_additional_targets") then
		self.additional_targets_chance = ability:GetLevelSpecialValueFor("additional_target_chance", 1)
		self.additional_targets = ability:GetLevelSpecialValueFor("additional_target_count", 1)
	end
end

function modifier_innate_twinstrike:DeclareFunctions()
	if IsServer() then return {	
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_EVENT_ON_ATTACK_RECORD,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
	} end
end

function modifier_innate_twinstrike:GetModifierProcAttack_Feedback(params)
	-- Death Ward bounced attack
	if params.damage_type == DAMAGE_TYPE_PURE then return end

	if self.parent:GetTeam() == params.target:GetTeam() then return end
	if self.parent.IsSplittingAttacksNow and self.parent:IsSplittingAttacksNow() then return end

	if not RollPercentage(self.proc_chance) then return end

	if self.fake_attack_records[params.record] then return end

	Timers:CreateTimer(self.proc_delay, function()
		if not IsValidAlive(self.parent) or not IsValidAlive(params.target) then return end

		self.parent:PerformAttack(params.target, true, true, true, false, true, false, false)

		-- secondary targets upgrade
		if not RollPercentage(self.additional_targets_chance) then return end

		local targets = FindUnitsInRadius(
			self.parent:GetTeam(),
			self.parent:GetAbsOrigin(),
			nil,
			self.parent:Script_GetAttackRange(),
			DOTA_UNIT_TARGET_TEAM_ENEMY,
			DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_OTHER,
			DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE,
			FIND_ANY_ORDER,
			false
		)

		local remaining_targets = self.additional_targets

		for _, target in pairs(targets) do
			if IsValidEntity(target) and target ~= params.target then
				self.parent:PerformSplitAttack(target, true, true, false, false)
				remaining_targets = remaining_targets - 1

				if remaining_targets <= 0 then break end
			end
		end
	end)

	if self.extra_attack_count <= 0 then return end

	for i = 1, self.extra_attack_count do
		Timers:CreateTimer(self.proc_delay + 0.1 * i, function()
			if not IsValidAlive(self.parent) or not IsValidAlive(params.target) then return end
			-- usual split attack behavior doesn't work here, since these attacks do use projectiles (so will take time to reach target)
			self._launching_fake_attacks = true
			self.parent:SetRangedProjectileName("particles/econ/attack/attack_modifier_ti9.vpcf")
			self.parent:PerformAttack(params.target, true, true, true, false, true, true, false)
			self.parent:SetRangedProjectileName(self.base_projectile_name)
			self._launching_fake_attacks = false
		end)
	end
end


function modifier_innate_twinstrike:OnAttackRecord(params)
	if params.attacker ~= self.parent then return end
	if not self._launching_fake_attacks then return end

	self.fake_attack_records[params.record] = true
end


function modifier_innate_twinstrike:OnAttackRecordDestroy(params)
	self.fake_attack_records[params.record] = nil
end
