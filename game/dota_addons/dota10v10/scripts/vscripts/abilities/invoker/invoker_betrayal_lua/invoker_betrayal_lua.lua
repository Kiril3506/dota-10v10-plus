invoker_betrayal_lua = class({})
LinkLuaModifier("modifier_invoker_betrayal_lua", "abilities/invoker/invoker_betrayal_lua/modifier_invoker_betrayal_lua.lua", LUA_MODIFIER_MOTION_NONE)

function invoker_betrayal_lua:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target or target:IsNull() or target:IsNeutralUnitType() then return end
    if target:TriggerSpellAbsorb(self) then return end

    -- Получаем длительность через Quas
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    local duration = self:GetLevelSpecialValueFor("duration", quas_level - 1)

    target:AddNewModifier(caster, self, "modifier_invoker_betrayal_lua", {duration = duration})
    target:EmitSound("Hero_Spectre.HauntCast")
end
