LinkLuaModifier("modifier_invoker_refresher_lua", "abilities/invoker/invoker_refresher_lua/invoker_refresher_lua.lua", LUA_MODIFIER_MOTION_NONE)

invoker_refresher_lua = class({})

-- Динамическое изменение кулдауна от уровня Wex
function invoker_refresher_lua:GetCooldown(level)
    local caster = self:GetCaster()
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    
    -- Получаем уровень векса (если он есть), иначе берем 1 уровень
    local wex_level = wex and wex:GetLevel() or 1
    
    -- Защита от нулевого уровня (если способность еще не прокачана вообще)
    if wex_level == 0 then wex_level = 1 end

    -- Запрашиваем значение "AbilityCooldown" из KV по индексу (уровень - 1)
    return self:GetLevelSpecialValueFor("AbilityCooldown", wex_level - 1)
end

function invoker_refresher_lua:OnSpellStart()
    local caster = self:GetCaster()
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local wex_level = wex and wex:GetLevel() or 1
    if wex_level == 0 then wex_level = 1 end
    
    local duration = self:GetLevelSpecialValueFor("refresher_duration", wex_level - 1)
    caster:AddNewModifier(caster, self, "modifier_invoker_refresher_lua", {duration = duration})
    caster:EmitSound("DOTA_Item.Refresher.Activate")
end

--------------------------------------------------------------------------------

modifier_invoker_refresher_lua = class({})

function modifier_invoker_refresher_lua:IsHidden() return false end
function modifier_invoker_refresher_lua:IsPurgable() return false end
function modifier_invoker_refresher_lua:GetTexture() return "item_refresher" end

function modifier_invoker_refresher_lua:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED
    }
end

function modifier_invoker_refresher_lua:OnAbilityExecuted(params)
    if not IsServer() then return end
    if params.unit ~= self:GetParent() then return end
    local ability = params.ability
    if not ability or ability == self:GetAbility() then return end
    if ability:IsItem() then return end
    
    local cost = ability:GetManaCost(-1)
    if cost > 0 then
        params.unit:GiveMana(cost)
    end
end

function modifier_invoker_refresher_lua:GetModifierPercentageManacost(params)
    local ability = params.ability
    if not ability or ability == self:GetAbility() then return 0 end
    if ability:IsItem() then return 0 end
    return 100
end

function modifier_invoker_refresher_lua:OnCreated()
    if not IsServer() then return end
    local hero = self:GetParent()
    local refresher_ability = self:GetAbility()
    if hero then
        for i = 0, hero:GetAbilityCount() - 1 do
            local ability = hero:GetAbilityByIndex(i)
            if ability and ability:GetLevel() > 0 and not ability:IsItem() and ability ~= refresher_ability then
                ability:EndCooldown()
            end
        end
    end
end

function modifier_invoker_refresher_lua:GetModifierPercentageCooldown(params)
    local ability = params.ability
    if not ability or ability == self:GetAbility() then return 0 end
    if ability:IsItem() then return 0 end
    return 100
end