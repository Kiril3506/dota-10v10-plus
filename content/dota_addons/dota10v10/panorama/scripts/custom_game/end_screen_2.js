/**
    DISCLAIMER:
    This file is heavily inspired and based on the open sourced code from Angel Arena Black Star, respecting their Apache-2.0 License.
    Thanks to Angel Arena Black Star.
 */

var imagefile = {
  npc_dota_hero_meepo: 'file://{images}/heroes/npc_dota_hero_meepo_custom.png',
  npc_dota_hero_techies: 'file://{images}/heroes/npc_dota_hero_techies_custom.png',
  npc_dota_hero_broodmother: 'file://{images}/heroes/npc_dota_hero_broodmother_custom.png',
  npc_dota_hero_visage: 'file://{images}/heroes/npc_dota_hero_visage_custom.png',
  npc_dota_hero_chen: 'file://{images}/heroes/npc_dota_hero_chen_custom.png',
  npc_dota_hero_pangolier: 'file://{images}/heroes/npc_dota_hero_pangolier_custom.png',
  npc_dota_hero_phantom_lancer: 'file://{images}/heroes/npc_dota_hero_phantom_lancer_custom.png',
  npc_dota_hero_brewmaster: 'file://{images}/heroes/npc_dota_hero_brewmaster_custom.png',
  npc_dota_hero_dark_seer: 'file://{images}/heroes/npc_dota_hero_dark_seer_custom.png',
};

var _ = (GameUI.CustomUIConfig && GameUI.CustomUIConfig()._) ? GameUI.CustomUIConfig()._ : undefined;

var LOADING_STATUS_OFFLINE = 3;

function FinishGame() {
  Game.FinishGame();
  Game.LeaveCurrentGame();
}

function IsMemberByPlayerId(playerId) {
  try {
    var memberTable = CustomNetTables.GetTableValue('member_table', playerId.toString());
    if (memberTable && memberTable.is_member) return true;
  } catch (e) {}
  return false;
}

/**
 * Creates Panel snippet and sets all player-releated information
 *
 * @param {Number} playerId Player ID
 * @param {Panel} rootPanel Panel that will be parent for that player
 */
