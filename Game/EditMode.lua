-------------------------------------------------------------------------------
-- WUI | 编辑模式
-------------------------------------------------------------------------------
local _, WUI = ...

WUI.EditMode = {}

local EM = WUI.EditMode
local C_EditMode = C_EditMode
local C_AddOns = C_AddOns
local EditModeManagerFrame = EditModeManagerFrame
local UIParent = UIParent
local UnitName = UnitName
local GetRealmName = GetRealmName
local CreateFrame = CreateFrame
local GetDB = function() return WUIDB end

-- 布局名称
local LAYOUT_NAME = "Wang"
local LAYOUT_COLORED_NAME = "|cFFFF00FFY|r|cFFFF6666U|r|cFFFF9900I|r"
local DEFAULT_LAYOUT_STRING =
    "2 50 0 0 0 7 7 UIParent 0.0 2.0 -1 ##$$%/&('%)$+$,$ 0 1 0 6 0 MainActionBar 0.0 4.0 -1 ##$$%/&('%(#,$ 0 2 0 0 0 UIParent 785.7 -1055.0 -1 ##$$%/&('%(#,$ 0 3 0 7 7 UIParent -372.5 2.0 -1 #$$'%,&('&(#,# 0 4 0 7 7 UIParent 372.5 2.0 -1 #$$'%,&('&(#,# 0 5 0 0 0 UIParent 1810.1 -411.5 -1 #$$$%/&('%(&,# 0 6 0 0 0 UIParent 1859.1 -411.5 -1 #$$$%/&('%(&,# 0 7 0 8 2 DamageMeter 0.0 4.0 -1 #$$$%/&('%(#,# 0 10 0 0 0 UIParent 785.7 -1021.0 -1 ##$$&('% 0 11 0 0 0 UIParent 785.7 -1021.0 -1 ##$$&('%,# 0 12 0 4 4 UIParent 0.0 -412.2 -1 ##$$&('% 1 -1 0 4 4 UIParent 0.0 -248.0 -1 #'$#%# 2 -1 1 2 2 UIParent 0.0 0.0 -1 ##$#%( 3 0 0 4 4 UIParent -334.7 -174.3 -1 $#3& 3 1 0 4 4 UIParent 333.8 -180.2 -1 %#3& 3 2 0 4 4 UIParent 333.5 -40.6 -1 %#&$3& 3 3 0 0 0 UIParent 28.7 -242.0 -1 '$(#)#-k.G/#1$3#5%607-7$ 3 4 0 0 0 UIParent 28.7 -242.0 -1 ,#-3.1/#0$1#2(5%6+7U 3 5 0 2 2 UIParent -294.0 -307.0 -1 &$*$3( 3 6 0 2 2 UIParent -294.0 -307.4 -1 -k.G/#4&5%6-6$7-7$ 3 7 0 7 7 UIParent -278.3 250.3 -1 3# 4 -1 0 4 4 UIParent 335.4 146.2 -1 # 5 -1 0 7 7 UIParent 401.2 148.8 -1 # 6 0 0 2 0 MinimapCluster 10.6 0.4 -1 ##$#%#&.(()( 6 1 1 2 8 BuffFrame -13.0 -15.0 -1 ##$#%#'+(()(-$ 6 2 1 1 1 UIParent 0.0 -25.0 -1 ##$#%$&.(()(+#,-,$ 7 -1 0 0 0 UIParent 399.7 -4.1 -1 # 8 -1 0 0 0 UIParent 52.7 -995.0 -1 #'$Q%$&Y 9 -1 0 8 2 MultiBarBottomRight 0.0 4.0 -1 # 10 -1 1 0 0 UIParent 16.0 -116.0 -1 # 11 -1 0 5 5 UIParent 0.0 -126.3 -1 # 12 -1 0 2 8 MinimapCluster 0.4 -4.4 -1 ##$#%# 13 -1 0 7 7 UIParent 874.7 2.0 -1 ##$#%)&) 14 -1 1 2 2 MicroButtonAndBagsBar 0.0 0.0 -1 ##$#%( 15 0 0 1 1 UIParent 0.0 -2.0 -1 # 15 1 1 7 1 MainStatusTrackingBarContainer 0.0 0.0 -1 # 16 -1 0 2 0 PlayerFrame 18.7 -18.1 -1 #( 17 -1 1 1 1 UIParent 0.0 -100.0 -1 ## 18 -1 0 2 2 UIParent -295.0 -259.3 -1 #- 19 -1 0 4 4 UIParent -0.0 224.7 -1 ## 20 0 0 7 7 UIParent 0.0 402.0 -1 ##$-%$&''&(-($)#+$,$-$ 20 1 0 1 7 UIParent -0.0 338.0 -1 ##$2%$&)'&(-($)#+$,$-$ 20 2 0 7 1 EssentialCooldownViewer 0.8 4.0 -1 ##$$%$&)'&(-($)#+$,$-$ 20 3 0 4 4 UIParent -276.3 -169.2 -1 #$$$%#&('((-($)#*#+$,$-$.U 21 -1 0 7 7 UIParent 0.0 332.0 -1 #$$# 22 0 0 1 1 UIParent 383.1 -95.8 -1 #$$$%$&.'&(#)-)$*$+$,$-#.#/U0% 22 1 0 4 4 UIParent 0.0 348.5 -1 &('()-)$*#+$ 22 2 0 4 4 UIParent 0.0 303.7 -1 &('()-)$*#+$ 22 3 0 0 0 UIParent 816.7 -320.0 -1 &('()-)$*#+$ 23 -1 0 8 2 MicroMenuContainer 0.0 4.0 -1 ##$#%#&w'm(#)U+$,$-1.(/#"
