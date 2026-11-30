LinkLuaModifier("modifier_oracle_bestow_hope", "heroes/hero_oracle/bestow_hope", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_bestow_hope_target", "heroes/hero_oracle/bestow_hope", LUA_MODIFIER_MOTION_NONE)

oracle_bestow_hope = class({
	GetIntrinsicModifierName = function() return "modifier_oracle_bestow_hope" end
})

-- Талант на бонус к золоту
function oracle_bestow_hope:GetBonusGoldPercent()
    local gold_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_4")
    return gold_talent and gold_talent:GetLevel() > 0 and 40 or 0
end

-- Автоматическое изучение способности при создании героя
if IsServer() then
    function oracle_bestow_hope:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function oracle_bestow_hope:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function oracle_bestow_hope:CastFilterResultTarget(hTarget)
    if not hTarget then
        return UF_FAIL_CUSTOM
    end

	if (self:GetSpecialValueFor("can_buff_self") == 0) then
		if (hTarget == self:GetCaster()) then
			return UF_FAIL_DISABLE_HELP
		end
	end
	if (hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber()) then
		return UF_FAIL_ENEMY
	end
	return UF_SUCCESS
end

function oracle_bestow_hope:GetCustomCastErrorTarget(hTarget)
    if not hTarget then
        return "#dota_hud_error_must_have_target"
    end
    if hTarget:GetTeamNumber() ~= self:GetCaster():GetTeamNumber() then
        return "#dota_hud_error_cant_cast_on_enemy"
    end
    return ""
end

function oracle_bestow_hope:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

    -- Добавляем проверку на существование цели
    if not target or target:IsNull() then
        return
    end

    -- Проверяем что цель союзник
    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
        return
    end

	if (self:GetAutoCastState() == true) then
		GameRules:SendCustomMessage("#Game_notification_oracle_bestow_hope", caster:GetPlayerID(), caster:GetPlayerID())
		if (not self.bestow_hope_target) then
			self.bestow_hope_target = target
			target:AddNewModifier(caster, self, "modifier_oracle_bestow_hope_target", nil)
		else
			if (self.bestow_hope_target) then
				self.bestow_hope_target:RemoveModifierByName("modifier_oracle_bestow_hope_target")
			end
			self.bestow_hope_target = target
			target:AddNewModifier(caster, self, "modifier_oracle_bestow_hope_target", nil)
		end
	else
		GameRules:SendCustomMessage("#Game_notification_oracle_bestow_hope_2", caster:GetPlayerID(), caster:GetPlayerID())
		if (caster:HasModifier("modifier_oracle_bestow_hope")) then
			local modifier = caster:FindModifierByName("modifier_oracle_bestow_hope")
			local gold = modifier:GetStackCount()
			
			-- Применяем бонус от таланта
			local bonus_gold = 0
			local bonus_gold_percent = self:GetBonusGoldPercent()
			if bonus_gold_percent > 0 then
				bonus_gold = math.floor(gold * bonus_gold_percent / 100)
			end
			
			local total_gold = gold + bonus_gold
			
			target:ModifyGold(total_gold, false, 0)
			if (target ~= caster) then
				caster:ModifyGold(gold, false, 0) -- Кастер получает только базовое золото
			end
			
			-- Визуальный эффект для бонусного золота
			if bonus_gold > 0 then
				local particle = ParticleManager:CreateParticle("particles/msg_fx/msg_gold.vpcf", PATTACH_OVERHEAD_FOLLOW, target)
				ParticleManager:SetParticleControl(particle, 1, Vector(0, bonus_gold, 0))
				ParticleManager:SetParticleControl(particle, 2, Vector(2, math.floor(bonus_gold)+1, 0))
				ParticleManager:SetParticleControl(particle, 3, Vector(100, 0, 0))
				ParticleManager:ReleaseParticleIndex(particle)
				
				-- Сообщение о бонусе
				SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, target, bonus_gold, nil)
			end
			
			modifier:SetStackCount(0)
			CustomGameEventManager:Send_ServerToAllClients("dota_oracle_bestow_hope_update", {})
		end
	end
end

modifier_oracle_bestow_hope = class({
	IsHidden = function() return false end,
	IsPurgable = function() return false end,
	RemoveOnDeath = function() return false end,
	DeclareFunctions = function() return {
		MODIFIER_PROPERTY_TOOLTIP
	} end
})

function modifier_oracle_bestow_hope:OnCreated()
	self.ability = self:GetAbility()

	self:OnRefresh()

	if not IsServer() then return end
	self:SetStackCount(0)
end

function modifier_oracle_bestow_hope:OnRefresh()
	self.gold_per_level = self.ability:GetSpecialValueFor("gold_per_level")
	self.bonus_gold_percent = self.ability:GetBonusGoldPercent()
end

function modifier_oracle_bestow_hope:OnTooltip()
	return self:GetStackCount()
end

modifier_oracle_bestow_hope_target = class({
	IsHidden = function() return false end,
	IsPurgable = function() return false end,
	RemoveOnDeath = function() return false end,
	DeclareFunctions = function() return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_GOLD_RATE_BOOST
	} end
})

function modifier_oracle_bestow_hope_target:OnCreated()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.caster = self:GetCaster()

	self:OnRefresh()
	if not IsServer() then return end
	self.oracle_wallet = self.caster:FindModifierByName("modifier_oracle_bestow_hope")

	self.pfx = ParticleManager:CreateParticle("particles/custom/units/heroes/oracle/oracle_bestow_hope.vpcf", PATTACH_OVERHEAD_FOLLOW, self.parent)
	self:AddParticle(self.pfx, false, false, -1, true, true)
end

function modifier_oracle_bestow_hope_target:OnRefresh()
	self.gold_pct_to_wallet = self.ability:GetSpecialValueFor("gold_pct_to_wallet")
	self.bonus_gold_percent = self.ability:GetBonusGoldPercent()
end

function modifier_oracle_bestow_hope_target:OnDeath(keys)
	if not IsServer() then return end
	local attacker = keys.attacker
	local unit = keys.unit
	
    -- Добавляем проверки на существование объектов
    if not attacker or attacker:IsNull() or not unit or unit:IsNull() then
        return
    end

    if not self.oracle_wallet or self.oracle_wallet:IsNull() then
        return
    end

	if attacker == self.parent then
		local unit_gold_bounty = unit:GetGoldBounty()
		local gold_into_wallet = math.floor(unit_gold_bounty / 100 * self.gold_pct_to_wallet)
		local gold_in_wallet = self.oracle_wallet:GetStackCount()
		local max_gold_in_wallet = self.oracle_wallet.gold_per_level * self.caster:GetLevel()

		if (gold_in_wallet + gold_into_wallet) > max_gold_in_wallet then
			gold_into_wallet = max_gold_in_wallet - gold_in_wallet
		end

		self.oracle_wallet:SetStackCount(gold_in_wallet + gold_into_wallet)
		CustomGameEventManager:Send_ServerToAllClients("dota_oracle_bestow_hope_update", {})
	end
end

-- Функция для бонуса к получаемому золоту от таланта
function modifier_oracle_bestow_hope_target:GetModifierPercentageGoldRateBoost()
	return self.bonus_gold_percent
end