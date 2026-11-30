if MeepoBossMode == nil then
    _G.MeepoBossMode = class({})
end

require("utils/timers")
require("utils/vector_target")
require("utils/table")
require("utils/dummy_spawn")
require("utils/custom_function")

-- Тут теперь весь прекеш
Precache = require "utils/precache"

function Activate()
    MeepoBossMode:InitGameMode()
    SendToServerConsole("tv_delay 0")   
end

MeepoBossMode.HERO_NAME_BOSS = "npc_dota_hero_bounty_hunter" -- Имя босса который будет
MeepoBossMode.MAX_RESPAWN_TIME = 40
MeepoBossMode.LimitedHeroesList = --если заполнить именами героев, то в пике будут доступны только определенные герои
{
    -- ["npc_dota_hero_axe"] = true,
}

MeepoBossMode.TESTERS_LIST = -- Список игроков для тестов
{
    1674854145
}

MeepoBossMode.TeamResources = MeepoBossMode.TeamResources or {
    [DOTA_TEAM_GOODGUYS] = {gold = 0, wood = 0, bounty = 0, lotus = 0},
    [DOTA_TEAM_BADGUYS] = {gold = 0, wood = 0, bounty = 0, lotus = 0},
}

MeepoBossMode.Lotuses_stash = MeepoBossMode.Lotuses_stash or {
    [DOTA_TEAM_GOODGUYS] = 0,
    [DOTA_TEAM_BADGUYS] = 0,
}

MeepoBossMode.Lotuses = MeepoBossMode.Lotuses or {
    [DOTA_TEAM_GOODGUYS] = {},
    [DOTA_TEAM_BADGUYS] = {},
}

MeepoBossMode.GoldTax = MeepoBossMode.GoldTax or {
    [DOTA_TEAM_GOODGUYS] = 5,
    [DOTA_TEAM_BADGUYS] = 5,
}

MeepoBossMode.creeps_bonuses = MeepoBossMode.creeps_bonuses or {
    [DOTA_TEAM_GOODGUYS] = {},
    [DOTA_TEAM_BADGUYS] = {},
}

