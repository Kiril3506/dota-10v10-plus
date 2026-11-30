akashi_zugzwang = class({})
LinkLuaModifier("modifier_akashi_zugzwang", "heroes/akashi/akashi_zugzwang.lua", LUA_MODIFIER_MOTION_NONE)

function akashi_zugzwang:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_antimage/antimage_mana_break.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_bane/bane_nightmare.vpcf", ctx)
    PrecacheResource("sound", "Hero_Bane.Nightmare", ctx)
    PrecacheResource("sound", "Hero_Antimage.ManaBreak", ctx)
end

function akashi_zugzwang:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")
    
    -- Проверка как родного Потока Акаши, так и Зоны Кисе
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")

    if is_zone then
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, enemy in pairs(enemies) do
            enemy:AddNewModifier(caster, self, "modifier_akashi_zugzwang", { duration = duration })
        end
    else
        target:AddNewModifier(caster, self, "modifier_akashi_zugzwang", { duration = duration })
    end
    EmitSoundOn("Hero_Bane.Nightmare", target)
end

function akashi_zugzwang:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(1, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- ДЕБАФФ ЦУГЦВАНГ
modifier_akashi_zugzwang = class({})

function modifier_akashi_zugzwang:IsHidden() return false end
function modifier_akashi_zugzwang:IsPurgable() return true end
function modifier_akashi_zugzwang:IsDebuff() return true end

function modifier_akashi_zugzwang:OnCreated()
    local ability = self:GetAbility()
    
    self.base_dps = ability:GetSpecialValueFor("base_dps")
    self.mana_burn = ability:GetSpecialValueFor("mana_burn")
    self.distance_threshold = ability:GetSpecialValueFor("distance_threshold")
    
    if not IsServer() then return end

    self.last_position = self:GetParent():GetAbsOrigin()
    
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bane/bane_nightmare.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    self:AddParticle(self.pfx, false, false, -1, false, false)

    self:StartIntervalThink(0.1)
end

function modifier_akashi_zugzwang:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    if not parent:IsAlive() then return end

    local current_position = parent:GetAbsOrigin()
    local distance = (current_position - self.last_position):Length2D()
    self.last_position = current_position

    if distance > 1000 then 
        distance = 0 
    end

    local threshold_per_think = self.distance_threshold * 0.1
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")

    -- 1. Урон за то, что СТОИТ НА МЕСТЕ (или кастер в Зоне)
    if distance < threshold_per_think or is_zone then
        local damage_per_think = self.base_dps * 0.1
        ApplyDamage({ 
            victim = parent, 
            attacker = caster, 
            damage = damage_per_think, 
            damage_type = DAMAGE_TYPE_MAGICAL, 
            ability = ability 
        })
    end

    -- 2. Сжигание маны за то, что ДВИЖЕТСЯ (без нанесения урона!)
    if distance >= threshold_per_think or is_zone then
        local burn_distance = distance > 0 and distance or 15 
        local mana_to_burn = (burn_distance / 100) * self.mana_burn
        local current_mana = parent:GetMana()
        
        if mana_to_burn > 0 and current_mana > 0 then
            local actual_mana_burned = math.min(current_mana, mana_to_burn)
            
            -- Безопасное отнимание маны без нанесения урона:
            parent:Script_ReduceMana(actual_mana_burned, ability)

            local burn_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_antimage/antimage_mana_break.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
            ParticleManager:ReleaseParticleIndex(burn_pfx)
        end
    end
end