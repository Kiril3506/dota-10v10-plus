LinkLuaModifier("modifier_io_tether_custom",      "abilities/io/tether", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_io_tether_custom_buff", "abilities/io/tether", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_io_tether_custom_slow", "abilities/io/tether", LUA_MODIFIER_MOTION_NONE)

-- Множитель усиления хила от предметов владельца (Holy Locket и т.п.)
local function GetHealAmpMultiplier(unit)
    local mult = 1.0
    for slot = 0, 8 do
        local item = unit:GetItemInSlot(slot)
        if item and not item:IsNull() then
            local amp = item:GetSpecialValueFor("heal_amp_pct")
            if amp == 0 then
                amp = item:GetSpecialValueFor("heal_amp")
            end
            mult = mult + amp / 100.0
        end
    end
    return mult
end

-- Расстояние от точки до отрезка (2D)
local function dist_to_segment_2d(point, a, b)
    local dx, dy = b.x - a.x, b.y - a.y
    local len_sq = dx * dx + dy * dy
    if len_sq == 0 then
        local ex, ey = point.x - a.x, point.y - a.y
        return math.sqrt(ex * ex + ey * ey)
    end
    local t = ((point.x - a.x) * dx + (point.y - a.y) * dy) / len_sq
    t = math.max(0, math.min(1, t))
    local ex = point.x - (a.x + t * dx)
    local ey = point.y - (a.y + t * dy)
    return math.sqrt(ex * ex + ey * ey)
end

if io_tether_custom_lua == nil then
    io_tether_custom_lua = class({})
end

function io_tether_custom_lua:OnToggle()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if self:GetToggleState() then
        caster:AddNewModifier(caster, self, "modifier_io_tether_custom", {})
    else
        caster:RemoveModifierByName("modifier_io_tether_custom")
    end
end

function io_tether_custom_lua:OnProjectileHit_ExtraData(target, location, extra_data)
    if not target or target:IsNull() or not target:IsAlive() then return false end
    local caster = self:GetCaster()
    if not caster or caster:IsNull() or not caster:IsAlive() then return false end

    local dmg_pct = (extra_data.dmg_pct_x100 or 100) / 100.0

    -- Базовый физический урон
    ApplyDamage({
        victim      = target,
        attacker    = caster,
        damage      = caster:GetAttackDamage() * dmg_pct,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability     = self,
    })

    -- Модификаторы атаки (Deso, Mjolnir и т.п.) — тихо, без снаряда
    caster:PerformAttack(target, false, true, true, false, false, true, true)

    return false
end

--------------------------------------------------------------------------------
-- Модификатор на IO — сканирование союзников + slow врагов
--------------------------------------------------------------------------------
modifier_io_tether_custom = class({})
function modifier_io_tether_custom:IsHidden()   return true  end
function modifier_io_tether_custom:IsPurgable() return false end

function modifier_io_tether_custom:OnCreated()
    if not IsServer() then return end
    self.tethered    = {}
    self.regen_tick  = 0
    self:StartIntervalThink(0.2)
end

modifier_io_tether_custom.OnRefresh = modifier_io_tether_custom.OnCreated

function modifier_io_tether_custom:OnDestroy()
    if not IsServer() then return end
    for ally, _ in pairs(self.tethered or {}) do
        if not ally:IsNull() then
            ally:RemoveModifierByName("modifier_io_tether_custom_buff")
            ally:RemoveModifierByName("modifier_wisp_overcharge")
        end
    end
end

function modifier_io_tether_custom:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_UNIT_HEALED,
    }
end

function modifier_io_tether_custom:OnUnitHealed(params)
    if not IsServer() then return end
    local io = self:GetParent()
    -- Только когда хилят самого IO
    if params.unit ~= io then return end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local pct = ability:GetSpecialValueFor("tether_hp_regen_pct") / 100.0
    local heal_amp = GetHealAmpMultiplier(io)
    local heal_amount = (params.heal_amount or 0) * pct * heal_amp
    if heal_amount <= 0 then return end

    for ally, _ in pairs(self.tethered or {}) do
        if not ally:IsNull() and ally:IsAlive() then
            local actual = math.min(heal_amount, ally:GetMaxHealth() - ally:GetHealth())
            if actual > 0 then
                ally:SetHealth(ally:GetHealth() + actual)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, ally, actual, nil)
            end
        end
    end
end

-- IO тоже получает бонус скорости пока tether активен
function modifier_io_tether_custom:GetModifierMoveSpeedBonus_Percentage()
    local a = self:GetAbility()
    return a and a:GetSpecialValueFor("tether_movespeed_bonus") or 0
end