MeepoBossMode.buildings_states = MeepoBossMode.buildings_states or {
    [DOTA_TEAM_GOODGUYS] = {
        ["npc_sawmill"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_lotus_pool_custom_old"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_gold_bag_dropper"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_rune_spawner"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_goodguys_healers"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта"
        },
        ["npc_dota_building_mango"] = {
            is_locked = "1",
            unlock_condition = "Требования: Лесопилка"
        },
        ["npc_dota_healer_custom"] = {
            is_locked = "1",
            unlock_condition = "Требования: Пруд лотосов"
        },
        ["npc_dota_wisdom_shrine"] = {
            is_locked = "1",
            unlock_condition = "Требования: Спавнер баунти"
        },
        ["npc_dota_tower_basic"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_double"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_splash"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_mini"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_rax_mele_shield"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_rax_range_damage"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
    },
    [DOTA_TEAM_BADGUYS] = {
        ["npc_sawmill"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_lotus_pool_custom_old"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_gold_bag_dropper"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_rune_spawner"] = {
            is_locked = "0",
            unlock_condition = "Вы достигли лимита построек этого типа"
        },
        ["npc_dota_goodguys_healers"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта"
        },
        ["npc_dota_building_mango"] = {
            is_locked = "1",
            unlock_condition = "Требования: Лесопилка"
        },
        ["npc_dota_healer_custom"] = {
            is_locked = "1",
            unlock_condition = "Требования: Пруд лотосов"
        },
        ["npc_dota_wisdom_shrine"] = {
            is_locked = "1",
            unlock_condition = "Требования: Спавнер баунти"
        },
        ["npc_dota_tower_basic"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_double"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_splash"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_tower_mini"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_rax_mele_shield"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
        ["npc_dota_rax_range_damage"] = {
            is_locked = "1",
            unlock_condition = "Требования: Шахта, Лесопилка, Пруд лотосов, Спавнер баунти"
        },
    },
}



_G.leaders_steam_idis = {}


CustomNetTables:SetTableValue("buildings_created", "buildings_states", MeepoBossMode.buildings_states)

_G.allow_building = {}

function MeepoBossMode:InitGameMode()
    Convars:SetFloat("dota_wearables_clientside", 0)
    
    if IsInToolsMode() then
        MeepoBossMode.TeamResources = {
            [DOTA_TEAM_GOODGUYS] = {gold = 10000, wood = 10000, stone = 10000, bounty = 10000, lotus = 10000},
            [DOTA_TEAM_BADGUYS] = {gold = 1, wood = 1, stone = 1, bounty = 1, lotus = 1},
        }
    end
    CustomNetTables:SetTableValue("teams_resouces", tostring(DOTA_TEAM_GOODGUYS), MeepoBossMode.TeamResources[DOTA_TEAM_GOODGUYS])
    CustomNetTables:SetTableValue("teams_resouces", tostring(DOTA_TEAM_BADGUYS), MeepoBossMode.TeamResources[DOTA_TEAM_BADGUYS])

    GameRules:GetGameModeEntity():SetUseDefaultDOTARuneSpawnLogic(true);
    GameRules:GetGameModeEntity():SetTowerBackdoorProtectionEnabled(true);
    GameRules:GetGameModeEntity():SetFreeCourierModeEnabled(true);
    GameRules:GetGameModeEntity():SetXPRuneSpawnInterval(420);
    GameRules:GetGameModeEntity():SetFriendlyBuildingMoveToEnabled(true);
    GameRules:SetTimeOfDay(0.25)
    GameRules:SetCustomGameTeamMaxPlayers(1, 3)
    GameRules:SetFilterMoreGold( true )
    GameRules:SetTreeRegrowTime( 45 )

    GameRules:GetGameModeEntity():SetExecuteOrderFilter( Dynamic_Wrap( self, "ExecuteOrderFilter" ), self )
    GameRules:GetGameModeEntity():SetModifyGoldFilter(Dynamic_Wrap(self, "ModifyGoldFilter"), self)
    GameRules:GetGameModeEntity():SetModifyExperienceFilter(Dynamic_Wrap(self, "ModifyExperienceFilter"), self)
    GameRules:GetGameModeEntity():SetModifierGainedFilter(Dynamic_Wrap(self, "ModifierGainedFilter"), self)
    -- GameRules:GetGameModeEntity():SetBountyRunePickupFilter(Dynamic_Wrap(self, "BountyRunePickupFilter"), self)

    ListenToGameEvent("dota_rune_activated_server", Dynamic_Wrap(self, "OnRunePickup"), self)
    ListenToGameEvent("npc_spawned", Dynamic_Wrap(self, "OnUnitSpawned"), self)
    ListenToGameEvent("game_rules_state_change", Dynamic_Wrap( self, "OnGameRulesStateChange" ), self )
    ListenToGameEvent("entity_killed", Dynamic_Wrap( self, "OnEntityKilled" ), self )
    ListenToGameEvent("player_chat", Dynamic_Wrap( self, "OnChat" ), self )
    ListenToGameEvent("dota_hero_inventory_item_change", Dynamic_Wrap( self, "dota_hero_inventory_item_change" ), self )
    
    GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS, 6)
    GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_BADGUYS, 6)

    if not IsInToolsMode() then
    else
        -- GameRules:SetStartingGold(99999)
        -- -- GameRules:SetCreepSpawningEnabled(false)
        -- GameRules:SetUseUniversalShopMode(true)
        -- GameRules:SetCustomGameSetupAutoLaunchDelay(0)
        -- GameRules:SetCustomGameSetupTimeout(-1)
        -- GameRules:SetPreGameTime( 6 )
        -- GameRules:SetStrategyTime( 30 )
        -- GameRules:SetShowcaseTime( 0 )
        -- GameRules:GetGameModeEntity():SetCustomGameForceHero(MeepoBossMode.HERO_NAME_BOSS)
    end
    CustomGameEventManager:RegisterListener( "build_unit_command", Dynamic_Wrap(self, "build_unit_command"))
    CustomGameEventManager:RegisterListener( "set_gold_slider_value", Dynamic_Wrap(self, "set_gold_slider_value"))
    CustomGameEventManager:RegisterListener( "upgrade_building", Dynamic_Wrap(self, "upgrade_building"))

    CustomGameEventManager:RegisterListener( "event_entity_drag", function(...) return event_entity_drag( ... ) end)
    CustomGameEventManager:RegisterListener( "event_entity_drag_stop", function(...) return event_entity_drag_stop( ... ) end)
end

function MeepoBossMode:OnRunePickup(data)
    if data.rune == 5 then
        local team = PlayerResource:GetTeam(data.PlayerID)
        MeepoBossMode.TeamResources[team]["bounty"] = MeepoBossMode.TeamResources[team]["bounty"] + 1
        CustomNetTables:SetTableValue("teams_resouces", tostring(team), MeepoBossMode.TeamResources[team])
    end
end

