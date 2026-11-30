LinkLuaModifier("modifier_generation_of_miracles", "heroes/kise/generation_select", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- ГЛАВНАЯ СПОСОБНОСТЬ
--------------------------------------------------------------------------------
gameplay_generation_of_miracles_select = class({})

function gameplay_generation_of_miracles_select:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    local mod = caster:FindModifierByName("modifier_generation_of_miracles")
    if mod then
        mod:ShowSelectionMenu()
    else
        caster:AddNewModifier(caster, self, "modifier_generation_of_miracles", { duration = duration })
    end
end

function gameplay_generation_of_miracles_select:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(6, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР (30 СЕКУНД)
--------------------------------------------------------------------------------
modifier_generation_of_miracles = class({})

function modifier_generation_of_miracles:IsHidden() return false end
function modifier_generation_of_miracles:IsDebuff() return false end
function modifier_generation_of_miracles:IsPurgable() return false end

function modifier_generation_of_miracles:OnCreated(kv)
    if not IsServer() then return end

    local hero = self:GetParent()

    -- 1. Сохраняем начальные уровни всех родных способностей Кисе
    self.original_ability_levels = {}
    for i = 0, 15 do
        local ability = hero:GetAbilityByIndex(i)
        if ability then
            local aname = ability:GetAbilityName()
            if aname ~= "rubick_empty_1_lua" and not string.find(aname, "special_bonus") then
                self.original_ability_levels[aname] = ability:GetLevel()
            end
        end
    end

    -- 2. Принудительно стираем украденный скилл и его модификатор
    self:PurgeStolenSpell(hero)

    -- 3. Открываем выбор
    self:ShowSelectionMenu()
end

function modifier_generation_of_miracles:SyncUpgrade(slot_index, new_level)
    if not IsServer() then return end

    local slot_to_kise_ability = {
        [1] = "kise_flash_imitation",                 -- Слот 1
        [2] = "kise_perfect_steal",                   -- Слот 2
        [3] = "rubick_steal_spell_lua",               -- Слот 3
        [5] = "kise_zone",                            -- Слот 5
        [6] = "gameplay_generation_of_miracles_select"-- Слот 6
    }

    local kise_ability_name = slot_to_kise_ability[slot_index]
    if kise_ability_name then
        self.original_ability_levels[kise_ability_name] = new_level
    end
end

function modifier_generation_of_miracles:PurgeStolenSpell(hero)
    local stolen_mod = hero:FindModifierByName("modifier_rubick_stolen_spell_1")
    if stolen_mod then
        local stolen_ability_name = stolen_mod.stolen_ability_name
        stolen_mod.is_being_moved = true
        stolen_mod:Destroy()

        if stolen_ability_name then
            local stolen_ability = hero:FindAbilityByName(stolen_ability_name)
            if stolen_ability then
                hero:RemoveAbilityByHandle(stolen_ability)
            end
        end
    end
end

function modifier_generation_of_miracles:ApplyAbilitySet(ability_data_list)
    local hero = self:GetParent()

    -- Очистка слотов с пропуском ТАЛАНТОВ
    for i = 0, 15 do
        local ability = hero:GetAbilityByIndex(i)
        if ability then
            local aname = ability:GetAbilityName()
            -- ВАЖНО: Не удаляем таланты!
            if not string.find(aname, "special_bonus") then
                hero:RemoveAbilityByHandle(ability)
            end
        end
    end

    -- Выдаем новые способности
    for _, item in ipairs(ability_data_list) do
        local name = item.name
        local level = item.level or 1

        if name ~= "generic_hidden" then
            local new_ability = hero:AddAbility(name)
            if new_ability then
                new_ability:SetLevel(math.max(1, level))
                new_ability:SetActivated(true)
            end
        end
    end
end

function modifier_generation_of_miracles:ShowSelectionMenu()
    if not IsServer() then return end

    local selection_abilities = {
        { name = "select_character_akashi", level = 1 },
        { name = "select_character_midorima", level = 1 },
        { name = "select_character_aomine", level = 1 },
        { name = "select_character_murasakibara", level = 1 }
    }
    self:ApplyAbilitySet(selection_abilities)
end

function modifier_generation_of_miracles:SelectHero(hero_type)
    if not IsServer() then return end

    local levels = self.original_ability_levels or {}

    local lvl_1 = levels["kise_flash_imitation"] or 0
    local lvl_2 = levels["kise_perfect_steal"] or 0
    local lvl_steal = levels["rubick_steal_spell_lua"] or 0
    local lvl_zone = levels["kise_zone"] or 0
    local lvl_ult = levels["gameplay_generation_of_miracles_select"] or 0

    local hero_kits = {
        akashi = {
            { name = "akashi_zugzwang",           level = lvl_1 },
            { name = "perfect_pass",              level = lvl_2 },
            { name = "perfect_rhythmic_play",     level = lvl_steal },
            { name = "eye_of_foresight",          level = lvl_zone },
            { name = "select_character_kise",     level = 1 },
            { name = "akashi_second_personality", level = lvl_ult },
            { name = "akashi_absolute_command",   level = 1 }
        },
        midorima = {
            { name = "midorima_high_arc_shot",    level = lvl_1 },
            { name = "midorima_full_court_range", level = lvl_2 },
            { name = "midorima_perfect_form",     level = lvl_steal },
            { name = "select_character_kise",     level = 1 },
            { name = "midorima_imperial_shot",    level = lvl_ult }
        },
        aomine = {
            { name = "aomine_speed_dribble",      level = lvl_1 },
            { name = "aomine_vanishing_agility",  level = lvl_2 },
            { name = "aomine_formless_shot",      level = lvl_steal },
            { name = "select_character_kise",     level = 1 },
            { name = "aomine_absolute_ace",       level = lvl_ult },
            { name = "aomine_streetball_freestyle", level = 1 }
        },
        murasakibara = {
            { name = "murasakibara_vice_claw",        level = lvl_1 },
            { name = "murasakibara_absolute_defense", level = lvl_2 },
            { name = "murasakibara_thors_hammer",     level = lvl_steal },
            { name = "select_character_kise",         level = 1 },
            { name = "murasakibara_power_dunk",       level = lvl_ult },
            { name = "murasakibara_the_pillar",       level = 1 }
        }
    }

    local kit = hero_kits[hero_type]
    if kit then
        self:ApplyAbilitySet(kit)
    end
end

-- Возврат к родному набору Кисе с сохранением талантов
function modifier_generation_of_miracles:RestoreKiseAbilities()
    if not IsServer() then return end

    local hero = self:GetParent()

    self:PurgeStolenSpell(hero)

    -- Удаляем все не-таланты
    for i = 0, 15 do
        local ability = hero:GetAbilityByIndex(i)
        if ability then
            local aname = ability:GetAbilityName()
            if not string.find(aname, "special_bonus") then
                hero:RemoveAbilityByHandle(ability)
            end
        end
    end

    local default_kise_layout = {
        "kise_flash_imitation",                  -- Слот 1
        "kise_perfect_steal",                    -- Слот 2
        "rubick_steal_spell_lua",                -- Слот 3
        "rubick_empty_1_lua",                    -- Слот 4
        "kise_zone",                             -- Слот 5
        "gameplay_generation_of_miracles_select" -- Слот 6
    }

    local levels = self.original_ability_levels or {}

    for _, name in ipairs(default_kise_layout) do
        local new_ability = hero:AddAbility(name)
        if new_ability then
            local saved_level = levels[name] or 1
            new_ability:SetLevel(saved_level)
            new_ability:SetActivated(true)
        end
    end
end

function modifier_generation_of_miracles:OnDestroy()
    if not IsServer() then return end

    local hero = self:GetParent()
    local main_ability_name = "gameplay_generation_of_miracles_select"
    local cd_duration = 120.0

    local main_ability_handle = self:GetAbility()
    if main_ability_handle and not main_ability_handle:IsNull() then
        cd_duration = main_ability_handle:GetSpecialValueFor("cooldown_after_duration")
    end

    self:RestoreKiseAbilities()

    local restored_main_ability = hero:FindAbilityByName(main_ability_name)
    if restored_main_ability then
        restored_main_ability:StartCooldown(cd_duration)
    end
end

--------------------------------------------------------------------------------
-- КНОПКИ ВЫБОРА
--------------------------------------------------------------------------------
select_character_akashi = class({})
function select_character_akashi:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_generation_of_miracles")
    if mod then mod:SelectHero("akashi") end
end

select_character_midorima = class({})
function select_character_midorima:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_generation_of_miracles")
    if mod then mod:SelectHero("midorima") end
end

select_character_aomine = class({})
function select_character_aomine:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_generation_of_miracles")
    if mod then mod:SelectHero("aomine") end
end

select_character_murasakibara = class({})
function select_character_murasakibara:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_generation_of_miracles")
    if mod then mod:SelectHero("murasakibara") end
end

select_character_kise = class({})
function select_character_kise:OnSpellStart()
    local caster = self:GetCaster()
    
    if caster:HasModifier("modifier_rubick_stolen_spell_1") then
        caster:RemoveModifierByName("modifier_rubick_stolen_spell_1")
    end

    local mod = caster:FindModifierByName("modifier_generation_of_miracles")
    if mod then 
        mod:RestoreKiseAbilities()
    end
end