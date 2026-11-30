-- items/ability_scroll.lua
print("🔄 Loading ability_scroll.lua...")

-- Основная функция замены способности
function OnScrollUsed(event)
    print("🎯 === OnScrollUsed CALLED ===")
    
    local caster = event.caster
    local ability = event.ability
    
    if not caster or not ability then
        print("❌ No caster or ability")
        return false
    end
    
    print("✅ Caster found: " .. caster:GetUnitName())
    
    -- Ищем способность wisp_relocate
    local relocate_ability = caster:FindAbilityByName("wisp_relocate")
    
    if not relocate_ability then
        print("❌ wisp_relocate not found!")
        -- Показываем все способности героя для отладки
        print("=== ALL ABILITIES ===")
        for i = 0, 15 do
            local abil = caster:GetAbilityByIndex(i)
            if abil and abil:GetAbilityName() ~= "" then
                print(i .. ": " .. abil:GetAbilityName() .. " (Level: " .. abil:GetLevel() .. ")")
            end
        end
        return false
    end
    
    print("✅ Found wisp_relocate! Level: " .. relocate_ability:GetLevel())
    
    -- Сохраняем уровень текущей способности
    local old_level = relocate_ability:GetLevel()
    
    -- Удаляем старую способность
    caster:RemoveAbility("wisp_relocate")
    print("✅ Removed wisp_relocate")
    
    -- Ждем немного перед добавлением новой способности
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("add_new_ability"), function()
        -- Добавляем новую способность
        local new_ability = caster:AddAbility("mars_arena_of_blood")
        
        if new_ability then
            new_ability:SetLevel(old_level)
            print("✅ Added mars_arena_of_blood at level " .. old_level)
            
            -- Визуальные эффекты
            EmitSoundOn("DOTA_Item.RefresherOrb.Activate", caster)
            local particle = ParticleManager:CreateParticle("particles/items2_fx/refresher.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
            ParticleManager:ReleaseParticleIndex(particle)
            
            -- Сообщение в чат которое точно работает
            GameRules:SendCustomMessage("<font color='#00FF00'>✨ Io's Relocate has been transformed into Sonic Wave!</font>", 0, 0)
            
            -- Лечение для визуального подтверждения
            caster:Heal(100, ability)
            
        else
            print("❌ Failed to add mars_arena_of_blood")
            GameRules:SendCustomMessage("<font color='#FF0000'>❌ Failed to transform ability!</font>", 0, 0)
        end
        
        return nil
    end, 0.1)
    
    -- Удаляем предмет
    if ability:GetCurrentCharges() > 1 then
        ability:SetCurrentCharges(ability:GetCurrentCharges() - 1)
        print("✅ Charges reduced")
    else
        caster:RemoveItem(ability)
        print("✅ Item removed")
    end
    
    return true
end

-- Класс для предмета
if item_scroll_of_cardinal_rebirth == nil then
    item_scroll_of_cardinal_rebirth = class({})
end

function item_scroll_of_cardinal_rebirth:OnSpellStart()
    print("⚡ === item_scroll_of_cardinal_rebirth:OnSpellStart ===")
    
    local caster = self:GetCaster()
    if not caster then return end
    
    -- Вызываем основную функцию
    OnScrollUsed({caster = caster, ability = self})
end

print("✅ ability_scroll.lua loaded successfully")