function MeepoBossMode:upgrade_building(data)
    local building = EntIndexToHScript(data.unit)
    local building_cost = data.building_cost
    local building_time = data.building_time
    local team = PlayerResource:GetTeam(data.PlayerID)
    if building then
        for resource, cost in pairs(building_cost) do
            if MeepoBossMode.TeamResources[team][resource] < cost then
                print("Not enough", resource, "to upgrade")
                return
            end
        end
        for resource, cost in pairs(building_cost) do
            MeepoBossMode.TeamResources[team][resource] = MeepoBossMode.TeamResources[team][resource] - cost
        end

        if building_cost["lotus"] ~= nil and building_cost["lotus"] > 0 then
            if MeepoBossMode.Lotuses_stash[team] >= building_cost["lotus"] then
                MeepoBossMode.Lotuses_stash[team] = MeepoBossMode.Lotuses_stash[team] - building_cost["lotus"]
            else
                building_cost["lotus"] = building_cost["lotus"] - MeepoBossMode.Lotuses_stash[team]
                MeepoBossMode.Lotuses_stash[team] = 0

                local lotus_table = {}
                local list = {
                    ["item_famango"] = 1,
                    ["item_great_famango"] = 10,
                    ["item_greater_famango"] = 30
                }
                for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
                    local player_team = PlayerResource:GetTeam(iPlayerID)
                    local hero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
                    if hero and player_team == team then
                        for i=0,14 do
                            local item = hero:GetItemInSlot(i)
                            if item and list[item:GetAbilityName()] then
                                table.insert(lotus_table, item)
                            end
                        end
                    end
                end
                table.sort(lotus_table, function(a, b) return list[a:GetAbilityName()] > list[b:GetAbilityName()] end)
                while building_cost["lotus"] > 0 and #lotus_table > 0 do
                    local item = lotus_table[1]
                    local item_value = list[item:GetAbilityName()]
                    local item_charges = item:GetCurrentCharges()
                    for i=1, item_charges do
                        if building_cost["lotus"] <= 0 then
                            break
                        end
                        item:SetCurrentCharges(item:GetCurrentCharges() - 1)
                        if building_cost["lotus"] < item_value then
                            MeepoBossMode.Lotuses_stash[team] = MeepoBossMode.Lotuses_stash[team] + (item_value - building_cost["lotus"])
                        end
                        building_cost["lotus"] = building_cost["lotus"] - item_value
                        if item:GetCurrentCharges() <= 0 then
                            table.remove(lotus_table, 1)
                            UTIL_Remove(item)
                        end
                    end
                end
            end
        end
        if IsInToolsMode() then
            building_time = 3
        end
        building:AddNewModifier(building, nil, "modifier_building_create", {building_time = building_time})
        CustomNetTables:SetTableValue("buildings_state", tostring(building:entindex()), {level = data.level + 1})
        local hHero = PlayerResource:GetSelectedHeroEntity(data.PlayerID)
        local exp_add = (GetXPNeededToReachNextLevel(hHero:GetLevel()) - GetXPNeededToReachNextLevel(hHero:GetLevel() - 1)) * 0.5
        hHero:AddExperience(exp_add, DOTA_ModifyXP_CreepKill, false, true)
        CustomNetTables:SetTableValue("teams_resouces", tostring(team), MeepoBossMode.TeamResources[team])
    end
end

function MeepoBossMode:set_gold_slider_value(data)
    MeepoBossMode.GoldTax[PlayerResource:GetTeam(data.PlayerID)] = data.value
end

function MeepoBossMode:build_unit_command(data)
    local position = Vector(data.location["0"], data.location["1"], data.location["2"])
    local hHero = PlayerResource:GetSelectedHeroEntity(data.PlayerID)
    if hHero then
        local level = hHero:GetLevel()
        local exp = hHero:GetCurrentXP() - GetXPNeededToReachNextLevel(hHero:GetLevel())
        hHero:HeroLevelUp(false)
        if exp ~= 0 and level ~= 1 then
            local exp_add = (GetXPNeededToReachNextLevel(hHero:GetLevel()) - GetXPNeededToReachNextLevel(hHero:GetLevel() - 1)) * 0.5
            hHero:AddExperience(exp_add, DOTA_ModifyXP_CreepKill, false, true)
        end
    end
    StartCreateBuilding(data.building_name, position, PlayerResource:GetTeam(data.PlayerID), data.building_target, data.building_cost, data.building_time, hHero)
end

function MeepoBossMode:dota_hero_inventory_item_change(event)
    local hero = EntIndexToHScript(event.hero_entindex)
    local name = EntIndexToHScript(event.item_entindex):GetAbilityName()
    local list = {
        ["item_famango"] = 1,
        ["item_great_famango"] = 10,
        ["item_greater_famango"] = 30
    }
    local lotus_counter = 0
    for i=0,14 do
        local item = hero:GetItemInSlot(i)
        if item and list[item:GetAbilityName()] then
            lotus_counter = lotus_counter + list[item:GetAbilityName()] * item:GetCurrentCharges()
        end
    end
    if hero and MeepoBossMode.Lotuses[hero:GetTeamNumber()][hero] ~= lotus_counter then
        MeepoBossMode.Lotuses[hero:GetTeamNumber()][hero] = lotus_counter
        local total_lotuses = 0
        for _,value in pairs(MeepoBossMode.Lotuses[hero:GetTeamNumber()]) do
            total_lotuses = total_lotuses + value
        end
        MeepoBossMode.TeamResources[hero:GetTeamNumber()]["lotus"] = min(99,total_lotuses + MeepoBossMode.Lotuses_stash[hero:GetTeamNumber()])
        CustomNetTables:SetTableValue("teams_resouces", tostring(hero:GetTeamNumber()), MeepoBossMode.TeamResources[hero:GetTeamNumber()])
    end
end

function MeepoBossMode:ModifierGainedFilter(data)
    if data.entindex_caster_const and data.entindex_parent_const then
        local caster = EntIndexToHScript(data.entindex_caster_const)
        local parent = EntIndexToHScript(data.entindex_parent_const)
        local modifier_name = data.name_const
        if modifier_name == "modifier_filler_heal" then
            if caster:GetTeamNumber() ~= parent:GetTeamNumber() then
                return false
            end
        end
    end
    return true
end

-- Order Filter Теперь тут все прописываем, + вызывается ордер на вектор таргет
function MeepoBossMode:ExecuteOrderFilter(data)
    VectorTarget:OrderFilter(data)
