let slider = $("#Slider");
slider.min = 1200;
slider.value = 1201;
slider.max = 18000;
slider.increment = 1;
slider.value = Math.floor(slider.value)

function SliderValueCheck()
{
    var slider = $("#Slider");
    $("#CameraDistance").text = Math.floor(slider.value)
    GameUI.SetCameraDistance( slider.value )
}

function ZoomIn() {
    slider.value -= slider.value / 15
    SliderValueCheck()
}

function ZoomOut() {
    slider.value += slider.value / 15
    SliderValueCheck()
}

function Init() {
    SetKeyBind(
        "F1", 
        ToggleVisibility, 
        () => {}
    )
    SetKeyBind(
        "MWHEELUP",
        ZoomIn,
        () => {}
    )
    SetKeyBind(
        "MWHEELDOWN",
        ZoomOut,
        () => {}
    )
}

function ToggleVisibility() {
    $.GetContextPanel().SetHasClass("Hidden", !$.GetContextPanel().BHasClass("Hidden"))
}

function SetKeyBind(button, press_func, release_func) {
    let bind_name = button + Math.floor(1e9 + Math.random() * 9e9) 
    Game.AddCommand("+" + bind_name, press_func, "", 0);
    Game.AddCommand("-" + bind_name, release_func, "", 0);
    Game.CreateCustomKeyBind(button, "+" + bind_name);
}
Init()
