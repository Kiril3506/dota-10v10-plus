GameEvents.Subscribe( "get_hotkey_ability", get_hotkey_ability);
function get_hotkey_ability( event_data ){
    $("#hotkey_plane").RemoveAndDeleteChildren();
    $("#hotkey_plane").visible = true;
    for(i in event_data){
        let parentPanel = $("#hotkey_plane");
        let newChildPanel = $.CreatePanel( "DOTAAbilityImage", parentPanel, "" );
        newChildPanel.style.width = "100px";
        newChildPanel.SetDraggable(true);
        newChildPanel.abilityname = event_data[i];
    }
}

//拖拽技能
$.RegisterEventHandler( 'DragStart', $("#hotkey_plane"), OnDragStart );
$.RegisterEventHandler( 'DragEnd', $("#hotkey_plane"), OnDragEnd);
$.RegisterEventHandler( 'DragEnter', $("#hotkey_plane"), OnDragEnter );
var land_panel,dragPanel,beginPanel;
var cur_position1,cur_position2;

function OnDragStart( click_panel, dragCallbacks )
{
    beginPanel = click_panel;
    cur_position1 = GameUI.GetCursorPosition()
    dragPanel = $.CreatePanel( "DOTAAbilityImage", $.GetContextPanel(), "" );
    dragPanel.style.width= "100px";
    
    dragPanel.abilityname = click_panel.abilityname;
    dragCallbacks.displayPanel = dragPanel;
    dragCallbacks.offsetX = 0; 
    dragCallbacks.offsetY = 0;
    return true;
}

function OnDragEnter( panel, draggedPanel )
{
    land_panel=panel;
    return true;
}

function OnDragEnd( click_panel, draggedPanel )
{
    //cur_position2 = GameUI.GetCursorPosition()
    draggedPanel.DeleteAsync(0)
    let tmp = land_panel.abilityname
    land_panel.abilityname = draggedPanel.abilityname
    beginPanel.abilityname = tmp
    GameEvents.SendCustomGameEventToServer("swap_ability", {ability1:land_panel.abilityname,ability2:beginPanel.abilityname});
    return true;
}

//开关快捷键面板
function toggle_hotkey_panel(){
    if($("#hotkey_plane").visible==true){$("#hotkey_plane").visible = false}else{$("#hotkey_plane").visible = true;GameEvents.SendCustomGameEventToServer("get_hotkey_ability", {});}
    
}