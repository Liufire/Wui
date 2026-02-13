local ADDON_NAME, WUI = ...

WUI.Locale = {}
WUI.Player = {}
WUI.VersionType = ""
WUI.IsDev = false

-- config
function WUI:getConfigByKey(key, default)
    return WUIDB and WUIDB[key] or default
end

--MINIMAPICON
local addon = LibStub("AceAddon-3.0"):NewAddon("Wang", "AceConsole-3.0")
local WangLDB = LibStub("LibDataBroker-1.1"):NewDataObject("Wang!", {
    type = "data source",
    text = "Wang!",
    icon = "Interface\\AddOns\\Wui\\Media\\images\\wang",
    OnClick = function()
        if not InCombatLockdown() then
            HideUIPanel(GameMenuFrame)
            if WUI.Installer and WUI.Installer.Show then
                WUI.Installer:Show()
            else
                print("|cFFFF0000安装器模块未加载|r")
            end 
        else
            print("|cFFFF0000战斗中无法启动安装器|r")
        end
    end,
})
local icon = LibStub("LibDBIcon-1.0")
 
function addon:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("WangDB", {
        profile = {
            minimap = {
                hide = false,
            },
        },
    })
    icon:Register("Wang!", WangLDB, self.db.profile.minimap)
    self:RegisterChatCommand("Wang", "CommandTheBunnies")
end
 
function addon:CommandTheBunnies()
    self.db.profile.minimap.hide = not self.db.profile.minimap.hide
    if self.db.profile.minimap.hide then
        icon:Hide("Wang!")
    else
        icon:Show("Wang!")
    end
end


-- db
WUIDB = (type(WUIDB) == "table" and WUIDB) or {}

_G.WUI = WUI