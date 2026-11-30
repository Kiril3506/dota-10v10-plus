pcall(require, "heroes/innates/innates_support")

innate_aghanims_blessing = class({})

function innate_aghanims_blessing:HasInnateUpgrade(upgrade_name)
    return (self._innate_upgrades and self._innate_upgrades[upgrade_name] == true) or false
end

function innate_aghanims_blessing:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_aghanims_blessing:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_aghanims_blessing", "heroes/innates/aghanims_blessing", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_ultimate_scepter_consumed_custom", "items/ultimate_scepter_2", LUA_MODIFIER_MOTION_NONE)

function innate_aghanims_blessing:GetIntrinsicModifierName()
    return "modifier_innate_aghanims_blessing"
end

function innate_aghanims_blessing:Spawn()
    if IsClient() then return end

    local caster = self:GetCaster()
    if not caster then return end

    Timers:CreateTimer(0, function()
        if IsValidAlive(caster) then
            caster.aghanims_blessing_innate = true
            caster:EmitSound("Hero_Alchemist.Scepter.Cast")

            local mod_shard = caster:AddNewModifier(caster, nil, "modifier_item_aghanims_shard", {})
            if mod_shard then pcall(function() mod_shard.override_networth = 0 end) end

            local mod_scepter = caster:AddNewModifier(caster, nil, "modifier_item_ultimate_scepter_consumed", {})
            if mod_scepter then pcall(function() mod_scepter.override_networth = 0 end) end

            local mod_custom = caster:AddNewModifier(caster, nil, "modifier_item_ultimate_scepter_consumed_custom", {})
            if mod_custom then pcall(function() mod_custom.override_networth = 0 end) end
        else
            return 0.1
        end
    end)
end

modifier_innate_aghanims_blessing = class({})

modifier_innate_aghanims_blessing.cheat_spell_exclusions = {
    skeleton_king_reincarnation = true
}

function modifier_innate_aghanims_blessing:IsHidden() return true end
function modifier_innate_aghanims_blessing:IsDebuff() return false end
function modifier_innate_aghanims_blessing:IsPurgable() return false end
function modifier_innate_aghanims_blessing:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_aghanims_blessing:HasUpgrade(upgrade_name)
    local ability = self:GetAbility()
    if ability and not ability:IsNull() and ability.HasInnateUpgrade and ability:HasInnateUpgrade(upgrade_name) then
        return true
    end

    local parent = self:GetParent()
    if parent and not parent:IsNull() then
        local playerID = parent:GetPlayerOwnerID()
        if playerID and playerID >= 0 then
            local pTable = CustomNetTables:GetTableValue("blessings", "player_" .. playerID)
            if pTable and (pTable.upgrade_id == upgrade_name or (upgrade_name == "bonus_stats" and pTable.upgrade_id == "aghanim_stats") or (upgrade_name == "refresh" and pTable.upgrade_id == "aghanim_cooldown") or (upgrade_name == "spell_amp" and pTable.upgrade_id == "aghanim_spell_amp")) then
                return true
            end
        end
    end

    return false
end

function modifier_innate_aghanims_blessing:OnCreated(keys)
    self.parent = self:GetParent()
    self.aghanim_abilities = {}

    self:OnRefresh(keys)

    if IsServer() then
        if self.parent and not self.parent:IsNull() then
            self.parent.aghanims_blessing_innate = true
            if not self.parent:HasModifier("modifier_item_aghanims_shard") then
                local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_aghanims_shard", {})
                if mod then pcall(function() mod.override_networth = 0 end) end
            end
            if not self.parent:HasModifier("modifier_item_ultimate_scepter_consumed") then
                local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_ultimate_scepter_consumed", {})
                if mod then pcall(function() mod.override_networth = 0 end) end
            end
            if not self.parent:HasModifier("modifier_item_ultimate_scepter_consumed_custom") then
                local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_ultimate_scepter_consumed_custom", {})
                if mod then pcall(function() mod.override_networth = 0 end) end
            end
            self.parent:EmitSound("Hero_Alchemist.Scepter.Cast")
        end

        if EventDriver and EventDriver.Listen then
            pcall(function()
                EventDriver:Listen("HeroBuilder:ability_added", self.CountAghanimUpgrades, self)
                EventDriver:Listen("HeroBuilder:ability_removed", self.CountAghanimUpgrades, self)
            end)
        end

        self:CountAghanimUpgrades()
    end
end

function modifier_innate_aghanims_blessing:OnRespawn(params)
    if not IsServer() then return end
    if not params or params.unit ~= self.parent then return end

    if not self.parent:HasModifier("modifier_item_aghanims_shard") then
        local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_aghanims_shard", {})
        if mod then pcall(function() mod.override_networth = 0 end) end
    end
    if not self.parent:HasModifier("modifier_item_ultimate_scepter_consumed") then
        local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_ultimate_scepter_consumed", {})
        if mod then pcall(function() mod.override_networth = 0 end) end
    end
    if not self.parent:HasModifier("modifier_item_ultimate_scepter_consumed_custom") then
        local mod = self.parent:AddNewModifier(self.parent, nil, "modifier_item_ultimate_scepter_consumed_custom", {})
        if mod then pcall(function() mod.override_networth = 0 end) end
    end
end

function modifier_innate_aghanims_blessing:OnRoundStart()
    self.refresh_upgrade_procced = false
end

function modifier_innate_aghanims_blessing:OnPvpStart()
    self.refresh_upgrade_procced = false
end

