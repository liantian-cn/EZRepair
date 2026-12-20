local addonName, ns = ...

local frame = CreateFrame("Frame")
local merchantOpen = false
local pendingCost, deadline

local function canGuildPay(cost)
    if not IsInGuild() or not CanGuildBankRepair() then return false end
    local limit = GetGuildBankWithdrawMoney()
    local balance = GetGuildBankMoney()
    if type(limit) ~= "number" or type(balance) ~= "number" then return false end
    -- 额度为 -1 时仍受公会银行余额限制。
    return balance >= cost and (limit == -1 or limit >= cost)
end

local function repair()
    if not CanMerchantRepair() then return end
    local cost, canRepair = GetRepairAllCost()
    if not canRepair or not cost or cost <= 0 then return end

    local db = _G.EZRepairDB
    local useGuild = db.preferGuild and canGuildPay(cost)
    if not useGuild and GetMoney() < cost then return end

    if db.showCost then
        pendingCost = cost
        deadline = GetTime() + 3
    end
    if useGuild then
        RepairAllItems(true)
    else
        RepairAllItems()
    end
end

local function confirmRepair()
    if not pendingCost then return end
    if GetTime() > deadline then
        pendingCost = nil
    elseif CanMerchantRepair() and GetRepairAllCost() == 0 then
        local cost = pendingCost
        pendingCost = nil
        print(addonName .. "：修理花费 " .. C_CurrencyInfo.GetCoinText(cost))
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addonName then return end
        self:UnregisterEvent(event)
        ns.InitSettings()
        self:RegisterEvent("MERCHANT_SHOW")
        self:RegisterEvent("MERCHANT_CLOSED")
        self:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
    elseif event == "MERCHANT_SHOW" then
        if merchantOpen then return end
        merchantOpen = true
        repair()
    elseif event == "MERCHANT_CLOSED" then
        merchantOpen = false
        pendingCost = nil
    elseif event == "UPDATE_INVENTORY_DURABILITY" then
        confirmRepair()
    end
end)
