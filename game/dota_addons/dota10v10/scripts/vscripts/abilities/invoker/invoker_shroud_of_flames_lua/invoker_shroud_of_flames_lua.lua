LinkLuaModifier("modifier_invoker_shroud_of_flames_barrier", "abilities/invoker/invoker_shroud_of_flames_lua/invoker_shroud_of_flames_lua.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_shroud_of_flames_debuff", "abilities/invoker/invoker_shroud_of_flames_lua/invoker_shroud_of_flames_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_shroud_of_flames_lua = class({})

function invoker_shroud_of_flames_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local quas_level = quas and quas:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    local duration = self:GetSpecialValueFor("duration")
    local barrier = self:GetLevelSpecialValueFor("barrier", quas_level - 1)
    -- Если уже есть модификатор, продлеваем длительность и стакаем барьер
    local mod = target:FindModifierByName("modifier_invoker_shroud_of_flames_barrier")
    if mod then
        mod:SetDuration(mod:GetRemainingTime() + duration, true)
        mod:AddBarrier(barrier)
        mod.exort_level = exort_level
    else
        target:AddNewModifier(caster, self, "modifier_invoker_shroud_of_flames_barrier", {duration = duration, barrier = barrier, exort_level = exort_level})
    end
    target:EmitSound("Hero_EmberSpirit.FlameGuard.Cast")
end

-- Барьер, который поглощает магический урон
modifier_invoker_shroud_of_flames_barrier = class({})

function modifier_invoker_shroud_of_flames_barrier:IsPurgable() return true end
function modifier_invoker_shroud_of_flames_barrier:IsHidden() return false end
function modifier_invoker_shroud_of_flames_barrier:GetTexture() return "invoker_shroud_of_flames" end

function modifier_invoker_shroud_of_flames_barrier:OnCreated(kv)
    if not IsServer() then return end
    self.barrier = tonumber(kv.barrier) or 0
    self.exort_level = tonumber(kv.exort_level) or 1
    self:SetStackCount(self.barrier)
end

function modifier_invoker_shroud_of_flames_barrier:AddBarrier(amount)
    self.barrier = self.barrier + amount
    self:SetStackCount(self.barrier)
end

function modifier_invoker_shroud_of_flames_barrier:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
        MODIFIER_EVENT_ON_ATTACKED
    }
end

function modifier_invoker_shroud_of_flames_barrier:GetModifierTotal_ConstantBlock(params)
    if params.target ~= self:GetParent() then return 0 end
    if params.damage_type ~= DAMAGE_TYPE_MAGICAL then return 0 end
    if self:GetParent():IsMagicImmune() then return 0 end
    local block = math.min(self:GetStackCount(), params.damage)
    if block > 0 then
        self:SetStackCount(self:GetStackCount() - block)
        -- 30% урона всем врагам в радиусе
        local parent = self:GetParent()
        local ability = self:GetAbility()
        local exort_level = self.exort_level or 1
        local shield_radius = ability:GetLevelSpecialValueFor("damage_shield_radius", exort_level - 1)
        local splash = block * 0.3
        local enemies = FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            shield_radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        for _,enemy in pairs(enemies) do
            ApplyDamage({
                victim = enemy,
                attacker = parent,
                ability = ability,
                damage = splash,
                damage_type = DAMAGE_TYPE_MAGICAL
            })
        end
        -- Наносим поглощённый урон атакующему
        if params.attacker and params.attacker ~= parent and params.attacker:GetTeamNumber() ~= parent:GetTeamNumber() then
            ApplyDamage({
                victim = params.attacker,
                attacker = parent,
                ability = ability,
                damage = block,
                damage_type = DAMAGE_TYPE_MAGICAL
            })
        end
        if self:GetStackCount() <= 0 then self:Destroy() end
        return block
    end
    return 0
end

function modifier_invoker_shroud_of_flames_barrier:OnAttacked(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    if params.target ~= parent then return end
    local attacker = params.attacker
    if not attacker or attacker == parent then return end
    if attacker:GetTeamNumber() == parent:GetTeamNumber() then return end
    local radius = self:GetAbility():GetSpecialValueFor("damage_trigger_radius")
    if (attacker:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D() > radius then return end
    self:GetAbility():ReleaseFlameCone(parent, attacker, self.exort_level)
end

-- Вспомогательная функция для выпуска конуса огня
function invoker_shroud_of_flames_lua:ReleaseFlameCone(parent, attacker, exort_level)
    local ability = self
    local start_radius = ability:GetSpecialValueFor("damage_start_radius")
    local end_radius = ability:GetSpecialValueFor("damage_end_radius")
    local travel = ability:GetLevelSpecialValueFor("damage_travel_distance", exort_level - 1)
    local speed = ability:GetSpecialValueFor("flame_speed")
    local damage = ability:GetLevelSpecialValueFor("damage", exort_level - 1)
    local direction = (attacker:GetAbsOrigin() - parent:GetAbsOrigin()):Normalized()
    local start_pos = parent:GetAbsOrigin() + direction * start_radius
    -- Используем обычный линейный projectile, но урон наносим только врагам
    local info = {
        Ability = ability,
        EffectName = "particles/units/heroes/hero_ember_spirit/ember_spirit_flameguard.vpcf",
        vSpawnOrigin = start_pos,
        fDistance = travel,
        fStartRadius = start_radius,
        fEndRadius = end_radius,
        Source = parent,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime = GameRules:GetGameTime() + 2.0,
        bDeleteOnHit = false,
        vVelocity = direction * speed,
        ExtraData = {damage = damage, caster = parent:entindex()}
    }
    ProjectileManager:CreateLinearProjectile(info)
end

function invoker_shroud_of_flames_lua:OnProjectileHit_ExtraData(target, location, data)
    if not target then return end
    local damage = data.damage or 0
    local caster = self:GetCaster()
    if data.caster then
        local ent = EntIndexToHScript(data.caster)
        if ent then caster = ent end
    end
    if caster and target:GetTeamNumber() ~= caster:GetTeamNumber() then
        ApplyDamage({
            victim = target,
            attacker = caster,
            ability = self,
            damage = damage,
            damage_type = DAMAGE_TYPE_MAGICAL
        })
    end
end
