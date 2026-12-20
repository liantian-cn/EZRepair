local addonName, ns = ...

local settings = _G.Settings

local function registerCheckbox(category, db, key, label, tooltip)
    if type(db[key]) ~= "boolean" then db[key] = true end
    local setting = settings.RegisterProxySetting(
        category,
        ("EZREPAIR_" .. key):upper(),
        settings.VarType.Boolean,
        label,
        true,
        function() return db[key] end,
        function(value) db[key] = value end
    )
    settings.CreateCheckbox(category, setting, tooltip)
end

function ns.InitSettings()
    if type(_G.EZRepairDB) ~= "table" then _G.EZRepairDB = {} end
    local db = _G.EZRepairDB
    local title = C_AddOns.GetAddOnMetadata(addonName, "Title")
    if not title or title == "" then title = addonName end
    local category = settings.RegisterVerticalLayoutCategory(title)
    registerCheckbox(category, db, "preferGuild", "优先使用公会修理",
        "公会资金或额度不足、无法查询或没有权限时，使用个人金币全额修理。关闭后始终自费。")
    registerCheckbox(category, db, "showCost", "花费结算",
        "确认修理完成后，在聊天框显示本次修理花费。关闭后仍会自动修理。")
    settings.RegisterAddOnCategory(category)
end
