dummy_spawn = class({})

function dummy_spawn:CreateDummyForTest()
    if GameRules:IsCheatMode() then
        Timers:CreateTimer(0.03,function()
            local hHero = PlayerResource:GetSelectedHeroEntity(0)
            if not hHero then
                return 0.03
            end
            hHero:AddItemByName("item_blink")
            local hPlayer = PlayerResource:GetPlayer(0)
            CreateUnitByName( "npc_dota_hero_target_dummy", Vector(-6707, -5186, 261), true, hHero, hHero, hHero:GetTeamNumber() == DOTA_TEAM_GOODGUYS and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS )
            DebugCreateUnit( hPlayer, "npc_dota_hero_snapfire", hHero:GetTeamNumber() == DOTA_TEAM_GOODGUYS and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS, false,
            function( hEnemy )
                hEnemy:SetControllableByPlayer( 0, false )
                hEnemy:SetRespawnPosition( Vector(-5578, -6343, 261) )
                FindClearSpaceForUnit( hEnemy, Vector(-5578, -6200, 261), false )
                hEnemy:Hold()
                hEnemy:SetIdleAcquire( false )
                hEnemy:SetAcquisitionRange( 0 )
                HeroMaxLevel(hEnemy)
                hEnemy:SetContextThink("43242423", function(hEnemy)
                    if not hEnemy:IsAlive() then
                        hEnemy:SetRespawnPosition( hEnemy:GetAbsOrigin() )
                        hEnemy:SetTimeUntilRespawn(1)
                        return 2
                    end
                    return 0.1
                end, 0.1)
            end )
            HeroMaxLevel(hHero)
            DebugCreateUnit( hPlayer, "npc_dota_hero_pudge", hHero:GetTeamNumber() == DOTA_TEAM_GOODGUYS and DOTA_TEAM_BADGUYS or DOTA_TEAM_GOODGUYS, false,
            function( hEnemy )
                hEnemy:SetControllableByPlayer( 0, false )
                hEnemy:SetRespawnPosition( Vector(-5578, -6343, 261) )
                FindClearSpaceForUnit( hEnemy, Vector(-5578, -6200, 261), false )
                hEnemy:Hold()
                hEnemy:SetIdleAcquire( false )
                hEnemy:SetAcquisitionRange( 0 )
                HeroMaxLevel(hEnemy)
                hEnemy:SetContextThink("43242423", function(hEnemy)
                    if not hEnemy:IsAlive() then
                        hEnemy:SetRespawnPosition( hEnemy:GetAbsOrigin() )
                        hEnemy:SetTimeUntilRespawn(1)
                        return 2
                    end
                    return 0.1
                end, 0.1)
            end )
        end)
    end
end