-- DeepPrint(data, "")
    if not data.units["0"] then return true end
    local unit = EntIndexToHScript(data.units["0"])
    local target = nil
    if data.entindex_target then
        target = EntIndexToHScript(data.entindex_target)
        if target and target:GetName() == "" then
            target = nil
        end
    end

    if unit.isLeader then
        local pos = Vector(data.position_x, data.position_y, data.position_z)
        local range = 100
        if pos == Vector(0,0,0) then
            if target then
                pos = target:GetAbsOrigin()
                -- range = range + target:GetPaddedCollisionRadius()
            end
        end
        local ent_s = Entities:FindAllInSphere(pos, 100)
        for _,ent in pairs(ent_s) do
            if ent:GetClassname() == "dota_item_drop" then
                local item = ent:GetContainedItem()
                if (item.team and item.team ~= unit:GetTeamNumber()) or (not item.team) then
                    return false
                end
                item = unit:AddItem(item)
                item:OnSpellStart()
                return false
            end
        end
    end

    -- if data.order_type == DOTA_UNIT_ORDER_PICKUP_ITEM then
    --     if unit.isLeader then
    --         local container = EntIndexToHScript(data.entindex_target)
    --         if container and container:GetClassname() == "dota_item_drop" then
    --             -- print(container:GetClassname())
    --             local item = container:GetContainedItem()
    --             if (item.team and item.team ~= unit:GetTeamNumber()) or (not item.team) then
    --                 return false
    --             end
    --             item = unit:AddItem(item)
    --             item:OnSpellStart()
    --             return false
    --         end
    --     end
    -- end
    -- if data.issuer_player_id_const then
    --     local leader = -1
    --     if PlayerResource:GetTeam(data.issuer_player_id_const) == DOTA_TEAM_GOODGUYS then
    --         leader = _G.leader_radiant
    --     elseif PlayerResource:GetTeam(data.issuer_player_id_const) == DOTA_TEAM_BADGUYS then
    --         leader = _G.leader_dire
    --     end
    --     if unit:GetPlayerOwnerID() ~= data.issuer_player_id_const and data.issuer_player_id_const == leader then
    --         local alow_orders = {
    --             [DOTA_UNIT_ORDER_CAST_POSITION] = 5,
    --             [DOTA_UNIT_ORDER_CAST_TARGET] = 6,
    --             [DOTA_UNIT_ORDER_CAST_TARGET_TREE] = 7,
    --             [DOTA_UNIT_ORDER_CAST_NO_TARGET] = 8,
    --             [DOTA_UNIT_ORDER_CAST_TOGGLE] = 9,
    --             [DOTA_UNIT_ORDER_CAST_TOGGLE_AUTO] = 20,
    --             [DOTA_UNIT_ORDER_CAST_RUNE] = 26,
    --             [DOTA_UNIT_ORDER_CAST_RIVER_PAINT] = 35,
    --             [DOTA_UNIT_ORDER_CAST_TOGGLE_ALT] = 40,
    --         }
    --         local allow_abilities = {
    --             ["item_ward_observer"] = true,
    --             ["item_ward_sentry"] = true,
    --             ["item_ward_dispenser"] = true,
    --         }
    --         if alow_orders[data.order_type] then
    --             if data.entindex_ability then
    --                 local ability = EntIndexToHScript(data.entindex_ability)
    --                 if allow_abilities[ability:GetAbilityName()] then
    --                     return true
    --                 end
    --             end
    --         end
    --         CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(data.issuer_player_id_const), "SendCustomError", {msg = "#error_cant_order"})
    --         return false
    --     end
    -- end

    if target and target.GetUnitName and (target:GetUnitName() == "npc_dota_goodguys_healers" or target:GetUnitName() == "npc_dota_badguys_healers") then
        if target:GetTeamNumber() ~= unit:GetTeamNumber() then
            unit:MoveToPosition(target:GetAbsOrigin())
            return false
        end
    end

    if data.entindex_ability then
        local ability = EntIndexToHScript(data.entindex_ability)
        if target then
            if target.GetUnitName and target:GetUnitName() == "npc_dota_lotus_pool_custom_old" and ability:GetAbilityName() == "abyssal_underlord_portal_warp" then
                data.entindex_ability = unit:FindAbilityByName("ability_lotus_collect"):GetEntityIndex()
                local mod = target:FindModifierByName("modifier_ability_lotus_pool_custom_old")
                if mod and mod.lotus_count > 0 then
                    return true
                else
                    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(unit:GetPlayerOwnerID()), "SendCustomError", {msg = "#error_lotus_empty"})
                    return false
                end
            end
        end
        if ability then
            if data.order_type == DOTA_UNIT_ORDER_CAST_TOGGLE_ALT then
                FireGameEvent("event_toggle_alt_cast", 
                {
                    ent_index = ability:GetEntityIndex(),
                    is_alted = not ability.alt_casted
                })
                ability.alt_casted = not ability.alt_casted
            end
        end
    end

    return true
end

