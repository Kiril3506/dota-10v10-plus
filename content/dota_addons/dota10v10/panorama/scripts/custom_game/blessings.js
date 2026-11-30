/** =========================================================================
   CUSTOM HERO CLASH INNATES & BLESSINGS SYSTEM - JAVASCRIPT
   ========================================================================= */

"use strict";

var g_BlessingHudSlot = null;

function GetPanel(id) {
    if (id === "BlessingHudSlot" && g_BlessingHudSlot) {
        return g_BlessingHudSlot;
    }
    var p = $( "#" + id );
    if (p) return p;
    var ctx = $.GetContextPanel();
    if (ctx) {
        var found = ctx.FindChildTraverse(id);
        if (found) return found;
    }
    var hud = GetDotaHud();
    if (hud) {
        return hud.FindChildTraverse(id);
    }
    return null;
}

function GetDotaHud() {
    var panel = $.GetContextPanel();
    while (panel && panel.id !== 'Hud') {
        panel = panel.GetParent();
    }
    if (!panel) {
        return $.GetContextPanel();
    }
    return panel;
}

// =========================================================================
// КАТАЛОГ РАБОЧИХ БЛАГОСЛОВЕНИЙ (20 ПОЛНОСТЬЮ РАБОЧИХ)
// =========================================================================

