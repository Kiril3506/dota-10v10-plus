rubick_empty_1_lua = class({})

function rubick_empty_1_lua:OnOwnerSpawned()
    if self:GetLevel() < 1 then self:SetLevel(1) end
end

function rubick_empty_1_lua:OnSpellStart()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    if not caster then return end

    -- Find the modifier that holds the stolen spell for this slot
    local modifier = caster:FindModifierByName("modifier_rubick_stolen_spell_1")
    if not modifier or not modifier.GetStolenAbility then return end
    
    local stolen_ability = modifier:GetStolenAbility()
    if not stolen_ability or not stolen_ability:IsFullyCastable() then return end

    -- Execute the cast order for the hidden, stolen ability
    caster:SetCursorCastTarget(self:GetCursorTarget())
    local order = {
        UnitIndex = caster:GetEntityIndex(),
        OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
        AbilityIndex = stolen_ability:entindex(),
        Queue = false
    }
    
    local behavior = stolen_ability:GetBehavior()

    if bit.band(behavior, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) == DOTA_ABILITY_BEHAVIOR_UNIT_TARGET then
        order.OrderType = DOTA_UNIT_ORDER_CAST_TARGET
        order.TargetIndex = self:GetCursorTarget():entindex()
    elseif bit.band(behavior, DOTA_ABILITY_BEHAVIOR_POINT) == DOTA_ABILITY_BEHAVIOR_POINT then
        order.OrderType = DOTA_UNIT_ORDER_CAST_POSITION
        order.Position = self:GetCursorPosition()
    end

    ExecuteOrderFromTable(order)
end

function rubick_empty_1_lua:GetManaCost(level)
    return self.stolen_mana_cost or 0
end