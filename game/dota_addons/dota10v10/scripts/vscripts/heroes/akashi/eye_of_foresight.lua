eye_of_foresight = class({})
LinkLuaModifier("modifier_eye_of_foresight_passive", "heroes/akashi/eye_of_foresight.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_eye_of_foresight_mark", "heroes/akashi/eye_of_foresight.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_eye_of_foresight_buff_active", "heroes/akashi/eye_of_foresight.lua", LUA_MODIFIER_MOTION_NONE)

function eye_of_foresight:OnOwnerSpawned()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function eye_of_foresight:OnHeroCalculateStatBonus()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function eye_of_foresight:GetIntrinsicModifierName()
    return "modifier_eye_of_foresight_passive"
end

function eye_of_foresight:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if target:TriggerSpellAbsorb(self) then return end
    
    local duration = 2.0
    if caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone") then
        duration = duration + 3.0
    end
    
    target:AddNewModifier(caster, self, "modifier_eye_of_foresight_mark", { duration = duration })
    EmitSoundOn("Hero_BountyHunter.Target", target)
end

--------------------------------------------------------------------------------
-- ПАССИВНОЕ ИЗУЧЕНИЕ
modifier_eye_of_foresight_passive = class({})
function modifier_eye_of_foresight_passive:IsHidden() return true end
function modifier_eye_of_foresight_passive:RemoveOnDeath() return false end

function modifier_eye_of_foresight_passive:OnCreated()
    if not IsServer() then return end
    self.recorded_spells = {}
    self.boosted_units = {}
    
    self.ignored_abilities = {
        ["item_tango"] = true, ["item_branches"] = true, ["item_flask"] = true,
        ["item_custom_flask_hp"] = true, ["item_clarity"] = true, ["item_faerie_fire"] = true,
        ["item_smoke_of_deceit"] = true, ["item_enchanted_mango"] = true, ["item_ward_dispenser"] = true,
        ["item_ward_sentry"] = true, ["item_ward_observer"] = true, ["item_custom_flask_mana"] = true,
        ["item_custom_speed_potion"] = true, ["item_blood_granade"] = true, ["item_bottle"] = true,
        ["item_dust"] = true, ["item_tome_of_knowledge"] = true, ["item_consumable_gem"] = true,
        ["item_candy_candy"] = true, ["item_tpscroll"] = true, ["item_tango_single"] = true,
        ["item_magic_wand"] = true, ["item_magic_stick"] = true, ["item_arcane_boots"] = true,
        ["item_quelling_blade"] = true, ["item_quelling_blade_2_datadriven"] = true, ["item_phase_boots"] = true,
        ["item_power_treads"] = true, ["item_mana_radiance"] = true, ["item_soul_ring"] = true,
        ["item_soul_ring_1"] = true, ["item_health_radiance"] = true, ["item_shadow_amulet"] = true,
        ["invoker_invoke"] = true, ["eye_of_foresight"] = true, ["akashi_zugzwang"] = true,
        ["perfect_pass"] = true, ["perfect_rhythmic_play"] = true, ["akashi_zone_flow"] = true,
        ["ankle_breaker"] = true, ["emperors_territory"] = true, ["invoker_quas"] = true,
        ["invoker_wex"] = true, ["invoker_exort"] = true,
    }
end

function modifier_eye_of_foresight_passive:DeclareFunctions()
    return { 
        MODIFIER_EVENT_ON_ABILITY_FULLY_CAST, 
        MODIFIER_EVENT_ON_DEATH,
    }
end

function modifier_eye_of_foresight_passive:OnAbilityFullyCast(params)
    if not IsServer() then return end
    local unit = params.unit
    local ability = params.ability

    if unit.foresight_error_ability == ability:GetAbilityName() then
        Timers:CreateTimer(0.03, function()
            ability:EndCooldown()
        end)
        unit.foresight_error_ability = nil
        unit:RemoveModifierByName("modifier_eye_of_foresight_mark")
    end
    
    if self.boosted_units[params.unit:GetEntityIndex()] then
        self.boosted_units[params.unit:GetEntityIndex()] = nil
    end

    if params.unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then return end
    if not params.unit:IsHero() then return end
    
    local ab_name = params.ability:GetAbilityName()
    if self.ignored_abilities[ab_name] then return end

    local dist = (params.unit:GetOrigin() - self:GetParent():GetOrigin()):Length2D()
    if dist <= 900 and self:GetParent():IsAlive() then
        self.recorded_spells[ab_name] = math.min((self.recorded_spells[ab_name] or 0) + 1, 10)
        self:SendStudyMessage(self:GetParent(), ab_name, self.recorded_spells[ab_name])
    end
end

function modifier_eye_of_foresight_passive:SendStudyMessage(unit, ab_name, count)
    local player = unit:GetPlayerOwner()
    if player and player.Notify then
        player:Notify("Изучение способности: " .. ab_name .. " [" .. count .. "/10]", DOTA_MESSAGE_TEXT_MESSAGE)
    else
        Say(unit, "Изучение способности: " .. ab_name .. " [" .. count .. "/10]", true)
    end
end

function modifier_eye_of_foresight_passive:SendStudyCompleteMessage(unit, ab_name)
    local player = unit:GetPlayerOwner()
    if player and player.Notify then
        player:Notify("Способность " .. ab_name .. " полностью изучена!", DOTA_MESSAGE_TEXT_MESSAGE)
    else
        Say(unit, "Способность " .. ab_name .. " полностью изучена!", true)
    end
end

--------------------------------------------------------------------------------
-- МЕТКА ПРЕДВИДЕНИЯ
modifier_eye_of_foresight_mark = class({})

function modifier_eye_of_foresight_mark:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ABILITY_START }
end

function modifier_eye_of_foresight_mark:OnAbilityStart(params)
    if not IsServer() or params.unit ~= self:GetParent() then return end
    
    local ability = params.ability

    local passive = self:GetCaster():FindModifierByName("modifier_eye_of_foresight_passive")
    local knowledge = 0
    if passive then knowledge = passive.recorded_spells[ability:GetAbilityName()] or 0 end

    if knowledge >= 10 then
        if passive then
            passive:SendStudyCompleteMessage(passive:GetParent(), ability:GetAbilityName())
        end

        params.unit:Interrupt()
        params.ability:StartCooldown(params.ability:GetCooldown(-1))
        EmitSoundOn("Hero_Silencer.GlobalSilence.Effect", params.unit)
    else
        params.unit.foresight_error_ability = ability:GetAbilityName()
    end

    self:Destroy()
end