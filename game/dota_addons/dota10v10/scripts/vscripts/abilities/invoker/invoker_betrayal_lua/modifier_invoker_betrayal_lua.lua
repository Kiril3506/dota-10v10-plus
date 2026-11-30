LinkLuaModifier("modifier_invoker_betrayal_lua", "abilities/invoker/invoker_betrayal_lua/modifier_invoker_betrayal_lua.lua", LUA_MODIFIER_MOTION_NONE)
modifier_invoker_betrayal_lua = class({})

function modifier_invoker_betrayal_lua:IsDebuff() return true end
function modifier_invoker_betrayal_lua:IsPurgable() return false end

function modifier_invoker_betrayal_lua:OnCreated(kv)
    if not IsServer() then return end
    self.original_team = self:GetParent():GetTeam()
    self:GetParent():SetTeam(DOTA_TEAM_NEUTRALS)
    self:GetParent():SetCustomDeathXP(0) -- Не даём опыт за убийство
    -- Партикл
    self.betrayal_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_shadow_demon/shadow_demon_demonic_purge_debuff.vpcf", PATTACH_POINT_FOLLOW , self:GetParent())
    -- Длительность партикла = длительности модификатора
    local duration = self:GetDuration() or 1
    ParticleManager:SetParticleControl(self.betrayal_pfx, 1, Vector(duration, 0, 0))
    local pos = self:GetParent():GetAbsOrigin()
    ParticleManager:SetParticleControl(self.betrayal_pfx, 0, pos)
end

function modifier_invoker_betrayal_lua:OnDestroy()
    if not IsServer() then return end
    if self.original_team then
        self:GetParent():SetTeam(self.original_team)
    end
    if self.betrayal_pfx then
        ParticleManager:DestroyParticle(self.betrayal_pfx, false)
        ParticleManager:ReleaseParticleIndex(self.betrayal_pfx)
    end
end
