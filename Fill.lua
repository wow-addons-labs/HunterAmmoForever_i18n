-- HunterAmmoForever_i18n / Fill.lua
-- 精确补满：只接管上游“补满（Fill quiver / ammo pouch）”模式。
-- 不修改 HunterAmmoForever 的任何文件；只在本商人会话里临时把上游的
-- autoBuy 置为 false，让上游 0.3 秒后的 TryAutoBuy 直接返回，然后由这里
-- 按“空槽 × 最大堆叠 + 同名未满堆叠余量”精确购买，最后一块允许是零头。
--
-- 上游的固定数量模式（200 / 400 / 600 / 800）完全不受影响。

local addonName, ns = ...

local TITLE_ZH = ns.TITLE_ZH or "猎人弹药助手"
local RANGED_SLOT, AMMO_SLOT = 18, 0

local GetInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetInfo        = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetNumSlots    = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots

----------------------------------------------------------------------
-- 存档（默认开启）
----------------------------------------------------------------------
local saved = _G.HunterAmmoForever_i18nDB
if type(saved) ~= "table" then
    saved = {}
    _G.HunterAmmoForever_i18nDB = saved
end
if saved.fillExact == nil then saved.fillExact = true end
ns.fillDB = saved

local function Say(msg)
    print("|cffffd100" .. TITLE_ZH .. ":|r " .. msg)
end

local function UpstreamDB()
    local db = _G.HunterAmmoForeverDB
    if type(db) == "table" then return db end
end

----------------------------------------------------------------------
-- API 包装（与上游保持同样的兼容写法）
----------------------------------------------------------------------
local function ClassOf(itemID)
    local _, _, _, _, _, classID, subID = GetInfoInstant(itemID)
    return classID, subID
end

-- "arrow" / "bullet" for ammo items (class 6), otherwise nil
local function AmmoKind(itemID)
    local c, s = ClassOf(itemID)
    if c == 6 then
        if s == 2 then return "arrow" elseif s == 3 then return "bullet" end
    end
end

local function BagFamily(bag)
    local free, fam
    if C_Container and C_Container.GetContainerNumFreeSlots then
        free, fam = C_Container.GetContainerNumFreeSlots(bag)
    elseif GetContainerNumFreeSlots then
        free, fam = GetContainerNumFreeSlots(bag)
    end
    return fam or 0
end

local function BagInvSlot(bag)
    if C_Container and C_Container.ContainerIDToInventoryID then
        return C_Container.ContainerIDToInventoryID(bag)
    elseif ContainerIDToInventoryID then
        return ContainerIDToInventoryID(bag)
    end
    return 19 + bag
end

-- "arrow" (quiver) / "bullet" (ammo pouch) for bags, otherwise nil
local function BagKind(bag)
    local fam = BagFamily(bag)
    if fam % 2 == 1 then return "arrow" end
    if math.floor(fam / 2) % 2 == 1 then return "bullet" end
    if fam ~= 0 then return nil end

    local id = GetInventoryItemID("player", BagInvSlot(bag))
    if id then
        local c, s = ClassOf(id)
        if c == 11 then
            if s == 2 then return "arrow" elseif s == 3 then return "bullet" end
        end
    end
end