local MAX_ACCOUNT_LAYOUTS = 5 -- 最大Account布局数量

-- 打印,支持多参数
function EM:Print(...) WUI:Print("|cFFFFFF00<编辑模式>|r ", ...) end

function EM:GetAllLayouts()
    if not EditModeManagerFrame then return nil end
    EditModeManagerFrame:UpdateDropdownOptions()
    local layouts = EditModeManagerFrame:GetLayouts()
    return layouts
end

-- 获取可用的布局名称和类型
function EM:GetLayoutInfo(name)
    local layouts = self:GetAllLayouts() or {}
    local exists = {}
    local accCount = 0
    local ACC_TYPE = Enum.EditModeLayoutType.Account
    local CHAR_TYPE = Enum.EditModeLayoutType.Character

    for _, layout in ipairs(layouts) do
        exists[layout.layoutName] = true
        if layout.layoutType == ACC_TYPE then accCount = accCount + 1 end
    end

    local layoutName = name
    local layoutType = accCount < MAX_ACCOUNT_LAYOUTS and ACC_TYPE or CHAR_TYPE -- 优先使用Account布局

    if exists[name] then
        local i = 1
        while exists[name .. "_" .. i] do i = i + 1 end
        layoutName = name .. "_" .. i
    end

    return layoutType, layoutName
end

-- 查找所有匹配的布局
function EM:FindExistingLayouts(name, matchSuffix)
    local layouts = self:GetAllLayouts() or {}
    local found = {}

    for index, layout in ipairs(layouts) do
        local isMatch = false
        if layout.layoutName == name then
            isMatch = true
        elseif matchSuffix and layout.layoutName:match("^" .. name .. "_?%d*$") then
            isMatch = true
        end

        if isMatch then
            table.insert(found, {index = index, layout = layout.layoutName})
        end
    end

    return found
end

-- 删除已存在的布局
function EM:DeleteLayout(name, matchSuffix)
    if not name or not EditModeManagerFrame then return end
    if matchSuffix == nil then matchSuffix = true end

    local foundLayouts = self:FindExistingLayouts(name, matchSuffix)

    -- 倒序删除，防止索引错位
    for i = #foundLayouts, 1, -1 do
        local entry = foundLayouts[i]
        EditModeManagerFrame:DeleteLayout(entry.index)
    end
end

function EM:DeleteDefaultLayout() self:DeleteLayout(LAYOUT_NAME, true) end

-- 导出当前活动布局为字符串
function EM:ExportLayout()
    if not EditModeManagerFrame then return nil end
    local activeLayoutInfo = EditModeManagerFrame:GetActiveLayoutInfo()
    return C_EditMode.ConvertLayoutInfoToString(activeLayoutInfo)
end

-- 导入布局字符串
function EM:ImportLayout(layoutString, layoutName, matchSuffix)
    if not layoutString or not layoutName or not EditModeManagerFrame or
        not C_EditMode then return end

    if matchSuffix == nil then matchSuffix = true end

    EM:DeleteLayout(layoutName, matchSuffix)

    local importLayoutInfo = C_EditMode.ConvertStringToLayoutInfo(layoutString)

    if not importLayoutInfo then return false end

    local layoutType, _layoutName = self:GetLayoutInfo(layoutName)

    if layoutType == nil then return false end

    EditModeManagerFrame:ImportLayout(importLayoutInfo, layoutType, _layoutName)

    return true
end

