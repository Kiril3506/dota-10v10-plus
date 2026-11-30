-- Врождённая способность: Гороскоп Оха Аса
midorima_horoscope = class({})

-- Константы
HOROSCOPE_UPDATE_INTERVAL = 600 -- 10 минут в секундах
GAME_STARTED = false -- Флаг, что игра реально началась
GAME_START_TIME = 0 -- Время, когда игра началась (по GameRules:GetGameTime())

-- Таблица для хранения всех экземпляров способности
if IsServer() then
    _G.MidorimaHoroscopeInstances = _G.MidorimaHoroscopeInstances or {}
end

-- Категории предметов по цене
TALISMAN_ITEMS_CATEGORY_1 = {
    "item_belt_of_strength", "item_boots",
    "item_blades_of_attack", "item_chainmail", "item_helm_of_iron_will",
    "item_ring_of_protection", "item_bracer", "item_talisman", "magic_wand",
}

TALISMAN_ITEMS_CATEGORY_2 = {
    "item_morbid_mask", "item_hand_of_midas", "item_phase_boots",
    "item_power_treads", "item_diffusal_blade", "item_sange", "item_yasha",
    "item_force_staff", "item_vanguard", "item_blink",
    "item_crystalys", "item_maelstrom",
}

TALISMAN_ITEMS_CATEGORY_3 = {
    "item_desolator", "item_black_king_bar", "item_manta", "item_butterfly",
    "item_daedalus", "item_satanic", "item_heart", "item_assault",
    "item_sheepstick", "item_shivas_guard", "item_ultimate_scepter",
    "item_abyssal_blade", "item_bloodthorn", "item_ethereal_blade",
    "item_radiance", "item_skadi", "item_divine_rapier",
}

-- Категории с правилами доступа
TALISMAN_CATEGORIES = {
    {name = "до 700 золота", items = TALISMAN_ITEMS_CATEGORY_1, available_from_day = 1, available_to_day = 4},
    {name = "до 1500 золота", items = TALISMAN_ITEMS_CATEGORY_2, available_from_day = 4, available_to_day = 6},
    {name = "2000+ золота", items = TALISMAN_ITEMS_CATEGORY_3, available_from_day = 6, available_to_day = 999},
}

-- Автоматическое изучение способности при создании героя
if IsServer() then
    function midorima_horoscope:OnOwnerSpawned()
        print("[ГОРОСКОП] OnOwnerSpawned вызван")
        
        -- Сохраняем экземпляр
        table.insert(_G.MidorimaHoroscopeInstances, self)
        
        if self:GetLevel() < 1 then
            print("[ГОРОСКОП] Устанавливаем уровень 1")
            self:SetLevel(1)
            
            -- Не создаём модификатор сразу, ждём следующий тик
            Timers:CreateTimer(0.1, function()
                self:CreateHoroscopeModifier()
                return nil
            end)
        end
    end
    
    function midorima_horoscope:OnHeroCalculateStatBonus()
        -- Этот метод вызывается очень часто, делаем только если нет модификатора
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
        
        local caster = self:GetCaster()
        if caster and not caster:HasModifier("modifier_midorima_horoscope") then
            Timers:CreateTimer(0.1, function()
                self:CreateHoroscopeModifier()
                return nil
            end)
        end
    end
end

------------------------------------------------------------------------------
-- Получить чистое игровое время (с момента начала игры)
------------------------------------------------------------------------------
function midorima_horoscope:GetPureGameTime()
    if not GAME_STARTED then
        return 0 -- Игра ещё не началась
    end
    
    local current_time = GameRules:GetGameTime()
    local pure_time = current_time - GAME_START_TIME
    return math.max(0, pure_time)
end

------------------------------------------------------------------------------
-- Проверить, началась ли игра
------------------------------------------------------------------------------
function midorima_horoscope:CheckGameStarted()
    if GAME_STARTED then
        return true
    end
    
    -- Проверяем состояние игры
    local state = GameRules:State_Get()
    if state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        print("[ГОРОСКОП] ========== ИГРА НАЧАЛАСЬ! ==========")
        GAME_STARTED = true
        GAME_START_TIME = GameRules:GetGameTime()
        
        -- Обновляем гороскоп для всех Мидорим
        local caster = self:GetCaster()
        if caster then
            self:ForceUpdateHoroscope()
        end
        
        return true
    end
    
    return false