var g_BlessingsCatalog = [
    {
        "id": "innate_magician",
        "name": "Чародей",
        "icon": "innates/innate_magician",
        "tag": "МАГИЯ",
        "tag_color": "#9c27b0",
        "desc": "Изменяет ваш основной атрибут на <b>Интеллект</b> и даёт бонусный интеллект в размере 1.0x от суммы других характеристик (Сила + Ловкость) плюс +1.0 за уровень.<br><br>Увеличивает область действия всех ваших способностей и предметов на 25%.",
        "upgrades": [
            {
                "id": "magician_increased_int",
                "name": "Волшебник",
                "desc": "Коэффициент конверсии характеристик в интеллект увеличен до 1.6x, а интеллект за уровень — до +1.6."
            },
            {
                "id": "magician_increased_aoe",
                "name": "Магия хаоса",
                "desc": "Бонус к радиусу способностей и предметов увеличен с +25% до +45%."
            },
            {
                "id": "magician_damage_bonus",
                "name": "Архимаг",
                "desc": "Дарует +5% к исходящему урону за каждую активную способность у героя."
            }
        ]
    },
    {
        "id": "innate_healer",
        "name": "Целитель",
        "icon": "innates/innate_healer",
        "tag": "ЗАЩИТА",
        "tag_color": "#388e3c",
        "desc": "Дарует пассивное восстановление здоровья в размере 1% от максимального запаса в секунду и увеличивает всё исходящее лечение на 25%.",
        "upgrades": [
            {
                "id": "healer_increased_effect",
                "name": "Доктор",
                "desc": "Бонус к исходящему лечению увеличен до 35%, а регенерация — до 1.5% от максимального здоровья в секунду."
            },
            {
                "id": "healer_spell_amp",
                "name": "Целительная магия",
                "desc": "Дарует дополнительный урон заклинаний в размере 20% от текущей регенерации здоровья героя."
            },
            {
                "id": "healer_aoe_damage",
                "name": "Аура очищения",
                "desc": "Каждые 0.5 сек. наносит всем врагам в радиусе 500 магический урон в размере 20% от текущей регенерации здоровья героя."
            }
        ]
    },
    {
        "id": "innate_rend",
        "name": "Раздирание",
        "icon": "innates/innate_rend",
        "tag": "АТАКА",
        "tag_color": "#e53935",
        "desc": "Каждая атака накладывает на цель эффект раздирания на 15 сек. (до 20 стаков). Каждый стак снижает броню цели на 1.0.<br><br>Дарует шанс критического удара в размере 2% за каждую единицу отрицательной брони цели (крит: 300% урона).",
        "upgrades": [
            {
                "id": "rend_increased_effect",
                "name": "Рвать и метать",
                "desc": "Снижение брони за каждый стак увеличено с 1.0 до 1.5 (до -30 брони суммарно)."
            },
            {
                "id": "rend_steals_armor",
                "name": "Кража брони",
                "desc": "За каждый снятый стак брони с врага герой получает +0.6 брони (до +12 брони)."
            },
            {
                "id": "rend_bleed",
                "name": "Растерзание",
                "desc": "При перемещении цель получает 5 чистого урона за каждый стак за каждые 100 единиц пройденного расстояния."
            }
        ]
    },
    {
        "id": "innate_trickster",
        "name": "Трикстер",
        "icon": "innates/innate_trickster",
        "tag": "СКОРОСТЬ",
        "tag_color": "#00acc1",
        "desc": "В бою накапливает стаки концентрации каждую секунду (до 10 стаков). Каждый стак дарует +3% к урону, +10 к скорости передвижения (снимает ограничение скорости) и +20 к скорости атаки.<br><br>При достижении максимума число стаков удваивается до 20 (+60% урона, +200 скорости, +400 скорости атаки). Вне боя стаки спадают.",
        "upgrades": [
            {
                "id": "trickster_max_stacks",
                "name": "Сверхконцентрация",
                "desc": "Базовый максимум стаков увеличен с 10 до 16 (при удвоении в бою достигает 32 стаков: +96% к урону, +320 к скорости, +640 к скорости атаки)."
            },
            {
                "id": "trickster_evasion",
                "name": "Иллюзорная защита",
                "desc": "Каждый стак концентрации дополнительно дарует +3% к уклонению и +3% к сопротивлению магии (до +60% / +96%)."
            },
            {
                "id": "trickster_swaps",
                "name": "Теневой обмен",
                "desc": "Раз в 12 секунд при атаке герой меняется местами с целью, обезоруживая её и накладывая 100% шанс промаха на 3 сек."
            }
        ]
    },
    {
        "id": "innate_berserker",
        "name": "Берсерк",
        "icon": "innates/innate_berserker",
        "tag": "АТАКА",
        "tag_color": "#d32f2f",
        "desc": "При получении смертельного урона или падении здоровья ниже 35% герой развеивает с себя все негативные эффекты, получает неуязвимость на 0.75 сек. и впадает в состояние Берсерка на 12 сек.: +25% к исходящему урону, +25% к вампиризму и -20% к входящему урону. Перезарядка: 75 сек.",
        "upgrades": [
            {
                "id": "berserker_bat_reduction",
                "name": "Неистовая ярость",
                "desc": "В состоянии Берсерка дарует +100 к скорости атаки и снижает базовый интервал атаки (BAT) до 1.1."
            },
            {
                "id": "berserker_damage_reduction",
                "name": "Железная кожа",
                "desc": "Снижение входящего урона в состоянии Берсерка усиливается с -20% до -45%."
            },
            {
                "id": "berserker_second_proc",
                "name": "Второе дыхание",
                "desc": "Позволяет эффекту Берсерка сработать второй раз подряд (при падении здоровья ниже 15%) до ухода способности на перезарядку."
            }
        ]
    },
    {
        "id": "innate_blank_soul",
        "name": "Пустая душа",
        "icon": "innates/innate_blank_soul",
        "tag": "АУРА",
        "tag_color": "#7b1fa2",
        "desc": "Излучает ауру пустоты в радиусе 700: снижает сопротивление магии всех врагов на 20% и их сопротивление эффектам на 20%.",
        "upgrades": [
            {
                "id": "bs_increased_effect",
                "name": "Усиление ауры",
                "desc": "Снижение сопротивления магии врагов в ауре увеличено до -35%, а снижение сопротивления эффектам — до -40%."
            },
            {
                "id": "bs_spell_damage",
                "name": "Очищение",
                "desc": "Аура также увеличивает входящий урон по врагам от всех заклинаний и способностей на 20%."
            },
            {
                "id": "bs_buff_ally",
                "name": "Священный покров",
                "desc": "Аура начинает действовать и на союзников, даруя им +25% к сопротивлению магии и +25% к сопротивлению эффектам."
            }
        ]
    },
    {
        "id": "innate_giant_strikes",
        "name": "Удары гиганта",
        "icon": "innates/innate_giant_strikes",
        "tag": "АТАКА",
        "tag_color": "#f57c00",
        "desc": "Ваша скорость атаки зафиксирована на 130. Вся избыточная скорость атаки конвертируется в дополнительный урон (1.5 урона за 1 ед. скорости).",
        "upgrades": [
            {
                "id": "gs_increased_damage",
                "name": "Ещё больше",
                "desc": "Конверсия избыточной скорости атаки увеличена до 2.5 урона за 1 ед. скорости атаки."
            },
            {
                "id": "gs_bonus_attack_speed",
                "name": "Быстрый гигант",
                "desc": "Фиксированная скорость атаки героя увеличена со 130 до 190."
            },
            {
                "id": "gs_titan_mode",
                "name": "Режим Титана",
                "desc": "Увеличивает размер модели героя на 40%, фиксирует дальность атаки на 700 и превращает атаки в дальнобойные снаряды (со скоростью 1200)."
            }
        ]
    },
    {
        "id": "innate_duelist",
        "name": "Дуэлянт",
        "icon": "innates/innate_duelist",
        "tag": "АТАКА",
        "tag_color": "#c2185b",
        "desc": "Если рядом с вами только один вражеский герой (в радиусе 600), вы наносите ему на 30% больше урона и получаете на 20% меньше урона. Победа в дуэли приносит дополнительно 150 золота.",
        "upgrades": [
            {
                "id": "duelist_increased_effect",
                "name": "Мастер дуэлей",
                "desc": "Бонус к исходящему урону в дуэли увеличен до +50%, а снижение входящего урона — до 35%."
            },
            {
                "id": "duelist_gold",
                "name": "Золотая дуэль",
                "desc": "Награда за победу над героем в дуэли увеличена до 300 золота, и навсегда даруется +5 к базовому урону."
            },
            {
                "id": "duelist_curse_removal",
                "name": "Триумф",
                "desc": "Победа в дуэли мгновенно снимает отрицательные эффекты и дарует реинкарнацию при смертельном уроне в дуэли (перезарядка: 180 сек)."
            }
        ]
    },
    {
        "id": "innate_overdrive",
        "name": "Овердрайв",
        "icon": "innates/innate_overdrive",
        "tag": "АТАКА",
        "tag_color": "#e64a19",
        "desc": "При вступлении в бой дарует +110% исходящего урона, который снижается на 4% каждую секунду.<br><br>Перезарядка: 15 сек. после выхода из боя или спада эффекта.",
        "upgrades": [
            {
                "id": "overdrive_increased_effect",
                "name": "Гипердрайв",
                "desc": "Начальный бонус к урону увеличен до +160%."
            },
            {
                "id": "overdrive_min_damage",
                "name": "Предохранитель",
                "desc": "Бонус к урону в бою больше не опускается ниже +30%."
            },
            {
                "id": "overdrive_overtime",
                "name": "Второе дыхание",
                "desc": "Каждая совершенная атака восстанавливает 3% потерянного урона от бонуса, продлевая действие эффекта."
            }
        ]
    },
    {
        "id": "innate_soul_link",
        "name": "Связь душ",
        "icon": "innates/innate_soul_link",
        "tag": "ПРИЗЫВ",
        "tag_color": "#00897b",
        "desc": "Связывает героя с вашими призванными существами в радиусе 900. Делится 15% атрибутов, перенаправляет 25% полученного урона на существ и передает 25% исходящего исцеления существам.",
        "upgrades": [
            {
                "id": "soul_link_shared_stats",
                "name": "Перенаправление урона",
                "desc": "Перенаправление урона увеличено до 40%, а доля разделяемых атрибутов — до 25%."
            },
            {
                "id": "soul_link_damage_reduction",
                "name": "Каменная связь",
                "desc": "Снижает входящий урон по всем связанным существам на 30%."
            },
            {
                "id": "soul_link_heal_link",
                "name": "Целительный резонанс",
                "desc": "100% любого исцеления и регенерации героя передается всем связанным существам."
            }
        ]
    },
    {
        "id": "innate_nimble",
        "name": "Ловкач",
        "icon": "innates/innate_nimble",
        "tag": "СКОРОСТЬ",
        "tag_color": "#2e7d32",
        "desc": "Изменяет основной атрибут на <b>Ловкость</b> и снимает ограничение скорости передвижения.<br><br>Дарует +1.5 ловкости за каждый уровень героя, а также дарует +1% уклонения за каждые 10 ловкости.",
        "upgrades": [
            {
                "id": "nimble_agi_bonus",
                "name": "Ветрокрылый",
                "desc": "Бонусная ловкость за уровень героя увеличена с +1.5 до +3.5 за уровень."
            },
            {
                "id": "nimble_evasion",
                "name": "Неуловимость",
                "desc": "Бонус к уклонению усилен: дополнительно дарует 1% уклонения за каждые 8 ловкости."
            },
            {
                "id": "nimble_multi_slash",
                "name": "Шквал клинков",
                "desc": "Каждая совершенная атака проводит 2 дополнительных мгновенных удара по цели."
            }
        ]
    },
    {
        "id": "innate_capitalist",
        "name": "Капиталист",
        "icon": "innates/innate_capitalist",
        "tag": "ЭКОНОМИКА",
        "tag_color": "#fbc02d",
        "desc": "Каждые 5 сек. приносит +15 золота плюс проценты (5% в минуту от текущего золота, лимит: 5000 золота).<br><br>Убийство крипов приносит на +35% больше золота.",
        "upgrades": [
            {
                "id": "capitalist_interest",
                "name": "Золотые горы",
                "desc": "Процент дохода увеличен до 10% в минуту, а лимит накапливаемого для процентов золота повышен до 10 000."
            },
            {
                "id": "capitalist_gold_on_kill",
                "name": "Охотник за головами",
                "desc": "Бонус к золоту за крипов увеличен до +70%, а убийство вражеского героя приносит дополнительно +400 золота."
            },
            {
                "id": "capitalist_investment",
                "name": "Кэшбэк",
                "desc": "При покупке любого предмета в лавке вам возвращается 15% от его стоимости золотом."
            }
        ]
    },
    {
        "id": "innate_sub_zero",
        "name": "Саб-Зиро",
        "icon": "innates/innate_sub_zero",
        "tag": "СТИХИИ",
        "tag_color": "#0288d1",
        "desc": "Атаки и заклинания накладывают обморожение: -5% скорости передвижения и -10 скорости атаки за стак (до 6 стаков). При 6 стаках цель замерзает на 1.5 сек. и получает на 20% больше урона.",
        "upgrades": [
            {
                "id": "sub_zero_frostbite",
                "name": "Ледяной шквал",
                "desc": "Обморожение невозможно развеять, и оно наносит 25 магического урона в секунду за каждый стак."
            },
            {
                "id": "sub_zero_freeze_duration",
                "name": "Глубокая заморозка",
                "desc": "Длительность заморозки увеличена с 1.5 до 2.5 сек., а также на цель накладывается безмолвие (Silence) на 2.5 сек."
            },
            {
                "id": "sub_zero_blizzard",
                "name": "Вечная мерзлота",
                "desc": "При заморозке вокруг цели бушует снежная буря, наносящая 120 магического урона в секунду всем врагам в радиусе 350."
            }
        ]
    },
    {
        "id": "innate_immunity",
        "name": "Иммунитет",
        "icon": "innates/innate_immunity",
        "tag": "ЗАЩИТА",
        "tag_color": "#43a047",
        "desc": "Дарует постоянный щит от любого урона в размере 25% от максимального запаса здоровья. Щит восстанавливается полностью, если герой не получал урон в течение 8 сек.",
        "upgrades": [
            {
                "id": "immunity_shield_size",
                "name": "Непробиваемый щит",
                "desc": "Емкость щита увеличена до 40% от максимального запаса здоровья."
            },
            {
                "id": "immunity_second_chance",
                "name": "Второй шанс",
                "desc": "При разрушении щита через 3 секунды он мгновенно восстанавливается на полную мощность (перезарядка: 45 сек)."
            },
            {
                "id": "immunity_buff_on_break",
                "name": "Абсолютный барьер",
                "desc": "При разрушении щита герой получает 100% сопротивление эффектам и невосприимчивость к дебаффам на 2.5 сек."
            }
        ]
    },
    {
        "id": "innate_bulky_band",
        "name": "Могучая свита",
        "icon": "innates/innate_bulky_band",
        "tag": "ПРИЗЫВ",
        "tag_color": "#6d4c41",
        "desc": "Глобальная аура на всех ваших призванных существ: дарует им +35% к максимальному здоровью, +8 к броне и +25% к сопротивлению магии.",
        "upgrades": [
            {
                "id": "bb_increased_effect",
                "name": "Стена титанов",
                "desc": "Бонусы свиты увеличены до +60% здоровья, +14 к броне и +40% к сопротивлению магии."
            },
            {
                "id": "bb_alive_bonus",
                "name": "Защитник повелителя",
                "desc": "Пока у героя живо хотя бы одно призванное существо, сам герой получает +20 к броне и +25% к сопротивлению магии."
            },
            {
                "id": "bb_health_into_damage",
                "name": "Сила массы",
                "desc": "Призванные существа получают дополнительный урон к атаке в размере 3% от своего максимального здоровья."
            }
        ]
    },
    {
        "id": "innate_dexterous_team",
        "name": "Ловкий отряд",
        "icon": "innates/innate_dexterous_team",
        "tag": "ПРИЗЫВ",
        "tag_color": "#558b2f",
        "desc": "Наделяет героя и всех ваших призванных существ сквозным перемещением, снимает ограничение скорости передвижения и дарует +20% к скорости, +20% к уклонению и +20% к сопротивлению эффектам.",
        "upgrades": [
            {
                "id": "dex_backstab",
                "name": "Удар в спину",
                "desc": "Атаки со спины от героя и его существ наносят на +50% больше урона."
            },
            {
                "id": "dex_vengeance",
                "name": "Возмездие отряда",
                "desc": "При гибели любого существа герой и выжившие получают +20% к скорости, уклонению и сопротивлению эффектам на 15 сек. (до 3 зарядов: +60%)."
            },
            {
                "id": "dex_ethereal_touch",
                "name": "Призрачные клинки",
                "desc": "Атаки ваших призванных существ наносят 35% от их урона в виде дополнительного чистого урона."
            }
        ]
    },
    {
        "id": "innate_sovereign",
        "name": "Повелитель",
        "icon": "innates/innate_sovereign",
        "tag": "ПРИЗЫВ",
        "tag_color": "#d84315",
        "desc": "Создает вокруг героя ауру власти (радиус 800), дарующую вашим призванным существам +35% к урону и +40 к скорости атаки.",
        "upgrades": [
            {
                "id": "sov_increased_radius",
                "name": "Великий купол",
                "desc": "Радиус ауры власти увеличен с 800 до 1200."
            },
            {
                "id": "sov_only_inside",
                "name": "Царская милость",
                "desc": "Бонус к исходящему урону призванных существ в ауре увеличен с +35% до +60%."
            },
            {
                "id": "sovereign_power_shift",
                "name": "Власть короны",
                "desc": "Герой передает 25% своего урона от атаки каждому призванному существу, находящемуся в ауре."
            }
        ]
    },
    {
        "id": "innate_elemental_trinity",
        "name": "Триединство стихий",
        "icon": "innates/innate_elemental_trinity",
        "tag": "СТИХИИ",
        "tag_color": "#7e57c2",
        "desc": "Атаки и способности накладывают эффект трех стихий: Огонь (периодический урон), Мороз (замедление передвижения и атаки), Молния (бонус к скорости атаки героя).",
        "upgrades": [
            {
                "id": "et_elemental_unity",
                "name": "Стихийное единство",
                "desc": "Эффекты всех трех стихий усиливаются на 50%."
            },
            {
                "id": "et_nature_power",
                "name": "Сила природы",
                "desc": "При одновременном воздействии всех 3 стихий цель получает оглушение на 1 сек. (перезарядка: 6 сек)."
            },
            {
                "id": "et_elemental_power",
                "name": "Стихийная мощь",
                "desc": "Стихии наносят дополнительно 80 чистого урона и снижают сопротивление магии цели на 25%."
            }
        ]
    },
    {
        "id": "innate_spellfury",
        "name": "Ярость заклинаний",
        "icon": "innates/innate_spellfury",
        "tag": "МАГИЯ",
        "tag_color": "#ab47bc",
        "desc": "Применение способности дарует заряд Ярости на 15 сек (+10 к скорости, +5% к урону заклинаний, +2.5% к вампиризму заклинаниями, ускорение применения). Убийство героя навсегда дарует 2 постоянных заряда.",
        "upgrades": [
            {
                "id": "spf_victorious",
                "name": "Победоносная ярость",
                "desc": "Убийство героя навсегда дарует сразу 4 постоянных заряда вместо 2."
            },
            {
                "id": "spf_protective",
                "name": "Защитная ярость",
                "desc": "Каждый заряд ярости также поглощает входящий урон (по 8 единиц за каждый заряд)."
            },
            {
                "id": "spf_temporal",
                "name": "Временная ярость",
                "desc": "Временные заряды дают дополнительно +3% к скорости применения заклинаний и -2% перезарядки."
            }
        ]
    },
    {
        "id": "innate_one_summon_army",
        "name": "Один в поле воин",
        "icon": "innates/innate_one_summon_army",
        "tag": "ПРИЗЫВ",
        "tag_color": "#8d6e63",
        "desc": "Все ваши призывы объединяются в одного могучего Чемпиона! Призыв второго существа поглощается чемпионом, исцеляя его на 15% HP и увеличивая его силу.<br><br>Чемпион получает +150% к здоровью, +100% к базовому урону и 100% всех характеристик героя.",
        "upgrades": [
            {
                "id": "osa_power_up",
                "name": "Сверхусиление",
                "desc": "Бонус здоровья чемпиона увеличен до +200%, передача характеристик героя — до 150%, а размер чемпиона возрастает на 50%."
            },
            {
                "id": "osa_life_in_death",
                "name": "Жизнь в смерти",
                "desc": "При гибели чемпион автоматически воскресает через 6 секунд возле героя."
            },
            {
                "id": "osa_massacre",
                "name": "Резня",
                "desc": "Чемпион получает 25% шанс критического удара (220%) и наносит 70% сплеш-урона по площади в радиусе 350."
            }
        ]
    }
];

