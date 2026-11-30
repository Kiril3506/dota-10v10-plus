-- Ликуем модификатор, чтобы игра его видела
LinkLuaModifier("modifier_frisk_stick_root", "abilities/frisk/frisk_stick.lua", LUA_MODIFIER_MOTION_NONE)

frisk_stick = class({})

function frisk_stick:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    -- Проверка на Линку
    if target:TriggerSpellAbsorb(self) then return end

    -- Получаем значения из AbilityValues (KV)
    local damage = self:GetSpecialValueFor("damage")
    local duration = self:GetSpecialValueFor("root_duration")

    -- Звук удара (как у Тини)
    EmitSoundOn("Hero_Tiny.Tree.Target", target)

    -- Наносим магический урон
    local damageTable = {
        victim = target,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self,
    }
    ApplyDamage(damageTable)

    -- Накладываем наш кастомный рут (с учетом сопротивления эффектам)
    target:AddNewModifier(caster, self, "modifier_frisk_stick_root", { 
        duration = duration * (1 - target:GetStatusResistance()) 
    })

    -- Визуальный эффект удара в момент попадания
    local impact_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_tiny/tiny_tree_grab_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(impact_pfx)
end

--------------------------------------------------------------------------------
-- Модификатор Оцепенения (Root)
--------------------------------------------------------------------------------
modifier_frisk_stick_root = class({})

function modifier_frisk_stick_root:IsHidden() return false end
function modifier_frisk_stick_root:IsPurgable() return true end

-- Та самая логика из твоего примера, которая "включает" рут
function modifier_frisk_stick_root:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
    }
end

-- Визуал рута на ногах у цели
function modifier_frisk_stick_root:GetEffectName()
    return "particles/units/heroes/hero_oracle/oracle_fortune_purge_root.vpcf"
end

function modifier_frisk_stick_root:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end