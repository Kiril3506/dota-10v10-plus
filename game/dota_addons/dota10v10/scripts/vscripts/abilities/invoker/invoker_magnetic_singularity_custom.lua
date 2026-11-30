invoker_magnetic_singularity_custom = class({})


function invoker_magnetic_singularity_custom:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_enigma/enigma_midnight_pulse.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_techies/techies_blast_off_fire.vpcf", ctx)
end

function invoker_magnetic_singularity_custom:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function invoker_magnetic_singularity_custom:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target_point = self:GetCursorPosition()

    -- Считываем сферы
    local wex_ability = caster:FindAbilityByName("invoker_wex_lua") 
    local exort_ability = caster:FindAbilityByName("invoker_exort_lua")

    local wex_level = math.max(1, wex_ability and wex_ability:GetLevel() or 1)
    local exort_level = math.max(1, exort_ability and exort_ability:GetLevel() or 1)

    local radius = self:GetSpecialValueFor("radius")
    local duration = self:GetLevelSpecialValueFor("pull_duration", wex_level - 1)
    local damage = self:GetLevelSpecialValueFor("explosion_damage", exort_level - 1)

    -- Звук появления
    EmitSoundOnLocationWithCaster(target_point, "Hero_Enigma.MidnightPulse", caster)

    -- ИСПРАВЛЕНО: Правильный PATTACH_WORLDORIGIN (без лишней буквы E)
    -- Используем стандартную воронку Энигмы (она отлично подходит для сингулярности)
    local particle_pull = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_midnight_pulse.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle_pull, 0, target_point)
    ParticleManager:SetParticleControl(particle_pull, 1, Vector(radius, radius, radius))

    local time_elapsed = 0
    local interval = 0.03 

    -- Таймер для стягивания врагов
    Timers:CreateTimer(0, function()
        if time_elapsed >= duration then
            -- ИСПРАВЛЕНО: Безопасное удаление партикля
            if particle_pull then
                ParticleManager:DestroyParticle(particle_pull, false)
                ParticleManager:ReleaseParticleIndex(particle_pull)
            end
            
            self:Explode(target_point, radius, damage)
            return nil
        end

        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(),
            target_point,
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )

        for _, enemy in pairs(enemies) do
            if enemy and not enemy:IsMagicImmune() and enemy:IsAlive() then
                local enemy_pos = enemy:GetAbsOrigin()
                local direction = (target_point - enemy_pos):Normalized()
                local distance = (target_point - enemy_pos):Length2D()

                local pull_speed = 150 * (wex_level * 0.5) 
                
                if distance > 20 then
                    local new_pos = enemy_pos + direction * (pull_speed * interval)
                    FindClearSpaceForUnit(enemy, new_pos, true)
                    
                    if time_elapsed == 0 then
                        enemy:Interrupt()
                    end
                end
            end
        end

        time_elapsed = time_elapsed + interval
        return interval
    end)
end

function invoker_magnetic_singularity_custom:Explode(point, radius, damage)
    local caster = self:GetCaster()

    EmitSoundOnLocationWithCaster(point, "Hero_KeeperOfTheLight.Illuminate.Max", caster)

    -- ИСПРАВЛЕНО: Огненный взрыв без привязки к юниту через PATTACH_WORLDORIGIN
    local particle_explode = ParticleManager:CreateParticle("particles/units/heroes/hero_techies/techies_blast_off_fire.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle_explode, 0, point)
    ParticleManager:ReleaseParticleIndex(particle_explode)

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

    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsMagicImmune() and enemy:IsAlive() then
            local damage_table = {
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self,
            }
            ApplyDamage(damage_table)
        end
    end
end