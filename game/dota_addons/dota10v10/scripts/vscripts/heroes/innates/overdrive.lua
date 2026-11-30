pcall(require, "heroes/innates/innates_support")

innate_overdrive = class({})

function innate_overdrive:HasInnateUpgrade(upgrade_name)
    if not self or not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a and self._innate_upgrades[a] == true then return true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r and self._innate_upgrades[r] == true then return true end
    end
    return false
end

function innate_overdrive:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a then self._innate_upgrades[a] = true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r then self._innate_upgrades[r] = true end
    end
end

function innate_overdrive:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_overdrive", "heroes/innates/overdrive", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_overdrive_cooldown", "heroes/innates/overdrive", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_overdrive_second_wind_cooldown", "heroes/innates/overdrive", LUA_MODIFIER_MOTION_NONE)

function innate_overdrive:GetIntrinsicModifierName()
	return "modifier_innate_overdrive"
end

--------------------------------------------------------------------------------

modifier_innate_overdrive = class({})

function modifier_innate_overdrive:IsHidden() return self:GetStackCount() <= 0 end
function modifier_innate_overdrive:IsPurgable() return false end
function modifier_innate_overdrive:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_overdrive:GetTexture() return "innates/innate_overdrive" end

function modifier_innate_overdrive:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.bonus_damage = 0
	self.is_active = false
	self.last_combat_time = 0
	self:OnRefresh()
end

function modifier_innate_overdrive:HasUpgradeIncreasedEffect()
	local ab = self:GetAbility()
	if ab and ab.HasInnateUpgrade and ab:HasInnateUpgrade("overdrive_increased_effect") then
		return true
	end
	if ab and ab._innate_upgrades and ab._innate_upgrades["overdrive_increased_effect"] then
		return true
	end
	return false
end

function modifier_innate_overdrive:HasUpgradeMinDamage()
	local ab = self:GetAbility()
	if ab and ab.HasInnateUpgrade and ab:HasInnateUpgrade("overdrive_min_damage") then
		return true
	end
	if ab and ab._innate_upgrades and ab._innate_upgrades["overdrive_min_damage"] then
		return true
	end
	return false
end

function modifier_innate_overdrive:HasUpgradeOvertime()
	local ab = self:GetAbility()
	if ab and ab.HasInnateUpgrade and ab:HasInnateUpgrade("overdrive_overtime") then
		return true
	end
	if ab and ab._innate_upgrades and ab._innate_upgrades["overdrive_overtime"] then
		return true
	end
	return false
end

function modifier_innate_overdrive:GetBaseBonus()
	if self:HasUpgradeIncreasedEffect() then
		return 160
	end
	return 110
end

function modifier_innate_overdrive:OnRefresh()
	-- dynamic
end

function modifier_innate_overdrive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_overdrive:OnTooltip()
	return self:GetStackCount()
end

function modifier_innate_overdrive:GetModifierTotalDamageOutgoing_Percentage()
	return self:GetStackCount()
end

function modifier_innate_overdrive:TryActivate()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	if self.is_active then return end
	if self.parent:HasModifier("modifier_innate_overdrive_cooldown") then return end

	self.is_active = true
	self.bonus_damage = self:GetBaseBonus()
	self:SetStackCount(math.floor(self.bonus_damage))

	pcall(function()
		local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_bloodrage.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
		ParticleManager:ReleaseParticleIndex(pfx)
		self.parent:EmitSound("Hero_Bloodseeker.Bloodrage")
	end)

	self:StartIntervalThink(1.0)
end

function modifier_innate_overdrive:OnAttackLanded(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		self.last_combat_time = GameRules:GetGameTime()
		self:TryActivate()
	end
end

function modifier_innate_overdrive:OnTakeDamage(keys)
	if not IsServer() then return end
	local is_enemy = false
	if keys.attacker == self.parent and keys.unit and keys.unit:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		is_enemy = true
	elseif keys.unit == self.parent and keys.attacker and keys.attacker:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		is_enemy = true
	end

	if is_enemy then
		self.last_combat_time = GameRules:GetGameTime()
		self:TryActivate()
	end

	-- Второе дыхание (Second Wind): падение здоровья ниже 30% мгновенно обновляет Овердрайв до полного значения (кд: 60 сек)
	if keys.unit == self.parent and self.parent:IsAlive() and self:HasUpgradeOvertime() then
		if not self.parent:HasModifier("modifier_innate_overdrive_second_wind_cooldown") then
			if self.parent:GetHealthPercent() < 30 then
				self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_innate_overdrive_second_wind_cooldown", { duration = 60.0 })
				self.parent:RemoveModifierByName("modifier_innate_overdrive_cooldown")
				self.is_active = true
				self.bonus_damage = self:GetBaseBonus()
				self.last_combat_time = GameRules:GetGameTime()
				self:SetStackCount(math.floor(self.bonus_damage))
				pcall(function()
					local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_bloodrage.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
					ParticleManager:ReleaseParticleIndex(pfx)
					self.parent:EmitSound("Hero_Bloodseeker.Rupture")
				end)
				self:StartIntervalThink(1.0)
			end
		end
	end
end

function modifier_innate_overdrive:OnIntervalThink()
	if not IsServer() then return end
	if not self.is_active then
		self:StartIntervalThink(-1)
		return
	end

	-- Снижение на 4% в секунду
	self.bonus_damage = (self.bonus_damage or self:GetBaseBonus()) - 4

	local has_min = self:HasUpgradeMinDamage()
	if has_min then
		self.bonus_damage = math.max(self.bonus_damage, 30)
	end

	-- Проверка выхода из боя (5 сек бездействия) или спада бонуса до 0
	local time_out_of_combat = GameRules:GetGameTime() - (self.last_combat_time or 0)
	local combat_ended = time_out_of_combat >= 5.0

	if combat_ended or self.bonus_damage <= 0 then
		self.bonus_damage = 0
		self.is_active = false
		self:SetStackCount(0)
		self:StartIntervalThink(-1)

		if self.parent and not self.parent:IsNull() and self.parent:IsAlive() then
			self.parent:AddNewModifier(self.parent, self:GetAbility(), "modifier_innate_overdrive_cooldown", { duration = 15.0 })
		end
		return
	end

	self:SetStackCount(math.floor(self.bonus_damage))
end

--------------------------------------------------------------------------------

modifier_innate_overdrive_cooldown = class({})
function modifier_innate_overdrive_cooldown:IsHidden() return false end
function modifier_innate_overdrive_cooldown:IsDebuff() return true end
function modifier_innate_overdrive_cooldown:IsPurgable() return false end
function modifier_innate_overdrive_cooldown:GetTexture() return "innates/innate_overdrive" end

--------------------------------------------------------------------------------

modifier_innate_overdrive_second_wind_cooldown = class({})
function modifier_innate_overdrive_second_wind_cooldown:IsHidden() return true end
function modifier_innate_overdrive_second_wind_cooldown:IsDebuff() return true end
function modifier_innate_overdrive_second_wind_cooldown:IsPurgable() return false end