function Snippet_Player(playerId, rootPanel, index) {
  try {
    var panel = $.CreatePanel('Panel', rootPanel, '');
    panel.BLoadLayoutSnippet('Player');
    panel.SetHasClass('IsLocalPlayer', playerId === Game.GetLocalPlayerID());

    var playerData = CustomNetTables.GetTableValue('player_stats', playerId.toString());
    var playerInfo = Game.GetPlayerInfo(playerId);

    var playerAvatar = panel.FindChildTraverse('PlayerAvatar');
    var playerNameScoreboard = panel.FindChildTraverse('PlayerNameScoreboard');
    var botNameScoreboard = panel.FindChildTraverse('BotNameScoreboard');

    if (playerInfo && playerInfo.player_steamid && playerInfo.player_steamid !== '0') {
      if (playerAvatar) playerAvatar.steamid = playerInfo.player_steamid;
      if (playerNameScoreboard) playerNameScoreboard.steamid = playerInfo.player_steamid;
      if (botNameScoreboard) botNameScoreboard.visible = false;
    } else {
      if (playerAvatar && playerInfo && playerInfo.player_steamid) {
        playerAvatar.steamid = playerInfo.player_steamid;
      }
      if (playerNameScoreboard) playerNameScoreboard.visible = false;
      if (botNameScoreboard) botNameScoreboard.visible = true;
    }

    try {
      if (typeof IsMemberByPlayerId === 'function' && IsMemberByPlayerId(playerId)) {
        panel.AddClass('IsMemberShip');
        const membershipString = $.Localize('#player_member_ship');
        const membershipIcon = panel.FindChildTraverse('PlayerMemberShip');

        if (membershipIcon) {
          membershipIcon.SetPanelEvent('onmouseover', () => {
            $.DispatchEvent('DOTAShowTextTooltip', membershipIcon, membershipString);
          });
          membershipIcon.SetPanelEvent('onmouseout', () => {
            $.DispatchEvent('DOTAHideTextTooltip');
          });
          membershipIcon.SetPanelEvent('onactivate', () => {
            GameEvents.SendCustomGameEventToAllClients('hud_open_page', {
              page: 'profile',
              param: 'member',
              playerId: Game.GetLocalPlayerID(),
            });
          });
        }
      }
    } catch (e) {
      $.Msg('Error checking membership: ', e);
    }

    panel.index = index; // For backwards compatibility
    panel.style.animationDelay = (index * 0.3) + 's';
    $.Schedule(index * 0.3, function () {
      try {
        panel.AddClass('AnimationEnd');
      } catch (e) {}
    });

    const heroName = Players.GetPlayerSelectedHero(playerId) || '';
    var heroIcon = panel.FindChildTraverse('HeroIcon');
    if (heroIcon) {
      if (imagefile[heroName]) {
        heroIcon.SetImage(imagefile[heroName]);
      } else if (heroName) {
        heroIcon.SetImage('file://{images}/heroes/' + heroName + '.png');
      }
    }
    panel.SetDialogVariableInt('hero_level', Players.GetLevel(playerId) || 1);
    panel.SetDialogVariable('hero_name', heroName ? $.Localize('#' + heroName) : '');

    panel.SetDialogVariableInt('kills', Players.GetKills(playerId) || 0);
    panel.SetDialogVariableInt('deaths', Players.GetDeaths(playerId) || 0);
    panel.SetDialogVariableInt('assists', Players.GetAssists(playerId) || 0);
    panel.SetDialogVariableInt('lasthits', Players.GetLastHits(playerId) || 0);

    const totalEarnedGold = Players.GetTotalEarnedGold(playerId) || 0;
    const virtualGoldData = CustomNetTables.GetTableValue('player_virtual_gold', playerId.toString());
    const transferredBackTotal = (virtualGoldData && virtualGoldData.transferred_back_total) ? virtualGoldData.transferred_back_total : 0;
    const adjustedGold = Math.max(0, totalEarnedGold - transferredBackTotal);
    panel.SetDialogVariableInt('money', adjustedGold);

    panel.SetDialogVariableInt('heroDamage', (playerData && playerData.heroDamage) ? playerData.heroDamage : 0);
    panel.SetDialogVariableInt('damagereceived', (playerData && playerData.damagereceived) ? playerData.damagereceived : 0);
    panel.SetDialogVariableInt('heroHealing', (playerData && playerData.healing) ? playerData.healing : 0);
    panel.SetDialogVariableInt('towerKills', (playerData && playerData.towerKills) ? playerData.towerKills : 0);
    panel.SetDialogVariableInt('stuns', Math.round((playerData && playerData.stuns) ? playerData.stuns : 0));
    const conductDelta = (playerData && playerData.conductDelta) ? playerData.conductDelta : 0;
    const conductPoint = (playerData && playerData.conductPoint) ? playerData.conductPoint : 100;
    const points = (playerData && playerData.points) ? playerData.points : 0;
    const dailyTask = playerData ? playerData.dailyTask : null;
    const pointsContainer = panel.FindChildTraverse('PointsLabel');
    const pointsValueLabel = panel.FindChildTraverse('PointsValue');
    const pointsModifierLabel = panel.FindChildTraverse('PointsModifier');
    const dailyTaskBadge = panel.FindChildTraverse('DailyTaskBadge');

    if (pointsValueLabel) pointsValueLabel.text = String(points);

    if (pointsModifierLabel) {
      if (conductDelta !== 0) {
        const sign = conductDelta > 0 ? '+' : '-';
        pointsModifierLabel.text = sign + Math.abs(conductDelta);
        pointsModifierLabel.visible = true;
      } else {
        pointsModifierLabel.visible = false;
      }
    }

    if (dailyTaskBadge) {
      if (dailyTask) {
        const dailyTaskValueLabel = dailyTaskBadge.FindChildTraverse('DailyTaskBadgeValue');
        if (dailyTaskValueLabel) dailyTaskValueLabel.text = '+' + (dailyTask.rewardSeasonPoint || 0);
        dailyTaskBadge.visible = true;
      } else {
        dailyTaskBadge.visible = false;
      }
    }

    if (pointsContainer) {
      const tooltipLines = [];
      if (dailyTask) {
        try {
          const dailyTaskTooltip = BuildDailyTaskTooltip(dailyTask);
          if (dailyTaskTooltip) tooltipLines.push(dailyTaskTooltip);
        } catch (e) {}
      }
      if (conductDelta !== 0) {
        let tooltipKey;
        if (conductDelta > 0) {
          tooltipKey = '#conduct_point_bonus_tooltip';
        } else if (conductPoint < 60) {
          tooltipKey = '#conduct_point_heavy_penalty_tooltip';
        } else {
          tooltipKey = '#conduct_point_light_penalty_tooltip';
        }
        try {
          tooltipLines.push($.Localize(tooltipKey).replace('{0}', conductPoint));
        } catch (e) {}
      }
      if (tooltipLines.length > 0) {
        const tooltipText = tooltipLines.join('<br>');
        pointsContainer.SetPanelEvent('onmouseover', () => {
          $.DispatchEvent('DOTAShowTextTooltip', pointsContainer, tooltipText);
        });
        pointsContainer.SetPanelEvent('onmouseout', () => {
          $.DispatchEvent('DOTAHideTextTooltip');
        });
      } else {
        pointsContainer.ClearPanelEvent('onmouseover');
        pointsContainer.ClearPanelEvent('onmouseout');
      }
    }

    panel.SetDialogVariableInt('strength', (playerData && playerData.str) ? playerData.str : 0);
    panel.SetDialogVariableInt('agility', (playerData && playerData.agi) ? playerData.agi : 0);
    panel.SetDialogVariableInt('intellect', (playerData && playerData.int) ? playerData.int : 0);

    const heroIndex = Players.GetPlayerHeroEntityIndex(playerId);

    var itemsContainer = panel.FindChildTraverse('ItemsContainer');
    if (itemsContainer) {
      for (var i = 0; i < 6; i++) {
        CreateItemImage(itemsContainer, heroIndex, i);
      }
    }

    var neutralItemContainer = panel.FindChildTraverse('NeutralItemContainer');
    if (neutralItemContainer) {
      CreateItemImage(neutralItemContainer, heroIndex, 16);
    }

    var neutralPassiveContainer = panel.FindChildTraverse('NeutralItemPassiveContainer');
    if (neutralPassiveContainer) {
      CreateItemImage(neutralPassiveContainer, heroIndex, 17);
    }

    const steamAccountID = playerData ? playerData.steamId : null;
    const abilitiesContainer = panel.FindChildTraverse('AbilitiesContainer');
    const isBot = !playerInfo || playerInfo.player_steamid === '0';

    if (abilitiesContainer) {
      if (isBot) {
        const botAbilityData = CustomNetTables.GetTableValue(
          'bot_passive_abilities',
          playerId.toString(),
        );
        if (botAbilityData) {
          if (botAbilityData.passiveAbilityName1) {
            CreateAbilityImage(abilitiesContainer, botAbilityData.passiveAbilityName1);
          }
          if (botAbilityData.passiveAbilityName2) {
            CreateAbilityImage(abilitiesContainer, botAbilityData.passiveAbilityName2);
          }
        }
      } else if (steamAccountID) {
        const lotteryStatus = CustomNetTables.GetTableValue('lottery_status', steamAccountID);
        if (lotteryStatus) {
          if (lotteryStatus.activeAbilityName) {
            CreateAbilityImage(abilitiesContainer, lotteryStatus.activeAbilityName);
          }
          if (lotteryStatus.passiveAbilityName) {
            CreateAbilityImage(abilitiesContainer, lotteryStatus.passiveAbilityName);
          }
          if (lotteryStatus.passiveAbilityName2) {
            CreateAbilityImage(abilitiesContainer, lotteryStatus.passiveAbilityName2);
          }
        }
      }
    }
  } catch (err) {
    $.Msg('Snippet_Player exception for playerId ' + playerId + ': ', err);
  }
}

