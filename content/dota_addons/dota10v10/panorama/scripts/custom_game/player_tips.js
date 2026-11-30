"use strict";

class PlayerTips {
    constructor() {
        this.tipContainer = $.GetContextPanel().FindChildTraverse("PlayerTipsContainer");
        if (this.tipContainer) {
            this.tipContainer.FindChildrenWithClassTraverse("ToastPanel").forEach(i => i.DeleteAsync(0));
        }
        var subscribe = GameEvents.Subscribe_custom || GameEvents.Subscribe;
        subscribe("PlayerTipped", event => this.PlayerTipped(event));

        this.lastAltState = false;
        this.SetupTopBarTips();
        this.CheckAltLoop();
    }

    SetToastPlayer(toast, id, image, label) {
        var info = Game.GetPlayerInfo(id);
        var sourceImage = toast.FindChildTraverse(image);
        var heroImageName = "";

        if (typeof Players !== "undefined" && typeof Players.GetPlayerSelectedHeroName === "function") {
            heroImageName = Players.GetPlayerSelectedHeroName(id);
        }
        if (!heroImageName && info && info.player_selected_hero) {
            heroImageName = info.player_selected_hero;
        }
        if (!heroImageName && typeof Players !== "undefined" && typeof Players.GetPlayerHeroEntityIndex === "function") {
            let ent = Players.GetPlayerHeroEntityIndex(id);
            if (ent !== -1 && typeof Entities !== "undefined") {
                heroImageName = Entities.GetUnitName(ent);
            }
        }
        if (typeof Game.GetHeroImage === "function" && heroImageName) {
            heroImageName = Game.GetHeroImage(id, heroImageName);
        }

        if (sourceImage && heroImageName) {
            sourceImage.SetImage(`file://{images}/heroes/${heroImageName}.png`);
            sourceImage.style.backgroundImage = `url("file://{images}/heroes/${heroImageName}.png"), url("s2r://panorama/images/heroes/${heroImageName}_png.vtex"), url("s2r://panorama/images/heroes/selection/${heroImageName}_png.vtex")`;
            sourceImage.style.backgroundSize = "cover";
            sourceImage.style.backgroundPosition = "center";
            sourceImage.style.backgroundRepeat = "no-repeat";
        }

        var sourceLabel = toast.FindChildTraverse(label);
        if (sourceLabel) {
            sourceLabel.text = (info && info.player_name) ? info.player_name : ("Player " + id);
        }
    }

    PlayerTipped(event) {
        if (!this.tipContainer) {
            this.tipContainer = $.GetContextPanel().FindChildTraverse("PlayerTipsContainer");
        }
        if (!this.tipContainer) return;

        var toast = $.CreatePanel("Panel", this.tipContainer, "TipToast", {
            class: "ToastPanel"
        });

        let phrase = (event.phrase && event.phrase !== "") ? event.phrase : "ХВАЛИТ";
        let upper = phrase.toUpperCase();
        let hasCustomVoice = (upper.indexOf("НАЙС") !== -1 || upper.indexOf("ЗАВАЛИСЬ") !== -1 || upper.indexOf("СДАВАЙСЯ") !== -1 || upper.indexOf("С ТОБОЙ") !== -1 || upper.indexOf("НЕ ВЫИГРАТЬ") !== -1);
        if (!hasCustomVoice) {
            Game.EmitSound("UI.Tip_Player");
        }

        toast.BLoadLayoutSnippet("PlayerTipToast");

        let icon_name = event.image || "1";
        toast.AddClass("TipTheme_" + icon_name);

        this.SetToastPlayer(toast, event.caster, "SourceHeroImage", "SourceHeroLabel");
        this.SetToastPlayer(toast, event.target, "TargetHeroImage", "TargetHeroLabel");

        let tipLabel = toast.FindChildTraverse("TipLabel");
        if (tipLabel) {
            tipLabel.text = phrase;
        }

        let image = toast.FindChildTraverse("TipCustomImage");
        if (image) {
            image.SetImage("file://{images}/custom_game/tips/tip_" + icon_name + ".png");
        }

        toast.AddClass("ToastVisible");
        $.Schedule(4.5, () => {
            toast.RemoveClass("ToastVisible");
            toast.DeleteAsync(0.31);
        });
    }

