-- HunterAmmoForever_i18n / Core.lua
-- 独立汉化插件：不修改 HunterAmmoForever 的任何文件，只在运行时替换显示文本。
-- 依赖 TOC 里的 ## Dependencies: HunterAmmoForever 保证上游先加载、先注册设置页。

local addonName, ns = ...

local T = ns.Translate
local ADDON_TITLE = "Hunter Ammo Forever"
local UPSTREAM_ADDON = "HunterAmmoForever"
local TITLE_ZH = ns.TITLE_ZH

local rawPrint = print
local unpack = unpack or table.unpack

----------------------------------------------------------------------
-- 聊天输出：只处理带插件标题前缀的消息，避免影响其它插件
----------------------------------------------------------------------
local HEAD_PATTERN = "^(|cffffd100" .. ADDON_TITLE .. "[^|]*|r)(.*)$"

local function TranslateMessage(msg)
    local head, rest = msg:match(HEAD_PATTERN)
    if head then
        local outHead = head:gsub(ADDON_TITLE, TITLE_ZH):gsub(" debug:", " 调试:")
        if rest and rest ~= "" then
            return outHead .. T(rest)
        end
        return outHead
    end
    return T(msg)
end

_G.print = function(...)
    local count = select("#", ...)
    if count == 0 then return rawPrint() end
    local args = { ... }
    for i = 1, count do
        local value = args[i]
        if type(value) == "string" and value:find(ADDON_TITLE, 1, true) then
            args[i] = TranslateMessage(value)
        end
    end
    return rawPrint(unpack(args))
end

----------------------------------------------------------------------
-- 组件文本替换
----------------------------------------------------------------------
local function PatchWidget(widget)
    if not widget then return end
    local kind = type(widget)
    if kind ~= "table" and kind ~= "userdata" then return end
    if widget.__hafi18nPatched then return end
    widget.__hafi18nPatched = true

    if type(widget.GetText) == "function" and type(widget.SetText) == "function" then
        local rawSetText = widget.SetText
        widget.SetText = function(self, text)
            return rawSetText(self, T(text))
        end
        local ok, current = pcall(widget.GetText, widget)
        if ok and type(current) == "string" and current ~= "" then
            pcall(rawSetText, widget, T(current))
        end
    end

    if type(widget.GetRegions) == "function" then
        local ok, regions = pcall(function() return { widget:GetRegions() } end)
        if ok and regions then
            for _, region in pairs(regions) do PatchWidget(region) end
        end
    end
    if type(widget.GetChildren) == "function" then
        local ok, children = pcall(function() return { widget:GetChildren() } end)
        if ok and children then
            for _, child in pairs(children) do PatchWidget(child) end
        end
    end
end

----------------------------------------------------------------------
-- 设置页注册钩子：翻译面板名，并替换面板里已经创建好的文字
----------------------------------------------------------------------
local PAGE_NAMES = {
    [ADDON_TITLE] = true,
    ["Low Ammo Warning"] = true,
    ["Screen Message"] = true,
    ["Auto-Buy & Equip"] = true,
    ["Bar Text"] = true,
    ["Bar Frame"] = true,
}

local function IsOurPage(panel, name)
    if type(name) == "string" and PAGE_NAMES[name] then return true end
    if panel and type(panel.name) == "string" and PAGE_NAMES[panel.name] then return true end
    return false
end

local function TranslatePanel(panel)
    local kind = type(panel)
    if (kind ~= "table" and kind ~= "userdata") or panel.__hafi18nPanel then return end
    panel.__hafi18nPanel = true
    if type(panel.name) == "string" then
        panel.name = T(panel.name)
    end
    PatchWidget(panel)
end

