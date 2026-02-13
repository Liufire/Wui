local ADDON_NAME, WUI = ...

WUI.Installer = {}
local Installer = WUI.Installer

-- 安装器窗口
local Frame = nil
local currentStep = 1
local executedSteps = {}

-- 声明局部函数以解决循环依赖
local GoNext
local UpdateInstallerUI

-- 常量定义
local LAYOUT_NAME = "WUI"
local LAYOUT_NAME_COLORED = "|cff00ff00" .. LAYOUT_NAME .. "|r"
local INSTALLER_TITLE = "安装向导"

-- 按钮样式函数
local function SkinButton(btn, r, g, b)
    btn:SetNormalFontObject("GameFontNormalLarge")
    btn:SetHighlightFontObject("GameFontHighlightLarge")

    r = r or 0.2
    g = g or 0.2
    b = b or 0.2

    local nTex = btn:CreateTexture()
    nTex:SetColorTexture(r, g, b, 1)
    nTex:SetAllPoints()
    btn:SetNormalTexture(nTex)

    local hTex = btn:CreateTexture()
    hTex:SetColorTexture(r + 0.1, g + 0.1, b + 0.1, 1)
    hTex:SetAllPoints()
    btn:SetHighlightTexture(hTex)

    local pTex = btn:CreateTexture()
    pTex:SetColorTexture(r - 0.1, g - 0.1, b - 0.1, 1)
    pTex:SetAllPoints()
    btn:SetPushedTexture(pTex)

    -- 边框
    if not btn.backdrop then
        btn.backdrop = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        btn.backdrop:SetAllPoints()
        btn.backdrop:SetBackdrop({
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1
        })
        btn.backdrop:SetBackdropBorderColor(0, 0, 0, 1)
    end
end

-- 设置状态信息
local function SetStatus(msg, type)
    if not Frame or not Frame.statusText then return end

    Frame.statusText:SetText(msg)

    if type == "error" then
        Frame.statusText:SetTextColor(1, 0.2, 0.2) -- 红色
    elseif type == "success" then
        Frame.statusText:SetTextColor(0.2, 1, 0.2) -- 绿色
    else
        Frame.statusText:SetTextColor(0.8, 0.8, 0.8) -- 灰色
    end
end

