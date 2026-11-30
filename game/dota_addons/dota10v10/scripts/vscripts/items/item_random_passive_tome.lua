item_random_passive_tome = class({})

local RANDOM_ABILITIES = {
    "ability_trigger_learned_skills",
    "ability_trigger_on_cast",
    "ability_trigger_on_attacked",
    "ability_trigger_on_move",
    "ability_trigger_on_spell_reflect",
    "ability_charge_damage"
}

function item_random_passive_tome:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    if not caster or not caster:IsRealHero() then return end

    -- 1. ПРОВЕРКА НА ЛИМИТ (максимум 1 скилл из списка у героя)
    for _, ability_name in ipairs(RANDOM_ABILITIES) do
        if caster:HasAbility(ability_name) then
            -- Если у героя УЖЕ есть хотя бы один скилл из списка, отменяем активацию
            CustomGameEventManager:Send_ServerToPlayer(caster:GetPlayerOwner(), "dota_hud_error_message", {
                splitscreenplayer = 0,
                reason = 80,
                message = "У вас уже есть способность из этого списка!"
            })
            return
        end
    end

    -- 2. ПЕРЕМЕШИВАЕМ СПИСОК ДЛЯ СЛУЧАЙНОГО ВЫБОРА
    local shuffled = {}
    for _, v in ipairs(RANDOM_ABILITIES) do
        table.insert(shuffled, v)
    end
    for i = #shuffled, 2, -1 do
        local j = RandomInt(1, i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end

    -- 3. ИЩЕМ СВОБОДНЫЙ ВИДИМЫЙ СЛОТ ("generic_hidden") ИЛИ ОСВОБОЖДАЕМ МЕСТО
    local empty_slot_name = nil
    for i = 0, caster:GetAbilityCount() - 1 do
        local abil = caster:GetAbilityByIndex(i)
        if abil then
            local name = abil:GetAbilityName()
            -- Запоминаем первый пустой слот на панели, чтобы поставить скилл туда
            if name == "generic_hidden" and not empty_slot_name then
                empty_slot_name = name
            elseif string.find(name, "special_bonus_") then
                -- Удаляем один неизученный талант в конце, чтобы не было переполнения 32 слотов
                if abil:GetLevel() == 0 then
                    caster:RemoveAbilityByHandle(abil)
                    break
                end
            end
        end
    end

    -- 4. ПРОБУЕМ ДОБАВИТЬ СПОСОБНОСТЬ (с защитой от ошибки Failed to create ability)
    local new_ability = nil
    local chosen_skill_name = nil

    for _, skill_name in ipairs(shuffled) do
        new_ability = caster:AddAbility(skill_name)
        if new_ability then
            chosen_skill_name = skill_name
            break -- Успешно создали скилл, выходим из цикла
        else
            print("[Tome Error] Способность не найдена в npc_abilities_custom.txt: " .. skill_name)
        end
    end

    -- Если ни одна способность не создалась, выходим и не тратим предмет
    if not new_ability then return end

    -- 5. ДЕЛАЕМ СКИЛЛ ВИДИМЫМ И ПРОКАЧИВАЕМ НА МАКСИМУМ
    new_ability:SetHidden(false)
    new_ability:SetLevel(new_ability:GetMaxLevel())

    -- Если у героя был пустой слот generic_hidden (обычно 4-й или 5-й слот на панели),
    -- меняем их местами, чтобы новая пассивка отобразилась прямо в HUD!
    if empty_slot_name then
        caster:SwapAbilities(empty_slot_name, chosen_skill_name, false, true)
        caster:RemoveAbility(empty_slot_name)
    end

    caster:EmitSound("Item.TomeOfKnowledge")

    -- 6. ГАРАНТИРОВАННАЯ ТРАТА ЗАРЯДА И УДАЛЕНИЕ ПРЕДМЕТА
    local charges = self:GetCurrentCharges()
    if charges > 1 then
        self:SetCurrentCharges(charges - 1)
    else
        caster:RemoveItem(self) -- Полностью удаляет предмет из инвентаря
    end
end