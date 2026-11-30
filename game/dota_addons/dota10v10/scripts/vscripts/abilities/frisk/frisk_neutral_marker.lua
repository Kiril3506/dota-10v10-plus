frisk_neutral_marker = class({})
-- Регистрируем модификатор
LinkLuaModifier("modifier_frisk_neutral_hidden", "abilities/frisk/frisk_neutral_marker.lua", LUA_MODIFIER_MOTION_NONE)

-- Автоматически качаем способность на 1 уровень при создании героя, 
-- чтобы она сразу была на панели, а не требовала очко прокачки
if IsServer() then
    function frisk_neutral_marker:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function frisk_neutral_marker:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

-- ПРОВЕРКА НА ВОЗМОЖНОСТЬ НАЖАТИЯ (Делает скилл серым/активным)
function frisk_neutral_marker:CastFilterResult()
    if not IsServer() then return UF_SUCCESS end
    
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then return UF_FAIL_CUSTOM end

    -- 1. Если уже выбран другой путь (Геноцид или Пацифист) — блокируем
    if caster:HasModifier("modifier_genocide") or caster:HasModifier("modifier_pacifist") then
        self.custom_cast_error = "#dota_hud_error_cant_cast_already_chosen" -- Ошибка в кастомном стиле
        return UF_FAIL_CUSTOM
    end

    -- 2. Если НЕТ шарда — блокируем (кнопка серая)
    if not caster:HasModifier("modifier_item_aghanims_shard") then
        self.custom_cast_error = "Недоступно без Aghanims Shard"
        return UF_FAIL_CUSTOM
    end

    return UF_SUCCESS
end

-- Текст ошибки, который пишется на экране, если нажать на серую кнопку
function frisk_neutral_marker:GetCustomCastError()
    return self.custom_cast_error or "#dota_hud_error_ability_inactive"
end

function frisk_neutral_marker:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()

    -- Проверяем, нет ли уже этого модификатора
    if not caster:HasModifier("modifier_frisk_neutral_hidden") then
        caster:AddNewModifier(caster, self, "modifier_frisk_neutral_hidden", {})
        
        caster:EmitSound("Hero_Antimage.Blink_out")
        print("Нейтральный модификатор активирован!")
    end
end

--------------------------------------------------------------------------------
-- СКРЫТЫЙ МОДИФИКАТОР
--------------------------------------------------------------------------------
modifier_frisk_neutral_hidden = class({})

function modifier_frisk_neutral_hidden:IsHidden() return false end 
function modifier_frisk_neutral_hidden:IsPurgable() return false end 
function modifier_frisk_neutral_hidden:RemoveOnDeath() return false end 
function modifier_frisk_neutral_hidden:AllowIllusionDuplicate() return true end

function modifier_frisk_neutral_hidden:OnCreated()
    if not IsServer() then return end
    print("Модификатор создан в памяти.")
end