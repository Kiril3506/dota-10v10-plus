knife_play = class({})

function knife_play:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")

    -- Звук начала (зловещий гул)
    caster:EmitSound("Hero_Enigma.BlackHole.Cast")
    
    -- Визуал темной ауры
    self.nfx = ParticleManager:CreateParticle("particles/units/heroes/hero_enigma/enigma_black_hole.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(self.nfx, 1, Vector(radius, 1, 1))
end

function knife_play:OnChannelThink(dt)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local damage_pct = self:GetSpecialValueFor("damage_pct")

    local damage = (caster:GetMaxHealth() * (damage_pct / 100)) * dt

    local units = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_BOTH,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        0,
        false
    )

    for _, unit in pairs(units) do
        if unit ~= caster then
            ApplyDamage({
                victim = unit,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_PURE,
                ability = self,
            })
        end
    end
end

function knife_play:OnChannelFinish(bInterrupted)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    
    if self.nfx then
        ParticleManager:DestroyParticle(self.nfx, false)
        ParticleManager:ReleaseParticleIndex(self.nfx)
    end

    -- Если докастовали до конца — финальный удар
    if not bInterrupted then
        caster:EmitSound("Hero_Nevermore.RequiemOfSouls")
        local final_dmg = self:GetSpecialValueFor("final_damage")

        local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false)
        for _, unit in pairs(units) do
            if unit ~= caster then
                ApplyDamage({
                    victim = unit,
                    attacker = caster,
                    damage = final_dmg,
                    damage_type = DAMAGE_TYPE_PURE,
                    ability = self,
                })
            end
        end
    end
end