-- 步骤定义
local steps = {
    [1] = {
        title = "界面布局",
        desc = "是否导入 ELVUI 界面布局？\n\n这将自动为您配置|cff00ff00编辑模式布局|r。",
        setup = function(content)
            local icon = content:CreateTexture(nil, "ARTWORK")
            icon:SetSize(64, 64)
            icon:SetPoint("CENTER", content, "CENTER", 0, -20) -- 向下移动图标 (20 -> -20)
            icon:SetTexture("Interface\\Icons\\Inv_Misc_Book_09")
            
            -- 检查是否存在 WUI 布局
            if C_EditMode and C_EditMode.GetLayouts then
                local layoutsInfo = C_EditMode.GetLayouts()
                local hasWuiLayout = false
                local currentLayoutName = WUI.EditMode:GetCurrentLayoutName()
                
                if layoutsInfo and layoutsInfo.layouts then
                    for _, layout in ipairs(layoutsInfo.layouts) do
                        if layout.layoutName == LAYOUT_NAME then
                            hasWuiLayout = true
                            break
                        end
                    end
                end
                
                if hasWuiLayout then
                    if currentLayoutName == LAYOUT_NAME then
                        SetStatus("当前布局为 " .. LAYOUT_NAME_COLORED .. "，无需切换", "success")
                    else
                        local btnSwitch = CreateFrame("Button", nil, content)
                        btnSwitch:SetSize(140, 30)
                        btnSwitch:SetPoint("TOP", icon, "BOTTOM", 0, -20)
                        btnSwitch:SetText("切换到 " .. LAYOUT_NAME .. " 布局")
                        SkinButton(btnSwitch, 0.0, 0.5, 0.8) -- 蓝色
                        btnSwitch:SetScript("OnClick", function()
                             local succ = WUI.EditMode:SwitchLayoutByName(LAYOUT_NAME)
                             if succ then
                                 SetStatus("已切换到 " .. LAYOUT_NAME .. " 布局", "success")
                                 -- 隐藏按钮
                                 btnSwitch:Hide()
                                 -- 0.5s后跳转到下一步
                                 C_Timer.After(0.5, function()
                                     -- 跳转到下一步
                                     GoNext()
                                 end)
                             end
                        end)
                    end
                end
            end
        end,
        execute = function()
            WUI.EditMode:DeleteDefaultLayout()
            WUI.EditMode:ImportDefaultLayout()
            WUIDB.ignoreWUISwitchPrompt = false 
            SetStatus("已应用 " .. LAYOUT_NAME .. " 布局", "success")
            return true
        end
    },
    [2] = {
        title = "冷却管理器",
        desc = "是否导入职业冷却监控配置？\n\n这将为您自动配置常用技能的|cff00ff00冷却管理器|r。",
        setup = function(content)
            local icon = content:CreateTexture(nil, "ARTWORK")
            icon:SetSize(64, 64)
            icon:SetPoint("CENTER", content, "CENTER", 0, -20) -- 向下移动图标 (20 -> -20)

            -- 获取当前职业图标
            local _, _, classId = UnitClass("player")
            local classInfo = C_CreatureInfo.GetClassInfo(classId)
            if classInfo then
                -- 使用职业图标纹理坐标
                icon:SetTexture(
                    "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                local coords = CLASS_ICON_TCOORDS[classInfo.classFile]
                if coords then
                    icon:SetTexCoord(unpack(coords))
                else
                    icon:SetTexture("Interface\\Icons\\Spell_Holy_MagicalSentry")
                end
            else
                icon:SetTexture("Interface\\Icons\\Spell_Holy_MagicalSentry")
            end
        end,
        execute = function()
            -- 启用冷却计时数字显示
            C_CVar.SetCVar("cooldownViewerEnabled", "1")

            if not WUI.CooldownMgr then
                SetStatus("错误：冷却管理器模块未加载", "error")
                return false
            end

            local succ, err = WUI.CooldownMgr:ImportClassCooldowns()
            if succ then
                SetStatus("已应用职业冷却配置", "success")
                return true
            else
                SetStatus("导入职业冷却配置失败: " ..
                              (err or "未知错误"), "error")
                return false
            end
        end
    },
    [3] = {
        title = "中央资源条",
        desc = "是否导入中央资源条配置？\n\n这将为您自动配置|cff00ff00中央资源条|r位置。",
        setup = function(content)
            local icon = content:CreateTexture(nil, "ARTWORK")
            icon:SetSize(64, 64)
            icon:SetPoint("CENTER", content, "CENTER", 0, -20) -- 向下移动图标 (20 -> -20)
            icon:SetTexture("Interface\\Icons\\Inv_Hammer_01")
        end,
        execute = function()
            local succ, err = WUI.SCRB:ImportDefaultProfile()
            if succ then
                SetStatus("已应用中央资源条", "success")
                WUI.SCRB:fullUpdateBars()
                return true
            else
                SetStatus("导入中央资源条失败: " ..
                              (err or "未知错误"), "error")
                return false
            end
        end
    },
    [4] = {
        title = "安装完成",
        desc = "|cFF00FF00恭喜您已完成安装！|r\n\n请记得点满天赋哦！\n\n|r",
        setup = function(content)
            local icon = content:CreateTexture(nil, "ARTWORK")
            icon:SetSize(64, 64)
            icon:SetPoint("CENTER", content, "CENTER", 0, -20) -- 向下移动图标 (20 -> -20)
            icon:SetTexture("Interface\\Icons\\Spell_Holy_Boredom") -- 使用一个庆祝或完成的图标
        end,
        execute = function()
            -- 这里的 execute 实际上是完成按钮的操作
            Installer:CompleteInstall()
            return true
        end
    }
}

-- 更新 UI 显示
UpdateInstallerUI = function()
    if not Frame then return end

    local stepData = steps[currentStep]

    -- 更新标题
    Frame.stepTitle:SetText(string.format("步骤 %d/%d: %s", currentStep,
                                          #steps, stepData.title))
    Frame.stepDesc:SetText(stepData.desc)

    -- 对最后一步的文字进行特殊处理（放大）
    if currentStep == #steps then
        Frame.stepDesc:SetFont(STANDARD_TEXT_FONT, 24, "OUTLINE") -- 放大并加粗
    else
        Frame.stepDesc:SetFont(STANDARD_TEXT_FONT, 16) -- 恢复正常大小
    end

    -- 重置状态信息
    SetStatus("", "info")

    -- 清理旧的内容
    if Frame.content.children then
        for _, child in ipairs(Frame.content.children) do
            child:Hide()
            child:SetParent(nil)
        end
    end
    Frame.content.children = {}

    -- 创建临时的内容容器（用于自动清理）
    local contentContainer = CreateFrame("Frame", nil, Frame.content)
    contentContainer:SetAllPoints()
    table.insert(Frame.content.children, contentContainer)

    -- 渲染步骤特定内容
    if stepData.setup then stepData.setup(contentContainer) end

    -- 更新按钮状态
    if currentStep == 1 then
        Frame.btnBack:Hide()
    else
        Frame.btnBack:Show()
    end

    if currentStep == #steps then
        Frame.btnBack:Hide() -- 最后一步不需要返回，已经是完成界面了
        Frame.btnSkip:Hide() -- 最后一步不需要跳过
        
        -- 检查是否有执行过任何步骤
        local hasExecutedAny = false
        for k, v in pairs(executedSteps) do
            if v then
                hasExecutedAny = true
                break
            end
        end
        
        if hasExecutedAny then
            Frame.btnExecute:SetText("完成并重载界面")
        else
            Frame.btnExecute:SetText("关闭窗口")
        end
        
        Frame.btnExecute:Show()
        -- 调整完成按钮位置居中
        Frame.btnExecute:ClearAllPoints()
        Frame.btnExecute:SetPoint("BOTTOM", 0, 20)
        Frame.btnExecute:SetWidth(160) -- 稍微加宽一点以容纳更长的文字
    else
        Frame.btnSkip:Show()
        Frame.btnSkip:SetText("跳过此步")
        Frame.btnExecute:SetText("导入配置")
        Frame.btnExecute:Show()
        -- 恢复按钮位置
        Frame.btnExecute:ClearAllPoints()
        Frame.btnExecute:SetPoint("BOTTOMRIGHT", -20, 20)
        Frame.btnExecute:SetWidth(120) -- 恢复默认宽度
    end
end

-- 导航函数
GoNext = function()
    if currentStep < #steps then
        currentStep = currentStep + 1
        UpdateInstallerUI()
    else
        -- 理论上不会走到这里，因为最后一步是 Finish
        Installer:CompleteInstall()
    end
end

local function GoBack()
    if currentStep > 1 then
        currentStep = currentStep - 1
        UpdateInstallerUI()
    end
end

-- 创建安装器 UI
local function CreateInstallerFrame()
    if Frame then return Frame end

    Frame = CreateFrame("Frame", "WUI_InstallerFrame", UIParent)
    Frame:SetSize(600, 420) -- 稍微增加高度以容纳状态行
    Frame:SetPoint("CENTER")
    Frame:SetFrameStrata("DIALOG")

    -- === 新增：使窗口可拖动 ===
    Frame:SetMovable(true)                          -- 设置为可移动
    Frame:EnableMouse(true)                         -- 启用鼠标交互
    Frame:RegisterForDrag("LeftButton")             -- 注册鼠标左键拖拽
    Frame:SetScript("OnDragStart", Frame.StartMoving) -- 开始移动
    Frame:SetScript("OnDragStop", Frame.StopMovingOrSizing) -- 停止移动

    -- 背景
    local bg = Frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.1, 0.1, 0.1, 0.95)

    -- 边框
    local border = CreateFrame("Frame", nil, Frame, "BackdropTemplate")
    border:SetAllPoints()
    border:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
    border:SetBackdropBorderColor(0, 0, 0, 1)

    -- 标题区域
    local logo = Frame:CreateFontString(nil, "OVERLAY")
    logo:SetFont(STANDARD_TEXT_FONT, 32, "OUTLINE")
    logo:SetPoint("TOPLEFT", 20, -20)
    logo:SetText(INSTALLER_TITLE)

    -- 这里就是新加入的关闭按钮
    local closeBtn = CreateFrame("Button", nil, Frame)
    closeBtn:SetSize(32, 32)
    closeBtn:SetPoint("TOPRIGHT", -2, -2)
    local closeText = closeBtn:CreateFontString(nil, "OVERLAY")
    closeText:SetFont(STANDARD_TEXT_FONT, 20, "OUTLINE")
    closeText:SetText("X")
    closeText:SetPoint("CENTER")
    closeBtn:SetScript("OnEnter", function() closeText:SetTextColor(1, 0.2, 0.2) end)
    closeBtn:SetScript("OnLeave", function() closeText:SetTextColor(1, 1, 1) end)
    closeBtn:SetScript("OnClick", function() Frame:Hide() end)

    local stepTitle = Frame:CreateFontString(nil, "OVERLAY")
    stepTitle:SetFont(STANDARD_TEXT_FONT, 18, "OUTLINE")
    stepTitle:SetPoint("TOPRIGHT", -20, -25)
    stepTitle:SetTextColor(0.8, 0.8, 0.8)
    Frame.stepTitle = stepTitle

    -- 分隔线
    local line = Frame:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("TOPLEFT", 20, -60)
    line:SetPoint("TOPRIGHT", -20, -60)
    line:SetColorTexture(0.3, 0.3, 0.3, 1)

    -- 内容区域
    local content = CreateFrame("Frame", nil, Frame)
    content:SetPoint("TOPLEFT", 20, -70)
    content:SetPoint("BOTTOMRIGHT", -20, 100) -- 调整底部留白给按钮和状态行
    Frame.content = content

    local stepDesc = content:CreateFontString(nil, "OVERLAY")
    stepDesc:SetFont(STANDARD_TEXT_FONT, 16)
    stepDesc:SetPoint("TOP", 0, -20)
    stepDesc:SetWidth(500)
    stepDesc:SetJustifyH("CENTER")
    stepDesc:SetTextColor(0.9, 0.9, 0.9)
    Frame.stepDesc = stepDesc

    -- 状态行
    local statusText = Frame:CreateFontString(nil, "OVERLAY")
    statusText:SetFont(STANDARD_TEXT_FONT, 14)
    statusText:SetPoint("BOTTOM", 0, 65)
    statusText:SetTextColor(0.8, 0.8, 0.8)
    Frame.statusText = statusText

    -- 底部按钮区域
    local btnBack = CreateFrame("Button", nil, Frame)
    btnBack:SetSize(100, 30)
    btnBack:SetPoint("BOTTOMLEFT", 20, 20)
    btnBack:SetText("返回")
    SkinButton(btnBack)
    btnBack:SetScript("OnClick", GoBack)
    Frame.btnBack = btnBack

    local btnExecute = CreateFrame("Button", nil, Frame)
        btnExecute:SetSize(120, 30)
        btnExecute:SetPoint("BOTTOMRIGHT", -20, 20)
        btnExecute:SetText("执行")
        SkinButton(btnExecute, 0.0, 0.5, 0.0) -- 绿色
        btnExecute:SetScript("OnClick", function(self)
            -- 防止连点
            self:Disable()
            C_Timer.After(1, function() self:Enable() end)

            -- 记录当前步骤已执行（除了最后一步）
            if currentStep < #steps then
                executedSteps[currentStep] = true
            end
            
            if steps[currentStep].execute() then
                -- 如果是最后一步，直接完成；否则延迟进入下一步
                if currentStep == #steps then
                    -- execute already called CompleteInstall
                else
                    C_Timer.After(0.5, GoNext) -- 稍微延迟一下，让用户看到成功消息
                end
            end
        end)
        Frame.btnExecute = btnExecute

    local btnSkip = CreateFrame("Button", nil, Frame)
    btnSkip:SetSize(100, 30)
    btnSkip:SetPoint("RIGHT", btnExecute, "LEFT", -10, 0)
    btnSkip:SetText("跳过")
    SkinButton(btnSkip, 0.3, 0.3, 0.3) -- 灰色/默认
    btnSkip:SetScript("OnClick", function(self) 
        -- 防止连点
        self:Disable()
        C_Timer.After(0.5, function() self:Enable() end)
        GoNext() 
    end)
    Frame.btnSkip = btnSkip

    UpdateInstallerUI()

    return Frame
end

-- 完成安装
function Installer:CompleteInstall()
    if not WUIDB then WUIDB = {} end
    
    -- 记录已安装的角色
    local charKey = UnitName("player") .. "-" .. GetRealmName()
    if not WUIDB.installedChars then WUIDB.installedChars = {} end
    WUIDB.installedChars[charKey] = true

    if Frame then Frame:Hide() end

    -- 检查是否有执行过任何步骤
    local hasExecutedAny = false
    for k, v in pairs(executedSteps) do
        if v then
            hasExecutedAny = true
            break
        end
    end

    -- 如果没有执行任何步骤（全跳过），则不重载界面
    if hasExecutedAny then
        ReloadUI()
    else
    end
end

-- 检查是否需要安装
function Installer:CheckInstall()
    -- 确保 DB 已初始化
    if not WUIDB then return end

    local charKey = UnitName("player") .. "-" .. GetRealmName()
    
    -- 检查当前角色是否已安装
    local isInstalled = false
    if WUIDB.installedChars and WUIDB.installedChars[charKey] then
        isInstalled = true
    end

    if not isInstalled then
        currentStep = 1
        executedSteps = {} -- 重置执行记录
        local f = CreateInstallerFrame()
        UpdateInstallerUI()
        f:Show()
    end
end

-- 手动打开安装器命令
function Installer:Show()
    currentStep = 1
    executedSteps = {} -- 重置执行记录
    local f = CreateInstallerFrame()
    UpdateInstallerUI()
    f:Show()
end

-- 注册事件监听
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        -- 延迟检查，确保 DB 已加载
        C_Timer.After(2, function() Installer:CheckInstall() end)
        -- unregister event
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

-- 重置安装状态 (清除所有角色的记录)
function Installer:ResetInstall()
    if not WUIDB then WUIDB = {} end
    WUIDB.isInstalled = false -- 兼容旧数据
    WUIDB.installedChars = {} -- 清除所有已安装角色记录
    WUIDB.ignoreWUISwitchPrompt = false -- 重置忽略提示标志
    WUI:Print(
        "已重置所有角色的安装状态，下次登录将重新弹出安装向导。")
end

-- 处理 slash 命令
function WUI:HandleSlashCommand(msg)
    local cmd = msg:lower()
    if cmd == "i" then
        Installer:Show()
        return true
    elseif cmd == "ri" then
        Installer:ResetInstall()
        return true
    end
    return false
end
