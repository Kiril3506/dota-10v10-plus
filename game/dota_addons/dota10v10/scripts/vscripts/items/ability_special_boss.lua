item_scroll_of_cardinal_rebirth = class({})

function item_scroll_of_cardinal_rebirth:OnSpellStart()
    print("=== Scroll of Cardinal Rebirth Activated ===")
    
    local caster = self:GetCaster()
    
    if not caster then
        print("ERROR: Caster is nil")
        return
    end
    
    print("Caster: " .. caster:GetUnitName())
    
    -- Находим способность Io ульт (Relocate)
    local old_ability = caster:FindAbilityByName("wisp_relocate")
    
    if not old_ability then
        print("ERROR: Ability wisp_relocate not found")
        self:RefundManaCost()
        return
    end
    
    print("Found old ability: " .. old_ability:GetName())
    print("Ability level: " .. old_ability:GetLevel())
    
    -- Получаем уровень текущей способности
    local ability_level = old_ability:GetLevel()
    
    -- Удаляем старую способность
    caster:RemoveAbility("wisp_relocate")
    print("Old ability removed")
    
    -- Даем время на удаление
    Timers:CreateTimer(0.1, function()
        -- Добавляем новую способность
        local new_ability = caster:AddAbility("mars_arena_of_blood")
        
        if new_ability then
            new_ability:SetLevel(ability_level)
            print("New ability added: " .. new_ability:GetName() .. " at level " .. ability_level)
            
            -- Воспроизводим эффекты
            self:PlayEffects()
        else
            print("ERROR: Failed to add new ability")
        end
    end)
    
    -- Уничтожаем предмет после использования
    Timers:CreateTimer(0.2, function()
        if not self:IsNull() then
            if self:GetCurrentCharges() > 1 then
                self:SetCurrentCharges(self:GetCurrentCharges() - 1)
                print("Charges reduced to: " .. self:GetCurrentCharges())
            else
                caster:RemoveItem(self)
                print("Item removed from inventory")
            end
        end
    end)
end

function item_scroll_of_cardinal_rebirth:PlayEffects()
    local sound_cast = "DOTA_Item.RefresherOrb.Activate"
    local particle_cast = "particles/items2_fx/refresher.vpcf"
    
    -- Звуковой эффект
    EmitSoundOn(sound_cast, self:GetCaster())
    print("Sound effect played")
    
    -- Particle эффект
    local particle = ParticleManager:CreateParticle(particle_cast, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:ReleaseParticleIndex(particle)
    print("Particle effect played")
end

function item_scroll_of_cardinal_rebirth:GetAbilityTextureName()
    return "item_refresher"
end

function item_scroll_of_cardinal_rebirth:IsRefreshable()
    return false
end

function item_scroll_of_cardinal_rebirth:ProcsMagicStick()
    return false
end