function modifier_io_tether_custom:OnIntervalThink()
    if not IsServer() then return end
    local io = self:GetParent()
    if not io or io:IsNull() or not io:IsAlive() then return end

    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return end

    local range = ability:GetSpecialValueFor("tether_range")
    local width = ability:GetSpecialValueFor("tether_width")

    -- Ищем всех союзных юнитов в радиусе (герои + крипы + юниты)
    local allies = FindUnitsInRadius(
        io:GetTeamNumber(), io:GetAbsOrigin(), nil, range,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false
    )

    local in_range = {}
    for _, ally in ipairs(allies) do
        if ally ~= io then
            in_range[ally] = true
            if not self.tethered[ally] then
                self.tethered[ally] = true
                ally:AddNewModifier(io, ability, "modifier_io_tether_custom_buff", {})
            end
        end
    end

    -- Убираем tether с тех кто вышел из зоны
    for ally, _ in pairs(self.tethered) do
        if not in_range[ally] then
            self.tethered[ally] = nil
            if not ally:IsNull() then
                ally:RemoveModifierByName("modifier_io_tether_custom_buff")
                ally:RemoveModifierByName("modifier_wisp_overcharge")
                ally:RemoveModifierByName("modifier_wisp_relocate_custom_return")
            end
        end
    end

    -- Синхронизируем overcharge с привязанными союзниками
    local io_overcharge = io:FindModifierByName("modifier_wisp_overcharge")
    local overcharge_ability = io:FindAbilityByName("wisp_overcharge")
    for ally, _ in pairs(self.tethered) do
        if not ally:IsNull() and ally:IsAlive() then
            if io_overcharge and overcharge_ability then
                ally:AddNewModifier(io, overcharge_ability, "modifier_wisp_overcharge", { duration = io_overcharge:GetRemainingTime() })
            else
                ally:RemoveModifierByName("modifier_wisp_overcharge")
            end
        end
    end


    -- Mesh-рег: каждую секунду (каждые 5 тиков по 0.2с)
    self.regen_tick = self.regen_tick + 1
    if self.regen_tick >= 5 then
        self.regen_tick = 0

        local hp_pct   = ability:GetSpecialValueFor("tether_hp_regen_pct")   / 100.0
        local mana_pct = ability:GetSpecialValueFor("tether_mana_regen_pct") / 100.0
        local heal_amp = GetHealAmpMultiplier(io)

        -- Собираем рег каждого активного союзника
        local active = {}
        local ally_hp_regen   = {}
        local ally_mana_regen = {}
        local total_ally_hp   = 0
        local total_ally_mana = 0

        for ally, _ in pairs(self.tethered) do
            if not ally:IsNull() and ally:IsAlive() then
                local hr = ally:GetHealthRegen() * hp_pct
                local mr = ally:GetManaRegen()   * mana_pct
                active[#active + 1]    = ally
                ally_hp_regen[ally]    = hr
                ally_mana_regen[ally]  = mr
                total_ally_hp          = total_ally_hp   + hr
                total_ally_mana        = total_ally_mana + mr
            end
        end

        -- IO получает сумму рег всех союзников
        local function apply_heal(unit, amount, alert)
            if amount <= 0 then return end
            local actual = math.min(amount, unit:GetMaxHealth() - unit:GetHealth())
            if actual > 0 then
                unit:SetHealth(unit:GetHealth() + actual)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, unit, actual, nil)
            end
        end
        local function apply_mana(unit, amount)
            if amount <= 0 then return end
            local actual = math.min(amount, unit:GetMaxMana() - unit:GetMana())
            if actual > 0 then
                unit:SetMana(unit:GetMana() + actual)
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_MANA_ADD, unit, actual, nil)
            end
        end

        apply_heal(io, total_ally_hp,   OVERHEAD_ALERT_HEAL)
        apply_mana(io, total_ally_mana)

        -- Каждый союзник получает: рег IO + рег всех ОСТАЛЬНЫХ союзников
        local io_hp_share   = io:GetHealthRegen() * hp_pct * heal_amp
        local io_mana_share = io:GetManaRegen()   * mana_pct

        for _, ally in ipairs(active) do
            local hp_to_ally   = io_hp_share   + total_ally_hp   - ally_hp_regen[ally]
            local mana_to_ally = io_mana_share  + total_ally_mana - ally_mana_regen[ally]
            apply_heal(ally, hp_to_ally,   OVERHEAD_ALERT_HEAL)
            apply_mana(ally, mana_to_ally)
        end
    end

    -- Проверяем врагов, проходящих сквозь тизер
    local io_pos = io:GetAbsOrigin()
    for ally, _ in pairs(self.tethered) do
        if not ally:IsNull() and ally:IsAlive() then
            local ally_pos = ally:GetAbsOrigin()
            local enemies = FindUnitsInRadius(
                io:GetTeamNumber(), io_pos, nil, range,
                DOTA_UNIT_TARGET_TEAM_ENEMY,
                DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
                0, FIND_ANY_ORDER, false
            )
            for _, enemy in ipairs(enemies) do
                if dist_to_segment_2d(enemy:GetAbsOrigin(), io_pos, ally_pos) <= width then
                    enemy:AddNewModifier(io, ability, "modifier_io_tether_custom_slow", { duration = 0.4 })
                end
            end
        end
    end
