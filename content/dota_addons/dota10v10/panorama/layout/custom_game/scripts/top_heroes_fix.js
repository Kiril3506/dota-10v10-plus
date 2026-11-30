var heroes_portrait = 
{
    "morphling" : true,
    "rubick" : true
}

let topbar = FindDotaHudElement("topbar")
function TopHeroesFix()
{ 
    if (!topbar) {
        topbar = FindDotaHudElement("topbar")
    }
    let TopBarRadiantPlayersContainer = topbar.FindChildTraverse("TopBarRadiantPlayersContainer")
    if (TopBarRadiantPlayersContainer)
    {
        for (var i = 0; i < Object.keys(heroes_portrait).length; i++) 
        {
            for (var d = 0; d < TopBarRadiantPlayersContainer.GetChildCount(); d++) 
            {
                let HeroImage = TopBarRadiantPlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == Object.keys(heroes_portrait)[i])
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        // if (Players.GetTeam( Game.GetLocalPlayerID()) == 2) {
                            fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_allied_coach_psd.vtex")';
                        // }
                        // else {
                        //     fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_enemy_coach_psd.vtex")';
                        // }
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            }
        }
    }
    let TopBarDirePlayersContainer = topbar.FindChildTraverse("TopBarDirePlayersContainer")
    if (TopBarDirePlayersContainer)
    {
        for (var i = 0; i < Object.keys(heroes_portrait).length; i++) 
        {
            for (var d = 0; d < TopBarDirePlayersContainer.GetChildCount(); d++) 
            {
                let HeroImage = TopBarDirePlayersContainer.GetChild(d).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == Object.keys(heroes_portrait)[i])
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        // if (Players.GetTeam( Game.GetLocalPlayerID()) == 2) {
                        //     fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_allied_coach_psd.vtex")';
                        // }
                        // else {
                            fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_enemy_coach_psd.vtex")';
                        // }
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            }
        }
    }

    $.Schedule(0.5 , TopHeroesFix);
}

let scoreboard = FindDotaHudElement("scoreboard");
function LeftHeroesFix()
{
    if (!scoreboard) {
        scoreboard = FindDotaHudElement("scoreboard")
    }
    let RadiantTeamContainer = scoreboard.FindChildTraverse("RadiantTeamContainer")
    if (RadiantTeamContainer)
    {
        for (var i = 0; i < Object.keys(heroes_portrait).length; i++) 
        {
            for (var d = 0; d < RadiantTeamContainer.GetChildCount(); d++) 
            {
                let HeroImage = RadiantTeamContainer.GetChild(d).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == Object.keys(heroes_portrait)[i])
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        // if (Players.GetTeam( Game.GetLocalPlayerID()) == 2) {
                            fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_allied_coach_psd.vtex")';
                        // }
                        // else {
                        //     fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_enemy_coach_psd.vtex")';
                        // }
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            } 
        }
    }
    let DireTeamContainer = scoreboard.FindChildTraverse("DireTeamContainer")
    if (DireTeamContainer)
    {
        for (var i = 0; i < Object.keys(heroes_portrait).length; i++) 
        {
            for (var d = 0; d < DireTeamContainer.GetChildCount(); d++) 
            {
                let HeroImage = DireTeamContainer.GetChild(d).FindChildTraverse("HeroImage")
                if (HeroImage && HeroImage.heroname == Object.keys(heroes_portrait)[i])
                {
                    let fix_hero_portrait = HeroImage.FindChildTraverse("fix_hero_portrait")
                    if (fix_hero_portrait == null)
                    {
                        fix_hero_portrait = $.CreatePanel('Panel', HeroImage, "fix_hero_portrait");
                        fix_hero_portrait.style.width = "100%"
                        fix_hero_portrait.style.height = "100%"
                        // if (Players.GetTeam( Game.GetLocalPlayerID()) == 2) {
                        //     fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_allied_coach_psd.vtex")';
                        // }
                        // else {
                            fix_hero_portrait.style.backgroundImage = 'url( "s2r://' + 'panorama/images/heroes/npc_dota_hero_enemy_coach_psd.vtex")';
                        // }
                        fix_hero_portrait.style.backgroundSize = "100% 100%"
                    } 
                }
            }
        }
    }
 
    $.Schedule(0.5 , LeftHeroesFix);
}

function GetDotaHud()
{
	let hPanel = $.GetContextPanel();

	while ( hPanel && hPanel.id !== 'Hud')
	{
        hPanel = hPanel.GetParent();
	}

	if (!hPanel)
	{
        throw new Error('Could not find Hud root from panel with id: ' + $.GetContextPanel().id);
	}

	return hPanel;
}

function FindDotaHudElement(sId)
{
	return GetDotaHud().FindChildTraverse(sId);
}

TopHeroesFix()
LeftHeroesFix()
