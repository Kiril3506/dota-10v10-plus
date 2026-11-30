pcall(require, "heroes/innates/innates_support")
innate_flexible = class({})
function innate_flexible:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_flexible:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_flexible:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_flexible", "heroes/innates/flexible", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_flexible_book_bonus", "heroes/innates/flexible", LUA_MODIFIER_MOTION_NONE)

function innate_flexible:GetIntrinsicModifierName()
	return "modifier_innate_flexible"
end

--------------------------------------------------------------------------------

modifier_innate_flexible = class({})

function modifier_innate_flexible:IsHidden() return false end
function modifier_innate_flexible:IsPurgable() return false end
function modifier_innate_flexible:RemoveOnDeath() return false end
function modifier_innate_flexible:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_flexible:GetTexture() return "innates/innate_flexible" end

function modifier_innate_flexible:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self:OnRefresh()

	if IsServer() then
		self:StartIntervalThink(180.0) -- every 3 mins
	end
end

function modifier_innate_flexible:OnRefresh()
	if not self.ability or self.ability:IsNull() then return end

	if self.ability:HasInnateUpgrade("flexible_extra_book") and not self.__extra_granted then
		self.__extra_granted = true
		if IsServer() then
			self:GrantBooks(2)
		end
	end

	if self.ability:HasInnateUpgrade("flexible_reselect") and not self.__reselect_triggered then
		self.__reselect_triggered = true
		if IsServer() and BlessingsManager then
			local pID = self.parent:GetPlayerOwnerID()
			BlessingsManager:OnPlayerResetBlessingTest({ PlayerID = pID })
		end
	end

	if self.ability:HasInnateUpgrade("flexible_stats_from_books") then
		local m = self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_flexible_book_bonus", {})
		if m and not m:IsNull() then
			m:SetStackCount(16)
		end
	end
end

function modifier_innate_flexible:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	self:GrantBooks(1)

	if self.ability and self.ability:HasInnateUpgrade("flexible_stats_from_books") then
		local m = self.parent:FindModifierByName("modifier_innate_flexible_book_bonus")
		if m and not m:IsNull() then
			m:SetStackCount(m:GetStackCount() + 4)
		end
	end
end

function modifier_innate_flexible:GrantBooks(count)
	for i = 1, (count or 1) do
		local item = self.parent:AddItemByName("item_tome_of_knowledge")
		if not item then
			item = CreateItem("item_tome_of_knowledge", self.parent, self.parent)
			CreateItemOnPositionSync(self.parent:GetAbsOrigin(), item)
		end
	end
end

--------------------------------------------------------------------------------

modifier_innate_flexible_book_bonus = class({})
function modifier_innate_flexible_book_bonus:IsHidden() return false end
function modifier_innate_flexible_book_bonus:IsPurgable() return false end
function modifier_innate_flexible_book_bonus:RemoveOnDeath() return false end
function modifier_innate_flexible_book_bonus:GetTexture() return "innates/innate_flexible" end

function modifier_innate_flexible_book_bonus:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
end

function modifier_innate_flexible_book_bonus:GetModifierBonusStats_Strength() return self:GetStackCount() end
function modifier_innate_flexible_book_bonus:GetModifierBonusStats_Agility() return self:GetStackCount() end
function modifier_innate_flexible_book_bonus:GetModifierBonusStats_Intellect() return self:GetStackCount() end
