LinkLuaModifier( "modifier_ability_npc_dota_gold_bag_dropper", "abilities/ability_npc_dota_gold_bag_dropper.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_gold_bag_dropper = class({})

function ability_npc_dota_gold_bag_dropper:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_gold_bag_dropper:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_gold_bag_dropper"
end

modifier_ability_npc_dota_gold_bag_dropper = class({})
function modifier_ability_npc_dota_gold_bag_dropper:IsHidden() return true end
function modifier_ability_npc_dota_gold_bag_dropper:IsDebuff() return false end
function modifier_ability_npc_dota_gold_bag_dropper:IsPurgable() return false end
function modifier_ability_npc_dota_gold_bag_dropper:IsPurgeException() return false end
function modifier_ability_npc_dota_gold_bag_dropper:IsStunDebuff() return false end
function modifier_ability_npc_dota_gold_bag_dropper:RemoveOnDeath() return false end
function modifier_ability_npc_dota_gold_bag_dropper:DestroyOnExpire() return false end

function modifier_ability_npc_dota_gold_bag_dropper:OnCreated()
    if not IsServer() then return end
    self.spawn_time = {20, 20, 20}
    if IsInToolsMode() then
        self.spawn_time = {5, 5, 5}
    end
    self.lotus_count = 0
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_npc_dota_gold_bag_dropper:OnRefresh()
    if not IsServer() then return end
    self:StartIntervalThink(self.spawn_time[self:GetAbility():GetLevel()])
end

function modifier_ability_npc_dota_gold_bag_dropper:OnIntervalThink()
    for i=1,self:GetAbility():GetLevel() do
        local pos = self:GetParent():GetAbsOrigin()
        local newItem
        local pcf_name
        if self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
            newItem = CreateItem("item_leader_gold_radiant",nil,nil)
            pcf_name = "particles/generic_gameplay/dropped_item_dire.vpcf"
        else
            newItem = CreateItem("item_leader_gold_dire",nil,nil)
            pcf_name = "particles/generic_gameplay/dropped_item_radiant.vpcf"
        end

        newItem.team = self:GetParent():GetTeamNumber()
        
        newItem:SetCurrentCharges(40 + math.floor(GameRules:GetDOTATime(false, false) / 60 + 1) * 3)
        local item = CreateItemOnPositionSync(pos,newItem)
        item:SetAbsOrigin(pos)
        local rv = RandomVector(RandomFloat( 150, 350 ))
        rv.z = 0
        local dropTarget = pos + rv
        -- newItem:LaunchLootInitialHeight(true, height, height + 200, 300, dropTarget)
        newItem:LaunchLootInitialHeight( false, 0, 300, 0.75, dropTarget )

        local pcf = ParticleManager:CreateParticleForPlayer(pcf_name, PATTACH_ABSORIGIN_FOLLOW, item, PlayerResource:GetPlayer(self:GetParent().leader))

        newItem:SetContextThink(DoUniqueString("string_1"), function()
            if item and not item:IsNull() and IsValidEntity(item) then
                local nFXIndex = ParticleManager:CreateParticle( "particles/items2_fx/veil_of_discord.vpcf", PATTACH_CUSTOMORIGIN, item )
                ParticleManager:SetParticleControl( nFXIndex, 0, item:GetOrigin() )
                ParticleManager:SetParticleControl( nFXIndex, 1, Vector( 35, 35, 25 ) )
                ParticleManager:ReleaseParticleIndex( nFXIndex )
                RemoveFOWViewer(newItem.team, newItem.fow)
                UTIL_Remove(newItem)
                UTIL_Remove(item)
            end
        end, 30)

        Timers:CreateTimer(2,function()
            if item and not item:IsNull() and IsValidEntity(item) then
                newItem.fow = AddFOWViewer(self:GetParent():GetTeamNumber(), item:GetAbsOrigin(), 150, 999, false)
            end
        end)
    end
end