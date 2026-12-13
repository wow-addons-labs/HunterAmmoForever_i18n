-- HunterAmmoForever_i18n / Localization.lua
-- 只把“显示文本”映射成中文：插件的存档键、逻辑键、媒体名（字体/声音）一律不动。
-- 没有命中的英文会记录到 ns.missing，供 /hafi18n missing 查看，方便上游更新后补词条。

local addonName, ns = ...

local ADDON_TITLE = "Hunter Ammo Forever"

ns.TITLE_ZH = "猎人弹药助手"
ns.UPSTREAM_VERSION = "2.8.0"

ns.L = {
    ----------------------------------------------------------------------
    -- 插件名、状态条、弹药类型
    ----------------------------------------------------------------------
    ["Hunter Ammo Forever"] = "猎人弹药助手",

    ["Arrows"] = "箭矢",
    ["Bullets"] = "子弹",
    ["Ammo"] = "弹药",

    ----------------------------------------------------------------------
    -- 鼠标提示
    ----------------------------------------------------------------------
    ["Ranged weapon"] = "远程武器",
    ["none"] = "无",
    ["Required ammo"] = "所需弹药",
    ["Loaded in ammo slot"] = "已装填在弹药栏",
    ["Total"] = "总计",
    ["Space in pouch"] = "弹药袋空位",
    ["Quiver"] = "箭袋",
    ["Ammo pouch"] = "弹药袋",
    ["no matching bag"] = "没有匹配的容器",
    ["unknown"] = "未知",
    ["Auto-buy"] = "自动购买",
    ["OFF"] = "关闭",
    ["Right-click: options"] = "右键：设置",
    ["Drag: move bar"] = "拖动：移动状态条",
    ["Left-click: options"] = "左键：设置",
    ["Right-click: show/hide bar"] = "右键：显示/隐藏状态条",
    ["Drag: move button"] = "拖动：移动按钮",

    ----------------------------------------------------------------------
    -- 设置：主页面
    ----------------------------------------------------------------------
    ["Display"] = "显示",
    ["Show minimap button"] = "显示小地图按钮",
    ["Show bar"] = "显示状态条",
    ["Lock bar position"] = "锁定状态条位置",
    ["Show ammo icon"] = "显示弹药图标",
    ["Show ammo type (Arrows / Bullets)"] = "显示弹药类型（箭矢 / 子弹）",
    ["Hide bar background and border"] = "隐藏状态条背景和边框",
    ["Icon and type apply to the bar and to the Broker / Bazooka text. With both off, only the number is shown."] =
        "图标和类型同时作用于状态条和 Broker / Bazooka 文字。两项都关闭时只显示数字。",
    ["Bar size"] = "状态条大小",
    ["Show bar:"] = "显示状态条：",
    ["'Only on mouseover' keeps the bar invisible until you move the mouse over its spot. 'Only when ammo is low' uses the amount from the Low Ammo Warning page. While this options window is open, the bar is always visible."] =
        "“仅鼠标悬停时”会让状态条保持隐藏，鼠标移到它的位置时才出现。“仅弹药不足时”使用“低弹药警告”页面里的数量。打开本设置窗口期间，状态条始终显示。",

    ----------------------------------------------------------------------
    -- 设置：低弹药警告
    ----------------------------------------------------------------------
    ["Low Ammo Warning"] = "低弹药警告",
    ["Warn me when ammo is running low"] = "弹药不足时提醒我",
    ["Warn when ammo drops to:"] = "弹药低于以下数量时提醒：",
    ["Custom amount"] = "自定义数量",
    ["Show message in:"] = "消息显示位置：",
    ["Chat"] = "聊天框",
    ["Center of screen"] = "屏幕中央",
    ["Chat and screen"] = "聊天框和屏幕",
    ["Sound"] = "声音",
    ["Play a sound with the warning"] = "提醒时播放声音",
    ["Sound:"] = "声音：",
    ["Play"] = "播放",
    ["The list is filled by LibSharedMedia, just like in WeakAuras: sounds from addons such as SharedMedia or BigWigs show up here automatically."] =
        "列表由 LibSharedMedia 提供，和 WeakAuras 一样：安装了 SharedMedia、BigWigs 等插件后，声音会自动出现在这里。",
    ["Test message"] = "测试消息",
    ["The warning appears once when your ammo drops to the chosen amount, and again after you refill above it. Font, size and position of the on-screen message are on the 'Screen Message' page."] =
        "弹药降到设定数量时提醒一次，补到该数量以上后会重新准备下一次提醒。屏幕消息的字体、大小和位置在“屏幕消息”页面设置。",

    ----------------------------------------------------------------------
    -- 设置：屏幕消息
    ----------------------------------------------------------------------
    ["Screen Message"] = "屏幕消息",
    ["Font:"] = "字体：",
    ["Message size"] = "消息大小",
    ["Message color:"] = "消息颜色：",
    ["Move message"] = "移动消息",
    ["Lock position"] = "锁定位置",
    ["Changing font, size or color shows a short preview. 'Move message' shows a green box on screen: drag it where you want the message, then click 'Lock position'. Where the message is shown (chat, screen or both) is set on the 'Low Ammo Warning' page."] =
        "修改字体、大小或颜色时会显示一段预览。“移动消息”会在屏幕上显示一个绿框：把它拖到希望消息出现的位置，然后点“锁定位置”。消息显示在哪里（聊天框、屏幕或两者）在“低弹药警告”页面设置。",

    ----------------------------------------------------------------------
    -- 设置：自动购买与装备
    ----------------------------------------------------------------------
    ["Auto-Buy & Equip"] = "自动购买与装备",
    ["Auto-buy ammo at vendors"] = "在商人处自动购买弹药",
    ["When a vendor window opens, buy the best ammo your ranged weapon and level allow."] =
        "打开商人窗口时，自动购买你的远程武器和等级允许的最佳弹药。",
    ["Amount to buy:"] = "购买数量：",
    ["200 pieces"] = "200 发",
    ["400 pieces"] = "400 发",
    ["600 pieces"] = "600 发",
    ["800 pieces"] = "800 发",
    ["Fill quiver / ammo pouch"] = "装满箭袋 / 弹药袋",
    ["Only buy while the quiver / ammo pouch has free space"] = "仅在箭袋 / 弹药袋有空位时购买",
    ["Never buys more than fits. Uncheck to always buy the full amount, even if the bag is full."] =
        "购买量不会超过可容纳的数量。取消勾选后，即使容器已满也会买满设定的数量。",
    ["Ask for confirmation before buying"] = "购买前请求确认",
    ["Shows how much ammo you are about to buy and what it costs. Nothing is bought until you click Yes."] =
        "购买前显示将要买的弹药数量和总价。点击“是”之前不会购买任何东西。",
    ["Ask when the vendor only has lower-level ammo"] = "商人只有低等级弹药时询问",
    ["Asks first if the best ammo at this vendor needs a lower level than the ammo you use now (or is more than 10 levels below you if you have none)."] =
        "如果该商人最好的弹药所需等级低于你当前使用的弹药（或在你没有弹药时低于你等级 10 级以上），会先询问。",
    ["Which ammo to buy:"] = "购买哪种弹药：",
    ["Best ammo for my level"] = "适合我等级的最佳弹药",
    ["Cheapest usable ammo"] = "最便宜的可用弹药",
    ["'Cheapest' buys the lowest price per piece among the ammo your level can use, to save gold. The lower-level question is skipped in that case."] =
        "“最便宜”会在你等级可用的弹药中按每发单价最低的购买，以节省金币。此时不再询问低等级弹药。",
    ["Auto-Equip"] = "自动装备",
    ["Equip matching ammo when I switch my ranged weapon"] = "切换远程武器时装备匹配的弹药",
    ["Switching between a bow / crossbow and a gun (for example with an equipment manager set) equips arrows or bullets automatically: the ammo you used last with that weapon type, otherwise the best ammo in your bags for your level."] =
        "在弓 / 弩和枪之间切换时（例如使用装备管理套装的场合），自动装备箭矢或子弹：优先使用该武器类型上次用过的弹药，否则使用背包中适合你等级的最佳弹药。",

    ----------------------------------------------------------------------
    -- 设置：状态条文字 / 外观
    ----------------------------------------------------------------------
    ["Bar Text"] = "状态条文字",
    ["Text color:"] = "文字颜色：",
    ["Tint ammo counter by remaining ammo"] = "根据剩余弹药改变计数器颜色",
    ["On: the number turns red, yellow or green depending on how much ammo is left, and the text color is used for the ammo type (Arrows / Bullets). Off: the whole text uses the text color. Also applies to the Broker / Bazooka text."] =
        "开启：数字会根据剩余弹药显示红、黄或绿色，弹药类型（箭矢 / 子弹）使用文字颜色。关闭：整段文字都使用文字颜色。对 Broker / Bazooka 文字同样生效。",

    ["Bar Frame"] = "状态条外观",
    ["Background"] = "背景",
    ["Background color:"] = "背景颜色：",
    ["Background opacity"] = "背景不透明度",
    ["Border"] = "边框",
    ["Border style:"] = "边框样式：",
    ["Solid (square)"] = "纯色（方形）",
    ["Tooltip (rounded)"] = "提示框（圆角）",
    ["Border color:"] = "边框颜色：",
    ["Border thickness"] = "边框粗细",
    ["Border opacity"] = "边框不透明度",
    ["Tip: 'Solid (square)' gives a plain square border without rounded corners. These settings have no effect while 'Hide bar background and border' is ticked on the main page."] =
        "提示：“纯色（方形）”只画方形边框，没有圆角。在主页面勾选“隐藏状态条背景和边框”时，这些设置不会生效。",

    ----------------------------------------------------------------------
    -- 下拉选项
    ----------------------------------------------------------------------
    ["Always"] = "总是",
    ["Only in combat"] = "仅战斗中",
    ["Only on mouseover"] = "仅鼠标悬停时",
    ["Only when ammo is low"] = "仅弹药不足时",
    ["Default (game font)"] = "默认（游戏字体）",
    ["Game: Raid Warning"] = "游戏：团队警报",

    ----------------------------------------------------------------------
    -- 聊天消息（无颜色部分；带颜色/标题的由规则处理）
    ----------------------------------------------------------------------
    ["Purchase cancelled."] = "已取消购买。",
    ["Confirmation dialog not available - nothing bought. Untick the confirmation options to buy automatically."] =
        "确认对话框不可用，未购买。取消勾选确认选项即可自动购买。",
    ["Vendor API not available."] = "商人 API 不可用。",
    ["Open a vendor window first, then type /haf buy."] = "请先打开商人窗口，再输入 /haf buy。",
    ["Vendor window was closed - nothing bought."] = "商人窗口已关闭，未购买。",
    ["Low ammo warning - drag to move"] = "低弹药警告 - 拖动以移动",
}

