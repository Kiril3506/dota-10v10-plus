-- items/oracle_alternative_scroll.lua
print("🔄 Loading oracle_alternative_scroll.lua...")

function ReplaceOracleWithAlternative(event)
    print("🎯 === REPLACE ORACLE WITH ALTERNATIVE ===")
    
    local caster = event.caster
    local ability = event.ability
    
    if not caster or caster:GetUnitName() ~= "npc_dota_hero_oracle" then
        print("❌ Not Oracle!")
        return false
    end
    
    local playerID = caster:GetPlayerOwnerID()
    local position = caster:GetAbsOrigin()
    local gold = caster:GetGold()
    local level = caster:GetLevel()
    
    print("🔄 Replacing Oracle with Alternative version...")
    
    -- Эффекты перед заменой
    EmitSoundOn("DOTA_Item.RefresherOrb.Activate", caster)
    local particle = ParticleManager:CreateParticle("particles/items2_fx/refresher.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(particle)
    
    -- Удаляем старого героя
    caster:ForceKill(false)
    
    -- Создаем нового героя через 2 секунды
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("create_alternative_oracle"), function()
        local player = PlayerResource:GetPlayer(playerID)
        if player then
            -- Создаем альтернативного Oracle
            local new_hero = PlayerResource:ReplaceHeroWith(playerID, "npc_dota_hero_oracle_alternative", gold, level)
            
            if new_hero then
                -- Телепортируем на старую позицию
                FindClearSpaceForUnit(new_hero, position, true)
                
                -- Сообщение об успехе
                GameRules:SendCustomMessage("✨ Oracle has been transformed into Alternative Version!", 0, 0)
                print("✅ Alternative Oracle created successfully!")
            else
                print("❌ Failed to create alternative Oracle")
                GameRules:SendCustomMessage("❌ Transformation failed!", 0, 0)
            end
        end
        return nil
    end, 2.0)
    
    -- Удаляем предмет
    caster:RemoveItem(ability)
    
    return true
end

-- Безопасная версия без замены героя
function SafeAlternativeActivation(event)
    print("🎯 === SAFE ALTERNATIVE ACTIVATION ===")
    
    local caster = event.caster
    local ability = event.ability
    
    if not caster then
        return false
    end
    
    print("✅ Caster: " .. caster:GetUnitName())
    
    -- Простые эффекты
    EmitSoundOn("DOTA_Item.Hand_Of_Midas", caster)
    
    local particle = ParticleManager:CreateParticle("particles/items_fx/blink_dagger_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(particle)
    
    -- Лечение
    caster:Heal(100, ability)
    
    -- Сообщение
    GameRules:SendCustomMessage("🔮 Alternative Oracle Scroll used! (Safe mode)", 0, 0)
    
    -- Удаляем предмет
    caster:RemoveItem(ability)
    
    print("✅ Safe activation completed")
    return true
end

-- Класс предмета
if item_alternative_oracle_scroll == nil then
    item_alternative_oracle_scroll = class({})
end

function item_alternative_oracle_scroll:OnSpellStart()
    print("⚡ === ITEM USED ===")
    
    local caster = self:GetCaster()
    if not caster then return end
    
    -- Сначала тестируем безопасную версию
    SafeAlternativeActivation({caster = caster, ability = self})
    
    -- Когда безопасная версия работает, раскомментируйте:
    -- if caster:GetUnitName() == "npc_dota_hero_oracle" then
    --     ReplaceOracleWithAlternative({caster = caster, ability = self})
    -- end
end

print("✅ oracle_alternative_scroll.lua loaded successfully")