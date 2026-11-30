pcall(require, "heroes/innates/innates_support")

innate_capitalist = class({})
function innate_capitalist:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_capitalist:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_capitalist:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_capitalist", "heroes/innates/capitalist", LUA_MODIFIER_MOTION_NONE)

function innate_capitalist:GetIntrinsicModifierName()
	return "modifier_innate_capitalist"
end

modifier_innate_capitalist = class({})

function modifier_innate_capitalist:IsHidden() return true end
function modifier_innate_capitalist:IsDebuff() return false end
function modifier_innate_capitalist:IsPurgable() return false end
function modifier_innate_capitalist:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_capitalist:OnCreated(keys)
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self:OnRefresh(keys)

	if IsServer() then
		self:StartIntervalThink(5.0)

		-- Listen for Cashback (capitalist_investment)
		if not self.item_purchase_listener then
			self.item_purchase_listener = ListenToGameEvent("dota_item_purchased", function(event)
				if not IsValidAlive(self.parent) then return end
				if self.ability and self.ability:HasInnateUpgrade("capitalist_investment") then
					local pid = self.parent:GetPlayerOwnerID()
					if pid and event.PlayerID == pid and event.itemcost and event.itemcost > 0 then
						local cashback = math.floor(event.itemcost * 0.15)
						if cashback > 0 then
							self.parent:ModifyGold(cashback, true, DOTA_ModifyGold_Unspecified)
							SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self.parent, cashback, nil)
							self.parent:EmitSound("General.Coins")
						end
					end
				end
			end, nil)
		end
	end
end

function modifier_innate_capitalist:OnDestroy()
	if self.item_purchase_listener then
		StopListeningToGameEvent(self.item_purchase_listener)
		self.item_purchase_listener = nil
	end
end

function modifier_innate_capitalist:OnRefresh(keys)
	local ability = self:GetAbility()
	if not ability or ability:IsNull() then return end

	self.bonus_gold_pct = ability:GetSpecialValueFor("bonus_gold") or 35
	self.interest_percent = (ability:GetSpecialValueFor("interest_percent") or 5) * 0.01
	self.interest_cap = ability:GetSpecialValueFor("interest_cap") or 5000

	-- Улучшение 1: Большие проценты (capitalist_interest / cap_increased_effect)
	if ability:HasInnateUpgrade("capitalist_interest") or ability:HasInnateUpgrade("cap_increased_effect") then
		self.interest_percent = 0.10
		self.interest_cap = 10000
	end

	-- Улучшение 2: Охотник за головами (capitalist_gold_on_kill / cap_creep_bounty)
	if ability:HasInnateUpgrade("capitalist_gold_on_kill") or ability:HasInnateUpgrade("cap_creep_bounty") then
		self.bonus_gold_pct = 70
		self.bonus_hero_kill_gold = 400
	end
end

function modifier_innate_capitalist:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	local player_id = self.parent:GetPlayerOwnerID()
	if not player_id or player_id < 0 then return end

	local hero_gold = self.parent:GetGold()
	local interest_gold = math.floor(math.min(hero_gold, self.interest_cap or 5000) * (self.interest_percent or 0.05) / 12)
	local passive_gold = 15
	local total = math.max(1, interest_gold + passive_gold)

	self.parent:ModifyGold(total, true, DOTA_ModifyGold_Unspecified)
end

function modifier_innate_capitalist:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
	}
end

function modifier_innate_capitalist:OnDeath(event)
	if not IsServer() then return end
	if not event.unit or not event.attacker then return end

	if event.attacker == self.parent and event.unit:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		if event.unit:IsRealHero() and self.bonus_hero_kill_gold then
			self.parent:ModifyGold(self.bonus_hero_kill_gold, true, DOTA_ModifyGold_HeroKill)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self.parent, self.bonus_hero_kill_gold, nil)
		else
			-- Creep bounty bonus without recursion
			local bounty = 50
			if event.unit.GetGoldBountyMax then
				bounty = event.unit:GetGoldBountyMax()
			elseif event.unit.GetMaximumGoldBounty then
				bounty = event.unit:GetMaximumGoldBounty()
			end
			local bonus = math.floor((bounty or 50) * ((self.bonus_gold_pct or 35) * 0.01))
			if bonus > 0 then
				self.parent:ModifyGold(bonus, true, DOTA_ModifyGold_CreepKill)
			end
		end
	end
end
