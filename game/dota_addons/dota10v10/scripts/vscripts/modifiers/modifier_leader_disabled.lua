modifier_leader_disabled = class({})
function modifier_leader_disabled:IsHidden() return true end
function modifier_leader_disabled:IsDebuff() return false end
function modifier_leader_disabled:IsPurgable() return false end
function modifier_leader_disabled:IsPurgeException() return false end
function modifier_leader_disabled:IsStunDebuff() return false end
function modifier_leader_disabled:RemoveOnDeath() return false end
function modifier_leader_disabled:DestroyOnExpire() return false end

function modifier_leader_disabled:OnCreated()
    if not IsServer() then return end
    self:GetParent():RemoveAbility("special_bonus_attributes")
    if not self:GetParent():IsRealHero() then
        self:GetParent():AddNoDraw()
        return
    end
    -- if IsInToolsMode() then
    --     self:GetParent():SetModel("models/props_gameplay/shopkeeper_fountain/shopkeeper_fountain.vmdl")
    --     self:GetParent():SetOriginalModel("models/props_gameplay/shopkeeper_fountain/shopkeeper_fountain.vmdl")
    --     return
    -- end
    local ents = Entities:FindAllByClassname("npc_dota_fort")
    if self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        for _,ent in pairs(ents) do
            if ent:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
                Timers:CreateTimer(FrameTime(),function()
                    self:GetParent():SetAbsOrigin(ent:GetAbsOrigin())
                end)
                self.fort = ent
            end
        end
        self:GetParent():SetModel("models/props_structures/radiant_ancient001.vmdl")
        self:GetParent():SetOriginalModel("models/props_structures/radiant_ancient001.vmdl")
        self:GetParent():SetModelScale(0.001)
    elseif self:GetParent():GetTeamNumber() == DOTA_TEAM_BADGUYS then
        for _,ent in pairs(ents) do
            if ent:GetTeamNumber() == DOTA_TEAM_BADGUYS then
                Timers:CreateTimer(FrameTime(),function()
                    self:GetParent():SetAbsOrigin(ent:GetAbsOrigin())
                end)
                self.fort = ent
            end
        end
        self:GetParent():SetModel("models/props_structures/dire_ancient_base001.vmdl")
        self:GetParent():SetOriginalModel("models/props_structures/dire_ancient_base001.vmdl")
        self:GetParent():SetModelScale(0.001)
    end
    self:StartIntervalThink(FrameTime())
    self:GetParent():SetNeverMoveToClearSpace(true)
    -- self:GetParent():AddNoDraw()
end

function modifier_leader_disabled:OnIntervalThink()
    self:GetParent():SetHealth(self.fort:GetHealth())
end

function modifier_leader_disabled:CheckState()
    if IsInToolsMode() then 
        return {
            [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        } 
    end
    if IsServer() then
        return {
            [MODIFIER_STATE_DISARMED] = true,
            [MODIFIER_STATE_INVULNERABLE] = true,
            [MODIFIER_STATE_NO_HEALTH_BAR] = true,
            [MODIFIER_STATE_ROOTED] = true,
            [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
            [MODIFIER_STATE_UNSELECTABLE] = true,
            [MODIFIER_STATE_UNTARGETABLE] = true,
            [MODIFIER_STATE_BLIND] = true,
        }
    end
end

function modifier_leader_disabled:DeclareFunctions()
    if not self:GetParent():IsRealHero() then return end
    return {
        MODIFIER_EVENT_ON_TREE_CUT_DOWN,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_MANA_BONUS,
        MODIFIER_EVENT_ON_DEATH
    }
end

function modifier_leader_disabled:OnTreeCutDown(data)
    if data.unit and data.unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then
        local r = RandomInt(1, 3)
        if data.unit:HasModifier("modifier_sawmill_upgrade") then
            r = RandomInt(4, 6)
        end
        MeepoBossMode.TeamResources[data.unit:GetTeamNumber()]["wood"] = min(999, MeepoBossMode.TeamResources[data.unit:GetTeamNumber()]["wood"] + r)
        CustomNetTables:SetTableValue("teams_resouces", tostring(data.unit:GetTeamNumber()), MeepoBossMode.TeamResources[data.unit:GetTeamNumber()])
    end
end

function modifier_leader_disabled:OnDeath(data)
    if data.unit:GetTeamNumber() ~= self:GetParent():GetTeamNumber() and data.unit:IsCreep() then
        local chance = 10
        if data.attacker:IsControllableByAnyPlayer() then
            chance = 20
        end
        if IsInToolsMode() then
            chance = 100
        end
        if RollPercentage(chance) then
            local pos = data.unit:GetAbsOrigin()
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

            local pcf = ParticleManager:CreateParticleForPlayer(pcf_name, PATTACH_ABSORIGIN_FOLLOW, item, PlayerResource:GetPlayer(self:GetParent():GetPlayerID()))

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
            end, 60)

            Timers:CreateTimer(2,function()
                if item and not item:IsNull() and IsValidEntity(item) then
                    newItem.fow = AddFOWViewer(self:GetParent():GetTeamNumber(), item:GetAbsOrigin(), 150, 999, false)
                    if not _G.notify_gold_radiant and self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
                        _G.notify_gold_radiant = true
                        MinimapEvent(DOTA_TEAM_GOODGUYS, self:GetParent(), item:GetAbsOrigin().x, item:GetAbsOrigin().y, DOTA_MINIMAP_EVENT_HINT_LOCATION, 5)
                        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetParent():GetPlayerID()), "ShowNotification", {
                            icon = "s2r://panorama/images/battlepass/ti7/campaign/staticon_gold_psd.vtex",
                            text = "На карте появился мешочек с золотом",
                        })
                    end
                    if not _G.notify_gold_dire and self:GetParent():GetTeamNumber() == DOTA_TEAM_BADGUYS then
                        _G.notify_gold_dire = true
                        MinimapEvent(DOTA_TEAM_BADGUYS, self:GetParent(), item:GetAbsOrigin().x, item:GetAbsOrigin().y, DOTA_MINIMAP_EVENT_HINT_LOCATION, 5)
                        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(self:GetParent():GetPlayerID()), "ShowNotification", {
                            icon = "s2r://panorama/images/battlepass/ti7/campaign/staticon_gold_psd.vtex",
                            text = "На карте появился мешочек с золотом",
                        })
                    end
                end
            end)
        end
    end
end

function modifier_leader_disabled:OnTakeDamage(data)
    if data.unit:GetTeamNumber() == self:GetParent():GetTeamNumber() then
        if data.attacker:IsControllableByAnyPlayer() then
            data.unit:AddNewModifier(self:GetParent(), nil, "modifier_ability_leader_drag_cooldown", {duration = 3})
        end
    end
end

function modifier_leader_disabled:GetModifierManaBonus()
    return -99999
end