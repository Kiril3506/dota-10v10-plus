pcall(require, "heroes/innates/innates_support")
innate_tinkerer = class({})
function innate_tinkerer:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_tinkerer:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_tinkerer:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_tinkerer", "heroes/innates/tinkerer", LUA_MODIFIER_MOTION_NONE)

function innate_tinkerer:GetIntrinsicModifierName()
	return "modifier_innate_tinkerer"
end

local ignored_special_values = {
	-- Tier 1
	item_dagger_of_ristul		= {health_sacrifice = true},
	item_safety_bubble			= {restore_time = true},
	item_duelist_gloves			= {radius = true},
	item_iron_talon				= {alternative_cooldown = true},
	
	-- Tier 2
	item_searing_signet			= {damage_threshold = true, burn_duration = true, burn_tickrate = true},
	item_misericorde 			= {missing_hp = true },
	item_mana_draught			= {water_acceleration = true},
	item_defiant_shell			= {counter_cooldown = true},
	
	-- Tier 3
	item_nemesis_curse			= {debuff_self = true},
	item_unrelenting_eye 		= {hero_reduction = true, hero_check_radius = true},
	item_stormcrafter 			= {interval = true},
	item_ogre_seal_totem		= {leap_distance = true, movement_turn_rate = true},
	item_jidi_pollen_bag		= {damage_interval = true},
	item_spellslinger			= {duration = true, restore_tickrate = true},
	
	-- Tier 4
	item_rattlecage				= {damage_threshold = true},
	item_metamorphic_mandible	= {size_decrease = true, armor_decrease = true},
	item_prophets_pendulum		= {delay_time = true, damage_interval = true},
	item_conjurers_catalyst		= {damage_threshold = true},

	-- Tier 5
	item_force_boots 			= {push_duration = true},
	item_riftshadow_prism		= {health_cost = true},
	item_dezun_bloodrite		= {health_pct = true},
	item_fallen_sky 			= {land_time = true, burn_interval = true, blink_damage_cooldown = true, buff_duration = true, slow_duration = true, meteor_burn_duration = true},

	-- Cycled Out
	item_spark_of_courage		= {health_pct = true},
	item_eye_of_midas 			= {active_cooldown = true},
	item_spell_fractal 			= {bonus_cooldown = true},
	item_teleports_behind_you 	= {meteor_fall_time = true, blink_damage_cooldown = true, buff_duration = true, slow_duration = true, meteor_burn_duration = true},
	item_turbulent_sturmaz		= {interval = true},
	item_doubloon				= {conversion_pct = true},
	item_vampire_fangs			= {creep_lifesteal_reduction_pct = true},
	item_specialists_array		= {secondary_target_range_bonus = true},
	item_philosophers_stone		= {bonus_damage = true},
	item_spell_prism			= {bonus_cooldown = true},
	item_quickening_charm		= {bonus_cooldown = true},
	item_book_of_shadows		= {duration = true},
	item_eye_of_the_vizier		= {mana_reduction_pct = true},
	item_havoc_hammer			= {angle = true},
	item_spy_gadget				= {scan_cooldown_reduction = true},
	item_bullwhip 				= {bullwhip_delay_time = true},
	item_witless_shako 			= {max_mana = true},
	item_mirror_shield 			= {block_cooldown = true},
	item_nether_shawl 			= {bonus_armor = true },
	item_gale_guard				= {barrier_pct = true},
	item_whisper_of_the_dread	= {vision_penalty = true},
	item_ninja_gear 			= {visibility_radius = true},
	item_unstable_wand			= {duration = true},
	item_ceremonial_robe		= {aura_radius = true},
	item_magnifying_monocle		= {damage_threshold = true, damage_disable = true},

	-- Enchantments
	item_enhancement_keen_eyed = {mana_reduction_pct = true},
	item_enhancement_greedy = {bonus_damage = true},
	item_enhancement_nimble = {hp_regen_reduce = true},
	item_enhancement_crude = {intelligence_pct = true},
	item_enhancement_titanic = {attack_speed = true},
	item_enhancement_feverish = {cooldown_reduction = true, cost_increase = true},
	item_enhancement_audacious = {incoming_damage = true},
	item_enhancement_hulking = {attack_speed = true},
}

local ignored_special_values_names = {
	AbilityManaCost = true,
	AbilityCooldown = true,
	AbilityChannelTime = true,
	AbilityChargeRestoreTime = true,
	AbilityChargesCustom = true,
	AbilityCharges = true,
}

modifier_innate_tinkerer = class({})