local function SlotItem(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info then return info.itemID, info.stackCount or 1 end
        return
    end
    local _, count, _, _, _, _, link = GetContainerItemInfo(bag, slot)
    if link then
        local id = GetInfoInstant(link)
        return id, count or 1
    end
end

local function StackSize(itemID)
    local v = select(8, GetInfo(itemID))
    return v or 200
end

local function MAPI(cname, gname)
    return (C_MerchantFrame and C_MerchantFrame[cname]) or _G[gname]
end

local function MerchantItemInfo(i)
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local t = C_MerchantFrame.GetItemInfo(i)
        if t then
            return t.price, t.stackCount or t.quantity or 1, t.numAvailable,
                   t.isPurchasable, (t.hasExtendedCost or t.extendedCost)
        end
        return
    end
    if GetMerchantItemInfo then
        local _, _, price, qty, avail, purch, _, ext = GetMerchantItemInfo(i)
        return price, qty, avail, purch, ext
    end
end

local function MoneyText(copper)
    copper = math.floor(tonumber(copper) or 0)
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = ("|cffffd100%d金|r"):format(g) end
    if s > 0 then parts[#parts + 1] = ("|cffc7c7cf%d银|r"):format(s) end
    if c > 0 or #parts == 0 then parts[#parts + 1] = ("|cffeda55f%d铜|r"):format(c) end
    return table.concat(parts, " ")
end

-- 一件特定弹药在匹配弹药袋里的精确空位：空槽 + 同名未满堆叠余量
local function SpaceFor(kind, itemID, stackSize)
    local space, bags = 0, 0
    for bag = 1, (NUM_BAG_SLOTS or 4) do
        if BagKind(bag) == kind then
            bags = bags + 1
            for slot = 1, (GetNumSlots(bag) or 0) do
                local id, cnt = SlotItem(bag, slot)
                if not id then
                    space = space + stackSize
                elseif id == itemID and cnt < stackSize then
                    space = space + (stackSize - cnt)
                end
            end
        end
    end
    return space, bags
end

-- 当前使用/携带的同类型弹药里最高的需求等级
local function HeldAmmoLevel(kind)
    local highest = 0
    local function Consider(id)
        if id and AmmoKind(id) == kind then
            local lvl = select(5, GetInfo(id))
            if lvl and lvl > highest then highest = lvl end
        end
    end
    Consider(GetInventoryItemID("player", AMMO_SLOT))
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            Consider((SlotItem(bag, slot)))
        end
    end
    return highest
end

local function DescribeChunks(chunks)
    local counts, order = {}, {}
    for _, q in ipairs(chunks) do
        if not counts[q] then counts[q] = 0; order[#order + 1] = q end
        counts[q] = counts[q] + 1
    end
    local parts = {}
    for _, q in ipairs(order) do parts[#parts + 1] = counts[q] .. " x " .. q end
    return table.concat(parts, " + ")
end

local function Summarize(plan, bought)
    if not plan or not bought or bought <= 0 then return end
    local cost = 0
    if plan.best.price > 0 then
        cost = math.ceil(bought * plan.best.price / plan.best.batch)
    end
    Say(("已购买 %d x %s，花费 %s。"):format(bought, plan.best.link, MoneyText(cost)))
end

----------------------------------------------------------------------
-- 上游“补满”模式会买什么
----------------------------------------------------------------------
local function RequiredKind()
    local need
    local wid = GetInventoryItemID("player", RANGED_SLOT)
    if wid then
        local c, s = ClassOf(wid)
        if c == 2 then
            if s == 3 then need = "bullet"
            elseif s == 2 or s == 18 then need = "arrow" end
        end
    end
    if not need then
        local eid = GetInventoryItemID("player", AMMO_SLOT)
        if eid then need = AmmoKind(eid) end
    end
    return need
end

local function AmmoName(kind)
    return (kind == "bullet") and "子弹" or "箭矢"
end

-- 与上游 TryAutoBuy 相同的选弹规则：cheapest 比单价，best 比需求等级/物品等级
local function FindBest(kind)
    local numItems = MAPI("GetNumItems", "GetMerchantNumItems")
    local getLink  = MAPI("GetItemLink", "GetMerchantItemLink")
    local maxStack = MAPI("GetItemMaxStack", "GetMerchantItemMaxStack")
    if not (numItems and getLink) then return nil, false, false, nil end

    local db = UpstreamDB()
    local choice = (db and db.ammoChoice) or "best"
    local level = UnitLevel("player") or 0
    local best, missing, sawAmmo

    for i = 1, (numItems() or 0) do
        local link = getLink(i)
        local id = link and GetInfoInstant(link)
        if id and AmmoKind(id) == kind then
            local price, batch, avail, purchasable, ext = MerchantItemInfo(i)
            if price and purchasable ~= false and not ext and avail ~= 0 then
                sawAmmo = true
                local _, _, _, ilvl, minLevel = GetInfo(link)
                if not minLevel then
                    missing = true
                elseif minLevel <= level then
                    local perPiece = price / math.max(batch or 1, 1)
                    local better
                    if not best then
                        better = true
                    elseif choice == "cheapest" then
                        better = perPiece < best.perPiece
                            or (perPiece == best.perPiece and minLevel > best.minLevel)
                    else
                        better = minLevel > best.minLevel
                            or (minLevel == best.minLevel and (ilvl or 0) > best.ilvl)
                    end
                    if better then
                        best = {
                            index = i, link = link, price = price, perPiece = perPiece,
                            batch = math.max(batch or 1, 1), avail = avail,
                            minLevel = minLevel, ilvl = ilvl or 0,
                        }
                    end
                end
            end
        end
    end

    return best, missing, sawAmmo, maxStack
end

-- 返回：计划表 / { retry = true } / { error = "..." } / {}（无事可做）
local function BuildPlan(attempt)
    local kind = RequiredKind()
    if not kind then return nil end

    local best, missing, sawAmmo, maxStack = FindBest(kind)
    if missing and attempt < 3 then
        return { retry = true }
    end
    if not best then
        if sawAmmo then
            return { error = ("这个商人没有你能使用的%s。"):format(AmmoName(kind)) }
        end
        return {}
    end

    local itemID = GetInfoInstant(best.link)
    local limit = (maxStack and maxStack(best.index)) or StackSize(itemID) or 200
    limit = tonumber(limit) or 200
    if limit <= 0 then limit = math.max(StackSize(itemID) or 200, 1) end

    local space, bags = SpaceFor(kind, itemID, limit)
    local bagName = (kind == "arrow") and "箭袋" or "弹药袋"
    if bags == 0 then
        return { error = ("没有装备匹配的%s，未购买。"):format(bagName) }
    end
    if space <= 0 then
        return { error = ("%s已满，未购买。"):format(bagName) }
    end

    -- 精确到件：空位 → 商人库存 → 金币（金币不足时能买多少买多少）
    local want = space
    if best.avail and best.avail >= 0 then
        want = math.min(want, best.avail * best.batch)
    end

    local affordable
    if best.price > 0 then
        affordable = math.floor(GetMoney() * best.batch / best.price)
        want = math.min(want, affordable)
    end
    want = math.floor(want)

    if want <= 0 then
        if affordable ~= nil and affordable <= 0 then
            return { error = ("金币不足，未购买%s。"):format(AmmoName(kind)) }
        end
        return { error = ("这个商人没有%s库存。"):format(AmmoName(kind)) }
    end

    -- 分块：每块不超过商人允许的单次最大堆叠；最后一块允许零头
    local chunks = {}
    local remaining = want
    while remaining > 0 do
        local q = math.min(remaining, limit)
        chunks[#chunks + 1] = q
        remaining = remaining - q
    end

    local cost = 0
    if best.price > 0 then
        cost = math.ceil(want * best.price / best.batch)
    end

    return {
        best = best, kind = kind, itemID = itemID, limit = limit,
        want = want, chunks = chunks, cost = cost,
    }
end

local function BuildWarning(plan)
    local db = UpstreamDB()
    if not db or not db.confirmLowLevel or db.ammoChoice == "cheapest" then return nil end

    local best = plan.best
    local level = UnitLevel("player") or 0
    local held = HeldAmmoLevel(plan.kind)

    if held > 0 and held > best.minLevel then
        return ("商人这里最好的弹药需要 %d 级，低于你现在使用的弹药（%d 级）。"):format(best.minLevel, held)
    elseif held == 0 and best.minLevel + 10 < level then
        return ("商人这里最好的弹药需要 %d 级，远低于你的等级（%d）。"):format(best.minLevel, level)
    end
end

----------------------------------------------------------------------
-- 会话状态与上游抑制
----------------------------------------------------------------------
local state = {
    active = false,
    merchantOpen = false,
    savedAutoBuy = nil,
    pending = nil,
    ticker = nil,
    buying = false,
    plan = nil,
    bought = 0,
}

local StartPurchase, EndSession, Attempt

local function RestoreAutoBuy()
    local value = state.savedAutoBuy
    state.savedAutoBuy = nil
    if value == nil then return end
    local db = UpstreamDB()
    -- 如果玩家在会话期间重新勾选了自动购买，保留玩家的选择
    if db and (db.autoBuy == false or db.autoBuy == nil) then
        db.autoBuy = value
    end
end

EndSession = function()
    local plan, bought = state.plan, state.bought
    state.plan, state.bought = nil, 0
    state.merchantOpen = false
    state.active = false
    state.buying = false
    state.pending = nil
    if state.ticker then
        local ticker = state.ticker
        state.ticker = nil
        pcall(ticker.Cancel, ticker)
    end
    if type(StaticPopup_Hide) == "function" then
        pcall(StaticPopup_Hide, "HUNTERAMMOFOREVER_I18N_FILL")
    end
    RestoreAutoBuy()
    -- 购买中途关窗/退出：补一条已买数量的结算
    Summarize(plan, bought)
end

local function AskToBuy(text, onAccept)
    if type(StaticPopup_Show) ~= "function" then
        Say("确认对话框不可用，未购买。请关闭确认选项后再试。")
        return
    end
    state.pending = onAccept
    StaticPopup_Show("HUNTERAMMOFOREVER_I18N_FILL", text)
end

StartPurchase = function(plan)
    if not state.active or not state.merchantOpen then
        Say("商人窗口已关闭，未购买。")
        return
    end

    local buyItem = BuyMerchantItem or (C_MerchantFrame and C_MerchantFrame.BuyItem)
    if type(buyItem) ~= "function" then
        Say("商人购买接口不可用，未购买。")
        return
    end
    if not (C_Timer and C_Timer.NewTicker) then
        Say("客户端不支持定时购买，未购买。")
        return
    end

    state.buying = true
    state.plan = plan
    state.bought = 0
    local chunks = plan.chunks
    local index, bought = 0, 0
    local finished = false
    local ticker

    local function Finish()
        if finished then return end
        finished = true
        if ticker then
            ticker:Cancel()
            if state.ticker == ticker then state.ticker = nil end
        end
        state.buying = false
        state.plan, state.bought = nil, 0
        if bought > 0 then
            Summarize(plan, bought)
        elseif not state.merchantOpen then
            Say("商人窗口已关闭，未购买。")
        end
    end

    ticker = C_Timer.NewTicker(0.2, function(t)
        if not state.active or not state.merchantOpen then
            Finish()
            return
        end

        local planned = chunks[index + 1]
        if not planned then
            Finish()
            return
        end
        index = index + 1

        local q = planned
        if plan.best.price > 0 then
            local affordable = math.floor(GetMoney() * plan.best.batch / plan.best.price)
            if affordable <= 0 then
                Finish()
                return
            end
            if q > affordable then q = affordable end
        end
        if q <= 0 then
            Finish()
            return
        end

        local ok, result = pcall(buyItem, plan.best.index, q)
        if not ok then
            Say(("购买失败，已停止：%s"):format(tostring(result)))
            Finish()
            return
        end
        if result == false then
            if plan.best.batch > 1 and (q % plan.best.batch) ~= 0 then
                Say("零头购买失败（客户端可能不支持按件购买），已停止。")
            else
                Say("购买失败，已停止。")
            end
            Finish()
            return
        end
        bought = bought + q
        state.bought = bought

        -- 金币在购买过程中变少：买完能买的部分就停
        if q < planned then
            Finish()
        end
    end, #chunks + 1)

    state.ticker = ticker
end

Attempt = function(attempt)
    if not state.active or not state.merchantOpen or state.buying then return end

    local ok, plan = pcall(BuildPlan, attempt)
    if not ok then
        Say(("精确补满计算失败：%s"):format(tostring(plan)))
        return
    end
    if not plan then return end

    if plan.retry then
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function() Attempt(attempt + 1) end)
        end
        return
    end
    if plan.error then
        Say(plan.error)
        return
    end
    if not plan.best then return end

    local db = UpstreamDB()
    local warning = BuildWarning(plan)
    if (db and db.confirmBuy) or warning then
        local text = ("购买 %s %s（%d 发），花费 %s？"):format(
            DescribeChunks(plan.chunks), plan.best.link, plan.want, MoneyText(plan.cost))
        if warning then
            text = "|cffff4040低级弹药！|r " .. warning .. "\n\n" .. text
        end
        AskToBuy(text, function()
            StartPurchase(plan)
        end)
    else
        StartPurchase(plan)
    end
end

local function StartSession()
    local db = UpstreamDB()
    if not db then return end
    if saved.fillExact == false then return end
    if not db.autoBuy then return end
    if db.amount ~= "full" then return end

    if state.active then EndSession() end

    state.active = true
    state.merchantOpen = true
    state.buying = false
    state.pending = nil
    state.savedAutoBuy = db.autoBuy
    db.autoBuy = false

    -- 上游在 MERCHANT_SHOW 后 0.3 秒调用 TryAutoBuy；此时它读到 false 会直接返回
    if C_Timer and C_Timer.After then
        C_Timer.After(0.3, function() Attempt(1) end)
    end
end

----------------------------------------------------------------------
-- 确认弹窗
----------------------------------------------------------------------
StaticPopupDialogs["HUNTERAMMOFOREVER_I18N_FILL"] = {
    text = "%s",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        local fn = state.pending
        state.pending = nil
        if fn and state.active then fn() end
    end,
    OnCancel = function()
        local had = state.pending ~= nil
        state.pending = nil
        if had and state.active then
            Say("已取消购买。")
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

----------------------------------------------------------------------
-- 命令：/hafi18n fill [on|off]
----------------------------------------------------------------------
local function FillCommand(msg)
    local arg = tostring(msg or ""):lower():gsub("^%s*fill%s*", ""):gsub("%s+$", "")

    if arg == "on" then
        saved.fillExact = true
        Say("精确补满已开启（只接管“补满”模式），下次打开商人时生效。")
    elseif arg == "off" then
        local wasActive = state.active
        saved.fillExact = false
        if wasActive then EndSession() end
        if wasActive then
            Say("精确补满已关闭，本次购买已停止。")
        else
            Say("精确补满已关闭。")
        end
    elseif arg == "" or arg == "status" then
        local suffix = state.active and "（本次商人购买中）" or ""
        Say(("精确补满：%s（只接管“补满”模式）%s。"):format(
            saved.fillExact and "开启" or "关闭", suffix))
    else
        Say("用法：/hafi18n fill on|off")
    end
end
ns.FillCommand = FillCommand

----------------------------------------------------------------------
-- 事件
----------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_CLOSED")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:SetScript("OnEvent", function(_, event)
    if event == "MERCHANT_SHOW" then
        StartSession()
    elseif event == "MERCHANT_CLOSED" then
        EndSession()
    elseif event == "PLAYER_LOGOUT" then
        EndSession()
    end
end)
