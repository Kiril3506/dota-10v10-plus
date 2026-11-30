LinkLuaModifier("modifier_oracle_wheel_of_fortune", "heroes/hero_oracle/wheel_of_fortune", LUA_MODIFIER_MOTION_NONE)

oracle_wheel_of_fortune = class({})

-- Талант на уменьшение КД при убийстве
function oracle_wheel_of_fortune:GetCooldownReductionOnKill()
    local cd_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_5")
    return cd_talent and cd_talent:GetLevel() > 0 and 15 or 0
end

-- Автоматическая прокачка Ethereal Distributor
function oracle_wheel_of_fortune:OnUpgrade()
	if not IsServer() then return end
	
	local caster = self:GetCaster()
	local ethereal_distributor = caster:FindAbilityByName("oracle_ethereal_distributor")
	
	if ethereal_distributor then
		ethereal_distributor:SetLevel(self:GetLevel())
	end
end

function oracle_wheel_of_fortune:Spawn()
	if IsServer() then
		ListenToGameEvent('player_chat', Dynamic_Wrap(oracle_wheel_of_fortune, 'OnPlayerRollInChat'), self)
		CustomGameEventManager:RegisterListener('use_oracle_wheel_of_fortune', function(_, keys) self:RollByButton(keys) end)
		
		-- Регистрируем обработчик убийств для таланта
		ListenToGameEvent('entity_killed', Dynamic_Wrap(oracle_wheel_of_fortune, 'OnEntityKilled'), self)
	end
end

-- Обработчик убийств для таланта
function oracle_wheel_of_fortune:OnEntityKilled(event)
	if not IsServer() then return end
	
	local killed_unit = EntIndexToHScript(event.entindex_killed)
	local attacker = EntIndexToHScript(event.entindex_attacker)
	
	if attacker == self:GetCaster() and killed_unit:IsRealHero() then
		local cd_reduction = self:GetCooldownReductionOnKill()
		if cd_reduction > 0 then
			local current_cooldown = self:GetCooldownTimeRemaining()
			local new_cooldown = math.max(0, current_cooldown - cd_reduction)
			self:StartCooldown(new_cooldown)
			
			-- Визуальный эффект
			local particle = ParticleManager:CreateParticle("particles/items_fx/octarine_core_lifesteal.vpcf", PATTACH_OVERHEAD_FOLLOW, attacker)
			ParticleManager:ReleaseParticleIndex(particle)
		end
	end
end

function oracle_wheel_of_fortune:CastFilterResult()
	if not IsServer() then return UF_SUCCESS end
	local caster = self:GetCaster()
	if not caster:HasModifier("modifier_oracle_wheel_of_fortune") then
		return UF_SUCCESS
	end
	return UF_FAIL_CUSTOM
end

function oracle_wheel_of_fortune:GetCustomCastError()
	if not IsServer() then return "" end
	local caster = self:GetCaster()
	if caster:HasModifier("modifier_oracle_wheel_of_fortune") then
		return "#dota_hud_error_cant_while_another_game"
	end
	return ""
end

function oracle_wheel_of_fortune:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_oracle_wheel_of_fortune", {duration = self:GetSpecialValueFor("delay")})
	
	GameRules:SendCustomMessage("#oracle_wheel_of_fortune_notification", 0, 0)
	CustomGameEventManager:Send_ServerToAllClients("hotline_oracle_wheel_of_fortune_used", {})
end

modifier_oracle_wheel_of_fortune = class({
	IsHidden = function() return false end,
	IsPurgable = function() return false end,
	RemoveOnDeath = function() return false end
})

function modifier_oracle_wheel_of_fortune:OnCreated()
	self.ability = self:GetAbility()
	self.players = {}

	self:OnRefresh()
end

function modifier_oracle_wheel_of_fortune:OnRefresh()
	self.delay = self.ability:GetSpecialValueFor("delay")
	self.min_exp = self:GetAbility():GetLevelSpecialValueFor("min_exp", self.ability:GetLevel()-1)
	self.max_exp = self:GetAbility():GetLevelSpecialValueFor("max_exp", self.ability:GetLevel()-1)
	self.min_gold = self:GetAbility():GetLevelSpecialValueFor("min_gold", self.ability:GetLevel()-1)
	self.max_gold = self:GetAbility():GetLevelSpecialValueFor("max_gold", self.ability:GetLevel()-1)
end

function modifier_oracle_wheel_of_fortune:OnRemoved()
	if not IsServer() then return end
	if self.players and next(self.players) then
		local winner_player_id = self:FindMaxNumberPlayerId(self.players)
		local winner = PlayerResource:GetSelectedHeroEntity(winner_player_id)
		local gold, exp = math.random(self.min_gold, self.max_gold), math.random(self.min_exp, self.max_exp)
		winner:ModifyGold(gold, true, 0)
		winner:AddExperience(exp, 0, true, true)

		local heroName = PlayerResource:GetSelectedHeroName(winner_player_id)
		GameRules:SendCustomMessage(heroName.." #oracle_wheel_of_fortune_winner", 0, 0)
	end
	CustomGameEventManager:Send_ServerToAllClients("hotline_oracle_wheel_of_fortune_hide_button", {})
end

function modifier_oracle_wheel_of_fortune:FindMaxNumberPlayerId(inputTable)
	if not IsServer() then return end
	local maxPlayerId, maxNumber = nil, nil

	for player_id, number in pairs(inputTable) do
		if maxNumber == nil or number > maxNumber then
			maxPlayerId, maxNumber = player_id, number
		end
	end

	return maxPlayerId
end

function oracle_wheel_of_fortune:OnPlayerRollInChat(keys)
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster:HasModifier("modifier_oracle_wheel_of_fortune") then return end
	if string.lower(keys.text) == "-roll" then
		local modifier = caster:FindModifierByName("modifier_oracle_wheel_of_fortune")
		if not modifier.players[keys.playerid] then
			local random_number = RandomInt(1, 100)
			modifier.players[keys.playerid] = random_number
			local heroName = PlayerResource:GetSelectedHeroName(keys.playerid)

			Timers:CreateTimer(FrameTime(), function()
				GameRules:SendCustomMessage(heroName.." #oracle_wheel_of_fortune_roll "..tostring(random_number), 0, 0)
			end)
		end
	end
end

function oracle_wheel_of_fortune:RollByButton(keys)
	if not IsServer() then return end
	local caster = self:GetCaster()
	if not caster then return end
	if not caster:HasModifier("modifier_oracle_wheel_of_fortune") then return end
	local modifier = caster:FindModifierByName("modifier_oracle_wheel_of_fortune")
	if not modifier.players[keys.playerid] then
		local random_number = RandomInt(1, 100)
		modifier.players[keys.playerid] = random_number
		local heroName = PlayerResource:GetSelectedHeroName(keys.playerid)

		Timers:CreateTimer(FrameTime(), function()
			GameRules:SendCustomMessage(heroName.." #oracle_wheel_of_fortune_roll "..tostring(random_number), 0, 0)
		end)
	end
end