function BuildDailyTaskTooltip(candidate) {
  if (!candidate) return null;
  const scopeKey = candidate.scope === 'personal_hero' ? 'hero' : 'general';
  const key = '#dailytask_task_' + scopeKey + '_' + (candidate.metric || '');
  const template = $.Localize(key);
  if (template === key) return null;
  const hero = candidate.heroName ? $.Localize('#' + candidate.heroName) : '';
  const target = String(candidate.target || '').replace(/\\B(?=(\\d{3})+(?!\\d))/g, ',');
  const sentence = template.replace(/\{hero\}/g, hero).replace(/\{target\}/g, target);
  return $.Localize('#dailytask_settlement_tooltip_prefix') + sentence;
}

function CreateAbilityImage(abilitiesContainer, abilityName) {
  if (!abilitiesContainer || !abilityName) return;
  const abilityPanel = $.CreatePanel('DOTAAbilityImage', abilitiesContainer, '', {
    abilityname: abilityName,
    showtooltip: true,
  });
  abilityPanel.AddClass('AbilityImage');
}

function CreateItemImage(container, heroIndex, slotIndex) {
  if (!container) return null;
  const itemPanel = $.CreatePanel('DOTAItemImage', container, '');
  if (heroIndex > 0) {
    const itemIndex = Entities.GetItemInSlot(heroIndex, slotIndex);
    if (itemIndex > 0) {
      itemPanel.itemname = Abilities.GetAbilityName(itemIndex);
      itemPanel.contextEntityIndex = itemIndex;
    }
  }
  return itemPanel;
}

