custom_mars_spear = class({})

LinkLuaModifier("modifier_custom_mars_spear_dragged", "heroes/mars/custom_mars_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_mars_spear_pinned", "heroes/mars/custom_mars_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_mars_spear_knockback", "heroes/mars/custom_mars_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_mars_spear_fire_aura", "heroes/mars/custom_mars_spear", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_mars_spear_fire_debuff", "heroes/mars/custom_mars_spear", LUA_MODIFIER_MOTION_NONE)

function custom_mars_spear:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local origin = caster:GetAbsOrigin()

    -- Параметры
    local speed = 1200
    local range = self:GetSpecialValueFor("spear_range")
    local width = self:GetSpecialValueFor("spear_width")
    local damage = self:GetSpecialValueFor("spear_damage")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local knockback_distance = self:GetSpecialValueFor("knockback_distance")
    local knockback_duration = self:GetSpecialValueFor("knockback_duration")

    local max_targets = self:GetSpecialValueFor("max_pierced_targets")
    if caster:HasModifier("modifier_item_aghanims_shard") then
        max_targets = self:GetSpecialValueFor("shard_max_targets")
    end

    local direction = (point - origin):Normalized()
    direction.z = 0

    -- Создаем невидимый dummy, который будет физически двигать копье и тащить героев
    local dummy = CreateUnitByName("npc_dota_custom_dummy", origin, false, caster, caster, caster:GetTeamNumber())
    dummy:AddNewModifier(caster, self, "modifier_custom_mars_spear_dragged", {})

    -- Логика полета через Thinker (перемещение dummy)
    local traveled = 0
    local pierced_count = 0
    local hit_enemies = {}
    local dragged_heroes = {}

    Timers:CreateTimer(function()
        if not dummy or dummy:IsNull() then return end
        
        local dt = 0.03
        local step = speed * dt
        traveled = traveled + step

        -- Движение копья
        local new_pos = dummy:GetAbsOrigin() + direction * step
        dummy:SetAbsOrigin(new_pos)

        -- Обзор (Flying Vision 300)
        AddFOWViewer(caster:GetTeamNumber(), new_pos, 300, 0.1, false)

        -- Проверка урона по врагам в радиусе (Width)
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), new_pos, nil, width, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        
        for _, enemy in pairs(enemies) do
            if not hit_enemies[enemy] then
                hit_enemies[enemy] = true

                -- Нанесение урона
                ApplyDamage({
                    victim = enemy,
                    attacker = caster,
                    damage = damage,
                    damage_type = DAMAGE_TYPE_MAGICAL,
                    ability = self
                })

                -- Отталкивание (Knockback)
                enemy:AddNewModifier(caster, self, "modifier_custom_mars_spear_knockback", {
                    duration = knockback_duration,
                    distance = knockback_distance,
                    dir_x = direction.x,
                    dir_y = direction.y
                })

                -- Протаскивание (только для героев)
                if enemy:IsRealHero() and pierced_count < max_targets then
                    pierced_count = pierced_count + 1
                    dragged_heroes[enemy] = true
                    enemy:AddNewModifier(caster, self, "modifier_custom_mars_spear_dragged", {})
                end
            end
        end

        -- Перемещение протащенных героев и проверка препятствий
        for hero, _ in pairs(dragged_heroes) do
            if hero and hero:IsAlive() then
                -- Ставим героя чуть позади копья, чтобы он не блокировал Collision
                local hero_pos = new_pos - direction * 50
                hero:SetAbsOrigin(hero_pos)
                hero:FaceTowards(new_pos + direction * 100)

                -- Проверка препятствий: Деревья, Постройки, Непроходимость, Перепад высот
                local is_blocked = GridNav:IsBlocked(hero_pos) or not GridNav:IsTraversable(hero_pos)
                local near_tree = GridNav:IsNearbyTree(hero_pos, 50, false)
                local near_building = GridNav:IsNearbyBuilding(hero_pos, 50, false)
                local height_diff = math.abs(GetGroundHeight(hero_pos.x, hero_pos.y) - GetGroundHeight(new_pos.x, new_pos.y))

                if is_blocked or near_tree or near_building or height_diff > 64 then
                    -- Пригвоздить к препятствию!
                    hero:RemoveModifierByName("modifier_custom_mars_spear_dragged")
                    hero:AddNewModifier(caster, self, "modifier_custom_mars_spear_pinned", {duration = stun_duration})
                    
                    dragged_heroes[hero] = nil
                    
                    -- Оставляем обзор на время оглушения
                    AddFOWViewer(caster:GetTeamNumber(), hero_pos, 300, stun_duration, false)

                    -- Останавливаем копье, так как герой пригвожден
                    Timers:CreateTimer(0.1, function()
                        if dummy and not dummy:IsNull() then dummy:RemoveSelf() end
                    end)
                    return
                end
            else
                dragged_heroes[hero] = nil
            end
        end

        -- Оставляем огненный след (Shard)
        if caster:HasModifier("modifier_item_aghanims_shard") then
            if not dummy.last_fire_pos or (new_pos - dummy.last_fire_pos):Length2D() > 100 then
                CreateModifierThinker(caster, self, "modifier_custom_mars_spear_fire_aura", {duration = self:GetSpecialValueFor("fire_duration")}, new_pos, caster:GetTeamNumber(), false)
                dummy.last_fire_pos = new_pos
            end
        end

        -- Конец дальности полета
        if traveled >= range then
            -- Задержка обзора 1 секунда
            AddFOWViewer(caster:GetTeamNumber(), new_pos, 300, 1.0, false)
            if dummy and not dummy:IsNull() then dummy:RemoveSelf() end
            return
        end

        return dt
    end)