var g_BlessingsMap = {};
for (var i = 0; i < g_BlessingsCatalog.length; i++) {
    var item = g_BlessingsCatalog[i];
    g_BlessingsMap[item.id] = item;
}

// Текущее состояние локального игрока
var g_LocalPlayerBlessing = null;
var g_LocalPlayerTier = 0;
var g_LocalPlayerUpgradeId = null;
var g_PendingSelectionTier = 0;
var g_CurrentTargetUnit = -1;
var g_TargetPlayerId = -1;
var g_TargetBlessing = null;
var g_TargetTier = 0;
var g_TargetUpgradeId = null;
var g_IsTargetLocalPlayer = true;

var g_PendingOptions = [];
var g_CurrentActiveFilter = "all";

// =========================================================================
// =========================================================================
// 1. ИНИЦИАЛИЗАЦИЯ И ПРИВЯЗКА К ХУДУ DOTA 2 (LOWER_HUD)
// =========================================================================

function AttachBlessingHudSlot() {
    var hud = GetDotaHud();
    if (!hud) {
        $.Schedule(0.2, AttachBlessingHudSlot);
        return;
    }

    var slot = g_BlessingHudSlot || $( "#BlessingHudSlot" ) || $.GetContextPanel().FindChildTraverse("BlessingHudSlot");
    if (!slot) {
        $.Schedule(0.2, AttachBlessingHudSlot);
        return;
    }

    g_BlessingHudSlot = slot;

    var lower_hud = hud.FindChildTraverse("lower_hud");
    if (lower_hud) {
        if (slot.GetParent() !== lower_hud) {
            slot.SetParent(lower_hud);
        }
        UpdateBlessingSlotPosition();
        UpdateBlessingHudSlot();
    } else {
        $.Schedule(0.2, AttachBlessingHudSlot);
    }
}

