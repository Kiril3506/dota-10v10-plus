modifier_genocide = class({})
modifier_genocide_complited = class({})

--------------------------------------------------------------------------------
-- ГЕНОЦИД (СМЕНА СПОСОБНОСТЕЙ)
--------------------------------------------------------------------------------
function modifier_genocide:IsHidden() return false end
function modifier_genocide:IsPurgable() return false end
function modifier_genocide:RemoveOnDeath() return false end

function modifier_genocide:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()

    if parent:HasModifier("modifier_pacifist") then
        print("Геноцид невозможен: выбран путь Пацифиста!")
        self:Destroy() -- Удаляем модификатор геноцида
        return 
    end
    if parent:HasModifier("modifier_frisk_neutral_hidden") then
        if not parent.bGenocideBlockedMessageSent then
            print("Геноцид заблокирован нейтральным путем!")
            parent.bGenocideBlockedMessageSent = true 
        end
        
        self:Destroy() 
        return 
    end

    parent.bGenocideBlockedMessageSent = false

    -- Таблица замен: ["старый_скилл"] = "новый_скилл"
    -- УБЕДИСЬ, ЧТО ЭТИ НАЗВАНИЯ СОВПАДАЮТ С ТВОИМ NPC_ABILITIES_CUSTOM.TXT
    self.skills_table = {
        ["frisk_stick"] = "little_devil",
        ["frisk_check"] = "silent_kill",
        ["frisk_encourage"] = "rip_and_tear",
        ["frisk_load"] = "chara_ultimate",
        ["frisk_pacifist_trigger"] = "chara_d",
        ["frisk_neutral_marker"] = "chara_death_sight"
    }
    print("Скилли заменени!")

    for old_name, new_name in pairs(self.skills_table) do
        local old_abl = parent:FindAbilityByName(old_name)
        
        if old_abl then
            local old_level = old_abl:GetLevel()
            
            -- Проверяем, есть ли уже этот скилл, если нет - добавляем
            local new_abl = parent:FindAbilityByName(new_name)
            if not new_abl then
                new_abl = parent:AddAbility(new_name)
            end

            if new_abl then
                new_abl:SetLevel(old_level)
                -- Скрываем старый, показываем новый
                old_abl:SetHidden(true)
                new_abl:SetHidden(false)
                
                -- Если SwapAbilities не сработал, этот метод точно заменит иконку
                parent:SwapAbilities(old_name, new_name, false, true)
            end
        else
            print("ОШИБКА: Не нашли старый скилл: " .. old_name)
        end
    end

    parent:EmitSound("chara.idea")
    
    -- Разбагиваем застревание, если оно было
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
end

function modifier_genocide:CheckState()
    -- Оставляем ТОЛЬКО возможность бить своих. 
    -- НИКАКИХ MODIFIER_STATE_STUNNED или ROOTED тут быть не должно!
    local state = {}
    if _G.MODIFIER_STATE_CAN_ATTACK_ALLIES then
        state[_G.MODIFIER_STATE_CAN_ATTACK_ALLIES] = true
    end
    return state
end

function modifier_genocide:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
    }
end

function modifier_genocide:GetModifierBonusStats_Agility()
    return 30
end

--------------------------------------------------------------------------------
-- ЗАВЕРШЕННЫЙ ГЕНОЦИД (МОДЕЛЬ ЧАРЫ)
--------------------------------------------------------------------------------
function modifier_genocide_complited:IsHidden() return false end
function modifier_genocide_complited:RemoveOnDeath() return false end

function modifier_genocide_complited:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MODEL_CHANGE,
        MODIFIER_PROPERTY_MODEL_SCALE,
    }
end

function modifier_genocide_complited:GetModifierModelChange()
    return "models/chara/chara.vmdl"
end

function modifier_genocide_complited:GetModifierModelScale()
    return 20
end