    GetAllTopBarPlayerPanels() {
        let topBar = typeof FindDotaHudElement === "function" ? FindDotaHudElement("topbar") : null;
        if (!topBar) return [];

        let panels = [];
        let containers = [
            topBar.FindChildTraverse("TopBarRadiantPlayersContainer"),
            topBar.FindChildTraverse("TopBarDirePlayersContainer"),
            topBar.FindChildTraverse("TopBarRadiantTeam"),
            topBar.FindChildTraverse("TopBarDireTeam")
        ];

        for (let container of containers) {
            if (!container) continue;
            let count = container.GetChildCount();
            for (let i = 0; i < count; i++) {
                let child = container.GetChild(i);
                if (child) {
                    let pID = child.GetAttributeInt("player_id", -1);
                    if (pID !== -1) {
                        panels.push({ panel: child, playerId: pID });
                    }
                }
            }
        }

        for (let pID = 0; pID < 24; pID++) {
            let p = topBar.FindChildTraverse("RadiantPlayer" + pID) || 
                    topBar.FindChildTraverse("DirePlayer" + pID) ||
                    topBar.FindChildTraverse("player_" + pID);
            if (p) {
                if (!panels.some(item => item.panel === p)) {
                    panels.push({ panel: p, playerId: pID });
                }
            }
        }

        return panels;
    }

    SetupTopBarTips() {
        let players = this.GetAllTopBarPlayerPanels();
        let isAlt = GameUI.IsAltDown();
        let localPlayerId = Game.GetLocalPlayerID();

        for (let item of players) {
            let pID = item.playerId;
            let playerPanel = item.panel;

            if (pID === localPlayerId) {
                continue;
            }

            let tipContainer = playerPanel.FindChildTraverse("PlayerTipContainer");
            if (!tipContainer) {
                tipContainer = $.CreatePanel("Panel", playerPanel, "PlayerTipContainer");
                tipContainer.style.horizontalAlign = "center";
                tipContainer.style.verticalAlign = "top";
                tipContainer.style.marginTop = "44px";
                tipContainer.style.width = "54px";
                tipContainer.style.height = "20px";
                tipContainer.style.zIndex = "50";
                tipContainer.style.visibility = isAlt ? "visible" : "collapse";
                tipContainer.style.opacity = isAlt ? "1.0" : "0.0";

                let tipButton = $.CreatePanel("Button", tipContainer, "PlayerTipButton");
                tipButton.style.width = "54px";
                tipButton.style.height = "20px";
                tipButton.style.backgroundColor = "gradient(linear, 0% 0%, 0% 100%, from(#423621), to(#1a1e22))";
                tipButton.style.border = "1px solid #76716b";
                tipButton.style.borderRadius = "3px";
                tipButton.style.boxShadow = "#ff8700 0px 0px 4px -1px";
                tipButton.style.flowChildren = "right";
                tipButton.style.align = "center center";

                let tipImage = $.CreatePanel("Panel", tipButton, "PlayerTipImage");
                tipImage.style.width = "14px";
                tipImage.style.height = "14px";
                tipImage.style.marginLeft = "3px";
                tipImage.style.marginRight = "2px";
                tipImage.style.verticalAlign = "center";
                tipImage.style.backgroundImage = 'url("s2r://panorama/images/dota_plus/currency_icon_png.vtex")';
                tipImage.style.backgroundSize = "contain";
                tipImage.style.backgroundRepeat = "no-repeat";
                tipImage.style.backgroundPosition = "center";

                let tipLabel = $.CreatePanel("Label", tipButton, "PlayerTipLabel");
                tipLabel.text = "TIP";
                tipLabel.style.fontSize = "12px";
                tipLabel.style.letterSpacing = "1px";
                tipLabel.style.color = "#fe9d31";
                tipLabel.style.textTransform = "uppercase";
                tipLabel.style.fontWeight = "bold";
                tipLabel.style.verticalAlign = "center";
                tipLabel.style.marginTop = "1px";

                tipButton.SetPanelEvent("onactivate", () => {
                    if (tipButton.BHasClass("Cooldown")) return;
                    tipButton.AddClass("Cooldown");
                    $.Schedule(2.0, () => tipButton.RemoveClass("Cooldown"));
                    GameEvents.SendCustomGameEventToServer("tip_player", {
                        target: pID
                    });
                });
            } else {
                tipContainer.style.visibility = isAlt ? "visible" : "collapse";
                tipContainer.style.opacity = isAlt ? "1.0" : "0.0";
            }
        }

        $.Schedule(1.0, () => this.SetupTopBarTips());
    }

    CheckAltLoop() {
        let isAlt = GameUI.IsAltDown();
        if (this.lastAltState !== isAlt) {
            this.lastAltState = isAlt;
            this.UpdateTipButtonsVisibility(isAlt);
        }
        $.Schedule(0.03, () => this.CheckAltLoop());
    }

    UpdateTipButtonsVisibility(isAlt) {
        let players = this.GetAllTopBarPlayerPanels();
        for (let item of players) {
            let tipContainer = item.panel.FindChildTraverse("PlayerTipContainer");
            if (tipContainer) {
                tipContainer.style.visibility = isAlt ? "visible" : "collapse";
                tipContainer.style.opacity = isAlt ? "1.0" : "0.0";
            }
        }
    }
}

var player_tips = new PlayerTips();
