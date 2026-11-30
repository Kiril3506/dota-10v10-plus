if table and not table.filter_array then
    table.filter_array = function(t, fn)
        if not t then return {} end
        local res = {}
        for _, v in ipairs(t) do
            if fn(v) then table.insert(res, v) end
        end
        return res
    end
end
function IsValidAlive(unit)
    return unit ~= nil and not unit:IsNull() and type(unit.IsAlive) == "function" and unit:IsAlive()
end
_G.IsValidAlive = IsValidAlive
-- innates_support.lua
-- Support library & environment stubs for Custom Hero Clash Innates in Regular Dota 2

-- Immediately mark as loaded in package.loaded to prevent any circular or re-entrancy issues
package.loaded["heroes/innates/innates_support"] = true

if _G.INNATES_SUPPORT_INITIALIZED then
    return true
end
_G.INNATES_SUPPORT_INITIALIZED = true

local status, err = pcall(function()
    print("[InnatesSupport] Initializing Regular Dota 2 Support Layer for Innates...")

    -- 1. Custom CHC Modifier Property Constants Fallbacks
    if _G.MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE_MASTERY == nil then
        _G.MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE_MASTERY = _G.MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE or 0
    end
    if _G.MODIFIER_PROPERTY_HEALTH_PERCENTAGE_CUSTOM == nil then
        _G.MODIFIER_PROPERTY_HEALTH_PERCENTAGE_CUSTOM = _G.MODIFIER_PROPERTY_EXTRA_HEALTH_PERCENTAGE or 0
    end
    if _G.MODIFIER_EVENT_ON_TAKEDAMAGE_CUSTOM == nil then
        _G.MODIFIER_EVENT_ON_TAKEDAMAGE_CUSTOM = _G.MODIFIER_EVENT_ON_TAKEDAMAGE or 0
    end
    if _G.MODIFIER_PROPERTY_ON_DEATH_CUSTOM == nil then
        _G.MODIFIER_PROPERTY_ON_DEATH_CUSTOM = _G.MODIFIER_EVENT_ON_DEATH or 0
    end
    if _G.MODIFIER_PROPERTY_ON_DEALDAMAGE_CUSTOM == nil then
        _G.MODIFIER_PROPERTY_ON_DEALDAMAGE_CUSTOM = _G.MODIFIER_EVENT_ON_TAKEDAMAGE or 0
    end
    if _G.MODIFIER_PROPERTY_ON_ATTACK_RECORD_CUSTOM == nil then
        _G.MODIFIER_PROPERTY_ON_ATTACK_RECORD_CUSTOM = _G.MODIFIER_EVENT_ON_ATTACK_RECORD or 0
    end
    if _G.MODIFIER_PROPERTY_ON_ATTACK_RECORD_DESTROY_CUSTOM == nil then
        _G.MODIFIER_PROPERTY_ON_ATTACK_RECORD_DESTROY_CUSTOM = _G.MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY or 0
    end

    -- 2. Innate Upgrades & Cross-Alias Resolution
    _G.INNATE_UPGRADE_ALIASES = {
        -- Blank Soul
        ["bs_increased_effect"] = "bs_increased_effect",
        ["bs_spell_damage"] = "bs_spell_damage",
        ["bs_buff_ally"] = "bs_buff_ally",
        ["blank_soul_amplification"] = "bs_increased_effect",
        ["blank_soul_pure_mind"] = "bs_spell_damage",
        ["blank_soul_stat_steal"] = "bs_buff_ally",

        -- Healer
        ["healer_increased_effect"] = "healer_increased_effect",
        ["healer_spell_amp"] = "healer_spell_amp",
        ["healer_aoe_damage"] = "healer_aoe_damage",
        ["healer_survivability"] = "healer_spell_amp",
        ["healer_healing_aura"] = "healer_aoe_damage",

        -- Rend
        ["rend_increased_effect"] = "rend_increased_effect",
        ["rend_steals_armor"] = "rend_steals_armor",
        ["rend_bleed"] = "rend_bleed",
        ["rend_armor_shred"] = "rend_steals_armor",
        ["rend_bleed_burst"] = "rend_bleed",

        -- Berserker
        ["berserker_bat_reduction"] = "berserker_bat_reduction",
        ["berserker_damage_reduction"] = "berserker_damage_reduction",
        ["berserker_second_proc"] = "berserker_second_proc",
        ["berserker_increased_effect"] = "berserker_bat_reduction",
        ["berserker_blood_frenzy"] = "berserker_damage_reduction",
        ["berserker_undying"] = "berserker_second_proc",

        -- Nimble
        ["nimble_agi_bonus"] = "nimble_agi_bonus",
        ["nimble_evasion"] = "nimble_evasion",
        ["nimble_multi_slash"] = "nimble_multi_slash",
        ["nimble_increased_effect"] = "nimble_agi_bonus",
        ["nimble_wind_burst"] = "nimble_evasion",
        ["nimble_speed_steal"] = "nimble_multi_slash",

        -- Bulky Band
        ["bulky_band_tankiness"] = "bb_increased_effect",
        ["bulky_band_shared_armor"] = "bb_alive_bonus",
        ["bulky_band_unyielding"] = "bb_health_into_damage",

        -- Dexterous Team
        ["dexterous_team_speed"] = "dex_vengeance",
        ["dexterous_team_crit"] = "dex_backstab",
        ["dexterous_team_blade_flurry"] = "dex_ethereal_touch",

        -- One Summon Army
        ["osa_power_up"] = "osa_power_up",
        ["osa_life_in_death"] = "osa_life_in_death",
        ["osa_massacre"] = "osa_massacre",
        ["one_summon_stats"] = "osa_power_up",
        ["one_summon_resists"] = "osa_life_in_death",
        ["one_summon_cleave"] = "osa_massacre",

        ["gs_increased_damage"] = "gs_increased_damage",
        ["gs_bonus_attack_speed"] = "gs_bonus_attack_speed",
        ["gs_titan_mode"] = "gs_titan_mode",

        ["et_elemental_unity"] = "et_elemental_unity",
        ["et_nature_power"] = "et_nature_power",
        ["et_elemental_power"] = "et_elemental_power",
        ["elemental_unity"] = "et_elemental_unity",
        ["nature_power"] = "et_nature_power",
        ["elemental_power"] = "et_elemental_power",

        ["aghanim_cooldown"] = "refresh",
        ["aghanim_spell_amp"] = "spell_amp",
        ["aghanim_stats"] = "bonus_stats",
        ["bb_alive_bonus"] = "bb_alive_bonus",
        ["bb_increased_effect"] = "bb_increased_effect",
        ["bb_health_into_damage"] = "bb_health_into_damage",
        ["blitz_speed"] = "blitz_stun",
        ["blitz_threshold"] = "blitz_crit_damage",
        ["brawler_max_stacks"] = "brawler_increased_effect",
        ["brawler_status_resist"] = "brawler_attack_stacks",
        ["brawler_unstoppable"] = "brawler_taunt",
        ["brute_hp_regen"] = "brute_hp_regen",
        ["brute_smash"] = "brute_smash",
        ["brute_str_bonus"] = "brute_str_bonus",
        ["ca_chain_reaction"] = "ca_reduces_armor",
        ["ca_mana_restore"] = "ca_increased_effect",
        ["ca_max_stacks"] = "ca_shared_stacks",
        ["capitalist_gold_on_kill"] = "capitalist_gold_on_kill",
        ["capitalist_interest"] = "capitalist_interest",
        ["capitalist_investment"] = "capitalist_investment",
        ["duelist_curse_removal"] = "duelist_curse_removal",
        ["duelist_gold"] = "duelist_gold",
        ["duelist_increased_effect"] = "duelist_increased_effect",
        ["dex_vengeance"] = "dex_vengeance",
        ["dex_backstab"] = "dex_backstab",
        ["dex_ethereal_touch"] = "dex_ethereal_touch",
        ["sov_increased_radius"] = "sov_increased_radius",
        ["sov_only_inside"] = "sov_only_inside",
        ["sovereign_power_shift"] = "sovereign_power_shift",
        ["flexible_double_tome"] = "flexible_reselect",
        ["flexible_stat_mastery"] = "flexible_stats_from_books",
        ["flexible_tome_interval"] = "flexible_extra_book",
        ["immunity_buff_on_break"] = "immunity_buff_on_break",
        ["immunity_second_chance"] = "immunity_second_chance",
        ["immunity_shield_size"] = "immunity_shield_size",
        ["immunity_debuff_immunity"] = "immunity_buff_on_break",
        ["immunity_bonus_multiplier"] = "immunity_shield_size",
        ["lb_apex"] = "lb_duel",
        ["lb_rapid_growth"] = "lb_overtime",
        ["lb_stat_growth"] = "lb_increased_effect",
        ["magician_increased_int"] = "magician_increased_int",
        ["magician_increased_aoe"] = "magician_increased_aoe",
        ["magician_damage_bonus"] = "magician_damage_bonus",
        ["magus_proc_chance"] = "magus_proc_chance",
        ["magus_silence"] = "magus_silence",
        ["magus_triple_cast"] = "magus_individual",
        ["mana_break_burn"] = "manabreak_increased_effect",
        ["mana_break_spell_damage"] = "manabreak_restoration",
        ["mana_break_void_strike"] = "manabreak_uses_health",
        ["mc_mana_burn_immunity"] = "mc_health_regen",
        ["mc_mana_to_hp"] = "mc_increased_effect",
        ["mc_spell_shield"] = "mc_hp_from_spent_mana",
        ["momentum_bonus_stats"] = "momentum_increased_effect",
        ["momentum_loss_immunity"] = "momentum_loss_immunity",
        ["momentum_speed_burst"] = "momentum_all_or_nothing",
        ["mow_armor_per_gold"] = "mow_affects_neutrals",
        ["mow_efficiency"] = "mow_increased_effect",
        ["mow_golden_strike"] = "mow_silence",
        ["overdrive_increased_effect"] = "overdrive_increased_effect",
        ["overdrive_min_damage"] = "overdrive_min_damage",
        ["overdrive_overtime"] = "overdrive_overtime",
        ["spf_victorious"] = "spf_victorious",
        ["spf_protective"] = "spf_protective",
        ["spf_temporal"] = "spf_temporal",
        ["parry_chance"] = "parry_spells",
        ["parry_counter_attack"] = "parry_blocks_damage",
        ["parry_damage_reflect"] = "parry_disarms",
        ["sa_cdr"] = "sa_first_cast_is_free",
        ["sa_damage_burst"] = "sa_bonus_stats_on_cast",
        ["sa_free_cast"] = "sa_overtime_proc",
        ["sd_infernal_haste"] = "sd_demonic_summoning",
        ["sd_ms_to_damage"] = "sd_increased_effect",
        ["sd_sonic_boom"] = "sd_sonic_boom",
        ["slow_burn_immolation"] = "sb_aoe_gain",
        ["slow_burn_max"] = "sb_debuff",
        ["slow_burn_rate"] = "sb_increased_effect",
        ["soul_link_damage_reduction"] = "soul_link_redirect_spells",
        ["soul_link_heal_link"] = "soul_link_shared_regen",
        ["soul_link_shared_stats"] = "soul_link_redirect_damage",
        ["sub_zero_blizzard"] = "sz_deals_damage",
        ["sub_zero_freeze_duration"] = "sz_silences",
        ["sub_zero_frostbite"] = "sz_undispellable",
        ["sunk_cost_damage_reduction"] = "sc_high_bet",
        ["sunk_cost_max_stacks"] = "sc_increased_effect",
        ["sunk_cost_retaliation"] = "sc_all_in",
        ["switcheroo_adaptive"] = "switcheroo_increased_effect_3",
        ["switcheroo_all_stats"] = "switcheroo_increased_effect_2",
        ["switcheroo_multiplier"] = "switcheroo_increased_effect",
        ["tinkerer_cdr"] = "bonus_neutral_cdr",
        ["tinkerer_free_charges"] = "bonus_neutral_stats",
        ["tinkerer_reset"] = "bonus_artifact_stats",
        ["toppler_armor_ignore"] = "tom_target_all",
        ["toppler_execution"] = "tom_true_sight",
        ["toppler_increased_damage"] = "tom_increased_effect",
        ["trickster_evasion"] = "trickster_evasion",
        ["trickster_max_stacks"] = "trickster_max_stacks",
        ["trickster_swaps"] = "trickster_swaps",
        ["twinstrike_aoe"] = "tw_additional_targets",
        ["twinstrike_count"] = "tw_increased_chance",
        ["twinstrike_crit"] = "tw_extra_attacks",
        ["universal_balance"] = "un_iron_branches_bonus",
        ["universal_damage_ratio"] = "un_increased_damage",
        ["universal_stat_bonus"] = "un_increased_stats",
        ["winner_creep_bonus"] = "winner_creep_bonus",
        ["winner_increased_bonus"] = "winner_effect",
        ["winner_risky_play"] = "winner_loses_stacks",
    }
    _G.REVERSE_INNATE_UPGRADE_ALIASES = {}
    for k, v in pairs(_G.INNATE_UPGRADE_ALIASES) do
        _G.REVERSE_INNATE_UPGRADE_ALIASES[v] = k
    end

    local function _HasInnateUpgrade(self, upgrade_name)
        if not self or not self._innate_upgrades then return false end
        if self._innate_upgrades[upgrade_name] == true then return true end
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if alias and self._innate_upgrades[alias] == true then return true end
        local r_alias = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r_alias and self._innate_upgrades[r_alias] == true then return true end
        return false
    end

    local function _AddInnateUpgrade(self, upgrade_name)
        if not self then return end
        self._innate_upgrades = self._innate_upgrades or {}
        self._innate_upgrades[upgrade_name] = true
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if alias then self._innate_upgrades[alias] = true end
        local r_alias = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r_alias then self._innate_upgrades[r_alias] = true end
    end

    _G._HasInnateUpgrade = _HasInnateUpgrade
    _G._AddInnateUpgrade = _AddInnateUpgrade

    -- Hook class({}) so every newly declared ability or modifier class gets innate upgrade methods
    local old_class = _G.class
    if old_class and not _G._INNATES_CLASS_HOOKED then
        _G._INNATES_CLASS_HOOKED = true
        _G.class = function(...)
            local c = old_class(...)
            if c and type(c) == "table" then
                c.HasInnateUpgrade = _HasInnateUpgrade
                c.AddInnateUpgrade = _AddInnateUpgrade
                c.HasUpgrade = _HasInnateUpgrade
            end
            return c
        end
    end

    -- Hook every possible base ability table
    local ability_tables = { CDOTABaseAbility, CDOTA_Ability_Lua, C_DOTABaseAbility, C_DOTA_Ability_Lua }
    for _, tbl in ipairs(ability_tables) do
        if tbl and type(tbl) == "table" then
            tbl.HasInnateUpgrade = _HasInnateUpgrade
            tbl.AddInnateUpgrade = _AddInnateUpgrade
            tbl.HasUpgrade = _HasInnateUpgrade
            if not tbl.GetLevelSpecialValueNoOverride then
                tbl.GetLevelSpecialValueNoOverride = function(self, special_name, level)
                    return (self.GetLevelSpecialValueFor and self:GetLevelSpecialValueFor(special_name, level)) or 0
                end
            end
        end
    end

    if CDOTA_Modifier_Lua and type(CDOTA_Modifier_Lua) == "table" then
        function CDOTA_Modifier_Lua:HasInnateUpgrade(upgrade_name)
            local ability = self:GetAbility()
            if ability and ability.HasInnateUpgrade then
                return ability:HasInnateUpgrade(upgrade_name)
            end
            if ability and ability._innate_upgrades then
                return _HasInnateUpgrade(ability, upgrade_name)
            end
            return false
        end
        CDOTA_Modifier_Lua.HasUpgrade = CDOTA_Modifier_Lua.HasInnateUpgrade

        function CDOTA_Modifier_Lua:AddIndependentStack(duration, max_stacks, refresh, data)
            if not IsServer() then return end
            duration = duration or 10
            max_stacks = max_stacks or 999999
            local count = (data and data.stacks) or 1

            local current = self:GetStackCount()
            local new_count = math.min(current + count, max_stacks)
            self:SetStackCount(new_count)
            if self.OnStackCountChanged then
                pcall(function() self:OnStackCountChanged(new_count) end)
            end

            if Timers and Timers.CreateTimer then
                Timers:CreateTimer(duration, function()
                    if not self or self:IsNull() then return end
                    local cur = self:GetStackCount()
                    if cur > 0 then
                        local min_s = self.permanent_stacks or 0
                        if cur > min_s then
                            local dec = math.max(min_s, cur - count)
                            self:SetStackCount(dec)
                            if self.OnStackCountChanged then
                                pcall(function() self:OnStackCountChanged(dec) end)
                            end
                        end
                    end
                end)
            end
        end
    end

    if _G.Lifesteal == nil then
        _G.Lifesteal = {
            RegisterModifier = function(self, unit, serial, flags, lifesteal_pct) end
        }
    end

    -- Patch existing innate classes already registered in _G
    for k, v in pairs(_G) do
        if (k:find("^innate_") or k:find("^modifier_innate_") or k:find("^modifier_")) and type(v) == "table" then
            v.HasInnateUpgrade = v.HasInnateUpgrade or _HasInnateUpgrade
            v.AddInnateUpgrade = v.AddInnateUpgrade or _AddInnateUpgrade
            v.HasUpgrade = v.HasUpgrade or _HasInnateUpgrade
        end
    end

    -- 3. CDOTA_BaseNPC methods (preventing any nil calls)
    local function SetupBaseNPCMethods(npc_tbl)
        if not npc_tbl or type(npc_tbl) ~= "table" then return end

        npc_tbl.GetInflictorAdjustedMagicResistRatio = function(self, ability)
            local armor = (self.GetMagicalArmorValue and self:GetMagicalArmorValue()) or 0.25
            return math.max(0.0, 1.0 - armor)
        end

        npc_tbl.IsDueling = function(self)
            if not self or self:IsNull() or not self.IsAlive or not self:IsAlive() then return false end
            if FindUnitsInRadius and self.GetTeamNumber and self.GetAbsOrigin then
                local enemies = FindUnitsInRadius(
                    self:GetTeamNumber(),
                    self:GetAbsOrigin(),
                    nil,
                    1200,
                    DOTA_UNIT_TARGET_TEAM_ENEMY,
                    DOTA_UNIT_TARGET_HERO,
                    DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
                    FIND_ANY_ORDER,
                    false
                )
                return enemies and #enemies > 0 or false
            end
            return true
        end

        npc_tbl.IsPlayerDueling = function(self, player_id) return true end
        npc_tbl.IsRoundStarted = function(self) return true end
        npc_tbl.IsPlayerInFountain = function(self)
            if not self or self:IsNull() or not self.HasModifier then return false end
            return self:HasModifier("modifier_fountain_aura_buff")
        end
        npc_tbl.IsTeamFightingCreeps = function(self) return true end
        npc_tbl.IsTeamInFountain = function(self) return self:IsPlayerInFountain() end
        npc_tbl.IsTeamAlive = function(self) return true end
        npc_tbl.GetModifierDuelGoldAmplification = function(self) return 0 end
        npc_tbl.GetModifierRoundPrizeGoldAmplification = function(self) return 0 end
        npc_tbl.IsOther = function(self) return false end
        npc_tbl.SendBuffRefreshToClients = function(self) end

        -- CHC Attack Splitting & Custom Action fallbacks
        npc_tbl.IsSplittingAttacksNow = function(self) return false end
        npc_tbl.PerformSplitAttack = function(self, target, bUseCastAttackOrb, bProcessProcs, bSkipCooldown, bIgnoreInvis, bUseProjectile, bFakeAttack, bNeverMiss)
            if not self or self:IsNull() or not target or target:IsNull() or not self.PerformAttack then return end
            return self:PerformAttack(target, bUseCastAttackOrb or false, bProcessProcs or false, bSkipCooldown or true, bIgnoreInvis or false, bUseProjectile or true, bFakeAttack or false, bNeverMiss or false)
        end
        npc_tbl.AddNewModifierSR = function(self, caster, ability, modifier_name, modifier_params)
            if not self or self:IsNull() or not self.AddNewModifier then return nil end
            return self:AddNewModifier(caster, ability, modifier_name, modifier_params)
        end
        npc_tbl.IsUntargetableFrom = function(self, from_unit) return false end
        npc_tbl.SetUnitCanRespawn = function(self, bCan) end
        npc_tbl.CalculateStatBonus = function(self, b) end
        npc_tbl.GetPrimaryAttribute = function(self) return DOTA_ATTRIBUTE_ALL end
        npc_tbl.CalculateGenericBonuses = function(self)
            if self.CalculateStatBonus then self:CalculateStatBonus(true) end
        end
        npc_tbl.GetIncreasedAttackSpeed = function(self, bIncludeRaw)
            if not self or self:IsNull() then return 0 end
            local as = 1.0
            if self.GetAttackSpeed then
                local status, res = pcall(self.GetAttackSpeed, self, bIncludeRaw or false)
                if status and type(res) == "number" then
                    as = res
                end
            end
            return math.max(0, math.floor((as - 1.0) * 100))
        end
        npc_tbl.ModifyGold = function(self, gold, bReliable, reason)
            if not self or self:IsNull() then return end
            local pid = (self.GetPlayerOwnerID and self:GetPlayerOwnerID()) or (self.GetPlayerID and self:GetPlayerID()) or -1
            if pid and pid >= 0 and PlayerResource and PlayerResource.ModifyGold then
                PlayerResource:ModifyGold(pid, math.floor(gold or 0), bReliable ~= false, reason or DOTA_ModifyGold_Unspecified or 0)
            end
        end
        npc_tbl.GetGold = function(self)
            if not self or self:IsNull() then return 0 end
            local pid = (self.GetPlayerOwnerID and self:GetPlayerOwnerID()) or (self.GetPlayerID and self:GetPlayerID()) or -1
            if pid and pid >= 0 and PlayerResource and PlayerResource.GetGold then
                return PlayerResource:GetGold(pid)
            end
            return 0
        end
        npc_tbl.GetGoldBounty = function(self)
            if not self or self:IsNull() then return 50 end
            if self.GetGoldBountyMax then
                local val = self:GetGoldBountyMax()
                if val and val > 0 then return val end
            end
            if self.GetMaximumGoldBounty then
                local val = self:GetMaximumGoldBounty()
                if val and val > 0 then return val end
            end
            return 50
        end
    end

    SetupBaseNPCMethods(CDOTA_BaseNPC)
    SetupBaseNPCMethods(C_DOTA_BaseNPC)

    -- 4. Global Objects from CHC
    _G.ROUND_MANAGER_ROUND_DURATION = 60
    _G.ROUND_MANAGER_GOLD_SOURCE_OTHER = 0

    if _G.RoundManager == nil then
        _G.RoundManager = {
            GiveGoldToPlayer = function(player_id, gold, reason, source)
                if player_id and player_id >= 0 and PlayerResource and PlayerResource.ModifyGold then
                    PlayerResource:ModifyGold(player_id, math.floor(gold or 0), true, DOTA_ModifyGold_Unspecified or 0)
                end
            end,
            GetCurrentRound = function()
                local time = (GameRules and GameRules.GetDOTATime and GameRules:GetDOTATime(false, false)) or 0
                return math.floor(time / 60) + 1
            end,
            GetCurrentRoundNumber = function()
                local time = (GameRules and GameRules.GetDOTATime and GameRules:GetDOTATime(false, false)) or 0
                return math.floor(time / 60) + 1
            end,
            IsRoundStarted = function() return true end,
            GetRoundDuration = function() return 60 end
        }
    end

    local dummy_spawner = {
        max_health_unit = nil,
        current_creeps = {},
        GetSpawnedUnits = function() return {} end
    }
    local dummy_round = {
        GetSpawner = function(self_ref, team) return dummy_spawner end,
        GetRoundNumber = function()
            local time = (GameRules and GameRules.GetDOTATime and GameRules:GetDOTATime(false, false)) or 0
            return math.floor(time / 60) + 1
        end
    }
    _G.RoundManager.GetCurrentRound = function() return dummy_round end

    if _G.PvpManager == nil then
        _G.PvpManager = {
            IsPlayerDueling = function(player_id) return true end,
            GetArenaCenter = function() return Vector(0, 0, 0) end
        }
    end

    if _G.GameMode == nil then
        _G.GameMode = {
            IsPlayerDueling = function(self_ref, player_id) return true end,
            GetAliveTeamCount = function(self_ref) return 2 end,
            IsPlayerInFountain = function(self_ref, player_id)
                local hero = PlayerResource and PlayerResource.GetSelectedHeroEntity and PlayerResource:GetSelectedHeroEntity(player_id)
                return hero and hero.HasModifier and hero:HasModifier("modifier_fountain_aura_buff") or false
            end,
            IsTeamDefeated = function(self_ref, team) return false end,
            IsTeamFightingCreeps = function(self_ref, team) return true end,
            IsTeamInFountain = function(self_ref, team) return false end,
            GetSetting = function(self_ref, setting) return 0 end,
            IsOvertime = function(self_ref) return false end
        }
    else
        _G.GameMode.IsPlayerDueling = _G.GameMode.IsPlayerDueling or function(self_ref, player_id) return true end
        _G.GameMode.GetAliveTeamCount = _G.GameMode.GetAliveTeamCount or function(self_ref) return 2 end
        _G.GameMode.IsPlayerInFountain = _G.GameMode.IsPlayerInFountain or function(self_ref, player_id)
            local hero = PlayerResource and PlayerResource.GetSelectedHeroEntity and PlayerResource:GetSelectedHeroEntity(player_id)
            return hero and hero.HasModifier and hero:HasModifier("modifier_fountain_aura_buff") or false
        end
        _G.GameMode.IsTeamDefeated = _G.GameMode.IsTeamDefeated or function(self_ref, team) return false end
        _G.GameMode.IsTeamFightingCreeps = _G.GameMode.IsTeamFightingCreeps or function(self_ref, team) return true end
        _G.GameMode.IsTeamInFountain = _G.GameMode.IsTeamInFountain or function(self_ref, team) return false end
        _G.GameMode.GetSetting = _G.GameMode.GetSetting or function(self_ref, setting) return 0 end
        _G.GameMode.IsOvertime = _G.GameMode.IsOvertime or function(self_ref) return false end
    end

    if _G.EventDriver == nil then
        _G.EventDriver = {
            Listen = function(event_name, callback, context)
                return { event = event_name, callback = callback, context = context }
            end,
            RemoveListener = function(handle) end
        }
    end

    -- 5. KeyValues and Helper Functions
    local _ABILITY_KV_CACHE = {}
    function GetAbilityKV(ability_name)
        if not ability_name then return {} end
        if _ABILITY_KV_CACHE[ability_name] then
            return _ABILITY_KV_CACHE[ability_name]
        end
        if KeyValues and KeyValues.AllAbilities and KeyValues.AllAbilities[ability_name] then
            _ABILITY_KV_CACHE[ability_name] = KeyValues.AllAbilities[ability_name]
            return _ABILITY_KV_CACHE[ability_name]
        end
        local kv = GetAbilityKeyValuesByName and GetAbilityKeyValuesByName(ability_name)
        if kv then
            _ABILITY_KV_CACHE[ability_name] = kv
            return kv
        end
        return {}
    end

    function RegisterSpecialValuesModifier(mod) end
    function RegisterSpellAmplifyMultModifier(mod) end
    function UnregisterModifier(mod) end
    function RegisterModifier(mod) end
    function GetCrownLevel(unit) return 0 end
    function GetSummonPowerBonusMultiplier(unit) return 1.0 end
    function GetAbilityTextureNameForAbility(ability_name) return ability_name end
    function GetUnitKeyValuesByName(unit_name) return {} end

    function IsBitOff(val, bitmask)
        if not val or not bitmask then return true end
        if bit and bit.band then
            return bit.band(val, bitmask) == 0
        end
        return true
    end

    function GetRandomPosInCircle(center, radius)
        local r = math.sqrt(RandomFloat(0, 1)) * (radius or 200)
        local theta = RandomFloat(0, 2 * math.pi)
        return center + Vector(r * math.cos(theta), r * math.sin(theta), 0)
    end

    function GetRandomPosInRect(center, width, height)
        local hw = (width or 200) / 2
        local hh = (height or 200) / 2
        return center + Vector(RandomFloat(-hw, hw), RandomFloat(-hh, hh), 0)
    end

    -- Helper to check if an entity is a valid living NPC
    local function IsValidLivingNPC(ent)
        return ent and not ent:IsNull() and type(ent.IsAlive) == "function" and ent:IsAlive()
    end

    -- Lifesteal engine implementation
    if _G.Lifesteal == nil then
        _G.Lifesteal = {
            _registered = {},
            RegisterModifier = function(self_ref, parent, serial, phys_pct, mag_pct)
                if not parent or parent:IsNull() or not parent.entindex then return end
                self_ref._registered[parent:entindex()] = {
                    phys = (phys_pct or 0) / 100.0,
                    mag = (mag_pct or 0) / 100.0
                }
            end,
            UnregisterModifier = function(self_ref, parent, serial)
                if not parent or parent:IsNull() or not parent.entindex then return end
                self_ref._registered[parent:entindex()] = nil
            end
        }

        if ListenToGameEvent then
            ListenToGameEvent("entity_hurt", function(keys)
                if not keys then return end
                local attacker_ent = keys.entindex_attacker and EntIndexToHScript and EntIndexToHScript(keys.entindex_attacker)
                local victim_ent = keys.entindex_killed and EntIndexToHScript and EntIndexToHScript(keys.entindex_killed)
                
                if not IsValidLivingNPC(attacker_ent) or not IsValidLivingNPC(victim_ent) then return end
                if attacker_ent == victim_ent then return end
                if not attacker_ent.GetTeamNumber or not victim_ent.GetTeamNumber then return end
                if attacker_ent:GetTeamNumber() == victim_ent:GetTeamNumber() then return end

                local data = _G.Lifesteal._registered[attacker_ent:entindex()]
                if data and keys.damage and keys.damage > 0 then
                    local pct = (data.phys > 0) and data.phys or data.mag
                    if pct > 0 and attacker_ent.Heal then
                        local heal = keys.damage * pct
                        attacker_ent:Heal(heal, nil)
                        if ParticleManager and ParticleManager.CreateParticle then
                            local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker_ent)
                            ParticleManager:ReleaseParticleIndex(pfx)
                        end
                    end
                end
            end, nil)
        end
    end

    -- HeroInnates & HeroBuilder stubs
    _G.HeroInnates = _G.HeroInnates or {
        ShowInnateAbilitySelection = function() end
    }
    _G.HeroBuilder = _G.HeroBuilder or {}

    print("[InnatesSupport] Initialized successfully.")
end)

if not status then
    print("[InnatesSupport] Warning during initialization: " .. tostring(err))
end

return true