function modifier_innate_aghanims_blessing:OnRefresh(keys)
    local ability = self:GetAbility()
    self.bonus_stats = 15
    self.proc_cooldown_value = 0.2

    if ability and not ability:IsNull() then
        local bs = ability:GetSpecialValueFor("bonus_stats")
        if bs and bs > 1 then
            self.bonus_stats = bs
        end
        local pcv = ability:GetSpecialValueFor("proc_cooldown_value")
        if pcv and pcv > 0 then
            self.proc_cooldown_value = pcv
        end
    end

    if self:HasUpgrade("aghanim_stats") or self:HasUpgrade("bonus_stats") then
        self.bonus_stats = 30
    end

    if self:HasUpgrade("aghanim_spell_amp") or self:HasUpgrade("spell_amp") then
        self.spell_amp_bonus = 20
    else
        self.spell_amp_bonus = 0
    end

    if self:HasUpgrade("aghanim_cooldown") or self:HasUpgrade("refresh") then
        self.has_refresh_upgrade = true
        self.refresh_upgrade_procced = false
    end

    if IsServer() and self.parent and not self.parent:IsNull() then
        self:CountAghanimUpgrades()
    end
end

local aghanim_keys = {"HasScepterUpgrade", "HasShardUpgrade", "IsGrantedByScepter", "IsGrantedByShard"}
function modifier_innate_aghanims_blessing:IsAbilityUgradedByAghanim(ability)
    if not ability or ability:IsNull() then return false end
    if self.aghanim_abilities[ability] ~= nil then return self.aghanim_abilities[ability] end

    local ability_name = ability:GetAbilityName()
    local kv = nil
    if GetAbilityKeyValuesByName then
        pcall(function() kv = GetAbilityKeyValuesByName(ability_name) end)
    end

    local extra_abilities = (ability.GetKeyValue and ability:GetKeyValue("AbilityDraftExtraAbilities")) or (kv and kv["AbilityDraftExtraAbilities"])
    if type(extra_abilities) == "table" then
        for extra_ability_name, extra_ability_type in pairs(extra_abilities) do
            if type(extra_ability_name) == "string" and type(extra_ability_type) == "string" and extra_ability_type ~= "" then
                self.aghanim_abilities[ability] = true
                return true
            end
        end
    end

    for _, key in pairs(aghanim_keys) do
        local kv_val = (ability.GetKeyValue and tonumber(ability:GetKeyValue(key))) or (kv and tonumber(kv[key])) or 0
        if kv_val == 1 then
            self.aghanim_abilities[ability] = true
            return true
        end
    end

    self.aghanim_abilities[ability] = false
    return false
end

function modifier_innate_aghanims_blessing:CountAghanimUpgrades()
    if not self.parent or self.parent:IsNull() then return end

    local count = 0
    for i = 0, self.parent:GetAbilityCount() - 1 do
        local ability = self.parent:GetAbilityByIndex(i)
        if ability and not ability:IsNull() then
            if self:IsAbilityUgradedByAghanim(ability) then
                count = count + 1
            end
        end
    end

    -- У героя всегда есть как минимум Благословение и Осколок Аганима
    if count < 2 then
        count = 2
    end

    self:SetStackCount(count)
    if self.parent.CalculateStatBonus then
        pcall(function() self.parent:CalculateStatBonus(false) end)
    end
end

function modifier_innate_aghanims_blessing:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
        MODIFIER_EVENT_ON_RESPAWN,
    }
end

function modifier_innate_aghanims_blessing:GetModifierBonusStats_Strength()
    if not self.parent or self.parent:IsNull() then return 0 end
    local per_upgrade = self.bonus_stats or 15
    return per_upgrade * math.max(self:GetStackCount(), 2)
end

function modifier_innate_aghanims_blessing:GetModifierBonusStats_Agility()
    if not self.parent or self.parent:IsNull() then return 0 end
    local per_upgrade = self.bonus_stats or 15
    return per_upgrade * math.max(self:GetStackCount(), 2)
end

function modifier_innate_aghanims_blessing:GetModifierBonusStats_Intellect()
    if not self.parent or self.parent:IsNull() then return 0 end
    local per_upgrade = self.bonus_stats or 15
    return per_upgrade * math.max(self:GetStackCount(), 2)
end

function modifier_innate_aghanims_blessing:GetModifierSpellAmplify_Percentage(params)
    return self.spell_amp_bonus or 0
end

function modifier_innate_aghanims_blessing:GetModifierPercentageCooldown(params)
    if self:HasUpgrade("aghanim_cooldown") or self:HasUpgrade("refresh") then
        if params and params.ability and params.ability.GetAbilityType and params.ability:GetAbilityType() == DOTA_ABILITY_TYPE_ULTIMATE then
            return 25
        end
    end
    return 0
end

function modifier_innate_aghanims_blessing:OnAbilityFullyCast(params)
    if not IsServer() then return end
    if not self.parent or self.parent:IsNull() or not params.ability or params.ability:IsNull() or params.unit ~= self.parent then return end
    if params.ability:IsPassive() then return end
    if not self.has_refresh_upgrade or self.refresh_upgrade_procced then return end

    local ability_name = params.ability:GetAbilityName()
    if self.cheat_spell_exclusions[ability_name] then return end

    if self:IsAbilityUgradedByAghanim(params.ability) then
        self.refresh_upgrade_procced = true

        self.parent:EmitSound("DOTA_Item.Refresher.Activate")
        local refresh_particle = ParticleManager:CreateParticle("particles/items2_fx/refresher.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
        ParticleManager:ReleaseParticleIndex(refresh_particle)
        params.ability:EndCooldown()
        params.ability:StartCooldown(self.proc_cooldown_value or 0.2)
    end
end