local L = ns.L

----------------------------------------------------------------------
-- 未翻译字符串记录
----------------------------------------------------------------------
local missing, missingSeen = {}, {}
ns.missing = missing

local function StripColors(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|r", "")
    return text
end

local function RememberMissing(text)
    if missingSeen[text] then return end
    local plain = StripColors(text)
    if not plain:find("%a") then return end              -- 纯数字/符号
    if plain:find("[\228-\233]") then return end          -- 已经含中文
    if text:find("=", 1, true) then return end            -- /haf debug 的键值输出
    missingSeen[text] = true
    missing[#missing + 1] = text
end

----------------------------------------------------------------------
-- 规则：处理带变量、颜色代码或组合文本的动态字符串
----------------------------------------------------------------------
local RULES = {}

local function AddRule(fn)
    RULES[#RULES + 1] = fn
end

-- 状态条里的“数字 + 类型”，类型包在颜色代码里：|cffXXXXXX 箭矢|r
AddRule(function(line)
    line = line:gsub("(|cff%x%x%x%x%x%x )Arrows(|r)", "%1箭矢%2")
    line = line:gsub("(|cff%x%x%x%x%x%x )Bullets(|r)", "%1子弹%2")
    line = line:gsub("(|cff%x%x%x%x%x%x )Ammo(|r)", "%1弹药%2")
    line = line:gsub("(|cff9d9d9d0) Ammo(|r)", "%1 弹药%2")
    return line
end)

-- 货币：10g 20s 30c -> 10金 20银 30铜
AddRule(function(line)
    line = line:gsub("(|cffffd100)(%d+)g(|r)", "%1%2金%3")
    line = line:gsub("(|cffc7c7cf)(%d+)s(|r)", "%1%2银%3")
    line = line:gsub("(|cffeda55f)(%d+)c(|r)", "%1%2铜%3")
    return line
end)

-- 滑块文字：Bar size: 100% -> 状态条大小: 100%
AddRule(function(line)
    return line:gsub("^(.-): (%d+%%?)$", function(label, value)
        return (L[label] or label) .. ": " .. value
    end)
end)

-- 下拉按钮：Display  v -> 显示  v（两个空格）
AddRule(function(line)
    return line:gsub("^(.-)  v$", function(label)
        return (L[label] or label) .. "  v"
    end)
end)

-- 提示框：Space in pouch (Quiver)
AddRule(function(line)
    return line:gsub("^Space in pouch %((.+)%)$", function(bag)
        return "弹药袋空位（" .. (L[bag] or bag) .. "）"
    end)
end)

-- 提示框：ON (200 pieces)
AddRule(function(line)
    return line:gsub("^ON %((.+)%)$", function(amount)
        return "开启（" .. (L[amount] or amount) .. "）"
    end)
end)

-- 滚动选择列表的提示
AddRule(function(line)
    return line:gsub("^Mouse wheel: scroll %((%d+) entries%)$", "滚轮：滚动（%1 项）")
end)

-- 低弹药警告
AddRule(function(line)
    line = line:gsub("Low ammo: only (%d+) arrows left!", "弹药不足：只剩 %1 支箭！")
    line = line:gsub("Low ammo: only (%d+) bullets left!", "弹药不足：只剩 %1 发子弹！")
    line = line:gsub("Low ammo warning %- drag to move", "低弹药警告 - 拖动以移动")
    return line
end)

-- 自动购买：聊天与确认框
AddRule(function(line)
    line = line:gsub("|cffff4040Lower%-level ammo!|r", "|cffff4040低级弹药！|r")

    line = line:gsub("Purchase cancelled%.", "已取消购买。")
    line = line:gsub("Confirmation dialog not available %- nothing bought%. Untick the confirmation options to buy automatically%.",
        "确认对话框不可用，未购买。取消勾选确认选项即可自动购买。")
    line = line:gsub("Vendor API not available%.", "商人 API 不可用。")
    line = line:gsub("Open a vendor window first, then type /haf buy%.", "请先打开商人窗口，再输入 /haf buy。")
    line = line:gsub("Vendor window was closed %- nothing bought%.", "商人窗口已关闭，未购买。")

    line = line:gsub("This vendor has no arrows usable at your level%.", "该商人没有适合你等级的箭矢。")
    line = line:gsub("This vendor has no bullets usable at your level%.", "该商人没有适合你等级的子弹。")

    line = line:gsub("No matching ammo pouch equipped %- nothing bought%. %(Untick the free%-space option to buy into your normal bags%.%)",
        "没有装备匹配的弹药袋，未购买。（取消勾选“空位限制”即可买进普通背包。）")
    line = line:gsub("No matching ammo pouch equipped %- nothing bought%.", "没有装备匹配的弹药袋，未购买。")
    line = line:gsub("No matching quiver equipped %- nothing bought%.", "没有装备匹配的箭袋，未购买。")

    line = line:gsub("Ammo pouch is full %- nothing bought%.", "弹药袋已满，未购买。")
    line = line:gsub("Quiver is full %- nothing bought%.", "箭袋已满，未购买。")

    line = line:gsub("Only (%d+) free space left, but this vendor sells arrows in stacks of (%d+) %- nothing bought%.",
        "只剩 %1 的空间，但该商人的箭矢按 %2 个一组出售，未购买。")
    line = line:gsub("Only (%d+) free space left, but this vendor sells bullets in stacks of (%d+) %- nothing bought%.",
        "只剩 %1 的空间，但该商人的子弹按 %2 个一组出售，未购买。")

    line = line:gsub("Not enough gold to buy arrows%.", "金币不足，无法购买箭矢。")
    line = line:gsub("Not enough gold to buy bullets%.", "金币不足，无法购买子弹。")

    line = line:gsub("This vendor has no arrows in stock%.", "该商人没有箭矢库存。")
    line = line:gsub("This vendor has no bullets in stock%.", "该商人没有子弹库存。")

    line = line:gsub("No arrows in your bags to equip%.", "背包里没有可装备的箭矢。")
    line = line:gsub("No bullets in your bags to equip%.", "背包里没有可装备的子弹。")

    line = line:gsub("Bought (%d+) x (.+) for (.+)%.", "已购买 %1 × %2，花费 %3。")
    line = line:gsub("Equipped (.+) as ammo%.", "已将 %1 装备为弹药。")

    line = line:gsub("The best ammo at this vendor requires level (%d+), lower than the ammo you use now %(level (%d+)%)%.",
        "此商人最好的弹药需要等级 %1，低于你当前使用的弹药（等级 %2）。")
    line = line:gsub("The best ammo at this vendor requires level (%d+), far below your level %((%d+)%)%.",
        "此商人最好的弹药需要等级 %1，远低于你的等级（%2）。")

    line = line:gsub("Buy (.+) %((%d+) pieces%) for (.+)%?", "购买 %1（%2 发），花费 %3？")
    return line
end)

----------------------------------------------------------------------
-- 翻译入口
----------------------------------------------------------------------
local function TranslateLine(line)
    local exact = L[line]
    if exact then return exact end
    local out = line
    for i = 1, #RULES do
        out = RULES[i](out)
    end
    return out
end

local function Translate(text)
    if type(text) ~= "string" or text == "" then return text end

    local exact = L[text]
    if exact then return exact end

    if not text:find("\n", 1, true) then
        local out = TranslateLine(text)
        if out == text then RememberMissing(text) end
        return out
    end

    local lines = {}
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local out = TranslateLine(line)
        if out == line then RememberMissing(line) end
        lines[#lines + 1] = out
    end
    return table.concat(lines, "\n")
end

ns.Translate = Translate