/**
 * Creates Team snippet and all in-team information
 *
 * @param {Number} team Team Index
 */
function Snippet_Team(team) {
  var teamsContainer = $("#TeamsContainer");
  if (!teamsContainer) return;

  var panel = $.CreatePanel('Panel', teamsContainer, '');
  panel.BLoadLayoutSnippet('Team');
  panel.SetHasClass('IsRight', true);
  panel.SetHasClass('IsWinner', Game.GetGameWinner() === team);

  const gameOptions = CustomNetTables.GetTableValue('game_options', 'game_options');
  const gameDifficultyData = CustomNetTables.GetTableValue('game_difficulty', 'all');
  const gameDifficulty = (gameDifficultyData && gameDifficultyData.difficulty) ? gameDifficultyData.difficulty : 0;

  var goldXpMultiplierPanel = panel.FindChildTraverse('GoldXpMultiplier');
  var towerPowerPanel = panel.FindChildTraverse('TowerPower');

  if (team === 2) {
    if (gameDifficulty > 0) {
      if (goldXpMultiplierPanel) {
        goldXpMultiplierPanel.text = $.Localize('#game_difficulty_title') + ' N' + gameDifficulty;
        goldXpMultiplierPanel.style.marginTop = '8px';
        goldXpMultiplierPanel.style.fontSize = '26px';
      }
    } else {
      if (goldXpMultiplierPanel && gameOptions && gameOptions.multiplier_radiant !== undefined) {
        goldXpMultiplierPanel.text =
          $.Localize('#player_multiplier') +
          ': x' + Number(gameOptions.multiplier_radiant).toFixed(1).replace(/\\.0+$/, '');
      }
      if (towerPowerPanel && gameOptions && gameOptions.tower_power_pct !== undefined) {
        towerPowerPanel.text =
          $.Localize('#tower_power') + ': ' + gameOptions.tower_power_pct + '%';
      }
    }
  } else {
    if (gameDifficulty > 0) {
      //
    } else {
      if (goldXpMultiplierPanel && gameOptions && gameOptions.multiplier_dire !== undefined) {
        goldXpMultiplierPanel.text =
          $.Localize('#player_multiplier') +
          ': x' + Number(gameOptions.multiplier_dire).toFixed(1).replace(/\\.0+$/, '');
      }
      if (towerPowerPanel && gameOptions && gameOptions.tower_power_pct !== undefined) {
        towerPowerPanel.text =
          $.Localize('#tower_power') + ': ' + gameOptions.tower_power_pct + '%';
      }
    }
  }

  const teamDetails = Game.GetTeamDetails(team);
  var teamScore = panel.FindChildTraverse('TeamScore');
  if (teamScore && teamDetails) {
    teamScore.text = teamDetails.team_score;
  }

  var ids = Game.GetPlayerIDsOnTeam(team);
  if (ids) {
    for (var i = 0; i < ids.length; i++) {
      var pid = ids[i];
      if (Players.IsValidPlayerID(pid)) {
        Snippet_Player(pid, panel, i + 1);
      }
    }
  }
}

