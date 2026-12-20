-- 模拟原生设置、商人事件和资金，不连接游戏。
local output = print
local frame, events, options
local now, cost, merchant, repairable = 0, 100, true, true
local guild, permission, limit, balance, money = true, true, 100, 100, 100
local calls, messages = {}, {}

function CreateFrame()
    frame, events = {}, {}
    function frame:RegisterEvent(event) events[event] = true end
    function frame:UnregisterEvent(event) events[event] = nil end
    function frame:SetScript(key, handler) self[key] = handler end
    return frame
end

local title = "|cFFFF9900EZ|r || 自动修理"
C_AddOns = { GetAddOnMetadata = function(addon, key)
    assert(addon == "EZRepair" and key == "Title")
    return title
end }
Settings = {
    VarType = { Boolean = "boolean" },
    RegisterVerticalLayoutCategory = function(name) return name end,
    RegisterProxySetting = function(category, key, kind, label, default, get, set)
        assert(category == (title or "EZRepair") and key:match("^EZREPAIR_"))
        assert(kind == "boolean" and default == true)
        return { label = label, get = get, set = set }
    end,
    CreateCheckbox = function(_, setting) options[setting.label] = setting end,
    RegisterAddOnCategory = function(category) assert(category == (title or "EZRepair")) end,
}
function CanMerchantRepair() return merchant end
function GetRepairAllCost() return cost, repairable end
function IsShiftKeyDown() return true end
function IsInGuild() return guild end
function CanGuildBankRepair() return permission end
function GetGuildBankWithdrawMoney() return limit end
function GetGuildBankMoney() return balance end
function GetMoney() return money end
function GetTime() return now end
function RepairAllItems(...)
    assert(select("#", ...) == 0 or (...) == true)
    calls[#calls + 1] = (...) and "guild" or "personal"
end
C_CurrencyInfo = { GetCoinText = function(value) return value .. "铜" end }
function print(text) messages[#messages + 1] = text end

local function fire(event, name)
    assert(events[event], event)
    frame:OnEvent(event, name)
end

local function loadAddon()
    local ns = {}
    options = {}
    assert(loadfile("Core/Settings.lua"))("EZRepair", ns)
    assert(loadfile("Core/Repair.lua"))("EZRepair", ns)
    fire("ADDON_LOADED", "Other")
    assert(not next(options))
    fire("ADDON_LOADED", "EZRepair")
    return options["优先使用公会修理"], options["花费结算"]
end

local prefer, show = loadAddon()
title = nil
assert(prefer.get() and show.get())
prefer.set(false)
show.set(false)
prefer, show = loadAddon()
assert(prefer.get() == false and show.get() == false)
EZRepairDB = "损坏"
loadAddon()
assert(EZRepairDB.preferGuild and EZRepairDB.showCost)
EZRepairDB = { preferGuild = 1, showCost = "false" }
prefer, show = loadAddon()
assert(prefer.get() and show.get())

local function open(expected)
    fire("MERCHANT_CLOSED")
    calls = {}
    fire("MERCHANT_SHOW")
    fire("MERCHANT_SHOW")
    assert(#calls == (expected and 1 or 0) and calls[1] == expected, tostring(expected))
end

merchant = false
open()
merchant, repairable = true, false
open()
repairable, cost = true, 0
open()
cost, money = 100, 0
open("guild")
limit = -1
open("guild")
balance = 99
open()
money = 100
open("personal")
balance = nil
open("personal")
balance, limit = 100, nil
open("personal")
limit = 99
open("personal")
limit, permission = 100, false
open("personal")
permission, guild = true, false
open("personal")
guild = true
prefer.set(false)
open("personal")

local function update(value)
    cost = value
    fire("UPDATE_INVENTORY_DURABILITY")
end

update(nil)
update(30)
assert(#messages == 0)
update(0)
update(0)
assert(#messages == 1 and messages[1] == "EZRepair：修理花费 100铜")

prefer.set(true)
show.set(false)
cost = 100
open("guild")
update(0)
show.set(true)
cost = 100
open("guild")
now = 4
update(0)
cost = 100
open("guild")
fire("MERCHANT_CLOSED")
update(0)
assert(#messages == 1)

cost = 100
open("guild")
now, cost = 6, 50
open("guild")
now = 8
update(0)
assert(#messages == 2 and messages[2] == "EZRepair：修理花费 50铜")
output("EZRepair OK")
