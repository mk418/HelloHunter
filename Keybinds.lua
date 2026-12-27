local _, ns = ...
ns.Keybinds = {}
local KB = ns.Keybinds
local owner = CreateFrame("Frame", "HelloHunter_BindOwner")

local function defaults()
    return {
        action = {
            "1", "2", "3", "4", "5", "6", "7",
            "SHIFT-1", "SHIFT-2", "SHIFT-3", "SHIFT-4", "SHIFT-5", "SHIFT-6", "SHIFT-7",
        },
        control = {
            "ALT-1", "ALT-2", "ALT-3", "ALT-4", "ALT-5", "ALT-6", "ALT-7", "ALT-8", "ALT-9", "ALT-0",
            "ALT--", "ALT-=",
        },
        utility = {},
    }
end

local MODIFIERS = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true, UNKNOWN = true }
local function chord(key)
    if not key or MODIFIERS[key] then return nil end
    local value = ""
    if IsAltKeyDown() then value = value .. "ALT-" end
    if IsControlKeyDown() then value = value .. "CTRL-" end
    if IsShiftKeyDown() then value = value .. "SHIFT-" end
    return value .. key
end
local function shortKey(key)
    if not key then return "" end
    return key:gsub("ALT%-", "a"):gsub("CTRL%-", "c"):gsub("SHIFT%-", "s"):gsub("BUTTON", "m")
end
local function mouseFocus()
    if GetMouseFoci then local focused = GetMouseFoci(); return focused and focused[1] end
    if GetMouseFocus then return GetMouseFocus() end
