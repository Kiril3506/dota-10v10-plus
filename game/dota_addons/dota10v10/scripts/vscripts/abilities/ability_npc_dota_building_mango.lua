LinkLuaModifier( "modifier_ability_npc_dota_building_mango", "abilities/ability_npc_dota_building_mango.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_building_mango = class({})

function ability_npc_dota_building_mango:OnUpgrade()
    print(IsServer())
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_building_mango:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_building_mango"
end

modifier_ability_npc_dota_building_mango = class({})
function modifier_ability_npc_dota_building_mango:IsHidden() return true end
function modifier_ability_npc_dota_building_mango:IsDebuff() return false end
function modifier_ability_npc_dota_building_mango:IsPurgable() return false end
function modifier_ability_npc_dota_building_mango:IsPurgeException() return false end
function modifier_ability_npc_dota_building_mango:IsStunDebuff() return false end
function modifier_ability_npc_dota_building_mango:RemoveOnDeath() return true end
function modifier_ability_npc_dota_building_mango:DestroyOnExpire() return false end

function modifier_ability_npc_dota_building_mango:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(120)
end

function modifier_ability_npc_dota_building_mango:OnIntervalThink()
    if not IsServer() then return end
    local persent = 100
    local predicted_hero = nil
    local heroes = HeroList:GetAllHeroes()
    for _,hero in pairs(heroes) do
        print(hero:GetUnitName())
        if hero:IsRealHero() and hero:GetTeamNumber() == self:GetParent():GetTeamNumber() and hero:GetUnitName() ~= "npc_dota_hero_morphling" and hero:GetUnitName() ~= "npc_dota_hero_rubick" then
            if hero:GetMana() / hero:GetMaxMana() * 100 < persent then
                persent = hero:GetMana() / hero:GetMaxMana() * 100
                predicted_hero = hero
            end
        end
    end
    if predicted_hero then
        local item = predicted_hero:FindItemInInventory("item_enchanted_mango")
        if predicted_hero:HasAnyAvailableInventorySpace() or (item and item:GetCurrentCharges() < 3) then
            predicted_hero:AddItemByName("item_enchanted_mango")
            self:StartIntervalThink(120)
        else
            self:StartIntervalThink(1)
        end
    end
end