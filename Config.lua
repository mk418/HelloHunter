local _, ns = ...
ns.Config = {}
local Config = ns.Config

local defaults = { schema = 1, showBars = true, showUtility = true, showCastBar = true, locked = true }
local function applyDefaults(target, source)
    for key, value in pairs(source) do if target[key] == nil then target[key] = value end end
end

function Config:Init()
    HelloHunterDB = HelloHunterDB or { schema = 1 }; HelloHunterDB.schema = 1
    HelloHunterCharDB = HelloHunterCharDB or {}; applyDefaults(HelloHunterCharDB, defaults)
end

local function checkbox(parent, label, anchor)
    local button = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    button:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
    local text = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("LEFT", button, "RIGHT", 2, 0); text:SetText(label)
    return button
end

function Config:CreatePanel()
    local panel = CreateFrame("Frame"); panel.name = "HelloHunter"
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16); title:SetText("HelloHunter")
    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    subtitle:SetText("Hunter ability manager for Classic Era.")
    local bars = checkbox(panel, "Show HelloHunter bars", subtitle)
    local utility = checkbox(panel, "Show attached utility buttons", bars)
    local locked = checkbox(panel, "Lock combat cluster", utility)
    local castbar = checkbox(panel, "Show cast bar (hides Blizzard's)", locked)
    local reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    reset:SetSize(120, 22); reset:SetPoint("TOPLEFT", castbar, "BOTTOMLEFT", 4, -18); reset:SetText("Reset position")
    reset:SetScript("OnClick", function() ns.ActionBar:ResetPosition() end)
    local help = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    help:SetPoint("TOPLEFT", reset, "BOTTOMLEFT", 0, -16); help:SetJustifyH("LEFT")
    help:SetText("Talent spells join the combat panel as you learn them.\n" ..
        "Aspects, pet care and Eagle Eye stay attached to the cluster's right edge.\n" ..
        "Right-click the sting button to choose which sting it casts.\n" ..
        "Ctrl casts Rank 1 on supported spells. Use /hhu keys to edit bindings.")
    local function sync()
        bars:SetChecked(HelloHunterCharDB.showBars ~= false)
        utility:SetChecked(HelloHunterCharDB.showUtility ~= false)
        locked:SetChecked(HelloHunterCharDB.locked ~= false)
        castbar:SetChecked(HelloHunterCharDB.showCastBar ~= false)
    end
    bars:SetScript("OnClick", function(self) ns.ActionBar:SetVisible(self:GetChecked()); sync() end)
    utility:SetScript("OnClick", function(self) ns.ActionBar:SetUtilityVisible(self:GetChecked()); sync() end)
    locked:SetScript("OnClick", function(self) ns.ActionBar:SetLocked(self:GetChecked()); sync() end)
    castbar:SetScript("OnClick", function(self) ns.CastBar:SetVisible(self:GetChecked()); sync() end)
    panel:SetScript("OnShow", sync)
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category); self.category = category
    end
    self.panel = panel
end

function Config:OpenPanel()
    if Settings and Settings.OpenToCategory and self.category then Settings.OpenToCategory(self.category:GetID()) end
end
