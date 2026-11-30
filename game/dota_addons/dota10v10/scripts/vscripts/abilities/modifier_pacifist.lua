modifier_pacifist = class({})

function modifier_pacifist:IsHidden() return false end
function modifier_pacifist:IsPurgable() return false end
function modifier_pacifist:RemoveOnDeath() return false end

--------------------------------------------------------------------------------
-- ИНИЦИАЛИЗАЦИЯ
--------------------------------------------------------------------------------
function modifier_pacifist:OnCreated()
    -- Инициализируем переменные сразу для корректной работы условий

    if not IsServer() then return end
    local parent = self:GetParent()

    -- Проверка на нейтральный путь
    if parent:HasModifier("modifier_frisk_neutral_hidden") then
        if not parent.bGenocideBlockedMessageSent then
            print("Пацифист заблокирован нейтральным путем!")
            parent.bGenocideBlockedMessageSent = true 
        end
        self:Destroy() 
        return 
    end

    parent.bGenocideBlockedMessageSent = false

    -- Таблица замен способностей
    self.skills_table = {
        ["frisk_stick"] = "frisk_mercy",
        ["frisk_check"] = "frisk_save",
        ["frisk_encourage"] = "frisk_toriel_pie", 
        ["frisk_load"] = "frisk_seven_souls",
        ["frisk_pacifist_trigger"] = "frisk_pacifist_ultimate_upgrade",
        ["frisk_neutral_marker"] = "generic_hidden"
    }

    print("Путь Пацифиста выбран!")

    for old_name, new_name in pairs(self.skills_table) do
        local old_abl = parent:FindAbilityByName(old_name)
        if old_abl then
            local old_level = old_abl:GetLevel()
            local new_abl = parent:FindAbilityByName(new_name)
            if not new_abl then new_abl = parent:AddAbility(new_name) end
            if new_abl then
                new_abl:SetLevel(old_level)
                old_abl:SetHidden(true)
                new_abl:SetHidden(false)
                parent:SwapAbilities(old_name, new_name, false, true)
            end
        end
    end

    -- Визуальные эффекты
    parent:EmitSound("Hero_Chen.HandOfGod")
    local p = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:ReleaseParticleIndex(p)

    -- ЗАПУСК ТАЙМЕРА ПРОВЕРКИ ТРУ ПАЦИФИСТА
    self:StartIntervalThink(1.0)
end

function modifier_pacifist:OnRefresh()
    if not IsServer() then return end
    self:StartIntervalThink(1.0) -- Перезапуск при обновлении скриптов
end

--------------------------------------------------------------------------------
-- РЕГИСТРАЦИЯ СОБЫТИЙ И БОНУСОВ
--------------------------------------------------------------------------------
function modifier_pacifist:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_HEALTH_GAINED,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE,
    }
end

function modifier_pacifist:GetModifierTotalDamageOutgoing_Percentage()
    return -35
end