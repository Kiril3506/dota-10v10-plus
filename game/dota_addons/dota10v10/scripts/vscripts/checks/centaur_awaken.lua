-- 临时实机脚本：半人马觉醒 issue 2766 执行说明「实机验证」8 步，用 --hero centaur 跑，验完删除
local check = require("modules.debug.check")

local AWAKEN = "special_bonus_unique_centaur_upgrade"
local MOD = "modifier_special_bonus_unique_centaur_upgrade"
local SHIELD = "modifier_special_bonus_unique_centaur_upgrade_shield"

-- 探针：记录每个单位最近一次受到的双刃剑伤害。引擎创建 modifier 时会再执行一遍本文件，类定义放在 return 之前
modifier_centaur_check_probe = modifier_centaur_check_probe or class({})
function modifier_centaur_check_probe:IsHidden() return true end
function modifier_centaur_check_probe:RemoveOnDeath() return false end
function modifier_centaur_check_probe:DeclareFunctions()
  return { MODIFIER_EVENT_ON_TAKEDAMAGE }
end
function modifier_centaur_check_probe:OnTakeDamage(params)
  if params.unit ~= self:GetParent() then return end
  local inflictor = params.inflictor
  if inflictor == nil or inflictor:GetAbilityName() ~= "centaur_double_edge" then return end
  _G.CENTAUR_PROBE = _G.CENTAUR_PROBE or {}
  _G.CENTAUR_PROBE[params.unit:entindex()] = { original = params.original_damage, damage = params.damage }
end

if not IsServer() then return end
if _G.CENTAUR_CHECK_STARTED then return end
_G.CENTAUR_CHECK_STARTED = true
LinkLuaModifier("modifier_centaur_check_probe", "checks/centaur_awaken", LUA_MODIFIER_MOTION_NONE)

local hero = PlayerResource:GetSelectedHeroEntity(0)
while hero:GetLevel() < 30 do hero:HeroLevelUp(false) end
local edge = hero:FindAbilityByName("centaur_double_edge")
edge:SetLevel(5)
local awaken = hero:FindAbilityByName(AWAKEN) or hero:AddAbility(AWAKEN)
awaken:SetLevel(1)
if not hero:HasModifier(MOD) then hero:AddNewModifier(hero, awaken, MOD, {}) end

FindClearSpaceForUnit(hero, Vector(0, 0, 256), true)
local enemy = CreateUnitByName("npc_dota_creep_badguys_melee", Vector(120, 0, 256), true, nil, nil, DOTA_TEAM_BADGUYS)
enemy:SetBaseMaxHealth(1000000)
enemy:SetMaxHealth(1000000)
enemy:SetHealth(1000000)
enemy:SetAttackCapability(DOTA_UNIT_CAP_NO_ATTACK)
enemy:AddNewModifier(enemy, nil, "modifier_disarmed", {})
enemy:AddNewModifier(enemy, nil, "modifier_rooted", {})
hero:AddNewModifier(hero, nil, "modifier_centaur_check_probe", {})
enemy:AddNewModifier(enemy, nil, "modifier_centaur_check_probe", {})

local function N()
  return edge:GetLevelSpecialValueNoOverride("edge_damage", 4)
    + hero:GetStrength() * edge:GetSpecialValueFor("strength_damage") / 100
end
local function stack()
  local m = hero:FindModifierByName(MOD)
  return m and m:GetStackCount() or -1
end
local function shield()
  return hero:FindModifierByName(SHIELD)
end
local function shieldStack()
  local m = shield()
  return m and m:GetStackCount() or -1
end
local function heal() hero:SetHealth(hero:GetMaxHealth()) end
local function hit(damage)
  ApplyDamage({ victim = hero, attacker = enemy, damage = damage, damage_type = DAMAGE_TYPE_PHYSICAL })
end
local function probe(unit)
  local p = _G.CENTAUR_PROBE and _G.CENTAUR_PROBE[unit:entindex()]
  return p or { original = -1, damage = -1 }
end
local function cast()
  edge:SetCursorCastTarget(enemy)
  edge:OnSpellStart()
end
local function flag(ok) return ok and 1 or 0 end

local n, loss, self1, self3
local steps = {}
local function step(delay, fn) steps[#steps + 1] = { delay = delay, fn = fn } end

-- 1 等 7 秒后放双刃剑
step(7, function()
  heal()
  n = N()
  cast()
  self1 = probe(hero).damage
  check.expect("s1_enemy_original_damage", probe(enemy).original, n, 2)
end)
step(0.7, function()
  check.expect("s1_modifier_exists", flag(hero:HasModifier(MOD)), 1)
  check.expect("s1_stack", stack(), 0)
  check.expect("s1_no_shield", flag(shield() == nil), 1)
end)

-- 2 小兵打 1000 物理
step(0.1, function()
  heal()
  local before = hero:GetHealth()
  hit(1000)
  loss = before - hero:GetHealth()
  print("[check] INFO s2_loss=" .. loss)
  check.expect("s2_loss_below_1000", flag(loss < 1000), 1)
end)
step(0.7, function()
  check.expect("s2_stack", stack(), loss, 2)
end)

-- 3 立刻放双刃剑
step(0.1, function()
  heal()
  cast()
  self3 = probe(hero).damage
  check.expect("s3_enemy_original_damage", probe(enemy).original, n + loss, 3)
  check.expect("s3_self_damage_larger", flag(self3 > self1), 1)
end)
step(0.7, function()
  check.expect("s3_stack", stack(), 0)
  check.expect("s3_shield_exists", flag(shield() ~= nil), 1)
  print("[check] INFO s3_shield_stack=" .. shieldStack() .. " loss=" .. loss)
end)

-- 4 连续 20 次 2000 物理
step(0.1, function()
  hero:RemoveModifierByName(SHIELD)
  for _ = 1, 20 do
    heal()
    hit(2000)
  end
  heal()
end)
step(0.7, function()
  check.expect("s4_stack_cap", stack(), 3 * n, 3)
end)

-- 5 立刻放双刃剑
step(0.1, function()
  heal()
  cast()
  check.expect("s5_enemy_original_damage", probe(enemy).original, 4 * n, 5)
end)
step(0.7, function()
  local s = shieldStack()
  check.expect("s5_shield_le_3n", flag(s <= 3 * n + 3), 1)
  check.expect("s5_shield_gt_2n", flag(s > 2 * n), 1)
end)

-- 6 有护盾时挨打
step(0.1, function()
  heal()
  local before = hero:GetHealth()
  local shieldBefore = shieldStack()
  hit(500)
  check.expect("s6_hp_loss", before - hero:GetHealth(), 0, 2)
  check.expect("s6_shield_decreased", flag(shieldStack() < shieldBefore), 1)
end)

-- 7 6 秒不再受伤
step(0.1, function()
  hero:RemoveModifierByName(SHIELD)
  heal()
  hit(1000)
end)
step(6.8, function()
  check.expect("s7_stack_zero", stack(), 0)
end)

-- 8 死亡清零：死亡期间等 1.2 秒再复活，看常驻 modifier 在死亡期间是否清空样本
step(0.1, function()
  heal()
  hit(1000)
  hero:ForceKill(false)
end)
step(1.2, function()
  hero:RespawnHero(false, false)
end)
step(0.7, function()
  check.expect("s8_alive", flag(hero:IsAlive()), 1)
  check.expect("s8_stack_zero", stack(), 0)
end)

local index = 0
local function run()
  index = index + 1
  local current = steps[index]
  if current == nil then
    check.done()
    return
  end
  Timers:CreateTimer(current.delay, function()
    current.fn()
    run()
  end)
end
run()
