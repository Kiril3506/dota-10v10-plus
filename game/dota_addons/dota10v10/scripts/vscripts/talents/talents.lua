require("talents/talents_settings")

if Talents == nil then
	Talents = class({})
end

function Talents:Init()
    self.bStarted = true
    print('[Talents] Module is active!')
    
    CustomGameEventManager:RegisterListener("talent_pick", Dynamic_Wrap(Talents, 'OnTalentPick'))
    CustomGameEventManager:RegisterListener("talents_reset", Dynamic_Wrap(Talents, 'OnTalentsReset'))
    ListenToGameEvent( "dota_player_gained_level", Dynamic_Wrap( Talents, 'OnPlayerGainedLevel' ), self )

    self:InsertTalents()
end

function Talents:OnRefreshTalents()
    local hasTalentModifier = self:HasModifier("modifier_custom_talents")
    CustomNetTables:SetTableValue("talents", tostring(self:GetEntityIndex()), { hasTalentModifier = hasTalentModifier })
end

function Talents:InsertTalents()
    for hero_name, ability_talents in pairs(TalentsList) do
        local abilities = {}

        for ability_num, ability_kv in pairs(ability_talents) do
            local ability = {}
            if ability_kv.ability_name ~= nil then
                ability.ability_name = ability_kv.ability_name
                for i=1,4 do
                    if ability_kv["line"..i] ~= nil then
                        ability["line"..i] = {}
                        for num, v in pairs(ability_kv["line"..i]) do
                            if v.talent_name ~= nil then
                                table.insert(ability["line"..i], v.talent_name)
                                local IsUlt = ability_num == 4
                                local Modifier = v.modifier_name ~= nil and v.modifier_name or ""
                                CustomNetTables:SetTableValue("talents", v.talent_name, {
                                    modifier_name = Modifier,
                                    is_ult = IsUlt,
                                    line = i,
                                    enable_on_level = IsUlt and GAINED_LEVELS_TALENTS[5] or GAINED_LEVELS_TALENTS[i],
                                    ability=ability_kv.ability_name,
                                    picked=false, 
                                    enabled=false
                                })
                                if v.values ~= nil then
                                    CustomNetTables:SetTableValue("talents", v.talent_name.."_values", v.values)
                                end
                            end
                        end
                    end
                end
                table.insert(abilities, ability)
            end
        end

        CustomNetTables:SetTableValue("talents", hero_name.."_info", abilities)
    end
end

function Talents:OnTalentPick(data)
    local Name = data.Name
    local PlayerID = data.PlayerID

    local Talent = CustomNetTables:GetTableValue("talents", Name)
    if Talent ~= nil then
        if Talent.picked == 0 then
            local HeroName = PlayerResource:GetSelectedHeroName(PlayerID)
            if Talent.line == 4 or Talent.line == 2 then
                if IsOtherLineTalentPicked(Talent.ability, Name, Talent.line, HeroName) then
                    return
                end
            end
            local HeroPoints = CustomNetTables:GetTableValue("talents", "player_"..PlayerID)
            if HeroPoints ~= nil then
                local MaxPoints = HeroPoints.MaxPoints
                local bEnabled = PlayerResource:GetLevel(PlayerID) >= Talent.enable_on_level
                if HeroPoints.points < MaxPoints then
                    CustomNetTables:SetTableValue("talents", "player_"..PlayerID, {points=HeroPoints.points+1, MaxPoints=HeroPoints.MaxPoints, MaxResets=HeroPoints.MaxResets})
                    CustomNetTables:SetTableValue("talents", Name, {
                        modifier_name = Talent.modifier_name,
                        is_ult = Talent.is_ult,
                        line = Talent.line,
                        enable_on_level = Talent.enable_on_level,
                        ability=Talent.ability, 
                        picked=true, 
                        enabled=bEnabled
                    })

                    if bEnabled == true then
                        Talents:ActivateTalent(PlayerID, Name, Talent)
                    end
                end
            end
        end
    end
end