function UpdateBlessingSlotPosition() {
    var hud = GetDotaHud();
    var slot = g_BlessingHudSlot || GetPanel("BlessingHudSlot");
    if (!hud || !slot) {
        $.Schedule(0.5, UpdateBlessingSlotPosition);
        return;
    }

    var lower_hud = hud.FindChildTraverse("lower_hud");
    var inventory = hud.FindChildTraverse("inventory");

    if (lower_hud && inventory) {
        if (slot.GetParent() !== lower_hud) {
            slot.SetParent(lower_hud);
        }

        var invPos = inventory.GetPositionWithinWindow();
        var lowerPos = lower_hud.GetPositionWithinWindow();
        var invW = inventory.actuallayoutwidth;
        var lowerH = lower_hud.actuallayoutheight;

                if (invW > 0 && invPos && lowerPos) {
            // Позиционирование над инвентарем (правее кнопки «дать пять» / петюни)
            var scale = slot.actualuiscale_x || 1.0;
            var invLeft = (invPos.x - lowerPos.x) / scale;
            var targetLeft = Math.round(invLeft + 80);
            var targetBottom = 125;
            if (lowerH > 0) {
                var invTopOffset = (lowerH - (invPos.y - lowerPos.y)) / scale;
                targetBottom = Math.round(invTopOffset + 6);
            }

            slot.style.horizontalAlign = "left";
            slot.style.verticalAlign = "bottom";
            slot.style.marginLeft = targetLeft + "px";
            slot.style.marginBottom = targetBottom + "px";
            slot.style.visibility = "visible";
        }
    }

    $.Schedule(1.0, UpdateBlessingSlotPosition);
}

function InitBlessingsUI() {
    // Гарантируем полное сокрытие окон при старте игры / стадии пика
    var modal = GetPanel("BlessingSelectionModal");
    if (modal) {
        modal.SetHasClass("Hidden", true);
        modal.visible = false;
        modal.style.visibility = "collapse";
        modal.style.opacity = "0.0";
    }
    var comp = GetPanel("BlessingsCompendiumWindow");
    if (comp) {
        comp.SetHasClass("Hidden", true);
        comp.visible = false;
        comp.style.visibility = "collapse";
        comp.style.opacity = "0.0";
    }

    AttachBlessingHudSlot();
    UpdateFromNetTables();
    RenderCompendium();
    UpdateTargetUnit();
    PeriodicTargetCheck();
}

// =========================================================================
// 2. ОБНОВЛЕНИЕ СОСТОЯНИЯ HUD-СЛОТА БЛАГОСЛОВЕНИЯ
// =========================================================================

function UpdateTargetUnit() {
    var localPlayerId = Players.GetLocalPlayer();
    var portraitUnit = Players.GetLocalPlayerPortraitUnit();
    var queryUnit = Players.GetQueryUnit(localPlayerId);

    var targetUnit = (queryUnit > -1) ? queryUnit : portraitUnit;
    if (targetUnit < 0) {
        targetUnit = Players.GetPlayerHeroEntityIndex(localPlayerId);
    }

    g_CurrentTargetUnit = targetUnit;

    var isHero = (targetUnit > -1) && Entities.IsHero(targetUnit);
    var targetPlayerId = (targetUnit > -1) ? Entities.GetPlayerOwnerID(targetUnit) : -1;

    if (isHero && targetPlayerId > -1 && targetPlayerId !== localPlayerId) {
        g_TargetPlayerId = targetPlayerId;
        g_IsTargetLocalPlayer = false;

        var pData = CustomNetTables.GetTableValue("blessings", "player_" + targetPlayerId);
        if (pData) {
            g_TargetBlessing = pData.id || null;
            g_TargetTier = pData.tier || 0;
            g_TargetUpgradeId = pData.upgrade_id || null;
        } else {
            g_TargetBlessing = null;
            g_TargetTier = 0;
            g_TargetUpgradeId = null;
        }
    } else {
        g_TargetPlayerId = localPlayerId;
        g_IsTargetLocalPlayer = true;
        g_TargetBlessing = g_LocalPlayerBlessing;
        g_TargetTier = g_LocalPlayerTier;
        g_TargetUpgradeId = g_LocalPlayerUpgradeId;
    }

    UpdateBlessingHudSlot();
}

function PeriodicTargetCheck() {
    UpdateTargetUnit();
    $.Schedule(0.25, PeriodicTargetCheck);
}

