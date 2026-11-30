LinkLuaModifier("modifier_midorima_exhaust", "heroes/midorima/modifier_midorima_exhaust", LUA_MODIFIER_MOTION_NONE)
modifier_midorima_exhaust = class({})

------------------------------------------------------------------------------
-- СВОЙСТВА МОДИФИКАТОРА
------------------------------------------------------------------------------
function modifier_midorima_exhaust:IsHidden() return false end
function modifier_midorima_exhaust:IsDebuff() return true end
function modifier_midorima_exhaust:IsPurgable() return false end
function modifier_midorima_exhaust:RemoveOnDeath() return true end

------------------------------------------------------------------------------
-- ТЕКСТ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:GetTexture()
    return "midorima_exhaust"
end

------------------------------------------------------------------------------
-- ОСНОВНАЯ ФУНКЦИЯ СОЗДАНИЯ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:OnCreated(params)
    if IsServer() then
        local stacks = tonumber(params.stacks) or 1
        self:SetStackCount(stacks)
        self.stacks = stacks
        self.created_time = GameRules:GetGameTime()
        self.is_processing_damage = false
        
        local parent = self:GetParent()
        if parent then
            local facet_id = parent:GetHeroFacetID()
            self.is_reach_stars = (facet_id == 2)
            
            if self.is_reach_stars then
                self:StartIntervalThink(1.0)
            end
        end
    end
end

------------------------------------------------------------------------------
-- ОСТАВШЕЕСЯ ВРЕМЯ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:GetRemainingTime()
    if not self.created_time then return 0 end
    local elapsed = GameRules:GetGameTime() - self.created_time
    return math.max(0, 10 - elapsed)
end

------------------------------------------------------------------------------
-- ПРОВЕРКА СОЮЗНИКОВ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:OnIntervalThink()
    if IsServer() and self.is_reach_stars then
        local parent = self:GetParent()
        if not parent then return end
        
        local allies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            250,
            DOTA_UNIT_TARGET_TEAM_FRIENDLY,
            DOTA_UNIT_TARGET_HERO,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        
        local nearby_allies = {}
        for _, ally in ipairs(allies) do
            if ally ~= parent then
                table.insert(nearby_allies, ally)
            end
        end
        
        if #nearby_allies > 0 then
            self.nearest_ally = nearby_allies[1]
            
            self.atsushi = nil
            for _, ally in ipairs(nearby_allies) do
                if ally:GetUnitName() == "npc_dota_hero_murasakibara" then
                    self.atsushi = ally
                    break
                end
            end
        else
            self.nearest_ally = nil
            self.atsushi = nil
        end
    end
end

------------------------------------------------------------------------------
-- ОБЪЯВЛЯЕМ ФУНКЦИИ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

------------------------------------------------------------------------------
-- ========== ВАЖНО: ФУНКЦИЯ DAMAGESPLIT ==========
------------------------------------------------------------------------------
function modifier_midorima_exhaust:DamageSplit(damage, damage_type, attacker)
    print("[ИСТОЩЕНИЕ] DamageSplit вызван! damage: " .. damage)
    
    local parent = self:GetParent()
    if not parent then return damage end
    
    -- Если есть Ацуши
    if self.atsushi and self.atsushi:IsAlive() then
        print("[ИСТОЩЕНИЕ] Ацуши забирает урон")
        
        -- Наносим урон Ацуши
        ApplyDamage({
            victim = self.atsushi,
            attacker = attacker or parent,
            damage = damage,
            damage_type = damage_type or DAMAGE_TYPE_PHYSICAL,
            ability = nil
        })
        
        -- Эффект
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_guardian_angel_cast.vpcf", PATTACH_OVERHEAD_FOLLOW, self.atsushi)
        ParticleManager:ReleaseParticleIndex(pfx)
        
        return 0
    
    -- Если есть союзник
    elseif self.nearest_ally and self.nearest_ally:IsAlive() then
        local half_damage = damage / 2
        print("[ИСТОЩЕНИЕ] Деление урона с " .. self.nearest_ally:GetUnitName())
        
        -- Наносим половину союзнику
        ApplyDamage({
            victim = self.nearest_ally,
            attacker = attacker or parent,
            damage = half_damage,
            damage_type = damage_type or DAMAGE_TYPE_PHYSICAL,
            ability = nil
        })
        
        -- Эффект
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_abaddon/abaddon_borrowed_time.vpcf", PATTACH_POINT_FOLLOW, parent)
        ParticleManager:SetParticleControl(pfx, 1, self.nearest_ally:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(pfx)
        
        return half_damage
    end
    
    return damage
end

------------------------------------------------------------------------------
-- ОБРАБОТЧИК ПОЛУЧЕНИЯ УРОНА
------------------------------------------------------------------------------
function modifier_midorima_exhaust:OnTakeDamage(params)
    if not IsServer() then return end
    
    local parent = self:GetParent()
    if params.unit ~= parent then return end
    if not self.is_reach_stars then return end
    if self.is_processing_damage then return end
    
    self.is_processing_damage = true
    
    local attacker = params.attacker
    local original_damage = params.damage
    local damage_type = params.damage_type
    
    print("[ИСТОЩЕНИЕ] Получен урон: " .. original_damage)
    
    local new_damage = self:DamageSplit(original_damage, damage_type, attacker)
    
    if new_damage ~= original_damage then
        -- Отменяем старый урон
        parent:SetHealth(parent:GetHealth() + original_damage)
        
        -- Наносим новый урон, если нужно
        if new_damage > 0 then
            ApplyDamage({
                victim = parent,
                attacker = attacker,
                damage = new_damage,
                damage_type = damage_type,
                ability = nil
            })
        end
    end
    
    self.is_processing_damage = false
end

------------------------------------------------------------------------------
-- ХАРАКТЕРИСТИКИ
------------------------------------------------------------------------------
function modifier_midorima_exhaust:GetModifierMoveSpeedBonus_Percentage()
    local stacks = self:GetStackCount()
    return -30 - (stacks * 5)
end

function modifier_midorima_exhaust:GetModifierAttackSpeedBonus_Constant()
    local stacks = self:GetStackCount()
    return -100 - (stacks * 20)
end

function modifier_midorima_exhaust:GetModifierIncomingDamagePercentage()
    local stacks = self:GetStackCount()
    return 30 + (stacks * 5)
end

function modifier_midorima_exhaust:GetModifierBaseDamageOutgoing_Percentage()
    local stacks = self:GetStackCount()
    return -30 - (stacks * 5)
end