end

--------------------------------------------------------------------------------
-- Модификатор на союзнике — beam + скорость + передача рег HP/маны
--------------------------------------------------------------------------------
modifier_io_tether_custom_buff = class({})
function modifier_io_tether_custom_buff:IsHidden()   return false end
function modifier_io_tether_custom_buff:IsPurgable() return false end
function modifier_io_tether_custom_buff:IsDebuff()   return false end

function modifier_io_tether_custom_buff:OnCreated()
    local io   = self:GetCaster()
    local ally = self:GetParent()
    local fx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_wisp/wisp_tether.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        io
    )
    ParticleManager:SetParticleControlEnt(fx, 0, io,   PATTACH_POINT_FOLLOW, "attach_hitloc", io:GetAbsOrigin(),   true)
    ParticleManager:SetParticleControlEnt(fx, 1, ally, PATTACH_POINT_FOLLOW, "attach_hitloc", ally:GetAbsOrigin(), true)
    self:AddParticle(fx, false, false, -1, false, false)

end

function modifier_io_tether_custom_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_io_tether_custom_buff:GetModifierMoveSpeedBonus_Percentage()
    local a = self:GetAbility()
    return a and a:GetSpecialValueFor("tether_movespeed_bonus") or 0
end

function modifier_io_tether_custom_buff:OnAttackLanded(params)
    if not IsServer() then return end

    local attacker = params.attacker
    local ally     = self:GetParent()
    local io       = self:GetCaster()

    -- Атаки самого союзника
    if attacker ~= ally then return end

    local target = params.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if not io or io:IsNull() or not io:IsAlive() then return end
    if target:GetTeamNumber() == io:GetTeamNumber() then return end

    local a = self:GetAbility()
    if not a or a:IsNull() then return end

    local talent = io:FindAbilityByName("special_bonus_unique_wisp_4")
    if not talent or talent:GetLevel() <= 0 then return end

    local dmg_pct = a:GetSpecialValueFor("tether_attack_damage_pct") / 100.0
    if dmg_pct <= 0 then return end
    Timers:CreateTimer(0.03, function()
        if not io or io:IsNull() or not io:IsAlive() then return end
        if not target or target:IsNull() or not target:IsAlive() then return end

        io:StartGesture(ACT_DOTA_ATTACK)

        ProjectileManager:CreateTrackingProjectile({
            Target            = target,
            Source            = io,
            Ability           = a,
            EffectName        = "particles/units/heroes/hero_wisp/wisp_base_attack.vpcf",
            bDodgeable        = true,
            bIsAttack         = true,
            bVisibleToEnemies = true,
            bReplaceExisting  = false,
            iMoveSpeed        = 900,
            iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
            ExtraData         = { dmg_pct_x100 = math.floor(dmg_pct * 100) },
        })
    end)
end

--------------------------------------------------------------------------------
-- Замедление на враге, прошедшем сквозь тизер
--------------------------------------------------------------------------------
modifier_io_tether_custom_slow = class({})
function modifier_io_tether_custom_slow:IsHidden()   return false end
function modifier_io_tether_custom_slow:IsPurgable() return true  end
function modifier_io_tether_custom_slow:IsDebuff()   return true  end

function modifier_io_tether_custom_slow:OnCreated()
    local enemy = self:GetParent()
    local fx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_wisp/wisp_tether_slow.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        enemy
    )
    ParticleManager:SetParticleControlEnt(fx, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
    self:AddParticle(fx, false, false, -1, false, false)
end

function modifier_io_tether_custom_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_io_tether_custom_slow:GetModifierMoveSpeedBonus_Percentage()
    local a = self:GetAbility()
    return a and -a:GetSpecialValueFor("tether_slow_move") or 0
end

function modifier_io_tether_custom_slow:GetModifierAttackSpeedBonus_Constant()
    local a = self:GetAbility()
    return a and -a:GetSpecialValueFor("tether_slow_attack") or 0
end