function UpdateBlessingHudSlot() {
    var slot = GetPanel("BlessingHudSlot");
    if (!slot) return;

    var iconImg = slot.FindChildTraverse("BlessingHudSlotIcon") || GetPanel("BlessingHudSlotIcon");
    var badgeLabel = slot.FindChildTraverse("BlessingHudSlotBadge") || GetPanel("BlessingHudSlotBadge");

    slot.style.visibility = "visible";
    slot.SetHasClass("PendingChoice", false);
    slot.SetHasClass("PendingUpgrade", false);
    slot.SetHasClass("Tier1Active", false);
    slot.SetHasClass("Tier2Active", false);
    slot.SetHasClass("EnemyActive", false);
    slot.SetHasClass("DefaultEmpty", false);

    if (badgeLabel) {
        badgeLabel.SetHasClass("Visible", false);
        badgeLabel.SetHasClass("BadgeTier1", false);
        badgeLabel.SetHasClass("BadgeTier2", false);
    }

    // =========================================================================
    // РЕЖИМ 1: ПРОСМОТР ДРУГОГО ИГРОКА (ВРАГ / СОЮЗНИК)
    // =========================================================================
    if (!g_IsTargetLocalPlayer) {
        if (g_TargetBlessing && g_BlessingsMap[g_TargetBlessing]) {
            if (iconImg) {
                iconImg.SetImage("file://{images}/custom_game/innates/" + g_TargetBlessing + ".png");
                iconImg.style.width = "100%";
                iconImg.style.height = "100%";
            }

            var localTeam = Players.GetTeam(Players.GetLocalPlayer());
            var targetTeam = (g_TargetPlayerId > -1) ? Players.GetTeam(g_TargetPlayerId) : -1;
            if (localTeam !== targetTeam) {
                slot.SetHasClass("EnemyActive", true);
            }

            if (g_TargetTier >= 2) {
                slot.SetHasClass("Tier2Active", true);
                if (badgeLabel) {
                    badgeLabel.text = "II";
                    badgeLabel.SetHasClass("BadgeTier2", true);
                    badgeLabel.SetHasClass("Visible", true);
                }
            } else {
                slot.SetHasClass("Tier1Active", true);
                if (badgeLabel) {
                    badgeLabel.text = "I";
                    badgeLabel.SetHasClass("BadgeTier1", true);
                    badgeLabel.SetHasClass("Visible", true);
                }
            }
            return;
        } else {
            // У выбранного героя ещё нет благословения
            slot.SetHasClass("DefaultEmpty", true);
            if (iconImg) {
                iconImg.SetImage("file://{images}/custom_game/star.png");
                iconImg.style.width = "28px";
                iconImg.style.height = "28px";
            }
            return;
        }
    }

    // =========================================================================
    // РЕЖИМ 2: ПРОСМОТР СВОЕГО ГЕРОЯ (ЛОКАЛЬНЫЙ ИГРОК)
    // =========================================================================
    // Состояние 1: Доступен выбор благословения (Тир 1 или Тир 2)
    if (g_PendingSelectionTier > 0) {
        if (g_PendingSelectionTier === 1 && !g_LocalPlayerBlessing) {
            slot.SetHasClass("PendingChoice", true);
            if (iconImg) {
                iconImg.SetImage("file://{images}/custom_game/star.png");
                iconImg.style.width = "28px";
                iconImg.style.height = "28px";
            }
            if (badgeLabel) {
                badgeLabel.text = "!";
                badgeLabel.SetHasClass("Visible", true);
            }
            return;
        } else if (g_PendingSelectionTier === 2) {
            slot.SetHasClass("PendingUpgrade", true);
            if (iconImg && g_LocalPlayerBlessing) {
                iconImg.SetImage("file://{images}/custom_game/innates/" + g_LocalPlayerBlessing + ".png");
                iconImg.style.width = "100%";
                iconImg.style.height = "100%";
            }
            if (badgeLabel) {
                badgeLabel.text = "!";
                badgeLabel.SetHasClass("Visible", true);
            }
            return;
        }
    }

    // Состояние 2: Выбрано благословение (Тир 1 или Тир 2)
    if (g_LocalPlayerBlessing && g_BlessingsMap[g_LocalPlayerBlessing]) {
        if (iconImg) {
            iconImg.SetImage("file://{images}/custom_game/innates/" + g_LocalPlayerBlessing + ".png");
            iconImg.style.width = "100%";
            iconImg.style.height = "100%";
        }

        if (g_LocalPlayerTier >= 2) {
            slot.SetHasClass("Tier2Active", true);
            if (badgeLabel) {
                badgeLabel.text = "II";
                badgeLabel.SetHasClass("BadgeTier2", true);
                badgeLabel.SetHasClass("Visible", true);
            }
        } else {
            slot.SetHasClass("Tier1Active", true);
            if (badgeLabel) {
                badgeLabel.text = "I";
                badgeLabel.SetHasClass("BadgeTier1", true);
                badgeLabel.SetHasClass("Visible", true);
            }
        }
        return;
    }

    // Состояние 3: Слот отображается со старта игры (до 20 мин, пустой)
    slot.SetHasClass("DefaultEmpty", true);
    if (iconImg) {
        iconImg.SetImage("file://{images}/custom_game/star.png");
        iconImg.style.width = "28px";
        iconImg.style.height = "28px";
    }
}

// Клик по HUD-слоту рядом с инвентарем
function OnBlessingHudSlotClicked() {
    var modal = GetPanel("BlessingSelectionModal");

    if (g_IsTargetLocalPlayer && g_PendingSelectionTier > 0 && modal) {
        if (modal.BHasClass("Hidden")) {
            modal.SetHasClass("Hidden", false);
            modal.visible = true;
            modal.style.visibility = "visible";
            modal.style.opacity = "1.0";
            Game.EmitSound("ui_generic_button_click");
        } else {
            modal.SetHasClass("Hidden", true);
            modal.visible = false;
            modal.style.visibility = "collapse";
            modal.style.opacity = "0.0";
            Game.EmitSound("ui_generic_button_click");
        }
    } else {
        ToggleBlessingsCompendium();
    }
}

