-- innate_base.lua
pcall(require, "heroes/innates/innates_support")

innate_base = innate_base or class({})

function innate_base:HasInnateUpgrade(upgrade_name)
    if not self or not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    if _G.INNATE_UPGRADE_ALIASES then
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if alias and self._innate_upgrades[alias] == true then return true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r_alias = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r_alias and self._innate_upgrades[r_alias] == true then return true end
    end
    return false
end

function innate_base:AddInnateUpgrade(upgrade_name)
    if not self then return end
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
    if _G.INNATE_UPGRADE_ALIASES then
        local alias = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if alias then self._innate_upgrades[alias] = true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r_alias = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r_alias then self._innate_upgrades[r_alias] = true end
    end
end

function innate_base:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


function innate_base:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end