local function InstallRegistrationHooks()
    if ns.regHooked then return end
    ns.regHooked = true

    if type(InterfaceOptions_AddCategory) == "function" then
        local rawAdd = InterfaceOptions_AddCategory
        InterfaceOptions_AddCategory = function(panel, ...)
            if IsOurPage(panel, panel and panel.name) then
                TranslatePanel(panel)
            end
            return rawAdd(panel, ...)
        end
    end

    if type(Settings) == "table" then
        if type(Settings.RegisterCanvasLayoutCategory) == "function" then
            local rawRegister = Settings.RegisterCanvasLayoutCategory
            Settings.RegisterCanvasLayoutCategory = function(panel, name, ...)
                if IsOurPage(panel, name) then
                    if type(name) == "string" then name = T(name) end
                    TranslatePanel(panel)
                end
                return rawRegister(panel, name, ...)
            end
        end
        if type(Settings.RegisterCanvasLayoutSubcategory) == "function" then
            local rawRegisterSub = Settings.RegisterCanvasLayoutSubcategory
            Settings.RegisterCanvasLayoutSubcategory = function(category, panel, name, ...)
                if IsOurPage(panel, name) then
                    if type(name) == "string" then name = T(name) end
                    TranslatePanel(panel)
                end
                return rawRegisterSub(category, panel, name, ...)
            end
        end
    end
end

InstallRegistrationHooks()

----------------------------------------------------------------------
-- GameTooltip：只翻译状态条和小地图按钮上的提示
----------------------------------------------------------------------
local function HookGameTooltip()
    local tooltip = _G.GameTooltip
    if not tooltip or tooltip.__hafi18nTooltip then return end
    tooltip.__hafi18nTooltip = true

    local function IsOurOwner(self)
        if type(self.GetOwner) ~= "function" then return false end
        local ok, owner = pcall(self.GetOwner, self)
        if not ok or not owner then return false end
        return owner == _G.HunterAmmoForeverBar or owner == _G.HunterAmmoForeverMinimapButton
    end

    local rawAddLine = tooltip.AddLine
    local rawAddDoubleLine = tooltip.AddDoubleLine

    tooltip.AddLine = function(self, text, ...)
        if IsOurOwner(self) then text = T(text) end
        return rawAddLine(self, text, ...)
    end
    tooltip.AddDoubleLine = function(self, left, right, ...)
        if IsOurOwner(self) then
            left = T(left)
            right = T(right)
        end
        return rawAddDoubleLine(self, left, right, ...)
    end
end

----------------------------------------------------------------------
-- 静态弹窗（购买确认）
----------------------------------------------------------------------
local function HookStaticPopup()
    if ns.popupHooked or type(StaticPopup_Show) ~= "function" then return end
    ns.popupHooked = true
    local rawShow = StaticPopup_Show
    StaticPopup_Show = function(which, textArg, ...)
        if type(textArg) == "string" then textArg = T(textArg) end
        return rawShow(which, textArg, ...)
    end
end

HookStaticPopup()

----------------------------------------------------------------------
-- LibDataBroker：标签、显示文字与 Broker 提示
----------------------------------------------------------------------
local function HookDataBroker()
    local LibStub = _G.LibStub
    if not LibStub then return end
    local ldb = LibStub:GetLibrary("LibDataBroker-1.1", true)
    if not ldb then return end

    if not ns.ldbTextHooked and type(ldb.RegisterCallback) == "function" then
        ns.ldbTextHooked = true
        ldb:RegisterCallback("LibDataBroker_AttributeChanged__text", function(event, name, key, value, dataobj)
            if name ~= ADDON_TITLE or key ~= "text" or type(value) ~= "string" then return end
            local translated = T(value)
            if translated ~= value and dataobj then
                dataobj.text = translated
            end
        end, ns)
    end

    local obj = ldb.GetDataObjectByName and ldb:GetDataObjectByName(ADDON_TITLE)
    if not obj then return end

    pcall(function() obj.label = T("Ammo") end)

    -- 登录时上游已经写过一次 text，这里补一次翻译；之后靠上面的回调。
    local current = obj.text
    if type(current) == "string" then
        local translated = T(current)
        if translated ~= current then
            pcall(function() obj.text = translated end)
        end
    end

    if type(obj.OnTooltipShow) == "function" and not ns.ldbTipHooked then
        ns.ldbTipHooked = true
        local rawOnTooltip = obj.OnTooltipShow
        obj.OnTooltipShow = function(tt)
            if type(tt) ~= "table" or tt.__hafi18nBusy then
                return rawOnTooltip(tt)
            end
            tt.__hafi18nBusy = true
            local rawAddLine, rawAddDoubleLine = tt.AddLine, tt.AddDoubleLine
            local function translatedLine(self, text, ...)
                return rawAddLine(self, T(text), ...)
            end
            local function translatedDoubleLine(self, left, right, ...)
                return rawAddDoubleLine(self, T(left), T(right), ...)
            end
            tt.AddLine, tt.AddDoubleLine = translatedLine, translatedDoubleLine
            local ok, err = pcall(rawOnTooltip, tt)
            tt.__hafi18nBusy = nil
            -- 提示框可能被多个 Broker 插件共用，调用完立刻还原。
            tt.AddLine, tt.AddDoubleLine = rawAddLine, rawAddDoubleLine
            if not ok then
                rawPrint(("|cffff8080%s|r 提示翻译出错：%s"):format(TITLE_ZH, tostring(err)))
            end
        end
    end