// Наведение мыши на HUD-слот: встроенная нативная подсказка
function OnBlessingHudSlotMouseOver() {
    var slot = GetPanel("BlessingHudSlot");
    if (!slot) return;

    var title = "";
    var body = "";

    // 1. Просмотр другого героя (Врага или Союзника)
    if (!g_IsTargetLocalPlayer) {
        var targetPlayerId = g_TargetPlayerId;
        var pName = (targetPlayerId > -1) ? Players.GetPlayerName(targetPlayerId) : "Герой";
        var localTeam = Players.GetTeam(Players.GetLocalPlayer());
        var targetTeam = (targetPlayerId > -1) ? Players.GetTeam(targetPlayerId) : -1;
        var isEnemy = (localTeam !== targetTeam);
        var prefix = isEnemy ? "<font color='#ff4444'>[ВРАГ] </font>" : "<font color='#44ff44'>[СОЮЗНИК] </font>";

        if (g_TargetBlessing && g_BlessingsMap[g_TargetBlessing]) {
            var b = g_BlessingsMap[g_TargetBlessing];
            var tierText = (g_TargetTier >= 2) ? " (ТИР 2)" : " (ТИР 1)";
            title = prefix + "<b><font color='#ffd700'>" + b.name + "</font></b>" + "<font color='#00e5ff'>" + tierText + "</font>";
            body = "<font color='#ffffff'>Игрок: <b>" + pName + "</b></font><br>" +
                   "<font color='#b0c3d9'>Категория: </font><font color='" + (b.tag_color || "#e040fb") + "'><b>" + b.tag + "</b></font><br><br>" +
                   b.desc;

            if (g_TargetUpgradeId && b.upgrades) {
                var foundUp = null;
                for (var u = 0; u < b.upgrades.length; u++) {
                    if (b.upgrades[u].id === g_TargetUpgradeId) {
                        foundUp = b.upgrades[u];
                        break;
                    }
                }
                if (foundUp) {
                    body += "<br><br><font color='#00e5ff'><b>★ УЛУЧШЕНИЕ: " + foundUp.name + "</b></font><br><font color='#b2ebf2'>" + foundUp.desc + "</font>";
                }
            }

            body += "<br><br><font color='#888888'><i>Нажмите, чтобы открыть меню всех навыков битвы</i></font>";
        } else {
            title = prefix + "<b><font color='#ffd700'>НАВЫК БИТВЫ</font></b>";
            body = "<font color='#ffffff'>Игрок: <b>" + pName + "</b></font><br><br>" +
                   "<font color='#888888'>Выбранный герой ещё не выбрал навык битвы.</font><br><br>" +
                   "<font color='#888888'><i>Нажмите, чтобы открыть меню всех навыков битвы</i></font>";
        }
        $.DispatchEvent("DOTAShowTitleTextTooltip", slot, title, body);
        return;
    }

    // 2. Просмотр своего героя
    if (g_LocalPlayerBlessing && g_BlessingsMap[g_LocalPlayerBlessing]) {
        var b = g_BlessingsMap[g_LocalPlayerBlessing];
        title = "<b><font color='#ffd700'>" + b.name + "</font></b>";
        body = "<font color='#b0c3d9'>Категория: </font><font color='" + (b.tag_color || "#e040fb") + "'><b>" + b.tag + "</b></font><br><br>" + b.desc;

        if (g_LocalPlayerUpgradeId && b.upgrades) {
            var foundUp = null;
            for (var u = 0; u < b.upgrades.length; u++) {
                if (b.upgrades[u].id === g_LocalPlayerUpgradeId) {
                    foundUp = b.upgrades[u];
                    break;
                }
            }
            if (foundUp) {
                body += "<br><br><font color='#00e5ff'><b>★ УЛУЧШЕНИЕ: " + foundUp.name + "</b></font><br><font color='#b2ebf2'>" + foundUp.desc + "</font>";
            }
        }

        if (g_PendingSelectionTier === 2) {
            body += "<br><br><font color='#fff066'><b>⚡ Доступно улучшение на 20-й мин! Нажмите для выбора.</b></font>";
        }

        body += "<br><br><font color='#888888'><i>Нажмите на иконку, чтобы открыть меню навыков</i></font>";
    } else if (g_PendingSelectionTier === 1) {
        title = "<b><font color='#ffd700'>ВЫБОР НАВЫКА БИТВЫ</font></b>";
        body = "<font color='#00ff88'><b>⚡ Доступен выбор навыка битвы (10-я мин)!</b></font><br><br>" +
               "Нажмите на этот слот, чтобы открыть окно и выбрать 1 из 4 предложенных навыков битвы.";
    } else {
        title = "<b><font color='#ffd700'>НАВЫКИ БИТВЫ</font></b>";
        body = "Выбор навыка битвы откроется на <b>10-й минуте</b> матча.<br>" +
               "Улучшение выбранного навыка откроется на <b>20-й минуте</b>.<br><br>" +
               "<font color='#888888'><i>Нажмите на иконку, чтобы посмотреть справочник всех 20 навыков битвы.</i></font>";
    }

    $.DispatchEvent("DOTAShowTitleTextTooltip", slot, title, body);
}

function OnBlessingHudSlotMouseOut() {
    var slot = GetPanel("BlessingHudSlot");
    if (slot) {
        $.DispatchEvent("DOTAHideTitleTextTooltip", slot);
    }
}

// =========================================================================
// 3. СИНХРОНИЗАЦИЯ С СЕРВЕРОМ ЧЕРЕЗ NETTABLES
// =========================================================================

function UpdateFromNetTables() {
    var localID = Players.GetLocalPlayer();
    if (localID < 0) return;

    var pData = CustomNetTables.GetTableValue("blessings", "player_" + localID);
    if (pData) {
        g_LocalPlayerBlessing = pData.id || null;
        g_LocalPlayerTier = pData.tier || 0;
        g_LocalPlayerUpgradeId = pData.upgrade_id || null;

        if (g_LocalPlayerTier > 0 && g_PendingSelectionTier === 1) {
            g_PendingSelectionTier = 0;
        }

        UpdateBlessingHudSlot();
        RenderCompendium();
    }
}

CustomNetTables.SubscribeNetTableListener("blessings", function(table, key, data) {
    var localID = Players.GetLocalPlayer();
    if (key === ("player_" + localID) && data) {
        g_LocalPlayerBlessing = data.id || null;
        g_LocalPlayerTier = data.tier || 0;
        g_LocalPlayerUpgradeId = data.upgrade_id || null;

        if (g_LocalPlayerTier > 0 && g_PendingSelectionTier === 1) {
            g_PendingSelectionTier = 0;
        }

        UpdateBlessingHudSlot();
        RenderCompendium();
    }
});

// =========================================================================
// 4. ОКНО ВЫБОРА БЛАГОСЛОВЕНИЯ (20 И 40 МИНУТА)
// =========================================================================

GameEvents.Subscribe("blessing_open_selection", function(data) {
    g_PendingSelectionTier = data.tier || 1;
    var modal = GetPanel("BlessingSelectionModal");
    if (!modal) return;

    var title = GetPanel("SelectionTitle");
    var badge = GetPanel("SelectionStageBadge");
    var subtitle = GetPanel("SelectionSubtitle");
    var cardsContainer = GetPanel("SelectionCardsContainer");
    var upgradeContainer = GetPanel("UpgradeContainer");

    if (data.tier === 1) {
        if (badge) badge.text = "Этап: 10-я минута";
        if (title) title.text = "ВЫБЕРИТЕ НАВЫК БИТВЫ";
        if (subtitle) subtitle.text = "Выберите 1 из 4 предложенных навыков битвы для усиления героя на всю игру";

        if (cardsContainer) cardsContainer.SetHasClass("Hidden", false);
        if (upgradeContainer) upgradeContainer.SetHasClass("Hidden", true);

        g_PendingOptions = [data.opt1, data.opt2, data.opt3, data.opt4];
        RenderSelectionCards(g_PendingOptions);
    } else {
        // На 40-й минуте ТОЛЬКО улучшение текущего навыка битвы! Выбор другого строго запрещен!
        if (badge) badge.text = "Этап: 20-я минута";
        if (title) title.text = "УЛУЧШИТЕ НАВЫК БИТВЫ";
        if (subtitle) subtitle.text = "Выберите 1 из 3 мощных улучшений вашего навыка битвы (другой навык выбрать нельзя)";

        if (cardsContainer) {
            cardsContainer.SetHasClass("Hidden", true);
            cardsContainer.RemoveAndDeleteChildren();
        }
        if (upgradeContainer) {
            upgradeContainer.SetHasClass("Hidden", false);
        }

        RenderUpgradeOptions(data.blessing_id || g_LocalPlayerBlessing);
    }

    // Не перекрываем экран автоматически во время боя
    modal.SetHasClass("Hidden", true);
    UpdateBlessingHudSlot();
    Game.EmitSound("General.BlessingReceived");

    var alertMsg = (data.tier === 1)
        ? "Доступен выбор навыка битвы! Нажмите на иконку у инвентаря."
        : "Доступно улучшение навыка битвы! Нажмите на иконку у инвентаря.";

    GameEvents.SendEventClientSide("dota_hud_error_message", {
        reason: 80,
        message: alertMsg
    });
});