function modifier_innate_tinkerer:IsHidden() return true end
function modifier_innate_tinkerer:IsDebuff() return false end
function modifier_innate_tinkerer:IsPurgable() return false end
function modifier_innate_tinkerer:RemoveOnDeath() return false end
function modifier_innate_tinkerer:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_tinkerer:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.neutral_list = {}

	local neutral_items_kv = LoadKeyValues("scripts/npc/neutral_items.txt")
	for item_tier, tier_data in pairs(neutral_items_kv.neutral_tiers) do
		if tier_data and type(tier_data) == "table" and tier_data.items then
			for k, v in pairs(tier_data.items or {}) do
				self.neutral_list[k] = tonumber(item_tier)
			end
		end
	end

	self.neutral_item_stats_pct_increase = self.ability:GetLevelSpecialValueFor("neutral_item_stats_pct_increase", 1) * 0.01
	self.bonus_artifact_stats = {}

	if self.ability:HasInnateUpgrade("bonus_artifact_stats") then
		self.bonus_artifact_stats =  {
			[1] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 0) * 0.01,
			[2] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 1) * 0.01,
			[3] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 2) * 0.01,
			[4] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 3) * 0.01,
			[5] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 5) * 0.01,
		}
	end

	if self.ability:HasInnateUpgrade("bonus_neutral_stats") then
		self.neutral_item_stats_pct_increase = self.ability:GetLevelSpecialValueFor("bonus_neutral_stats", 1) * 0.01
	end

	-- print("Tinkerer neutral list built:", self.bonus_artifact_stats)
	-- DeepPrintTable(self.neutral_list)

	self.bonus_cdr_per_tier_upgrade = {
		[1] = self.ability:GetLevelSpecialValueFor("bonus_neutral_cdr", 0),
		[2] = self.ability:GetLevelSpecialValueFor("bonus_neutral_cdr", 1),
		[3] = self.ability:GetLevelSpecialValueFor("bonus_neutral_cdr", 2),
		[4] = self.ability:GetLevelSpecialValueFor("bonus_neutral_cdr", 3),
		[5] = self.ability:GetLevelSpecialValueFor("bonus_neutral_cdr", 5),
	}
	
	RegisterSpecialValuesModifier(self)

	if IsClient() then return end

	self:RefreshNeutralSlot(DOTA_ITEM_NEUTRAL_SLOT)
	self:RefreshNeutralSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)


	EventDriver:Listen("HeroInnates:upgrade_selected", self.OnUpgradeSelected, self)
end


function modifier_innate_tinkerer:OnRefresh()
	if self.ability:HasInnateUpgrade("bonus_artifact_stats") then
		self.bonus_artifact_stats = {
			[1] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 0) * 0.01,
			[2] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 1) * 0.01,
			[3] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 2) * 0.01,
			[4] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 3) * 0.01,
			[5] = self.ability:GetLevelSpecialValueFor("bonus_artifact_stats", 5) * 0.01,
		}
	end

	if self.ability:HasInnateUpgrade("bonus_neutral_stats") then
		self.neutral_item_stats_pct_increase = self.ability:GetLevelSpecialValueFor("bonus_neutral_stats", 1) * 0.01
	end
end


function modifier_innate_tinkerer:RefreshNeutralSlot(slot)
	local item = self.parent:GetItemInSlot(slot)

	if item and item:GetItemState() == 1 then
		item:OnUnequip()
		
		Timers:CreateTimer(0.01, function()
			item:OnEquip()
		end)
	end
end


function modifier_innate_tinkerer:OnUpgradeSelected(event)
	if event.hero ~= self.parent then return end

	self:RefreshNeutralSlot(DOTA_ITEM_NEUTRAL_SLOT)
	self:RefreshNeutralSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)	
end


function modifier_innate_tinkerer:GetNeutralItemsTier(item_name)
	if not self.neutral_list then return 0 end

	return self.neutral_list[item_name] or 0
end


function modifier_innate_tinkerer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
	}
end

function modifier_innate_tinkerer:GetAbilitySpecialValueMultiplier(keys)
	if not self.ability or not keys.ability then return end
	if ignored_special_values_names[keys.ability_special_value] then return 0 end

	local ability_name = keys.ability:GetAbilityName()

	if string.starts(ability_name, "item_enhancement_") and not (ignored_special_values[ability_name] and ignored_special_values[ability_name][keys.ability_special_value]) then
		return self.neutral_item_stats_pct_increase
	end
	
	if self.bonus_artifact_stats[1] and self.neutral_list[ability_name] and not (ignored_special_values[ability_name] and ignored_special_values[ability_name][keys.ability_special_value]) then
		local tier = self:GetNeutralItemsTier(ability_name)
		return self.bonus_artifact_stats[tier] or 0
	end

	return 0
end

function modifier_innate_tinkerer:GetModifierPercentageCooldown(params)
	if not self.ability:HasInnateUpgrade("bonus_neutral_cdr") then return 0 end
	if not IsValidEntity(params.ability) then return end

	local ability_name = params.ability:GetAbilityName()
	local tier = self:GetNeutralItemsTier(ability_name)

	return self.bonus_cdr_per_tier_upgrade[tier] or 0
end


function modifier_innate_tinkerer:GetModifierProcAttack_Feedback(keys)
	-- Death Ward bounced attack
	if keys.damage_type == DAMAGE_TYPE_PURE then return end

	local parent = self:GetParent()
	if not parent:HasModifier("modifier_item_heavy_blade") then return end
	
	local target = keys.target

	if parent:IsRealHero() and parent:GetTeam() ~= target:GetTeam() and target.GetMaxMana and target:GetMaxMana() and target:GetMaxMana() > 1 then
		-- take 4% of max mana and multiply by 0.85
		-- the vanila witchbane damage is already applied
		local damage = target:GetMaxMana() * 0.04 * self.neutral_item_stats_pct_increase
		ApplyDamage({
			victim = target, 
			attacker = parent, 
			damage = damage, 
			damage_type = DAMAGE_TYPE_MAGICAL, 
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
		})
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, target, damage, nil)
	end
end