end

----------------------------------------------------------------------
-- 滚动选择列表是第一次打开下拉时懒创建的，轮询到就替换
----------------------------------------------------------------------
local function WatchPicker()
    local watcher = CreateFrame("Frame")
    local elapsed = 0
    watcher:SetScript("OnUpdate", function(self, delta)
        elapsed = elapsed + delta
        if elapsed < 0.5 then return end
        elapsed = 0
        local picker = _G.HunterAmmoForeverPicker
        if picker then
            PatchWidget(picker)
            self:SetScript("OnUpdate", nil)
        end
    end)
end

----------------------------------------------------------------------
-- 版本与状态
----------------------------------------------------------------------
local function UpstreamVersion()
    if type(GetAddOnMetadata) == "function" then
        local ok, version = pcall(GetAddOnMetadata, UPSTREAM_ADDON, "Version")
        if ok then return version end
    end
    return nil
end

local function PrintStatus()
    rawPrint(("|cff33ff99%s|r：本地化 v0.1.0，适配上游 v%s。"):format(TITLE_ZH, ns.UPSTREAM_VERSION))
    local version = UpstreamVersion()
    if version and version ~= ns.UPSTREAM_VERSION then
        rawPrint(("|cffffd100注意：|r 上游当前版本为 %s，可能新增了未翻译的字符串，输入 /hafi18n missing 查看。")
            :format(tostring(version)))
    end
    rawPrint(("已记录 %d 条未翻译字符串。"):format(#ns.missing))
    if ns.fillDB then
        rawPrint(("精确补满：%s（只接管“补满”模式）。"):format(ns.fillDB.fillExact and "开启" or "关闭"))
    end
    rawPrint("命令：/hafi18n missing | /hafi18n fill on|off")
end

SLASH_HUNTERAMMOFOREVERI18N1 = "/hafi18n"
SLASH_HUNTERAMMOFOREVERI18N2 = "/hafzh"
SlashCmdList["HUNTERAMMOFOREVERI18N"] = function(msg)
    msg = tostring(msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "missing" or msg == "m" then
        if #ns.missing == 0 then
            rawPrint(("|cff33ff99%s|r：没有发现未翻译字符串。"):format(TITLE_ZH))
        else
            rawPrint(("|cff33ff99%s|r：共 %d 条未翻译字符串："):format(TITLE_ZH, #ns.missing))
            for _, text in ipairs(ns.missing) do
                rawPrint("  |cffff8080" .. text .. "|r")
            end
        end
    elseif msg == "fill" or msg:match("^fill%s") then
        if type(ns.FillCommand) == "function" then
            ns.FillCommand(msg)
        else
            rawPrint(("|cff33ff99%s|r：精确补满模块未加载。"):format(TITLE_ZH))
        end
    else
        PrintStatus()
    end
end

----------------------------------------------------------------------
-- 登录后：状态条、警告框、提示框、数据对象都已被上游创建
----------------------------------------------------------------------
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
    local bar = _G.HunterAmmoForeverBar
    if bar and bar.text then PatchWidget(bar.text) end
    local warning = _G.HunterAmmoForeverWarning
    if warning and warning.text then PatchWidget(warning.text) end

    HookGameTooltip()
    HookDataBroker()
    WatchPicker()
end)