end

-- Модификатор для протаскиваемого героя (чтобы он не мог двигаться и кастовать)
modifier_custom_mars_spear_dragged = class({})
function modifier_custom_mars_spear_dragged:IsHidden() return false end
function modifier_custom_mars_spear_dragged:IsStunDebuff() return true end
function modifier_custom_mars_spear_dragged:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end
function modifier_custom_mars_spear_dragged:GetEffectName()
    return "particles/units/heroes/hero_mars/mars_spear_impact.vpcf" -- визуал протаскивания
end

-- Модификатор Оглушения (Пригвоздение)
modifier_custom_mars_spear_pinned = class({})
function modifier_custom_mars_spear_pinned:IsHidden() return false end
function modifier_custom_mars_spear_pinned:IsStunDebuff() return true end
function modifier_custom_mars_spear_pinned:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end
function modifier_custom_mars_spear_pinned:GetEffectName()
    return "particles/units/heroes/hero_mars/mars_spear_stun.vpcf"
end

-- Модификатор Отталкивания (Knockback)
modifier_custom_mars_spear_knockback = class({})
function modifier_custom_mars_spear_knockback:IsHidden() return true end
function modifier_custom_mars_spear_knockback:OnCreated(kv)
    if not IsServer() then return end
    self.direction = Vector(kv.dir_x, kv.dir_y, 0)
    self.distance = kv.distance
    self.speed = self.distance / kv.duration
    self.traveled = 0
    self:StartIntervalThink(0.03)
end
function modifier_custom_mars_spear_knockback:OnIntervalThink()
    if not IsServer() then return end
    local dt = 0.03
    local step = self.direction * (self.speed * dt)
    self.traveled = self.traveled + step:Length2D()
    
    if self.traveled >= self.distance then
        self:Destroy()
        return
    end
    self:GetParent():SetAbsOrigin(self:GetParent():GetAbsOrigin() + step)
end

-- Аура Огненного Следа (Shard)
modifier_custom_mars_spear_fire_aura = class({})
function modifier_custom_mars_spear_fire_aura:IsHidden() return true end
function modifier_custom_mars_spear_fire_aura:IsAura() return true end
function modifier_custom_mars_spear_fire_aura:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("fire_radius") end
function modifier_custom_mars_spear_fire_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_custom_mars_spear_fire_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_custom_mars_spear_fire_aura:GetModifierAura() return "modifier_custom_mars_spear_fire_debuff" end
function modifier_custom_mars_spear_fire_aura:GetAuraDuration() return self:GetAbility():GetSpecialValueFor("fire_linger_duration") end

function modifier_custom_mars_spear_fire_aura:OnCreated()
    if not IsServer() then return end
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_spear_burning_trail.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(pfx, false, false, -1, false, false)
end

-- Дебафф от Огня (Горение и Замедление)
modifier_custom_mars_spear_fire_debuff = class({})
function modifier_custom_mars_spear_fire_debuff:IsHidden() return false end
function modifier_custom_mars_spear_fire_debuff:IsDebuff() return true end
function modifier_custom_mars_spear_fire_debuff:OnCreated()
    self.slow = self:GetAbility():GetSpecialValueFor("fire_slow")
    self.damage = self:GetAbility():GetSpecialValueFor("fire_damage")
    if not IsServer() then return end
    self:StartIntervalThink(1.0)
    self:OnIntervalThink() -- Сразу наносим урон при входе
end
function modifier_custom_mars_spear_fire_debuff:OnIntervalThink()
    if not IsServer() then return end
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self:GetAbility()
    })
end
function modifier_custom_mars_spear_fire_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end
function modifier_custom_mars_spear_fire_debuff:GetModifierMoveSpeed_Bonus_Percentage()
    return -self.slow
end
function modifier_custom_mars_spear_fire_debuff:GetEffectName()
    return "particles/units/heroes/hero_huskar/huskar_burning_spear_debuff.vpcf"
end