-- Gold Filter
function MeepoBossMode:ModifyGoldFilter(params)
    hero = PlayerResource:GetSelectedHeroEntity(params.player_id_const)
    -- if hero and params.reason_const == DOTA_ModifyGold_CreepKill or params.reason_const == DOTA_ModifyGold_NeutralKill then
    --     local tax = MeepoBossMode.GoldTax[hero:GetTeamNumber()] or 0
    --     local gold_after_tax = math.max(0, params.gold - math.floor(params.gold * tax / 100))
    --     MeepoBossMode.TeamResources[hero:GetTeamNumber()]["gold"] = MeepoBossMode.TeamResources[hero:GetTeamNumber()]["gold"] + (params.gold - gold_after_tax)
    --     CustomNetTables:SetTableValue("teams_resouces", tostring(hero:GetTeamNumber()), MeepoBossMode.TeamResources[hero:GetTeamNumber()])
    --     CreateEffectGold( (params.gold - gold_after_tax), hero )
    --     params.gold = gold_after_tax
    -- end
    return true
end

function MeepoBossMode:ModifyExperienceFilter(params)
    local hero = PlayerResource:GetSelectedHeroEntity(params.player_id_const)
    if hero and hero.isLeader then
        return false
    end
    return true
end

function MeepoBossMode:BountyRunePickupFilter(params)
    -- local hero = PlayerResource:GetSelectedHeroEntity(params.player_id_const)
    -- print(hero:GetName())
    -- if hero and hero.isLeader then
    --     MeepoBossMode.TeamResources[hero:GetTeamNumber()]["bounty"] = MeepoBossMode.TeamResources[hero:GetTeamNumber()]["bounty"] + 1
    --     CustomNetTables:SetTableValue("teams_resouces", tostring(hero:GetTeamNumber()), MeepoBossMode.TeamResources[hero:GetTeamNumber()])
    -- end
    return true
end

-- Смерть любого юнита на карте
function MeepoBossMode:OnEntityKilled( data )
    local killedUnit
    local killerEntity
    if data.entindex_killed then
        killedUnit = EntIndexToHScript( data.entindex_killed )
        if killedUnit and killedUnit:GetUnitName() == "npc_dota_goodguys_tower4" then
            local fort
            local ents = Entities:FindAllByClassname("npc_dota_fort")
            for _,ent in pairs(ents) do
                if ent:GetTeamNumber() == killedUnit:GetTeamNumber() then
                    fort = ent
                    break
                end
            end
            if fort:IsInvulnerable() then
                return
            end
            for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
                local steam_id = PlayerResource:GetSteamAccountID(iPlayerID)
                for _,id in pairs(_G.leaders_steam_idis) do
                    if steam_id == id then
                        if PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_GOODGUYS then
                            local hHero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
                            if hHero then
                                local ability = hHero:FindAbilityByName("ability_fort_bm")
                                if ability then
                                    ability:SetHidden(false)
                                end
                                local ability = hHero:FindAbilityByName("ability_fort_telekinesis")
                                if ability then
                                    ability:SetHidden(false)
                                end
                                local ability = hHero:FindAbilityByName("ability_fort_ray")
                                if ability then
                                    ability:SetHidden(false)
                                end
                            end
                        end
                    end
                end
            end
        end
        if killedUnit and killedUnit:GetUnitName() == "npc_dota_badguys_tower4" then
            local fort
            local ents = Entities:FindAllByClassname("npc_dota_fort")
            for _,ent in pairs(ents) do
                if ent:GetTeamNumber() == killedUnit:GetTeamNumber() then
                    fort = ent
                    break
                end
            end
            if fort:IsInvulnerable() then
                return
            end
            for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
                local steam_id = PlayerResource:GetSteamAccountID(iPlayerID)
                for _,id in pairs(_G.leaders_steam_idis) do
                    if steam_id == id then
                        if PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_BADGUYS then
                            local hHero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
                            if hHero then
                                local ability = hHero:FindAbilityByName("ability_fort_bm")
                                if ability then
                                    ability:SetHidden(false)
                                end
                                local ability = hHero:FindAbilityByName("ability_fort_telekinesis")
                                if ability then
                                    ability:SetHidden(false)
                                end
                                local ability = hHero:FindAbilityByName("ability_fort_ray")
                                if ability then
                                    ability:SetHidden(false)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if data.entindex_attacker then
        killerEntity = EntIndexToHScript( data.entindex_attacker )
    end
end

-- Кастомные читы для проверки
function MeepoBossMode:OnChat(data)
    if not MeepoBossMode.TESTERS_LIST[PlayerResource:GetSteamAccountID(data.playerid)] then return end
    if data.text == "rss" then
        for k,v in pairs(MeepoBossMode.TeamResources[DOTA_TEAM_GOODGUYS]) do
            MeepoBossMode.TeamResources[DOTA_TEAM_GOODGUYS][k] = v + 1000
        end
        CustomNetTables:SetTableValue("teams_resouces", tostring(DOTA_TEAM_GOODGUYS), MeepoBossMode.TeamResources[DOTA_TEAM_GOODGUYS])
    end
    if data.text == "ub" then
        CustomGameEventManager:Send_ServerToTeam(DOTA_TEAM_GOODGUYS, "unlock_button_lua", {button_id = "BuffTower"})
    end
    if data.text == "c" then
        local hHero = PlayerResource:GetSelectedHeroEntity(data.playerid)
        CreateUnitByName("npc_dota_creep_badguys_ranged", hHero:GetAbsOrigin(), true, nil, nil, hHero:GetOpposingTeamNumber())
    end
    if data.text == "t" then
        local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, 99999, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
        for _,unit in pairs(units) do
            if not unit:IsFort() then
                unit:Kill(nil,nil)
            end
        end
    end
