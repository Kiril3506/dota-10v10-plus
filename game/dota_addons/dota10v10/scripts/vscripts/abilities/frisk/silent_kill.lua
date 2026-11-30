silent_kill = class({})
LinkLuaModifier("modifier_silent_kill_dash", "abilities/frisk/silent_kill.lua", LUA_MODIFIER_MOTION_NONE)

function silent_kill:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/chara_sounds.vsndevts", ctx)
end

function silent_kill:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local target = self:GetCursorTarget()

    -- ЗАПРЕТ НАЖАТИЯ НА СЕБЯ
    if target and target == caster then
        -- Сбрасываем кулдаун и возвращаем ману, так как каст не удался
        self:EndCooldown()
        caster:GiveMana(self:GetManaCost(self:GetLevel()))
        
        -- Выводим сообщение об ошибке (опционально)
        local player = caster:GetPlayerOwner()
        if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "display_custom_error", { message = "#dota_hud_error_cant_cast_on_self" })
        end
        return
    end

    -- Если нажали в ту же точку, где стоим — выбираем направление вперед
    if point == caster:GetAbsOrigin() then
        point = caster:GetAbsOrigin() + caster:GetForwardVector() * 10
    end

    local direction = (point - caster:GetAbsOrigin()):Normalized()
    local distance = self:GetSpecialValueFor("dash_range")
    local speed = self:GetSpecialValueFor("dash_speed")

    caster:EmitSound("chara_w")

    -- Накладываем модификатор движения
    caster:AddNewModifier(caster, self, "modifier_silent_kill_dash", {
        duration = distance / speed,
        vx = direction.x,
        vy = direction.y,
        distance = distance
    })
end

--------------------------------------------------------------------------------
modifier_silent_kill_dash = class({})

function modifier_silent_kill_dash:IsHidden() return true end

function modifier_silent_kill_dash:OnCreated(kv)
    if not IsServer() then return end
    -- Получаем вектор направления из переданных координат
    self.direction = Vector(kv.vx, kv.vy, 0)
    self.speed = self:GetAbility():GetSpecialValueFor("dash_speed")
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.hit_units = {} 

    -- Запускаем таймер обновления позиции (кадры)
    self:StartIntervalThink(FrameTime())
end

function modifier_silent_kill_dash:OnIntervalThink()
    if not IsServer() then return end
    
    local me = self:GetParent()
    local pos = me:GetAbsOrigin()
    
    -- Вычисляем следующую точку
    local next_pos = pos + self.direction * self.speed * FrameTime()
    next_pos = GetGroundPosition(next_pos, me)
    me:SetAbsOrigin(next_pos)

    -- Поиск целей
    local targets = FindUnitsInRadius(
        me:GetTeamNumber(),
        next_pos,
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_BOTH,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        0,
        false
    )

    for _, target in pairs(targets) do
        if target ~= me and not self.hit_units[target:GetEntityIndex()] then
            self.hit_units[target:GetEntityIndex()] = true
            
            -- Визуал удара
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/astral_step_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
            ParticleManager:ReleaseParticleIndex(pfx)

            ApplyDamage({
                victim = target,
                attacker = me,
                damage = self.damage,
                damage_type = DAMAGE_TYPE_PURE,
                ability = self:GetAbility()
            })

            -- Мгновенный откат при убийстве
            if not target:IsAlive() then
                self:GetAbility():EndCooldown()
            end
        end
    end
end

function modifier_silent_kill_dash:OnDestroy()
    if not IsServer() then return end
    -- Безопасно приземляем героя
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_silent_kill_dash:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_STUNNED] = true, -- Фриск не может кастовать во время полета
    }
end