GameEvents.Subscribe("blessing_close_selection", function(data) {
    var modal = GetPanel("BlessingSelectionModal");
    if (modal) {
        modal.SetHasClass("Hidden", true);
    }
    g_PendingSelectionTier = 0;
    UpdateBlessingHudSlot();
});

function HideSelectionModal() {
    var modal = GetPanel("BlessingSelectionModal");
    if (modal) {
        modal.SetHasClass("Hidden", true);
        modal.visible = false;
        modal.style.visibility = "collapse";
        modal.style.opacity = "0.0";
    }
    Game.EmitSound("ui_generic_button_click");
}

function RenderSelectionCards(options) {
    var container = GetPanel("SelectionCardsContainer");
    if (!container) return;
    container.RemoveAndDeleteChildren();

    var romanNumerals = ["I", "II", "III", "IV"];

    for (var i = 0; i < options.length; i++) {
        var id = options[i];
        if (!id || !g_BlessingsMap[id]) continue;
        var b = g_BlessingsMap[id];

        var card = $.CreatePanel("Panel", container, "SelectionCard_" + id);
        card.SetHasClass("SelectionCard", true);

        // Бейдж номера варианта
        var choiceBadge = $.CreatePanel("Label", card, "ChoiceBadge_" + id);
        choiceBadge.SetHasClass("CardChoiceBadge", true);
        choiceBadge.text = "ВАРИАНТ " + (romanNumerals[i] || (i + 1));

        // Рамка иконки с подсветкой
        var iconWrapper = $.CreatePanel("Panel", card, "IconWrapper_" + id);
        iconWrapper.SetHasClass("CardIconWrapper", true);

        var icon = $.CreatePanel("Image", iconWrapper, "CardIcon_" + id);
        icon.SetHasClass("CardIcon", true);
        icon.SetImage("file://{images}/custom_game/innates/" + b.id + ".png");

        // Категория
        var tag = $.CreatePanel("Label", card, "CardTag_" + id);
        tag.SetHasClass("CardTag", true);
        tag.text = b.tag;
        var tagColor = b.tag_color || "#ffd700";
        tag.style.backgroundColor = tagColor;
        tag.style.boxShadow = tagColor + "55 0px 0px 10px 0px";

        // Название
        var title = $.CreatePanel("Label", card, "CardTitle_" + id);
        title.SetHasClass("CardTitle", true);
        title.text = b.name;

        // Декоративный разделитель
        var divider = $.CreatePanel("Panel", card, "Divider_" + id);
        divider.SetHasClass("CardDivider", true);

        // Описание в аккуратном блоке со скроллом
        var descBox = $.CreatePanel("Panel", card, "CardDescBox_" + id);
        descBox.SetHasClass("CardDescBox", true);

        var desc = $.CreatePanel("Label", descBox, "CardDesc_" + id);
        desc.SetHasClass("CardDesc", true);
        desc.text = b.desc;

        // Премиальная кнопка выбора
        var btn = $.CreatePanel("Button", card, "CardSelectBtn_" + id);
        btn.SetHasClass("CardSelectBtn", true);
        var btnLbl = $.CreatePanel("Label", btn, "");
        btnLbl.SetHasClass("CardSelectBtnLabel", true);
        btnLbl.text = "ВЫБРАТЬ";

        (function(blessingId) {
            btn.SetPanelEvent("onactivate", function() {
                ChooseBlessing(blessingId);
            });
            card.SetPanelEvent("onactivate", function() {
                ChooseBlessing(blessingId);
            });
        })(id);
    }
}

function ChooseBlessing(blessingId) {
    // На 40-й минуте сменить благословение нельзя
    if (g_LocalPlayerTier >= 2 || (g_LocalPlayerTier >= 1 && g_PendingSelectionTier === 2)) {
        GameEvents.SendEventClientSide("dota_hud_error_message", {
            reason: 80,
            message: "На 40-й минуте нельзя сменить благословение, доступно только улучшение!"
        });
        Game.EmitSound("General.CastFail_AbilityInCooldown");
        return;
    }

    var localID = Players.GetLocalPlayer();
    GameEvents.SendCustomGameEventToServer("blessing_choose", {
        PlayerID: localID,
        blessing_id: blessingId
    });
    Game.EmitSound("ui_upgrade_ability");
    HideSelectionModal();
}

function RenderUpgradeOptions(blessingId) {
    var container = GetPanel("UpgradeContainer");
    if (!container) return;
    container.RemoveAndDeleteChildren();

    var b = g_BlessingsMap[blessingId];
    if (!b || !b.upgrades) return;

    // Информационный баннер текущего навыка
    var banner = $.CreatePanel("Panel", container, "UpgradeCurrentBlessingBanner");
    banner.SetHasClass("UpgradeCurrentBlessingBanner", true);

    var curIcon = $.CreatePanel("Image", banner, "CurrentBlessingIcon");
    curIcon.SetHasClass("UpgradeCurrentIcon", true);
    curIcon.SetImage("file://{images}/custom_game/innates/" + b.id + ".png");

    var curInfoCol = $.CreatePanel("Panel", banner, "CurrentBlessingInfoCol");
    curInfoCol.SetHasClass("UpgradeCurrentInfoCol", true);

    var curTitleLbl = $.CreatePanel("Label", curInfoCol, "CurrentBlessingTitle");
    curTitleLbl.SetHasClass("UpgradeCurrentTitle", true);
    curTitleLbl.text = "ТЕКУЩИЙ НАВЫК БИТВЫ: " + b.name.toUpperCase();

    var curDescLbl = $.CreatePanel("Label", curInfoCol, "CurrentBlessingDesc");
    curDescLbl.SetHasClass("UpgradeCurrentDesc", true);
    curDescLbl.text = "Выберите 1 из 3 мощных путей эволюции навыка (другой навык выбрать нельзя):";

    var row = $.CreatePanel("Panel", container, "UpgradeRow");
    row.SetHasClass("SelectionCardsRow", true);

    var romanNumerals = ["I", "II", "III"];

    for (var i = 0; i < b.upgrades.length; i++) {
        var up = b.upgrades[i];

        var card = $.CreatePanel("Panel", row, "UpgradeCard_" + up.id);
        card.SetHasClass("SelectionCard", true);
        card.SetHasClass("UpgradeCard", true);

        var numBadge = $.CreatePanel("Label", card, "");
        numBadge.SetHasClass("UpgradeNumBadge", true);
        numBadge.text = "УЛУЧШЕНИЕ " + (romanNumerals[i] || (i + 1));

        var iconWrapper = $.CreatePanel("Panel", card, "UpIconWrapper_" + up.id);
        iconWrapper.SetHasClass("CardIconWrapper", true);
        iconWrapper.SetHasClass("UpgradeIconWrapper", true);

        var icon = $.CreatePanel("Image", iconWrapper, "UpIcon_" + up.id);
        icon.SetHasClass("CardIcon", true);
        icon.SetImage("file://{images}/custom_game/innates/" + b.id + ".png");

        var title = $.CreatePanel("Label", card, "");
        title.SetHasClass("CardTitle", true);
        title.SetHasClass("UpgradeTitle", true);
        title.text = up.name;

        var divider = $.CreatePanel("Panel", card, "UpDivider_" + up.id);
        divider.SetHasClass("CardDivider", true);
        divider.SetHasClass("UpgradeDivider", true);

        var descBox = $.CreatePanel("Panel", card, "UpDescBox_" + up.id);
        descBox.SetHasClass("CardDescBox", true);
        descBox.SetHasClass("UpgradeDescBox", true);

        var desc = $.CreatePanel("Label", descBox, "");
        desc.SetHasClass("CardDesc", true);
        desc.SetHasClass("UpgradeDesc", true);
        desc.text = up.desc;

        var btn = $.CreatePanel("Button", card, "");
        btn.SetHasClass("CardSelectBtn", true);
        btn.SetHasClass("UpgradeSelectBtn", true);
        var btnLbl = $.CreatePanel("Label", btn, "");
        btnLbl.SetHasClass("CardSelectBtnLabel", true);
        btnLbl.text = "УЛУЧШИТЬ";

        (function(upgradeId) {
            btn.SetPanelEvent("onactivate", function() {
                ChooseUpgrade(upgradeId);
            });
            card.SetPanelEvent("onactivate", function() {
                ChooseUpgrade(upgradeId);
            });
        })(up.id);
    }
}

