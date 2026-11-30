LinkLuaModifier("modifier_midorima_exhaust", "heroes/midorima/modifier_midorima_exhaust", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_scepter_vision", "heroes/midorima/midorima_imperial_shot", LUA_MODIFIER_MOTION_NONE)

midorima_imperial_shot = class({})

-- Максимальное время каста (10 секунд)
local MAX_CAST_TIME = 10

------------------------------------------------------------------------------
-- ДИНАМИЧЕСКОЕ ВРЕМЯ КАСТА
------------------------------------------------------------------------------
function midorima_imperial_shot:GetCastPoint()
    if IsServer() then
        local caster = self:GetCaster()
        local target_loc = self:GetCursorPosition()
        local distance = (target_loc - caster:GetAbsOrigin()):Length2D()
        
        -- Проверка потока
        if caster:HasModifier("modifier_midorima_zone") or 
           caster:HasModifier("modifier_midorima_zone_akashi") then
            return 0
        end
        
        if caster:HasModifier("modifier_akashi_zone_buff") then
            return 0
        end
        
        local cast_time = math.min(MAX_CAST_TIME, 0.5 + (distance / 1000))
        return cast_time
    end
    return 0.5
end

------------------------------------------------------------------------------
-- НАЧАЛО КАНАЛИРОВАНИЯ
------------------------------------------------------------------------------
function midorima_imperial_shot:OnChannelThink(flInterval)
    if IsServer() then
        local caster = self:GetCaster()
        
        -- АГАНИМ: ОБЗОР ВО ВРЕМЯ КАНАЛИРОВАНИЯ
        if caster:HasScepter() and not self.vision_active then
            local point = self:GetCursorPosition()
            
            self.vision_thinker = CreateModifierThinker(
                caster,
                self,
                "modifier_midorima_scepter_vision_thinker",
                {duration = MAX_CAST_TIME + 2},
                point,
                caster:GetTeamNumber(),
                false
            )
            
            self.vision_active = true
            self.vision_point = point
            
            print("[АГАНИМ] Обзор активирован")
            
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_remote_mine_launch.vpcf", PATTACH_WORLDORIGIN, nil)
            ParticleManager:SetParticleControl(pfx, 0, point)
            ParticleManager:SetParticleControl(pfx, 1, Vector(800, 0, 0))
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end

------------------------------------------------------------------------------
-- ПРОВЕРКА ТАЛАНТОВ 25 УРОВНЯ
------------------------------------------------------------------------------
function midorima_imperial_shot:HasPureDamageTalent(caster)
    -- Проверяем талант special_bonus_unique_midorima_7 (ульт наносит чистый урон)
    local talent = caster:FindAbilityByName("special_bonus_unique_midorima_7")
    return talent and talent:GetLevel() > 0
end

function midorima_imperial_shot:HasPierceBkbTalent(caster)
    -- Проверяем талант special_bonus_unique_midorima_8 (ульт пробивает BKB)
    local talent = caster:FindAbilityByName("special_bonus_unique_midorima_8")
    return talent and talent:GetLevel() > 0
end

------------------------------------------------------------------------------
-- НАЧАЛО ПРИМЕНЕНИЯ
------------------------------------------------------------------------------
function midorima_imperial_shot:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local ability = self
    
    -- Проверка талантов 25 уровня
    local has_pure_damage = self:HasPureDamageTalent(caster)
    local has_pierce_bkb = self:HasPierceBkbTalent(caster)
    
    print("[УЛЬТ] Таланты: чистый урон=" .. tostring(has_pure_damage) .. ", пробитие BKB=" .. tostring(has_pierce_bkb))

    -- Проверка потока
    local is_in_zone = caster:HasModifier("modifier_midorima_zone") or 
                       caster:HasModifier("modifier_midorima_zone_akashi")
    
    if is_in_zone then
        self:CreateInstantUltimateEffect(point, has_pure_damage, has_pierce_bkb)
        return
    end
    
    -- Проверка гороскопа на смещение
    local horoscope = caster:FindModifierByName("modifier_midorima_horoscope")
    if horoscope then
        local rank = horoscope:GetStackCount()
        local has_talisman = horoscope:HasTalisman()
        
        if rank >= 10 and rank <= 12 and not has_talisman then
            if RandomInt(1, 100) <= 40 then
                local angle = RandomFloat(0, 2 * math.pi)
                local distance = RandomFloat(500, 600)
                local offset = Vector(math.cos(angle) * distance, math.sin(angle) * distance, 0)
                
                local original_point = point
                point = point + offset
                
                local misfire_pfx = ParticleManager:CreateParticle("particles/econ/items/techies/techies_arcana/techies_arcana_ambient_v2.vpcf", PATTACH_WORLDORIGIN, nil)
                ParticleManager:SetParticleControl(misfire_pfx, 0, original_point)
                ParticleManager:ReleaseParticleIndex(misfire_pfx)
                
                caster:EmitSound("Techies.LandMine.Detonate")
            end
        end
    end
    
    -- Получаем значения скилла
    local radius = self:GetSpecialValueFor("radius")
    local base_damage = self:GetSpecialValueFor("damage")
    local dist_bonus_pct = self:GetSpecialValueFor("dist_bonus_pct")
    local base_delay = self:GetSpecialValueFor("base_delay")
    
    -- Расстояние до цели
    local distance = (point - caster:GetAbsOrigin()):Length2D()
    
    if caster:HasModifier("modifier_akashi_zone_buff") then
        base_delay = 0.1
    end
    
    --------------------------------------------------------------------------
    -- 1. ЭФФЕКТ ПРЕДУПРЕЖДЕНИЯ НА ЗЕМЛЕ
    --------------------------------------------------------------------------
    local launch_pfx = ParticleManager:CreateParticle(
        "particles/econ/items/invoker/invoker_apex/invoker_sun_strike_team_blastup_immortal1.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(launch_pfx, 0, point)
    ParticleManager:SetParticleControl(launch_pfx, 1, Vector(radius, 0, 0))
    
    caster:EmitSound("midorima_imperial_shot")
    
    --------------------------------------------------------------------------
    -- 2. ОСЛАБЛЕНИЕ МИДОРИМЫ
    --------------------------------------------------------------------------
    local exhaustion_stacks = math.floor(distance / 500)
    exhaustion_stacks = math.min(10, exhaustion_stacks)
    
    caster:AddNewModifier(
        caster,
        ability,
        "modifier_midorima_exhaust",
        {
            duration = 10,
            stacks = exhaustion_stacks
        }
    )
    
    --------------------------------------------------------------------------
    -- 3. ТАЙМЕР ВЗРЫВА
    --------------------------------------------------------------------------
    Timers:CreateTimer(base_delay, function()
        -- Удаляем предупреждение
        ParticleManager:DestroyParticle(launch_pfx, false)
        ParticleManager:ReleaseParticleIndex(launch_pfx)
        
        -- Находим врагов в радиусе
        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(),
            point,
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        
        -- Эффекты удара
        local blast_pfx = ParticleManager:CreateParticle(
            "particles/econ/items/lina/lina_ti7/lina_spell_light_strike_array_ti7_gold_impact_sparks.vpcf",
            PATTACH_WORLDORIGIN,
            nil
        )
        ParticleManager:SetParticleControl(blast_pfx, 0, point)
        ParticleManager:SetParticleControl(blast_pfx, 1, Vector(radius, 0, 0))
        ParticleManager:ReleaseParticleIndex(blast_pfx)
        
        local exp_pfx = ParticleManager:CreateParticle(
            "particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf",
            PATTACH_WORLDORIGIN,
            nil
        )
        ParticleManager:SetParticleControl(exp_pfx, 0, point)
        ParticleManager:ReleaseParticleIndex(exp_pfx)
        
        -- Расчет урона
        local multiplier = (distance / 500) * (dist_bonus_pct / 100)
        local final_damage = base_damage * (1 + multiplier)
        
        -- Флаг для отслеживания, попал ли ульт по герою
        local hit_hero = false
        
        -- Наносим урон с учетом талантов
        for _, enemy in ipairs(enemies) do
            -- Определяем базовый тип урона
            local damage_type = DAMAGE_TYPE_MAGICAL
            if has_pure_damage then 
                damage_type = DAMAGE_TYPE_PURE
            end
            
            -- Флаги урона
            local damage_flags = 0
            
            -- === ВАЖНО: Если есть талант на пробитие BKB ===
            if has_pierce_bkb then
                -- Проверяем, под BKB ли враг
                if enemy:IsMagicImmune() then
                    print("[УЛЬТ] Враг под BKB, но талант пробивает!")
                    
                    -- Для чистого урона под BKB используем специальный подход
                    if has_pure_damage then
                        -- Наносим урон напрямую через SetHealth (обходит все защиты)
                        local new_health = enemy:GetHealth() - final_damage
                        if new_health < 0 then new_health = 0 end
                        enemy:SetHealth(new_health)
                        
                        -- Проверка на смерть
                        if new_health <= 0 then
                            enemy:Kill(nil, caster)
                        end
                        
                        -- Эффект пробития
                        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_doom_bringer/doom_bringer_doom.vpcf", PATTACH_OVERHEAD_FOLLOW, enemy)
                        ParticleManager:ReleaseParticleIndex(pfx)
                    else
                        -- Для магического урона под BKB используем флаг
                        damage_flags = DOTA_DAMAGE_FLAG_IGNORES_MAGIC_IMMUNE
                        
                        ApplyDamage({
                            victim = enemy,
                            attacker = caster,
                            damage = final_damage,
                            damage_type = damage_type,
                            ability = ability,
                            damage_flags = damage_flags
                        })
                    end
                else
                    -- Враг не под BKB, обычный урон
                    ApplyDamage({
                        victim = enemy,
                        attacker = caster,
                        damage = final_damage,
                        damage_type = damage_type,
                        ability = ability
                    })
                end
            else
                -- Нет таланта на пробитие, обычный урон
                ApplyDamage({
                    victim = enemy,
                    attacker = caster,
                    damage = final_damage,
                    damage_type = damage_type,
                    ability = ability
                })
            end
            
            enemy:EmitSound("midorima_imperial_shot_impact")
            
            if enemy:IsHero() then
                hit_hero = true
            end
        end
        
        -- АГАНИМ: Сокращение перезарядки
        local has_scepter = caster:HasScepter()
        if has_scepter and hit_hero then
            local cooldown = ability:GetCooldownTimeRemaining()
            local new_cooldown = math.max(0, cooldown - 30)
            
            if new_cooldown <= 0 then
                ability:EndCooldown()
            else
                ability:EndCooldown()
                ability:StartCooldown(new_cooldown)
            end
            
            print("[АГАНИМ] Попадание по герою! Перезарядка сокращена")
            
            caster:EmitSound("DOTA_Item.Refresher.Activate")
            
            local refresh_pfx = ParticleManager:CreateParticle("particles/items_fx/refresher.vpcf", PATTACH_OVERHEAD_FOLLOW, caster)
            ParticleManager:ReleaseParticleIndex(refresh_pfx)
        end
        
        return nil
    end)
end

------------------------------------------------------------------------------
-- МГНОВЕННЫЙ ЭФФЕКТ УЛЬТА В ПОТОКЕ
------------------------------------------------------------------------------
function midorima_imperial_shot:CreateInstantUltimateEffect(point, has_pure_damage, has_pierce_bkb)
    local caster = self:GetCaster()
    local ability = self
    local radius = self:GetSpecialValueFor("radius")
    local base_damage = self:GetSpecialValueFor("damage")
    local dist_bonus_pct = self:GetSpecialValueFor("dist_bonus_pct")
    local distance = (point - caster:GetAbsOrigin()):Length2D()
    local has_scepter = caster:HasScepter()
    
    -- Эффект удара сразу
    local blast_pfx = ParticleManager:CreateParticle(
        "particles/econ/items/lina/lina_ti7/lina_spell_light_strike_array_ti7_gold_impact_sparks.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(blast_pfx, 0, point)
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(blast_pfx)
    
    local exp_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf",
        PATTACH_WORLDORIGIN,
        nil
    )
    ParticleManager:SetParticleControl(exp_pfx, 0, point)
    ParticleManager:ReleaseParticleIndex(exp_pfx)
    
    caster:EmitSound("midorima_imperial_shot")
    
    -- Урон
    local multiplier = (distance / 500) * (dist_bonus_pct / 100)
    local final_damage = base_damage * (1 + multiplier)
    
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        point,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    
    local hit_hero = false
    
    -- Наносим урон с учетом талантов
    for _, enemy in ipairs(enemies) do
        -- Определяем базовый тип урона
        local damage_type = DAMAGE_TYPE_MAGICAL
        if has_pure_damage then
            damage_type = DAMAGE_TYPE_PURE
        end
        
        -- Флаги урона
        local damage_flags = 0
        
        -- === ВАЖНО: Если есть талант на пробитие BKB ===
        if has_pierce_bkb then
            -- Проверяем, под BKB ли враг
            if enemy:IsMagicImmune() then
                print("[УЛЬТ] Враг под BKB, но талант пробивает!")
                
                -- Для чистого урона под BKB используем специальный подход
                if has_pure_damage then
                    -- Наносим урон напрямую через SetHealth (обходит все защиты)
                    local new_health = enemy:GetHealth() - final_damage
                    if new_health < 0 then new_health = 0 end
                    enemy:SetHealth(new_health)
                    
                    -- Проверка на смерть
                    if new_health <= 0 then
                        enemy:Kill(nil, caster)
                    end
                    
                    -- Эффект пробития
                    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_doom_bringer/doom_bringer_doom.vpcf", PATTACH_OVERHEAD_FOLLOW, enemy)
                    ParticleManager:ReleaseParticleIndex(pfx)
                else
                    -- Для магического урона под BKB используем флаг
                    damage_flags = DOTA_DAMAGE_FLAG_IGNORES_MAGIC_IMMUNE
                    
                    ApplyDamage({
                        victim = enemy,
                        attacker = caster,
                        damage = final_damage,
                        damage_type = damage_type,
                        ability = ability,
                        damage_flags = damage_flags
                    })
                end
            else
                -- Враг не под BKB, обычный урон
                ApplyDamage({
                    victim = enemy,
                    attacker = caster,
                    damage = final_damage,
                    damage_type = damage_type,
                    ability = ability
                })
            end
        else
            -- Нет таланта на пробитие, обычный урон
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = final_damage,
                damage_type = damage_type,
                ability = ability
            })
        end
        
        enemy:EmitSound("midorima_imperial_shot_impact")
        
        if enemy:IsHero() then
            hit_hero = true
        end
    end
    
    -- Аганим: сокращение перезарядки
    if has_scepter and hit_hero then
        local cooldown = ability:GetCooldownTimeRemaining()
        local new_cooldown = math.max(0, cooldown - 30)
        
        if new_cooldown <= 0 then
            ability:EndCooldown()
        else
            ability:EndCooldown()
            ability:StartCooldown(new_cooldown)
        end
        
        caster:EmitSound("DOTA_Item.Refresher.Activate")
        
        local refresh_pfx = ParticleManager:CreateParticle("particles/items_fx/refresher.vpcf", PATTACH_OVERHEAD_FOLLOW, caster)
        ParticleManager:ReleaseParticleIndex(refresh_pfx)
    end