function Talents:OnPlayerGainedLevel(data)
    local PlayerID = data.PlayerID
    local Level = data.level
    local EntIndex = data.hero_entindex
    if EntIndex ~= nil then
        local Hero = EntIndexToHScript(EntIndex)
        if Hero ~= nil then
            local HeroName = Hero:GetUnitName()
            local Talents = GetHeroTalents(HeroName)

            for _, TalentName in pairs(Talents) do
                local TalentTable = CustomNetTables:GetTableValue("talents", TalentName)
                if TalentTable ~= nil then
                    local bEnabled = Level >= TalentTable.enable_on_level
                    if TalentTable.picked == 1 and TalentTable.enabled == 0 and bEnabled == true then
                        CustomNetTables:SetTableValue("talents", TalentName, {
                            modifier_name = TalentTable.modifier_name,
                            is_ult = TalentTable.is_ult,
                            line = TalentTable.line,
                            enable_on_level = TalentTable.enable_on_level,
                            ability=TalentTable.ability, 
                            picked=true, 
                            enabled=true
                        })
                        self:ActivateTalent(PlayerID, TalentName, TalentTable)
                    end
                end
            end
        end
    end
end

function Talents:ActivateTalent(PlayerID, TalentName, Talent)
    local Hero = PlayerResource:GetSelectedHeroEntity(PlayerID)
    if Talent.modifier_name ~= "" then
        if Hero ~= nil and Hero:IsAlive() then
            Hero:AddNewModifier(Hero, nil, Talent.modifier_name, {})
        elseif Hero ~= nil then
            Timers:CreateTimer(0, function()
                if not Hero:IsAlive() then
                    return 0.1
                else
                    Hero:AddNewModifier(Hero, nil, Talent.modifier_name, {})
                end
            end)
        end
    end
    if Hero ~= nil then
        local ability = Hero:FindAbilityByName(Talent.ability)
        if ability ~= nil and ability.OnTalentPicked ~= nil then
            ability:OnTalentPicked(TalentName)
        end
    end
end

function Talents:OnTalentsReset(data)
    local PlayerID = data.PlayerID
    local Hero = PlayerResource:GetSelectedHeroEntity(PlayerID)
    local PlayerInfo = CustomNetTables:GetTableValue("talents", "player_"..PlayerID)

    if PlayerInfo ~= nil and Hero ~= nil then
        if PlayerInfo.MaxResets > 0 then
            CustomNetTables:SetTableValue("talents", "player_"..PlayerID, {points=0, MaxPoints=PlayerInfo.MaxPoints, MaxResets=PlayerInfo.MaxResets-1})
            
            local HeroName = Hero:GetUnitName()
            local Talents = GetHeroTalents(HeroName)

            for _, TalentName in pairs(Talents) do
                local TalentTable = CustomNetTables:GetTableValue("talents", TalentName)
                if TalentTable ~= nil and TalentTable.picked == 1 then
                    if TalentTable.modifier_name ~= "" then
                        Hero:RemoveModifierByName(TalentTable.modifier_name)
                    end
                    CustomNetTables:SetTableValue("talents", TalentName, {
                        modifier_name = TalentTable.modifier_name,
                        is_ult = TalentTable.is_ult,
                        line = TalentTable.line,
                        enable_on_level = TalentTable.enable_on_level,
                        ability=TalentTable.ability, 
                        picked=false, 
                        enabled=false
                    })

                    local ability = Hero:FindAbilityByName(TalentTable.ability)
                    if ability ~= nil and ability.OnTalentReseted ~= nil then
                        ability:OnTalentReseted(TalentName)
                    end
                end
            end
        end
    end
end

function GetHeroTalents(HeroName)
    local HeroAbilitiesTalents = CustomNetTables:GetTableValue("talents", HeroName.."_info")
    local Talents = {}
    if HeroAbilitiesTalents ~= nil then
        for _, Ability in pairs(HeroAbilitiesTalents) do
            for i=1,4 do
                if Ability["line"..i] ~= nil then
                    for num, TalentName in pairs(Ability["line"..i]) do
                        table.insert(Talents, TalentName)
                    end
                end
            end
        end
    end
    return Talents
end

function IsOtherLineTalentPicked(AbilityName, FirstTalent, line, HeroName)
    local HeroAbilitiesTalents = CustomNetTables:GetTableValue("talents", HeroName.."_info")
    local Talent = false
    if HeroAbilitiesTalents ~= nil then
        for _, Ability in pairs(HeroAbilitiesTalents) do
            if Ability.ability_name == AbilityName then
                for i=1,4 do
                    if Ability["line"..i] ~= nil then
                        for num, TalentName in pairs(Ability["line"..i]) do
                            if TalentName ~= FirstTalent and i==line then
                                local TalentTable = CustomNetTables:GetTableValue("talents", TalentName)
                                if TalentTable ~= nil and TalentTable.picked == 1 then
                                    Talent = true
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return Talent
end

if not Talents.bStarted then Talents:Init() end