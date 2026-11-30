GameEvents.Subscribe("CreateIngameErrorMessage", function(data) 
{
    GameEvents.SendEventClientSide("dota_hud_error_message", 
    {
        "splitscreenplayer": 0,
        "reason": data.reason || 80,
        "message": data.message
    })
})

GameUI.CustomUIConfig().team_select = 
{
    "bShowSpectatorTeam" : true
}