end

------------------------------------------------------------------------------
-- Получить номер дня (1, 2, 3, 4+)
------------------------------------------------------------------------------
function midorima_horoscope:GetDayNumber()
    local pure_time = self:GetPureGameTime()
    -- +1 потому что день 1 начинается с 0 секунд
    local day = math.floor(pure_time / HOROSCOPE_UPDATE_INTERVAL) + 1
    return day
end

------------------------------------------------------------------------------
-- Получить доступные категории для текущего дня
------------------------------------------------------------------------------
function midorima_horoscope:GetAvailableCategories()
    local day = self:GetDayNumber()
    local available = {}
    
    for _, category in ipairs(TALISMAN_CATEGORIES) do
        if day >= category.available_from_day and day <= category.available_to_day then
            table.insert(available, category)
        end
    end
    
    return available
end

------------------------------------------------------------------------------
-- Получить случайную категорию из доступных
------------------------------------------------------------------------------
function midorima_horoscope:GetRandomCategory()
    local available = self:GetAvailableCategories()
    if #available == 0 then
        return TALISMAN_CATEGORIES[1]
    end
    
    local index = RandomInt(1, #available)
    print("[ГОРОСКОП] День " .. self:GetDayNumber() .. ", выбрана категория: " .. available[index].name)
    return available[index]
end

------------------------------------------------------------------------------
-- Получить случайный предмет из категории
------------------------------------------------------------------------------
function midorima_horoscope:GetRandomItemFromCategory(category)
    local items = category.items
    local index = RandomInt(1, #items)
    return items[index]
end

------------------------------------------------------------------------------
-- Получить локализованное имя предмета
------------------------------------------------------------------------------
function midorima_horoscope:GetTalismanItemName(item_name)
    local display_name = item_name:gsub("item_", ""):gsub("_", " ")
    display_name = display_name:gsub("^%l", string.upper)
    
    local special_names = {
        ["blades of attack"] = "Blades of Attack",
        ["belt of strength"] = "Belt of Strength",
        ["robe"] = "Robe of the Magi",
        ["boots"] = "Boots of Speed",
        ["chainmail"] = "Chainmail",
        ["talisman"] = "Null Talisman",
        ["bracer"] = "Bracer",
        ["magic"] = "Magic Wand",
        ["helm of iron will"] = "Helm of Iron Will",
        ["ring of protection"] = "Ring of Protection",
        ["morbid mask"] = "Morbid Mask",
        ["hand of midas"] = "Hand of Midas",
        ["phase boots"] = "Phase Boots",
        ["power treads"] = "Power Treads",
        ["diffusal blade"] = "Diffusal Blade",
        ["sange"] = "Sange",
        ["yasha"] = "Yasha",
        ["force staff"] = "Force Staff",
        ["vanguard"] = "Vanguard",
        ["blink"] = "Blink Dagger",
        ["crystalys"] = "Crystalys",
        ["maelstrom"] = "Maelstrom",
        ["desolator"] = "Desolator",
        ["black king bar"] = "Black King Bar",
        ["manta"] = "Manta Style",
        ["butterfly"] = "Butterfly",
        ["daedalus"] = "Daedalus",
        ["satanic"] = "Satanic",
        ["heart"] = "Heart of Tarrasque",
        ["assault"] = "Assault Cuirass",
        ["sheepstick"] = "Scythe of Vyse",
        ["shivas guard"] = "Shiva's Guard",
        ["ultimate scepter"] = "Aghanim's Scepter",
        ["abyssal blade"] = "Abyssal Blade",
        ["bloodthorn"] = "Bloodthorn",
        ["ethereal blade"] = "Ethereal Blade",
        ["radiance"] = "Radiance",
        ["skadi"] = "Eye of Skadi",
        ["divine rapier"] = "Divine Rapier",
    }
    
    if special_names[display_name] then
        return special_names[display_name]
    end
    
    return display_name
end

------------------------------------------------------------------------------
-- Показать уведомление игроку (через чат)
------------------------------------------------------------------------------
function midorima_horoscope:ShowTalismanNotification(item_name, category_name)
    local caster = self:GetCaster()
    if not caster then return end
    
    local localized_name = self:GetTalismanItemName(item_name)
    local message = "Сегодня твой талисман: " .. localized_name .. " (" .. category_name .. ")"
    
    print("[ГОРОСКОП] " .. message)
    Say(caster, message, false)
    caster:EmitSound("General.Coins")
end

------------------------------------------------------------------------------
-- Создание модификатора гороскопа (с защитой)
------------------------------------------------------------------------------
function midorima_horoscope:CreateHoroscopeModifier()
    print("[ГОРОСКОП] CreateHoroscopeModifier вызван")
    
    local caster = self:GetCaster()
    if not caster then 
        print("[ГОРОСКОП] Ошибка: нет кастера, повтор через 0.5 сек")
        -- Пробуем ещё раз через полсекунды
        Timers:CreateTimer(0.5, function()
            self:CreateHoroscopeModifier()
            return nil
        end)
        return 
    end
    
    if caster:IsNull() then
        print("[ГОРОСКОП] Ошибка: кастер уничтожен")
        return
    end
    
    if not caster:HasModifier("modifier_midorima_horoscope") then
        print("[ГОРОСКОП] Добавляем модификатор")
        local modifier = caster:AddNewModifier(caster, self, "modifier_midorima_horoscope", {})
        
        if modifier then
            print("[ГОРОСКОП] Модификатор успешно добавлен")
        else
            print("[ГОРОСКОП] Ошибка: модификатор не создался")
        end
    else
        print("[ГОРОСКОП] Модификатор уже есть")
    end
end

------------------------------------------------------------------------------
-- Получить текущий ранг (с учётом игрового времени)
------------------------------------------------------------------------------
function midorima_horoscope:GetCurrentRank()
    local pure_time = self:GetPureGameTime()
    local interval = math.floor(pure_time / HOROSCOPE_UPDATE_INTERVAL)
    
    math.randomseed(interval + 1000)
    local rank = RandomInt(1, 12)
    
    print("[ГОРОСКОП] Чистое время: " .. pure_time .. ", интервал: " .. interval .. ", ранг: " .. rank)
    return rank
end

------------------------------------------------------------------------------
-- Принудительное обновление гороскопа (при старте игры)
------------------------------------------------------------------------------
function midorima_horoscope:ForceUpdateHoroscope()
    local caster = self:GetCaster()
    if not caster then return end
    
    local horoscope = caster:FindModifierByName("modifier_midorima_horoscope")
    if not horoscope then return end
    
    -- Обновляем ранг
    horoscope:SetStackCount(self:GetCurrentRank())
    
    -- Выбираем новую категорию и предмет
    local category = self:GetRandomCategory()
    local new_talisman = self:GetRandomItemFromCategory(category)
    
    -- Сохраняем
    horoscope:SetTalismanItem(new_talisman)
    horoscope:SetTalismanCategory(category.name)
    
    -- Показываем уведомление
    self:ShowTalismanNotification(new_talisman, category.name)
    
    print("[ГОРОСКОП] Принудительное обновление при старте игры")
    
    horoscope:ForceRefresh()
end

------------------------------------------------------------------------------
-- Обновить гороскоп (вызывается по таймеру)
------------------------------------------------------------------------------
function midorima_horoscope:UpdateHoroscope()
    local caster = self:GetCaster()
    if not caster then return end
    
    local horoscope = caster:FindModifierByName("modifier_midorima_horoscope")
    if not horoscope then return end
    
    -- Получаем чистое время
    local pure_time = self:GetPureGameTime()
    
    -- Если игра ещё не началась, не обновляем
    if pure_time < 1 then
        return
    end
    
    -- Обновляем ранг
    horoscope:SetStackCount(self:GetCurrentRank())
    
    -- Выбираем новую категорию и предмет
    local category = self:GetRandomCategory()
    local new_talisman = self:GetRandomItemFromCategory(category)
    
    -- Сохраняем
    horoscope:SetTalismanItem(new_talisman)
    horoscope:SetTalismanCategory(category.name)
    
    -- Показываем уведомление
    self:ShowTalismanNotification(new_talisman, category.name)
    
    print("[ГОРОСКОП] Плановое обновление в чистое время: " .. pure_time)
    
    horoscope:ForceRefresh()
end

LinkLuaModifier("modifier_midorima_horoscope", "heroes/midorima/midorima_horoscope", LUA_MODIFIER_MOTION_NONE)

-- Глобальная функция для принудительного обновления (для дебага)
function DebugMidorimaHoroscope()
    print("[ДЕБАГ] Принудительное обновление гороскопа")
    for _, instance in ipairs(_G.MidorimaHoroscopeInstances) do
        if instance and not instance:IsNull() then
            instance:ForceUpdateHoroscope()
        end
    end
end

-- Проверяем состояние игры каждую секунду глобально
if IsServer() then
    Timers:CreateTimer(1, function()
        local state = GameRules:State_Get()
        if state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS and not GAME_STARTED then
            print("[ГОРОСКОП] Глобальный детектор: игра началась!")
            GAME_STARTED = true
            GAME_START_TIME = GameRules:GetGameTime()
            
            -- Обновляем все экземпляры
            for _, instance in ipairs(_G.MidorimaHoroscopeInstances) do
                if instance and not instance:IsNull() then
                    instance:ForceUpdateHoroscope()
                end
            end
        end
        return 1
    end)
end

-- Модификатор гороскопа
modifier_midorima_horoscope = class({})

function modifier_midorima_horoscope:IsHidden() return false end
function modifier_midorima_horoscope:IsPurgable() return false end
function modifier_midorima_horoscope:RemoveOnDeath() return false end

function modifier_midorima_horoscope:OnCreated(params)
    self.talisman_item = nil
    self.talisman_category = nil
    self.game_started_handled = false
    self.next_update_time = nil
    
    if IsServer() then
        local ability = self:GetAbility()
        if not ability then return end
        
        -- Устанавливаем начальный ранг
        self:SetStackCount(ability:GetCurrentRank())
        
        -- Выбираем первую категорию и предмет
        local category = ability:GetRandomCategory()
        self.talisman_item = ability:GetRandomItemFromCategory(category)
        self.talisman_category = category.name
        
        print("[МОДИФИКАТОР] Создан, талисман: " .. self.talisman_item .. ", категория: " .. self.talisman_category)
        
        -- Запускаем проверку состояния игры каждую секунду
        self:StartIntervalThink(1)
    end
end

function modifier_midorima_horoscope:OnIntervalThink()
    if IsServer() then
        local ability = self:GetAbility()
        if not ability then return end
        
        -- Проверяем, началась ли игра
        if ability:CheckGameStarted() and not self.game_started_handled then
            self.game_started_handled = true
            
            -- Показываем талисман
            if self.talisman_item and self.talisman_category then
                ability:ShowTalismanNotification(self.talisman_item, self.talisman_category)
            end
            
            -- Устанавливаем время первого планового обновления (через 10 минут после старта)
            self.next_update_time = ability:GetPureGameTime() + 600
            
            print("[МОДИФИКАТОР] Игра началась, следующее обновление через 600 секунд")
            
        elseif ability:CheckGameStarted() then
            -- Игра идёт, проверяем, не пора ли обновить
            local current_time = ability:GetPureGameTime()
            
            if self.next_update_time and current_time >= self.next_update_time then
                -- Обновляем гороскоп
                ability:UpdateHoroscope()
                
                -- Устанавливаем следующее обновление
                self.next_update_time = current_time + 600
                print("[МОДИФИКАТОР] Плановое обновление, следующее через 600 секунд")
            end
        end
    end
end

function modifier_midorima_horoscope:SetTalismanItem(item_name)
    self.talisman_item = item_name
end

function modifier_midorima_horoscope:SetTalismanCategory(category_name)
    self.talisman_category = category_name
end

function modifier_midorima_horoscope:GetTalismanItem()
    return self.talisman_item
end

function modifier_midorima_horoscope:GetTalismanCategory()
    return self.talisman_category
end

------------------------------------------------------------------------------
-- Проверка наличия талисмана
------------------------------------------------------------------------------
function modifier_midorima_horoscope:HasTalisman()
    local parent = self:GetParent()
    
    if not self.talisman_item then
        return false
    end
    
    for i = 0, 5 do
        local item = parent:GetItemInSlot(i)
        if item and item:GetName() == self.talisman_item then
            return true
        end
    end
    
    for i = 6, 8 do
        local item = parent:GetItemInSlot(i)
        if item and item:GetName() == self.talisman_item then
            return true
        end
    end
    
    return false
end

------------------------------------------------------------------------------
-- Модификаторы
------------------------------------------------------------------------------
function modifier_midorima_horoscope:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_MISS_PERCENTAGE,
    }
end

function modifier_midorima_horoscope:GetModifierTotalDamageOutgoing_Percentage()
    local rank = self:GetStackCount()
    local has_talisman = self:HasTalisman()
    
    if rank <= 3 then 
        return has_talisman and 30 or 20
    elseif rank <= 6 then 
        return has_talisman and 20 or 10
    elseif rank <= 9 then 
        return has_talisman and -5 or -15
    else 
        return has_talisman and -10 or -30 
    end
end

function modifier_midorima_horoscope:GetModifierMiss_Percentage()
    local rank = self:GetStackCount()
    local has_talisman = self:HasTalisman()
    
    if rank <= 6 then 
        return 0
    elseif rank <= 9 then 
        return has_talisman and 10 or 20
    else 
        return has_talisman and 15 or 40 
    end
end

function modifier_midorima_horoscope:GetTexture()
    return "midorima_horoscope"
end

if IsServer() then
    print("[ГЛОБАЛЬНЫЙ ХУК] Регистрация события entity_hurt")
    -- Используем таймер, чтобы не зарегистрировать событие слишком рано
    Timers:CreateTimer(0.1, function()
        ListenToGameEvent("entity_hurt", Dynamic_Wrap(MidorimaDamageHandler, "OnEntityHurt"), nil)
        print("[ГЛОБАЛЬНЫЙ ХУК] Событие зарегистрировано")
        return nil
    end)
end

if IsServer() then
    print("[ГЛОБАЛЬНЫЙ ХУК] Регистрация события entity_hurt")
    
    Timers:CreateTimer(0.5, function()
        ListenToGameEvent("entity_hurt", function(keys)
            -- === ВАЖНО: проверяем, что keys существует ===
            if not keys then 
                print("[ГЛОБАЛЬНЫЙ ХУК] keys nil, пропускаем")
                return 
            end
            
            if not keys.entindex_killed then 
                print("[ГЛОБАЛЬНЫЙ ХУК] нет entindex_killed")
                return 
            end
            
            print("[ГЛОБАЛЬНЫЙ ХУК] Событие урона! victim: " .. keys.entindex_killed)
            
            local victim = EntIndexToHScript(keys.entindex_killed)
            if not victim then 
                print("[ГЛОБАЛЬНЫЙ ХУК] victim nil")
                return 
            end
            
            print("[ГЛОБАЛЬНЫЙ ХУК] victim name: " .. victim:GetUnitName())
            
            if victim:GetUnitName() ~= "npc_dota_hero_midorima" then 
                return 
            end
            
            local facet_id = victim:GetHeroFacetID()
            if facet_id ~= 2 then 
                return 
            end
            
            local exhaust = victim:FindModifierByName("modifier_midorima_exhaust")
            if not exhaust then 
                return 
            end
            
            local attacker = EntIndexToHScript(keys.entindex_attacker)
            local damage = keys.damage
            local damage_type = keys.damagetype or DAMAGE_TYPE_PHYSICAL
            
            print("[ГЛОБАЛЬНЫЙ ХУК] Урон: " .. damage .. ", тип: " .. damage_type)
            
            local new_damage = exhaust:DamageSplit(damage, damage_type, attacker)
            
            if new_damage ~= damage then
                print("[ГЛОБАЛЬНЫЙ ХУК] Урон изменен! Старый: " .. damage .. ", Новый: " .. new_damage)
                
                local current_health = victim:GetHealth()
                victim:SetHealth(current_health + damage)
                
                if new_damage > 0 then
                    ApplyDamage({
                        victim = victim,
                        attacker = attacker,
                        damage = new_damage,
                        damage_type = damage_type,
                        ability = nil
                    })
                end
            end
        end, nil)
        
        print("[ГЛОБАЛЬНЫЙ ХУК] Событие зарегистрировано")
        return nil
    end)
end