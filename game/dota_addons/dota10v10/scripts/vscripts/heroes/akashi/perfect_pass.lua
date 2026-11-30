perfect_pass = class({})

LinkLuaModifier("modifier_perfect_pass_buff", "heroes/akashi/perfect_pass.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_perfect_pass_midorima_buff", "heroes/akashi/perfect_pass.lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- ОГРАНИЧЕНИЯ ЦЕЛИ (Нельзя на себя и на противников)
--------------------------------------------------------------------------------
function perfect_pass:CastFilterResultTarget(target)
    local caster = self:GetCaster()

    if target == caster then
        return UF_FAIL_CUSTOM
    end

    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
        return UF_FAIL_ENEMY
    end

    return UnitFilter(
        target,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NOT_SELF,
        caster:GetTeamNumber()
    )
end

function perfect_pass:GetCustomCastErrorTarget(target)
    if target == self:GetCaster() then
        return "#dota_hud_error_cant_cast_on_self"
    end
    return ""
end

--------------------------------------------------------------------------------
-- ПРИМЕНЕНИЕ СПОСОБНОСТИ
--------------------------------------------------------------------------------
function perfect_pass:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or target == caster then return end

    local duration = self:GetSpecialValueFor("duration")
    local midorima_duration = self:GetSpecialValueFor("midorima_buff_duration") or 5.0

    -- Проверка на наличие Потока у Акаши
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")

    -- Наложение базового баффа
    target:AddNewModifier(caster, self, "modifier_perfect_pass_buff", { 
        duration = duration,
        is_zone = is_zone and 1 or 0
    })

    -- Проверка на Мидориму
    local unit_name = target:GetUnitName()
    local is_midorima = (unit_name == "npc_dota_hero_midorima") 
        or target:HasAbility("midorima_high_arc_shot") 
        or target:HasAbility("midorima_imperial_shot")

    if is_midorima then
        target:AddNewModifier(caster, self, "modifier_perfect_pass_midorima_buff", { duration = midorima_duration })
    end

    -- Визуальные и звуковые эффекты
    target:EmitSound("Hero_KeeperOfTheLight.ChakraMagic.Target")
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_keeper_of_the_light/kotl_chakra_magic.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pfx)
end

function perfect_pass:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(2, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- ОСНОВНОЙ МОДИФИКАТОР БАФФА (Скорость атаки + Скорость передвижения)
--------------------------------------------------------------------------------
modifier_perfect_pass_buff = class({})

function modifier_perfect_pass_buff:IsHidden() return false end
function modifier_perfect_pass_buff:IsDebuff() return false end
function modifier_perfect_pass_buff:IsPurgable() return true end

function modifier_perfect_pass_buff:OnCreated(kv)
    if not IsServer() then return end
    self.is_zone = (kv and kv.is_zone == 1)
    self:SetHasCustomPriority(true)
end

function modifier_perfect_pass_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_perfect_pass_buff:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if not ability then return 0 end

    local base_ms = ability:GetSpecialValueFor("move_speed_pct")
    if self.is_zone then
        base_ms = base_ms + ability:GetSpecialValueFor("zone_move_speed_bonus")
    end
    return base_ms
end

function modifier_perfect_pass_buff:GetModifierAttackSpeedBonus_Constant()
    local ability = self:GetAbility()
    if not ability then return 0 end

    local base_as = ability:GetSpecialValueFor("attack_speed")
    if self.is_zone then
        base_as = base_as + ability:GetSpecialValueFor("zone_attack_speed_bonus")
    end
    return base_as
end

function modifier_perfect_pass_buff:GetEffectName()
    return "particles/units/heroes/hero_marci/marci_rebound_allybuff.vpcf"
end

--------------------------------------------------------------------------------
-- СПЕЦИАЛЬНЫЙ БАФФ ДЛЯ МИДОРИМЫ (+20% УРОНА)
--------------------------------------------------------------------------------
modifier_perfect_pass_midorima_buff = class({})

function modifier_perfect_pass_midorima_buff:IsHidden() return false end
function modifier_perfect_pass_midorima_buff:IsDebuff() return false end
function modifier_perfect_pass_midorima_buff:IsPurgable() return true end

function modifier_perfect_pass_midorima_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_perfect_pass_midorima_buff:GetModifierTotalDamageOutgoing_Percentage()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("midorima_damage_pct")
    end
    return 20
end

function modifier_perfect_pass_midorima_buff:GetEffectName()
    return "particles/units/heroes/hero_oracle/oracle_purifyingflames.vpcf"
end