midorima_high_arc_shot = class({})

function midorima_high_arc_shot:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/midorima_high_arc_shot.vsndevts", ctx)
    PrecacheResource("particle", "particles/econ/items/invoker/invoker_apex/invoker_sun_strike_team_blastup_immortal1.vpcf", ctx)
    PrecacheResource("particle", "particles/econ/items/techies/techies_arcana/techies_arcana_ambient_v2.vpcf", ctx)
    PrecacheResource("particle", "particles/econ/items/lina/lina_ti7/lina_spell_light_strike_array_ti7_gold_impact_sparks.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_enigma/enigma_blackhole_pull.vpcf", ctx) -- Для эффекта стягивания
end

-- Динамическое изменение времени подготовки
function midorima_high_arc_shot:GetCastPoint()
    if IsServer() then
        local caster = self:GetCaster()
        local target_loc = self:GetCursorPosition()
        local distance = (target_loc - caster:GetAbsOrigin()):Length2D()
        local extra_cast_point = (distance / 500) * self:GetSpecialValueFor("cast_increase_per_500")
        caster:EmitSound("midorima_high_arc_shot")
        
        -- Проверка потока
        if caster:HasModifier("modifier_midorima_zone") or 
           caster:HasModifier("modifier_midorima_zone_akashi") then
            return 0
        end
        
        if caster:HasModifier("modifier_akashi_zone_buff") then
            return 0
        end
        return 0.5 + extra_cast_point
    end
    return 0.5
end

function midorima_high_arc_shot:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()

    -- Проверка потока
    local is_in_zone = caster:HasModifier("modifier_midorima_zone") or 
                       caster:HasModifier("modifier_midorima_zone_akashi")
    
    if is_in_zone then
        self:CreateImpactEffect(point, true)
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
    
    local radius = self:GetSpecialValueFor("radius") 
    local base_damage = self:GetSpecialValueFor("damage")
    local dist_bonus_pct = self:GetSpecialValueFor("dist_bonus_pct")
    local base_delay = self:GetSpecialValueFor("base_delay")
    
    local distance = (point - caster:GetAbsOrigin()):Length2D()

    if caster:HasModifier("modifier_akashi_zone_buff") then
        base_delay = 0.1
    end

    -- Эффект предупреждения
    local launch_pfx = ParticleManager:CreateParticle("particles/econ/items/invoker/invoker_apex/invoker_sun_strike_team_blastup_immortal1.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(launch_pfx, 0, point) 
    ParticleManager:SetParticleControl(launch_pfx, 1, Vector(radius, 0, 0)) 
    
    

    -- Таймер приземления
    Timers:CreateTimer(base_delay, function()
        ParticleManager:DestroyParticle(launch_pfx, false)
        ParticleManager:ReleaseParticleIndex(launch_pfx)

        self:CreateImpactEffect(point, false)
        
        return nil
    end)
end

-- Функция создания эффекта взрыва (с поддержкой шарда)
function midorima_high_arc_shot:CreateImpactEffect(point, is_instant)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local base_damage = self:GetSpecialValueFor("damage")
    local dist_bonus_pct = self:GetSpecialValueFor("dist_bonus_pct")
    local distance = (point - caster:GetAbsOrigin()):Length2D()
    
    -- Проверка наличия шарда
    local has_shard = caster:HasScepter() or caster:HasModifier("modifier_item_aghanims_shard") -- или своя проверка
    
    -- Проверка истощения
    local has_exhaust = caster:HasModifier("modifier_midorima_exhaust")
    
    -- Увеличение радиуса при истощении (если есть шард)
    local final_radius = radius
    if has_shard and has_exhaust then
        final_radius = radius * 1.5 -- Увеличиваем радиус на 50%
        print("[ШАРД] Радиус увеличен: " .. final_radius)
    end
    
    -- Эффект удара
    local blast_pfx = ParticleManager:CreateParticle("particles/econ/items/lina/lina_ti7/lina_spell_light_strike_array_ti7_gold_impact_sparks.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(blast_pfx, 0, point)
    ParticleManager:SetParticleControl(blast_pfx, 1, Vector(final_radius, 0, 0))
    ParticleManager:ReleaseParticleIndex(blast_pfx)
    
    -- Эффект мины
    local exp_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_land_mine_explode.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(exp_pfx, 0, point)
    ParticleManager:ReleaseParticleIndex(exp_pfx)
    
    -- ЭФФЕКТ СТЯГИВАНИЯ (если есть шард)
    if has_shard then
        local vacuum_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_blackhole_pull.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(vacuum_pfx, 0, point)
        ParticleManager:SetParticleControl(vacuum_pfx, 1, Vector(final_radius, 0, 0))
        ParticleManager:ReleaseParticleIndex(vacuum_pfx)
    end
    
    
    -- Расчет урона
    local multiplier = (distance / 500) * (dist_bonus_pct / 100)
    local final_damage = base_damage * (1 + multiplier)
    
    -- Проверка "Идеального паса" от Акаши
    -- Если бафф прилетел во время каста, увеличиваем итоговый урон в 1.3 раза
    if caster:HasModifier("modifier_perfect_pass_buff") then
        final_damage = final_damage * 1.3
        
        
        -- Визуальный эффект усиленного броска (золотые искры)
        local pass_pfx = ParticleManager:CreateParticle("particles/econ/items/lina/lina_ti7/lina_spell_light_strike_array_ti7_gold_impact_sparks.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(pass_pfx, 0, point)
        ParticleManager:ReleaseParticleIndex(pass_pfx)
        
        print("[АККАШИ] Идеальный пас! Урон увеличен на 30%")
    end
    
    -- Поиск врагов
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        point,
        nil,
        final_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    
    -- СТЯГИВАНИЕ (если есть шард)
    if has_shard then
        for _, enemy in ipairs(enemies) do
            local enemy_pos = enemy:GetAbsOrigin()
            local direction = (point - enemy_pos):Normalized()
            local pull_strength = 100 -- Сила стягивания
            
            -- Применяем силу к врагу
            enemy:SetAbsOrigin(enemy_pos + direction * pull_strength)
            
            -- Оглушаем на короткое время (чтобы не убежали сразу)
            enemy:AddNewModifier(caster, self, "modifier_stunned", {duration = 0.2})
        end
    end
    
    -- Нанесение урона
    for _, enemy in ipairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = final_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
    end
end