end
local function shownControls()
    local result = {}
    for _, button in ipairs(ns.ActionBar.controlButtons or {}) do if button:IsShown() then result[#result + 1] = button end end
    return result
end
local function shownUtility()
    local result = {}
    for _, button in ipairs(ns.ActionBar.utilityButtons or {}) do if button:IsShown() then result[#result + 1] = button end end
    return result
end
local function removeKey(bindings, key)
    for _, list in pairs(bindings) do
        for position, candidate in pairs(list) do if candidate == key then list[position] = nil end end
    end
end

-- Bindings saved when there were fewer control defaults get the new ones once,
-- unless the slot or key is already in use or the control bindings were cleared.
-- The first release had eight.
local function addNewControlDefaults(bindings, previousCount)
    if next(bindings.control) == nil then return end
    local used, control = {}, defaults().control
    for _, list in pairs(bindings) do for _, key in pairs(list) do used[key] = true end end
    for position = previousCount + 1, #control do
        local key = control[position]
        if not bindings.control[position] and not used[key] then bindings.control[position] = key end
    end
end

local function controlVariant(key)
    if not key or key == "" or key:find("CTRL-", 1, true) then return nil end
    local modified
    if key:sub(1, 4) == "ALT-" then modified = "ALT-CTRL-" .. key:sub(5)
    else modified = "CTRL-" .. key end
    local existing = GetBindingAction and GetBindingAction(modified)
    if existing and existing ~= "" then return nil end
    return modified
end

function KB:Apply()
    if not ns.enabled or not ns.ActionBar.buttons or InCombatLockdown() then return end
    ClearOverrideBindings(owner)
    local bindings = HelloHunterCharDB.keybinds; if not bindings then return end
    local claimed = {}
    for _, list in pairs(bindings) do
        for _, key in pairs(list) do if key and key ~= "" then claimed[key] = true end end
    end
    local function bind(list, buttons, addControlVariant)
        for position, key in pairs(list) do
            local button = buttons[position]
            if button and key and key ~= "" then
                SetOverrideBindingClick(owner, true, key, button:GetName(), "LeftButton")
                local modified = addControlVariant and controlVariant(key)
                if modified and not claimed[modified] then
                    SetOverrideBindingClick(owner, true, modified, button:GetName(), "LeftButton")
                end
            end
        end
    end
    if HelloHunterCharDB.showBars ~= false then
        bind(bindings.action, ns.ActionBar.buttons, true); bind(bindings.control, shownControls())
    end
    if HelloHunterCharDB.showBars ~= false and HelloHunterCharDB.showUtility ~= false then bind(bindings.utility, shownUtility(), true) end
end

function KB:SetLabel(button, key)
    if not button._hmKeyLabel then
        local label = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
        label:SetPoint("TOPRIGHT", -2, -2); label:SetJustifyH("RIGHT"); button._hmKeyLabel = label
    end
    button._hmKeyLabel:SetText(shortKey(key))
end

function KB:RefreshLabels()
    if not ns.ActionBar.buttons then return end
    local bindings = HelloHunterCharDB.keybinds
    for position, button in ipairs(ns.ActionBar.buttons) do self:SetLabel(button, bindings and bindings.action[position]) end
    local controls = shownControls()
    for position, button in ipairs(controls) do self:SetLabel(button, bindings and bindings.control[position]) end
    for _, button in ipairs(ns.ActionBar.controlButtons or {}) do if not button:IsShown() then self:SetLabel(button, nil) end end
    local utility = shownUtility()
    for position, button in ipairs(utility) do self:SetLabel(button, bindings and bindings.utility[position]) end
    for _, button in ipairs(ns.ActionBar.utilityButtons or {}) do if not button:IsShown() then self:SetLabel(button, nil) end end
end

function KB:Assign(kind, position, key)
    local bindings = HelloHunterCharDB.keybinds; removeKey(bindings, key); bindings[kind][position] = key
    self:Apply(); self:RefreshLabels()
    print(("|cffabd473HelloHunter|r bound %s to %s slot %d"):format(key, kind, position))
end
function KB:Clear(kind, position)
    HelloHunterCharDB.keybinds[kind][position] = nil; self:Apply(); self:RefreshLabels()
end
function KB:ClearAll()
    HelloHunterCharDB.keybinds = { action = {}, control = {}, utility = {} }; self:Apply(); self:RefreshLabels()
    print("|cffabd473HelloHunter|r keybindings cleared.")
end
function KB:ResetDefaults()
    HelloHunterCharDB.keybinds = defaults(); self:Apply(); self:RefreshLabels()
    print("|cffabd473HelloHunter|r keybindings reset.")
end

function KB:TargetUnderMouse()
    local focused = mouseFocus(); if not focused then return end
    for position, button in ipairs(ns.ActionBar.buttons or {}) do if button == focused then return "action", position end end
    for position, button in ipairs(shownControls()) do if button == focused then return "control", position end end
    for position, button in ipairs(shownUtility()) do if button == focused then return "utility", position end end
end
function KB:OnKey(key)
    if key == "ESCAPE" then self:ExitMode(); return end
    local kind, position = self:TargetUnderMouse(); if not kind then return end
    if key == "DELETE" or key == "BACKSPACE" then self:Clear(kind, position); return end
    local binding = chord(key); if binding then self:Assign(kind, position, binding) end
end
function KB:EnsureUI()
    if self.capture then return end
    local capture = CreateFrame("Frame", nil, UIParent); capture:SetPoint("CENTER"); capture:SetSize(1, 1)
    capture:SetFrameStrata("FULLSCREEN_DIALOG"); capture:EnableKeyboard(false); capture:SetPropagateKeyboardInput(false); capture:Hide()
    capture:SetScript("OnKeyDown", function(_, key) KB:OnKey(key) end); self.capture = capture
    local banner = capture:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); banner:SetPoint("TOP", UIParent, "TOP", 0, -140)
    banner:SetText("HelloHunter keybind mode\nHover a button and press a key. Delete clears. Esc exits."); banner:Hide(); self.banner = banner
end
function KB:EnterMode()
    if not ns.enabled or not ns.ActionBar.buttons then return end
    if HelloHunterCharDB.showBars == false then
        print("|cffabd473HelloHunter|r turn a button panel on first."); return
    end
    if InCombatLockdown() then print("|cffabd473HelloHunter|r can't edit bindings in combat."); return end
    self.mode = true; self:EnsureUI(); self.capture:EnableKeyboard(true); self.capture:Show(); self.banner:Show(); self:RefreshLabels()
end
function KB:ExitMode()
    self.mode = false
    if self.capture then self.capture:EnableKeyboard(false); self.capture:Hide() end
    if self.banner then self.banner:Hide() end
    self:Apply()
end
function KB:ToggleMode() if self.mode then self:ExitMode() else self:EnterMode() end end

ns:On("ADDON_LOADED", function(name)
    if name ~= ns.ADDON_NAME then return end
    if HelloHunterCharDB.keybinds == nil then HelloHunterCharDB.keybinds = defaults()
    else
        HelloHunterCharDB.keybinds.action = HelloHunterCharDB.keybinds.action or {}
        HelloHunterCharDB.keybinds.control = HelloHunterCharDB.keybinds.control or {}
        HelloHunterCharDB.keybinds.utility = HelloHunterCharDB.keybinds.utility or {}
        for position in pairs(HelloHunterCharDB.keybinds.action) do
            if type(position) == "number" and position > 14 then HelloHunterCharDB.keybinds.action[position] = nil end
        end
        addNewControlDefaults(HelloHunterCharDB.keybinds, HelloHunterCharDB.controlKeyCount or 8)
    end
    HelloHunterCharDB.controlKeyCount = #defaults().control
end)
ns:On("PLAYER_REGEN_DISABLED", function()
    if KB.mode then KB:ExitMode(); print("|cffabd473HelloHunter|r keybind mode closed (entered combat).") end
end)
ns:On("PLAYER_REGEN_ENABLED", function() KB:Apply() end)
