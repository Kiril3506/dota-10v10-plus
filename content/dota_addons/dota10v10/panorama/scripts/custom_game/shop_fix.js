"use strict";

(() =>
{
    let pShop = FindDotaHudElement("GridBasicItems");
    pShop.RemoveAndDeleteChildren();

    let pShop2 = FindDotaHudElement("GridUpgradeItems");
    pShop2.RemoveAndDeleteChildren();
})();