function ChooseUpgrade(upgradeId) {
    var localID = Players.GetLocalPlayer();
    GameEvents.SendCustomGameEventToServer("blessing_upgrade", {
        PlayerID: localID,
        upgrade_id: upgradeId
    });
    Game.EmitSound("ui_upgrade_ability");
    HideSelectionModal();
}

// =========================================================================
// 5. КАТАЛОГ / СПРАВОЧНИК ВСЕХ НАВЫКОВ БИТВЫ
// =========================================================================

function ToggleBlessingsCompendium() {
    var w = GetPanel("BlessingsCompendiumWindow");
    if (!w) return;
    var isHidden = w.BHasClass("Hidden") || w.style.visibility === "collapse" || !w.visible;
    if (isHidden) {
        w.SetHasClass("Hidden", false);
        w.visible = true;
        w.style.visibility = "visible";
        w.style.opacity = "1.0";
        RenderCompendium();
        Game.EmitSound("ui_generic_button_click");
    } else {
        w.SetHasClass("Hidden", true);
        w.visible = false;
        w.style.visibility = "collapse";
        w.style.opacity = "0.0";
        Game.EmitSound("ui_generic_button_click");
    }
}

function SetCompendiumFilter(cat) {
    FilterCompendium(cat);
}

function FilterCompendium(cat) {
    g_CurrentActiveFilter = cat;

    var filterBar = GetPanel("CompendiumFilterBar");
    if (filterBar) {
        for (var i = 0; i < filterBar.GetChildCount(); i++) {
            var child = filterBar.GetChild(i);
            child.SetHasClass("Active", false);
        }
    }

    var btn = GetPanel("Filter_" + cat) || GetPanel("FilterBtn_" + cat);
    if (btn) btn.SetHasClass("Active", true);

    RenderCompendium();
    Game.EmitSound("ui_generic_button_click");
}

function RenderCompendium() {
    var container = GetPanel("CompendiumGrid") || GetPanel("CompendiumGridContainer") || GetPanel("CompendiumListContainer");
    if (!container) return;
    container.RemoveAndDeleteChildren();

    for (var i = 0; i < g_BlessingsCatalog.length; i++) {
        var b = g_BlessingsCatalog[i];

        // Фильтрация по категории
        if (g_CurrentActiveFilter !== "all" && b.tag !== g_CurrentActiveFilter) {
            continue;
        }

        var isMyBlessing = (b.id === g_LocalPlayerBlessing);

        var item = $.CreatePanel("Panel", container, "CompItem_" + b.id);
        item.SetHasClass("CompItem", true);
        item.SetHasClass("CompendiumItem", true);
        if (isMyBlessing) {
            item.SetHasClass("MyActiveBlessing", true);
        }

        // Верхний ряд: иконка, название, категория
        var topRow = $.CreatePanel("Panel", item, "TopRow_" + b.id);
        topRow.SetHasClass("CompItemTopRow", true);

        var icon = $.CreatePanel("Image", topRow, "CompIcon_" + b.id);
        icon.SetHasClass("CompItemIcon", true);
        icon.SetImage("file://{images}/custom_game/innates/" + b.id + ".png");

        var nameCol = $.CreatePanel("Panel", topRow, "NameCol_" + b.id);
        nameCol.style.flowChildren = "down";
        nameCol.style.verticalAlign = "center";

        var nameLabel = $.CreatePanel("Label", nameCol, "NameLabel_" + b.id);
        nameLabel.SetHasClass("CompItemName", true);
        nameLabel.text = b.name;

        var tagBadgeRow = $.CreatePanel("Panel", nameCol, "TagBadgeRow_" + b.id);
        tagBadgeRow.style.flowChildren = "right";

        var tagLabel = $.CreatePanel("Label", tagBadgeRow, "TagLabel_" + b.id);
        tagLabel.SetHasClass("CompItemTag", true);
        tagLabel.text = b.tag;
        tagLabel.style.backgroundColor = b.tag_color || "#444";

        if (isMyBlessing) {
            var myBadge = $.CreatePanel("Label", tagBadgeRow, "MyBadge_" + b.id);
            myBadge.SetHasClass("CompMyBadge", true);
            myBadge.text = (g_LocalPlayerTier >= 2) ? "АКТИВНО (ТИР 2)" : "АКТИВНО (ТИР 1)";
        }

        // Базовый эффект
        var descBox = $.CreatePanel("Panel", item, "DescBox_" + b.id);
        descBox.SetHasClass("CompItemDescBox", true);

        var descHead = $.CreatePanel("Label", descBox, "DescHead_" + b.id);
        descHead.SetHasClass("CompItemDescHead", true);
        descHead.text = "Базовый эффект (10-я минута):";

        var descText = $.CreatePanel("Label", descBox, "DescText_" + b.id);
        descText.SetHasClass("CompItemDescText", true);
        descText.text = b.desc;

        // Блок улучшений
        var upBox = $.CreatePanel("Panel", item, "UpBox_" + b.id);
        upBox.SetHasClass("CompItemUpBox", true);

        var upHead = $.CreatePanel("Label", upBox, "UpHead_" + b.id);
        upHead.SetHasClass("CompItemUpHead", true);
        upHead.text = "Улучшения (20-я минута, выбор 1 из 3):";

        if (b.upgrades) {
            for (var u = 0; u < b.upgrades.length; u++) {
                var up = b.upgrades[u];
                var upLine = $.CreatePanel("Panel", upBox, "UpLine_" + b.id + "_" + up.id);
                upLine.SetHasClass("CompItemUpLine", true);

                var isThisUpActive = isMyBlessing && (g_LocalPlayerUpgradeId === up.id);
                if (isThisUpActive) {
                    upLine.SetHasClass("ActiveUpgradeLine", true);
                }

                var upNameLbl = $.CreatePanel("Label", upLine, "");
                upNameLbl.SetHasClass("CompItemUpName", true);
                upNameLbl.text = "• " + up.name + (isThisUpActive ? " [АКТИВНО]" : "");

                var upDescLbl = $.CreatePanel("Label", upLine, "");
                upDescLbl.SetHasClass("CompItemUpDesc", true);
                upDescLbl.text = up.desc;
            }
        }
    }
}

// Инициализация при загрузке UI
(function() {
    InitBlessingsUI();
})();

GameEvents.Subscribe("dota_player_update_selected_unit", UpdateTargetUnit);
GameEvents.Subscribe("dota_player_update_query_unit", UpdateTargetUnit);