-- 导入默认布局字符串
function EM:ImportDefaultLayout()
    return EM:ImportLayout(DEFAULT_LAYOUT_STRING, LAYOUT_NAME, true)
end

-- 获取当前激活的编辑模式布局名称
function EM:GetCurrentLayoutName()
    if not C_EditMode then return nil end
    local layouts = self:GetAllLayouts() or {}
    local activeIndex = (C_EditMode.GetLayouts() or {}).activeLayout
    if not activeIndex then return nil end

    return layouts[activeIndex].layoutName
end

-- 根据布局名称切换编辑模式配置
function EM:SwitchLayoutByName(targetName)
    if not C_EditMode then return end

    local layouts = self:GetAllLayouts() or {}

    for index, layout in ipairs(layouts) do
        if layout.layoutName == targetName then
            C_EditMode.SetActiveLayout(index)
            self:Print("已切换到布局: |cFFFF00FF" .. targetName .. "|r")
            return true
        end
    end

    self:Print("未找到名为 |cFFFF00FF" .. targetName .. "|r 的布局")
    return false
end

-- 显示切换提示框
function EM:ShowSwitchPrompt()
    if _G["WUI_SwitchLayoutPrompt"] then
        _G["WUI_SwitchLayoutPrompt"]:Show()
        return
    end

    -- 创建提示框
    local frame = CreateFrame("Frame", "WUI_SwitchLayoutPrompt", UIParent,
                              "BackdropTemplate")
    frame:SetFrameStrata("DIALOG") -- 提高层级
    frame:SetPoint("CENTER")
    frame:SetSize(450, 180)

    local isElvUILoaded = C_AddOns.IsAddOnLoaded("ElvUI")
    if isElvUILoaded and _G.ElvUI then
        if frame.SetTemplate then frame:SetTemplate("Transparent") end
    else
        frame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 32,
            insets = {left = 11, right = 12, top = 12, bottom = 11}
        })
        frame:SetBackdropColor(0.1, 0.1, 0.1, 0.9) -- 加深背景
    end

    local text = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    text:SetPoint("CENTER", 0, 20)
    text:SetWidth(380)
    text:SetJustifyH("CENTER")
    text:SetText(string.format(
                     "检测到您已导入 %s 布局，但当前未启用。\n\n是否切换到 %s 布局？",
                     LAYOUT_COLORED_NAME, LAYOUT_COLORED_NAME))

    -- 取消按钮 (左边，灰色)
    local btnNo = CreateFrame("Button", nil, frame, "GameMenuButtonTemplate")
    btnNo:SetPoint("BOTTOMLEFT", 20, 20)
    btnNo:SetSize(80, 25)
    btnNo:SetText("取消")
    btnNo:SetScript("OnClick", function() frame:Hide() end)

    -- 不再提示 (取消按钮右边)
    local check =
        CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    check:SetPoint("LEFT", btnNo, "RIGHT", 10, 0)
    check.text:SetText("不再提示")
    check:SetScript("OnClick", function(self)
        local db = GetDB()
        if not db then db = {} end
        db.ignoreWUISwitchPrompt = self:GetChecked()
    end)

    -- 切换按钮 (最右边)
    local btnYes = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    btnYes:SetPoint("BOTTOMRIGHT", -20, 20)
    btnYes:SetSize(80, 25)
    btnYes:SetText("切换")
    btnYes:SetScript("OnClick", function()
        EM:SwitchLayoutByName(LAYOUT_NAME)
        frame:Hide()
    end)

    if isElvUILoaded and ElvUI then
        local E, L, V, P, G = unpack(ElvUI)
        local S = E:GetModule('Skins')
        if S then
            S:HandleButton(btnNo)
            S:HandleButton(btnYes)
            S:HandleCheckBox(check)
        end
    end

    frame:Show()
end

-- 检查并提示切换到 WUI 布局
function EM:CheckAndPromptSwitchToWUI()
    if not C_EditMode then return end

    -- 检查是否已勾选不再提示 (账户级别)
    local db = GetDB()
    if db and db.ignoreWUISwitchPrompt then return end

    -- 检查当前角色是否已通过安装器安装，如果未安装，则不弹出切换提示
    local charKey = UnitName("player") .. "-" .. GetRealmName()
    if not (db and db.installedChars and db.installedChars[charKey]) then
        return
    end

    local currName = self:GetCurrentLayoutName()

    if not currName or currName == LAYOUT_NAME then return end

    local layouts = self:GetAllLayouts() or {}

    for _, layout in ipairs(layouts) do
        if layout.layoutName == LAYOUT_NAME then
            EM:ShowSwitchPrompt()
            return
        end
    end
end