end

------------------------------------------------------------------------------
-- ПРЕРЫВАНИЕ КАНАЛИРОВАНИЯ
------------------------------------------------------------------------------
function midorima_imperial_shot:OnChannelFinish(bInterrupted)
    if IsServer() then
        local caster = self:GetCaster()
        
        if bInterrupted then
            caster:EmitSound("midorima_shot_fail")
            print("[УЛЬТ] Каст ПРЕРВАН")
            
            if self.vision_thinker and self.vision_thinker:IsNull() == false then
                self.vision_thinker:RemoveSelf()
                self.vision_active = false
            end
        else
            print("[УЛЬТ] Каст успешно завершен")
        end
    end
end

------------------------------------------------------------------------------
-- МОДИФИКАТОР ДЛЯ ИСТОЧНИКА ОБЗОРА
------------------------------------------------------------------------------
modifier_midorima_scepter_vision_thinker = class({})

function modifier_midorima_scepter_vision_thinker:IsHidden() return true end
function modifier_midorima_scepter_vision_thinker:IsPurgable() return false end
function modifier_midorima_scepter_vision_thinker:RemoveOnDeath() return true end

function modifier_midorima_scepter_vision_thinker:OnCreated()
    if IsServer() then
        self:GetParent():SetDayTimeVisionRange(800)
        self:GetParent():SetNightTimeVisionRange(800)
        print("[АГАНИМ] Источник обзора создан")
    end
end

function modifier_midorima_scepter_vision_thinker:OnDestroy()
    if IsServer() then
        print("[АГАНИМ] Источник обзора уничтожен")
    end
end