-- Файл: scripts/vscripts/abilities/elder_titan_innate_water_debuff.lua

-- Название класса способности, которое соответствует имени файла
elder_titan_innate_water_debuff = class({})

-- Имя модификатора
local MODIFIER_NAME = "modifier_elder_titan_innate_water_debuff"
-- Частота проверки позиции (в секундах)
local CHECK_INTERVAL = 0.2

function elder_titan_innate_water_debuff:OnAbilityUpgraded()
    -- Для врожденной способности, которая сразу на 1 уровне, можно
    -- использовать этот хук для запуска проверки
    self:StartWaterCheck()
end

-- Запуск циклической проверки
function elder_titan_innate_water_debuff:StartWaterCheck()
    local hero = self:GetCaster()
    if not hero or hero:IsNull() then return end
    
    self:CheckHeroPosition(hero)
end

function elder_titan_innate_water_debuff:OnCreated()
    local hero = self:GetCaster()
    if not hero or hero:IsNull() then return end
    
    -- Запускаем циклическую проверку
    self:CheckHeroPosition(hero)
end

function elder_titan_innate_water_debuff:CheckHeroPosition(hero)
    -- Проверка на существование и смерть
    if hero:IsNull() or hero:IsDead() then 
        if hero:HasModifier(MODIFIER_NAME) then
            hero:RemoveModifierByName(MODIFIER_NAME)
        end
        return
    end

    local bInWater = self:IsUnitInRiver(hero)

    if bInWater then
        -- Применяем модификатор, используя длительность 0 для бесконечного действия
        if not hero:HasModifier(MODIFIER_NAME) then
            hero:AddNewModifier(
                hero,
                self, -- Ссылка на способность
                MODIFIER_NAME,
                {}
            )
        end
    else
        -- Снимаем модификатор, если юнит вышел из воды
        if hero:HasModifier(MODIFIER_NAME) then
            hero:RemoveModifierByName(MODIFIER_NAME)
        end
    end

    -- Запуск следующей проверки через таймер
    Timers:CreateTimer(CHECK_INTERVAL, function()
        self:CheckHeroPosition(hero)
    end)
end

-- === ФУНКЦИЯ ПРОВЕРКИ МЕСТНОСТИ (River Check) ===
-- Определяем, находится ли юнит в реке, проверяя Z-координату земли.
function elder_titan_innate_water_debuff:IsUnitInRiver(unit)
    local vOrigin = unit:GetAbsOrigin()
    local fGroundHeight = GridNav:GetGroundHeight(vOrigin)
    
    -- Река обычно имеет Z-координату значительно ниже 0. 
    -- Используем порог -100 как стандартное значение для рек на карте Dota 2.
    if fGroundHeight < -100 then
        return true
    end
    
    return false
end