function OnGameResult(_table, key, value) {
  if (key !== 'ending_data') {
    return;
  }

  if (!value || !value.winner_team_id) {
    return;
  }

  var endScreenWindow = $("#EndScreenWindow");
  if (endScreenWindow) {
    endScreenWindow.visible = true;
  }

  var teamsContainer = $("#TeamsContainer");
  if (teamsContainer) {
    teamsContainer.RemoveAndDeleteChildren();
  }

  try {
    Snippet_Team(2);
  } catch (e) {
    $.Msg('Snippet_Team(2) error: ', e);
  }

  try {
    Snippet_Team(3);
  } catch (e) {
    $.Msg('Snippet_Team(3) error: ', e);
  }

  var result_label = $("#EndScreenVictory");
  if (result_label) {
    if (value.winner_team_id === 2) {
      result_label.text = $.Localize('#custom_end_screen_victory_message');
      result_label.style.color = '#5ebd51';
    } else {
      result_label.text = $.Localize('#custom_end_screen_lose_message');
      result_label.style.color = '#d14343';
    }
  }

  var game_time = $("#GameTime");
  var timerValue = Game.GetDOTATime(false, true);

  if (timerValue > 0 && game_time) {
    var min = Math.floor(timerValue / 60);
    var sec = Math.floor(timerValue % 60);

    var timerText = '';
    timerText += min < 10 ? '0' : '';
    timerText += min;
    timerText += ':';
    timerText += sec < 10 ? '0' : '';
    timerText += sec;
    game_time.text = $.Localize('#DOTA_Lobby_Settings_Scenario_GameTime') + ' ' + timerText;
  }
}

function find_hud_element_safe(find) {
  try {
    if (typeof find_hud_element === 'function') {
      var el = find_hud_element(find);
      if (el) return el;
    }
  } catch (e) {}
  try {
    var p = $.GetContextPanel();
    while (p && p.GetParent()) {
      p = p.GetParent();
    }
    if (p) return p.FindChildTraverse(find);
  } catch (e) {}
  return null;
}

(function () {
  $.Msg('CustomGameEndScreen2.js loaded');
  try {
    GameUI.SetDefaultUIEnabled(DotaDefaultUIElement_t.DOTA_DEFAULT_UI_ENDGAME, false);
  } catch (e) {}

  try {
    var gameEndContainer = find_hud_element_safe('GameEndContainer');
    if (gameEndContainer) {
      gameEndContainer.visible = false;
    }
  } catch (e) {}

  try {
    $.GetContextPanel().RemoveClass('FadeOut');
  } catch (e) {}

  var endScreenWindow = $("#EndScreenWindow");
  if (endScreenWindow) {
    endScreenWindow.visible = false;
  }

  try {
    const loading = CustomNetTables.GetTableValue('loading_status', 'loading_status');
    var offlineHint = $("#OfflineHint");
    if (offlineHint) {
      offlineHint.visible = loading != null && loading.status === LOADING_STATUS_OFFLINE;
    }
  } catch (e) {}

  CustomNetTables.SubscribeNetTableListener('ending_status', OnGameResult);
  OnGameResult(null, 'ending_data', CustomNetTables.GetTableValue('ending_status', 'ending_data'));
})();