end

-- Смена стадий
function MeepoBossMode:OnGameRulesStateChange(params)
    local state = GameRules:State_Get()
    if state == DOTA_GAMERULES_STATE_HERO_SELECTION then
        local radiant_ids = {}
        local dire_ids = {}
        print(PlayerResource:GetPlayerCount())
        for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
            if PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_GOODGUYS then
                table.insert(radiant_ids, PlayerResource:GetSteamAccountID(iPlayerID))
            elseif PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_BADGUYS then
                table.insert(dire_ids, PlayerResource:GetSteamAccountID(iPlayerID))
            end
        end
        table.insert(_G.leaders_steam_idis, radiant_ids[RandomInt(1, #radiant_ids)])
        table.insert(_G.leaders_steam_idis, dire_ids[RandomInt(1, #dire_ids)])
        DeepPrint(_G.leaders_steam_idis, "")
        CustomNetTables:SetTableValue("leaders_ids", "leaders_ids", _G.leaders_steam_idis)
        MeepoBossMode:BlockHeroPick()
        if not IsInToolsMode() then
            MeepoBossMode:ViewersRuineGame()
        end
    end
    if state == DOTA_GAMERULES_STATE_STRATEGY_TIME then
        for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
            if not PlayerResource:HasSelectedHero(iPlayerID) then
                local player = PlayerResource:GetPlayer(iPlayerID)
                if player then
                    player:MakeRandomHeroSelection()
                end
            end
        end
        -- if IsInToolsMode() then
        --     GameRules:BotPopulate()
        -- end
    end
    if state == DOTA_GAMERULES_STATE_PRE_GAME then
        Timers:CreateTimer(1,function()
            UpdateSlots(0, 6)
        end)
        Timers:CreateTimer(5,function()    
            -- _G.leader_radiant = nil
            -- _G.leader_dire = nil

            -- for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
            --     local steam_id = PlayerResource:GetSteamAccountID(iPlayerID)
            --     for _,id in pairs(_G.leaders_steam_idis) do
            --         if steam_id == id then
            --             if PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_GOODGUYS then
            --                 _G.leader_radiant = iPlayerID
            --             elseif PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_BADGUYS then
            --                 _G.leader_dire = iPlayerID
            --             end
            --         end
            --     end
            -- end

            -- for iPlayerID = 0, PlayerResource:GetPlayerCount() - 1 do
            --     local hHero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
            --     if hHero then
            --         if iPlayerID ~= _G.leader_radiant and PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_GOODGUYS then
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_radiant, 0, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_radiant, 1, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_radiant, 2, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_radiant, 3, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_radiant, 4, true)
            --         end
            --     end
            --     if hHero then
            --         if iPlayerID ~= _G.leader_dire and PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_BADGUYS then
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_dire, 0, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_dire, 1, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_dire, 2, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_dire, 3, true)
            --             PlayerResource:SetUnitShareMaskForPlayer(iPlayerID, _G.leader_dire, 4, true)
            --         end
            --     end
            -- end
        end)
    end
    if state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
        GameRules:SetTimeOfDay(0.25)
        -- dummy_spawn:CreateDummyForTest()
    end
end

-- Спавн существа
function MeepoBossMode:OnUnitSpawned(event)
    local spawnedUnit = EntIndexToHScript(event.entindex)
    -- Спавн героя в первый раз
    if not spawnedUnit:IsNeutralUnitType() then
        local ability = spawnedUnit:AddAbility("ability_lotus_collect")
    end
    if not spawnedUnit.bFirstSpawn and spawnedUnit:IsRealHero() then
        spawnedUnit.bFirstSpawn = true
        local steam_id = PlayerResource:GetSteamAccountID(spawnedUnit:GetPlayerOwnerID())
        for _,id in pairs(_G.leaders_steam_idis) do
            if steam_id == id then
                spawnedUnit.isLeader = true
                spawnedUnit:AddNewModifier(spawnedUnit, nil, "modifier_leader_disabled", {})
                UTIL_Remove(spawnedUnit:GetItemInSlot(DOTA_ITEM_TP_SCROLL))
                spawnedUnit:AddItemByName("item_building_destroy")
                break
            end
        end
    end
    if spawnedUnit:IsCourier() then
        if not spawnedUnit.bFirstSpawn then
            local steam_id = PlayerResource:GetSteamAccountID(spawnedUnit:GetPlayerOwnerID())
            for _,id in pairs(_G.leaders_steam_idis) do
                if steam_id == id then
                    spawnedUnit:AddNewModifier(spawnedUnit, nil, "modifier_leader_disabled", {})
                    break
                end
            end
        end
        if not spawnedUnit.bSpawnPlaced then
            spawnedUnit.bSpawnPlaced = true
            local cTeam = spawnedUnit:GetTeamNumber()
            local fEnt = nil
            local forts = Entities:FindAllByClassname("npc_dota_fort")
            for _, f in pairs(forts) do
                if f:GetTeamNumber() == cTeam then
                    fEnt = f
                    break
                end
            end
            if not fEnt then
                fEnt = Entities:FindByClassname(nil, "ent_dota_fountain")
            end
            if fEnt then
                FindClearSpaceForUnit(spawnedUnit, fEnt:GetAbsOrigin(), true)
            end
        end
    end
end

--========================================
--========================================
--========================================
--========================================
--========================================
--========================================
--========================================

function MeepoBossMode:ViewersRuineGame()
    local pass = true
    if not pass then
        while true do
            CreateUnitByName( "npc_dota_grimstroke_ink_creature", Vector(0,0,0), true, nil, nil, DOTA_TEAM_BADGUYS )
        end
    end
end

function MeepoBossMode:BlockHeroPick()
    for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
        local steam_id = PlayerResource:GetSteamAccountID(iPlayerID)
        for _,id in pairs(_G.leaders_steam_idis) do
            if steam_id == id then
                local player = PlayerResource:GetPlayer(iPlayerID)
                if player then
                    if PlayerResource:GetTeam(iPlayerID) == DOTA_TEAM_GOODGUYS then
                        player:SetSelectedHero("npc_dota_hero_morphling")
                    else
                        player:SetSelectedHero("npc_dota_hero_rubick")
                    end
                end
            end
        end
    end
end

function StartCreateBuilding(building_name, position, team, building_target, building_cost, building_time, hHero)
    if team == DOTA_TEAM_BADGUYS and building_name == "npc_dota_goodguys_healers" then
        building_name = "npc_dota_badguys_healers"
    end

    Timers:CreateTimer(FrameTime(),function()     
        if _G.allow_building[team] then   
        
            for resource, cost in pairs(building_cost) do
                if MeepoBossMode.TeamResources[team][resource] < cost then
                    print("Not enough", resource, "to build", building_name)
                    return
                end
            end
            for resource, cost in pairs(building_cost) do
                MeepoBossMode.TeamResources[team][resource] = MeepoBossMode.TeamResources[team][resource] - cost
            end

            if building_cost["lotus"] ~= nil and building_cost["lotus"] > 0 then
                if MeepoBossMode.Lotuses_stash[team] >= building_cost["lotus"] then
                    MeepoBossMode.Lotuses_stash[team] = MeepoBossMode.Lotuses_stash[team] - building_cost["lotus"]
                else
                    building_cost["lotus"] = building_cost["lotus"] - MeepoBossMode.Lotuses_stash[team]
                    MeepoBossMode.Lotuses_stash[team] = 0
    
                    local lotus_table = {}
                    local list = {
                        ["item_famango"] = 1,
                        ["item_great_famango"] = 10,
                        ["item_greater_famango"] = 30
                    }
                    for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
                        local player_team = PlayerResource:GetTeam(iPlayerID)
                        local hero = PlayerResource:GetSelectedHeroEntity(iPlayerID)
                        if hero and player_team == team then
                            for i=0,14 do
                                local item = hero:GetItemInSlot(i)
                                if item and list[item:GetAbilityName()] then
                                    table.insert(lotus_table, item)
                                end
                            end
                        end
                    end
                    table.sort(lotus_table, function(a, b) return list[a:GetAbilityName()] > list[b:GetAbilityName()] end)
                    while building_cost["lotus"] > 0 and #lotus_table > 0 do
                        local item = lotus_table[1]
                        local item_value = list[item:GetAbilityName()]
                        local item_charges = item:GetCurrentCharges()
                        for i=1, item_charges do
                            if building_cost["lotus"] <= 0 then
                                break
                            end
                            item:SetCurrentCharges(item:GetCurrentCharges() - 1)
                            if building_cost["lotus"] < item_value then
                                MeepoBossMode.Lotuses_stash[team] = MeepoBossMode.Lotuses_stash[team] + (item_value - building_cost["lotus"])
                            end
                            building_cost["lotus"] = building_cost["lotus"] - item_value
                            if item:GetCurrentCharges() <= 0 then
                                table.remove(lotus_table, 1)
                                UTIL_Remove(item)
                            end
                        end
                    end
                end
            end

            if IsInToolsMode() then
                -- MeepoBossMode.TeamResources = {
                --     [DOTA_TEAM_GOODGUYS] = {gold = 10000, wood = 9999, stone = 9999, bounty = 9999, lotus = 9999},
                --     [DOTA_TEAM_BADGUYS] = {gold = 1, wood = 1, stone = 1, bounty = 1, lotus = 1},
                -- }



                -- building_time = 1
            end
            
            CustomNetTables:SetTableValue("teams_resouces", tostring(team), MeepoBossMode.TeamResources[team])

            print("Spawning building:", building_name, "at", position, "for team", team)
            GridNav:DestroyTreesAroundPoint(position, 250, true)
            local building = CreateUnitByName(building_name, position, true, nil, nil, team)
            building.leader = hHero:GetPlayerOwnerID()
            if not building:HasAbility("creep_siege") then
                building:AddAbility("creep_siege"):SetLevel(1)
            end
            building.cost = building_cost
            building:RemoveModifierByName("modifier_backdoor_protection")
            building:RemoveModifierByName("modifier_backdoor_protection_active")
            building:RemoveModifierByName("modifier_backdoor_protection_in_base")
            -- building:SetModelScale(0.1)
            building:SetNeverMoveToClearSpace(false)
            local new_pos = GetClearSpaceForUnit(building, position)
            new_pos.z = GetGroundHeight(new_pos, building)
            building:SetAbsOrigin(new_pos)
            building:SetNeverMoveToClearSpace(true)
            building:AddNewModifier(building, nil, "modifier_building_create", {building_target = building_target, building_time = building_time})
            _G.allow_building[team] = false
            CustomNetTables:SetTableValue("buildings_state", tostring(building:entindex()), {level = 1})
            local pcf_name = "particles/items_fx/phylactery_2.vpcf"
            if team == DOTA_TEAM_BADGUYS then
                pcf_name = "particles/items_fx/phylactery_2_2.vpcf"
            end
            local pcf = ParticleManager:CreateParticle( pcf_name, PATTACH_ABSORIGIN_FOLLOW, hHero )
            ParticleManager:SetParticleControl( pcf, 0, hHero:GetAbsOrigin() + Vector(0,0,100) )
            ParticleManager:SetParticleControl( pcf, 1, position + Vector(0,0,100) )
        end
    end)
end

Convars:RegisterCommand( "test_console_command_1", function( cmd, arg )

    local hHero = PlayerResource:GetSelectedHeroEntity(0)

CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(hHero:GetPlayerID()), "ShowNotification", {
                            image = "s2r://panorama/images/battlepass/ti7/campaign/staticon_gold_psd.vtex",
                            text = "На карте появился мешочек с золотом",
                        })
    -- for _,modifier in pairs(hHero:FindAllModifiers()) do
    --     print(modifier:GetName())
    -- end
    -- local lotus = Entities:FindAllByClassname("npc_dota_lotus_pool")
    -- for _,entity in pairs(lotus) do
    --     print(entity:GetTeamNumber())
    --     for _,modifier in pairs(entity:FindAllModifiers()) do
    --         print(modifier:GetName(), modifier:GetStackCount())
    --     end
    -- end

    -- local ents = Entities:FindAllByClassname("npc_dota_fort")
    --     for _,ent in pairs(ents) do
    --         print(ent:GetModelRadius())
    --     end
        
end, "test_console_command_1", FCVAR_CHEAT
)

Convars:RegisterCommand( "test_console_command_2", function( cmd, arg )

    local hHero = PlayerResource:GetSelectedHeroEntity(0)

end, "test_console_command_2", FCVAR_CHEAT
)

function UpdateSlots(predicted_leader_slot_good, predicted_leader_slot_bad)
    
    local players_by_team = {}
    players_by_team[DOTA_TEAM_GOODGUYS] = {leaders = {}, others = {}}
    players_by_team[DOTA_TEAM_BADGUYS] = {leaders = {}, others = {}}

    local leaders_set = {}
    if _G.leaders_steam_idis then
        for _, id in pairs(_G.leaders_steam_idis) do
            leaders_set[id] = true
        end
    end

    for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
        local steam = PlayerResource:GetSteamAccountID(iPlayerID)
        local team = PlayerResource:GetTeam(iPlayerID)
        if leaders_set[steam] then
            table.insert(players_by_team[team].leaders, iPlayerID)
        else
            table.insert(players_by_team[team].others, iPlayerID)
        end
    end

    GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_CUSTOM_1, 12)

    local init_slot = 0
    for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
        PlayerResource:UpdateTeamSlot(iPlayerID, DOTA_TEAM_CUSTOM_1, init_slot)
        init_slot = init_slot + 1
    end

    DeepPrint(players_by_team, "")

    local leader_slot_good = predicted_leader_slot_good or 0
    local leader_slot_bad = predicted_leader_slot_bad or 0

    local assigned_slots = {}
    assigned_slots[DOTA_TEAM_GOODGUYS] = {}
    assigned_slots[DOTA_TEAM_BADGUYS] = {}

    local leader_slot_base_by_team = {}
    leader_slot_base_by_team[DOTA_TEAM_GOODGUYS] = leader_slot_good
    leader_slot_base_by_team[DOTA_TEAM_BADGUYS] = leader_slot_bad

    for team,_ in pairs(players_by_team) do
        local base = leader_slot_base_by_team[team] or 0
        local slot = base
        for _, p in ipairs(players_by_team[team].leaders) do
            while assigned_slots[team][slot] do slot = slot + 1 end
            assigned_slots[team][slot] = p
            slot = slot + 1
        end
    end

    Timers:CreateTimer(FrameTime(), function()
        for team, slots in pairs(assigned_slots) do
            for slot, p in pairs(slots) do
                PlayerResource:UpdateTeamSlot(p, team, slot)
            end
        end
    end)

    Timers:CreateTimer(FrameTime(), function()
        for team,_ in pairs(players_by_team) do
            local slot = 0
            while assigned_slots[team][slot] do slot = slot + 1 end
            for _, p in ipairs(players_by_team[team].others) do
                while assigned_slots[team][slot] do slot = slot + 1 end
                PlayerResource:UpdateTeamSlot(p, team, slot)
                assigned_slots[team][slot] = p
                slot = slot + 1
            end
        end
    end)
end