forged_spirit_burn_lua = class({})
LinkLuaModifier("modifier_forged_spirit_burn_lua", "abilities/invoker/invoker_forge_spirit_lua/modifier_forged_spirit_burn_lua", LUA_MODIFIER_MOTION_NONE)

function forged_spirit_burn_lua:IsStealable() return false end
function forged_spirit_burn_lua:IsRefreshable() return false end

function forged_spirit_burn_lua:OnUpgrade()
    if not IsServer() then return end
    local caster = self:GetCaster()
    -- Автоматически прокачиваем всем forge spirit
    if caster._forge_spirits then
        for _, unit in pairs(caster._forge_spirits) do
            if unit and not unit:IsNull() and unit:HasAbility("forged_spirit_burn_lua") then
                local ab = unit:FindAbilityByName("forged_spirit_burn_lua")
                if ab then ab:SetLevel(self:GetLevel()) end
            end
        end
    end
end

function forged_spirit_burn_lua:OnOwnerSpawned()
    if not IsServer() then return end
    if self:GetLevel() < 1 then self:SetLevel(1) end
end

function forged_spirit_burn_lua:OnSpellStart()
    -- Неактивная, но не скрытая
end
