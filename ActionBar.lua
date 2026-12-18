local ADDON_NAME, ns = ...
ns.ActionBar = {}
local AB = ns.ActionBar

local BUTTON, GAP, ROW_GAP, SECTION = 36, 4, 4, 10
local COLS, ROWS, HEADER, WIDTH, MAX_SLOTS = 7, 2, 30, 316, 14
local COMBAT_SLOTS = ns.Abilities.COMBAT_SLOTS
local UTILITY_COLS, UTILITY_ROWS, MAX_UTILITY = 4, 7, 28
local PET_BUTTON, PET_GAP, PET_SLOTS = 28, 4, 10
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
local SpellInRange = IsSpellInRange or (C_Spell and C_Spell.IsSpellInRange)

local function include(ability) return ns.Abilities:IsAvailable(ability) end
local function activeSpell(ability)
    return ns.Abilities:ActiveSpell(ability, IsControlKeyDown and IsControlKeyDown())
end

local function iconFor(ability)
    if not ability then return nil end
    return select(3, GetSpellInfo(activeSpell(ability) or ability.name))
end

local hoveredButton
local function showButtonTooltip(button, force)
    local ability = button.currentAbility; if not ability then return end
    local controlHeld = IsControlKeyDown and IsControlKeyDown() or false
    local signature
    do
        local spellName, spellRank, _, _, _, _, spellID = ns.Abilities:SpellInfo(ability, controlHeld)
        spellName = spellName or activeSpell(ability) or ability.name
        signature = table.concat({ tostring(spellID or spellName), tostring(spellRank), tostring(controlHeld),
            tostring(ability.special), tostring(ability.group) }, ":")
        if not force and button.tooltipSignature == signature then return end
        button.tooltipSignature = signature
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        if spellID then GameTooltip:SetSpellByID(spellID) else GameTooltip:SetText(spellName) end
        if spellRank and spellRank ~= "" and GameTooltipTextRight1 then
            GameTooltipTextRight1:SetText("|cff808080" .. spellRank .. "|r"); GameTooltipTextRight1:Show()
        end
        if ability.rankOne then GameTooltip:AddLine("Hold Ctrl to cast Rank 1.", 0.75, 0.75, 0.75, true) end
        if button:GetAttribute("stingmenu") then GameTooltip:AddLine("Right-click to choose a sting.", 0.75, 0.75, 0.75, true) end
    end
    GameTooltip:Show()
end

local function createButton(parent, suffix)
    local button = CreateFrame("Button", "HelloHunter_" .. suffix, parent, "SecureActionButtonTemplate")
    button:SetSize(BUTTON, BUTTON); button:RegisterForClicks("AnyUp"); button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type", "macro")
    local icon = button:CreateTexture(nil, "BACKGROUND"); icon:SetAllPoints(); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); button.icon = icon
    local frame = button:CreateTexture(nil, "ARTWORK"); frame:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    frame:SetSize(BUTTON * 1.7, BUTTON * 1.7); frame:SetPoint("CENTER", 0, -1)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate"); cooldown:SetAllPoints(icon)
    cooldown.noCooldownCount = true; if cooldown.SetHideCountdownNumbers then cooldown:SetHideCountdownNumbers(true) end
    button.cooldown = cooldown
    local count = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    local font = count:GetFont(); if font then count:SetFont(font, 18, "OUTLINE") end
    count:SetPoint("CENTER"); count:Hide(); button.count = count
    local itemCount = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    itemCount:SetPoint("BOTTOMRIGHT", -2, 2); itemCount:Hide(); button.itemCount = itemCount
    local subtext = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
    subtext:SetPoint("BOTTOM", 0, 2); button.subtext = subtext
    local soft = button:CreateTexture(nil, "OVERLAY"); soft:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    soft:SetBlendMode("ADD"); soft:SetVertexColor(0.55, 0.35, 1); soft:SetSize(BUTTON * 1.8, BUTTON * 1.8); soft:SetPoint("CENTER"); soft:Hide()
    button.soft = soft
    -- Same green border the pet row uses for its active action.
    local active = button:CreateTexture(nil, "OVERLAY"); active:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    active:SetBlendMode("ADD"); active:SetVertexColor(0.2, 1, 0.35); active:SetSize(BUTTON * 1.75, BUTTON * 1.75)
    active:SetPoint("CENTER"); active:Hide(); button.active = active
    button:SetScript("OnEnter", function(self)
        hoveredButton = self; self.tooltipSignature = nil; showButtonTooltip(self, true)
    end)
    button:SetScript("OnLeave", function(self)
        if hoveredButton == self then hoveredButton = nil end
        self.tooltipSignature = nil; GameTooltip_Hide()
    end)
    return button
end

local function shortKey(key)
    if not key then return "" end
    return key:gsub("ALT%-", "a"):gsub("CTRL%-", "c"):gsub("SHIFT%-", "s"):gsub("BUTTON", "m")
end

local function createPetButton(parent, index)
    local button = CreateFrame("Button", "HelloHunter_Pet" .. index, parent, "SecureActionButtonTemplate")
    button:SetSize(PET_BUTTON, PET_BUTTON); button:RegisterForClicks("AnyUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "pet"); button:SetAttribute("action", index); button:SetID(index)
    local stockButton = _G["PetActionButton" .. index]
    if stockButton then button:SetAttribute("type2", "click"); button:SetAttribute("clickbutton2", stockButton) end
    local icon = button:CreateTexture(nil, "BACKGROUND")
    icon:SetAllPoints(); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); button.icon = icon
    local frame = button:CreateTexture(nil, "ARTWORK"); frame:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    frame:SetSize(PET_BUTTON * 1.7, PET_BUTTON * 1.7); frame:SetPoint("CENTER", 0, -1)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    local active = button:CreateTexture(nil, "OVERLAY"); active:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    active:SetBlendMode("ADD"); active:SetVertexColor(0.2, 1, 0.35); active:SetSize(PET_BUTTON * 1.75, PET_BUTTON * 1.75)
    active:SetPoint("CENTER"); active:Hide(); button.active = active
    local autocast = button:CreateTexture(nil, "OVERLAY"); autocast:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    autocast:SetBlendMode("ADD"); autocast:SetVertexColor(1, 0.75, 0.15); autocast:SetSize(PET_BUTTON * 1.55, PET_BUTTON * 1.55)
    autocast:SetPoint("CENTER"); autocast:Hide(); button.autocast = autocast
    local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate"); cooldown:SetAllPoints(icon)
    cooldown.noCooldownCount = true; if cooldown.SetHideCountdownNumbers then cooldown:SetHideCountdownNumbers(true) end
    button.cooldown = cooldown
    local key = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
    key:SetPoint("TOPRIGHT", -1, -1); key:SetJustifyH("RIGHT"); button.key = key
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetPetAction(self:GetID()); GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    return button
end

function AB:RefreshPetBar()
    if not self.petButtons then return end
    for index, button in ipairs(self.petButtons) do
        local name, texture, _, isActive, autoCastAllowed, autoCastEnabled, spellID = GetPetActionInfo(index)
        local stock = _G["PetActionButton" .. index]
        local stockIcon = (stock and (stock.icon or stock.Icon)) or _G["PetActionButton" .. index .. "Icon"]
        local atlas = stockIcon and stockIcon.GetAtlas and stockIcon:GetAtlas()
        if atlas and button.icon.SetAtlas then
            button.icon:SetAtlas(atlas)
        else
            local stockTexture = stockIcon and stockIcon.GetTexture and stockIcon:GetTexture()
            texture = stockTexture or texture
            if not texture and spellID then texture = select(3, GetSpellInfo(spellID)) end
            button.icon:SetTexture(texture)
        end
        button.active:SetShown(isActive and true or false)
        button.autocast:SetShown(autoCastAllowed and autoCastEnabled or false)
        button.key:SetText(shortKey(GetBindingKey("BONUSACTIONBUTTON" .. index)))
        if name then
            local start, duration, enable = GetPetActionCooldown(index)
            if enable ~= 0 and start and duration and duration > 0 then button.cooldown:SetCooldown(start, duration)
            else button.cooldown:Clear() end
            button.icon:SetVertexColor(1, 1, 1)
        else
            button.cooldown:Clear()
        end
    end
end

local function showSpellAlert(button)
    if not button.hmSpellAlert then
        local alert = CreateFrame("Frame", nil, button, "ActionButtonSpellAlertTemplate")
        alert:SetSize(BUTTON * 1.4, BUTTON * 1.4); alert:SetPoint("CENTER")
        button.hmSpellAlert = alert
    end
    local alert = button.hmSpellAlert
    alert:Show(); alert.playingAnimation = true; alert.ProcStartAnim:Play()
end

local function hideSpellAlert(button)
    local alert = button.hmSpellAlert; if not alert then return end
    alert:Hide(); alert.ProcStartAnim:Stop(); alert.playingAnimation = false
end

local function showHardGlow(button)
    if button.hardGlowOn then return end
    if ActionButtonSpellAlertMixin then
        if pcall(showSpellAlert, button) then button.hardGlowOn = "alert"; return end
        pcall(hideSpellAlert, button)
    elseif ActionButton_ShowOverlayGlow and pcall(ActionButton_ShowOverlayGlow, button) then
        button.hardGlowOn = "overlay"; return
    end
end

local function hideHardGlow(button)
    if not button.hardGlowOn and not button.overlay then return end
    if button.hardGlowOn == "alert" then pcall(hideSpellAlert, button)
    elseif ActionButton_HideOverlayGlow then pcall(ActionButton_HideOverlayGlow, button)
    elseif button.overlay then button.overlay:Hide(); button.overlay = nil end
    button.hardGlowOn = nil
end

local function setHardGlow(button, enabled)
    if enabled and button:IsVisible() then showHardGlow(button) else hideHardGlow(button) end
end

local function applyAbility(button, ability)
    if button.currentAbility ~= ability then setHardGlow(button, false) end
    button.currentAbility = ability; button.tooltipSignature = nil; button.count:Hide(); button.itemCount:Hide(); button.subtext:SetText("")
    if not ability then button.icon:SetTexture(nil); return end
    button.icon:SetTexture(iconFor(ability))
end

local function gridHeight(rows) return rows * BUTTON + (rows - 1) * ROW_GAP end
local function clusterHeight(combatRows)
    return HEADER + SECTION + PET_BUTTON + SECTION + gridHeight(ROWS) + SECTION + gridHeight(combatRows)
end

-- The sting menu. Both snippets run in the secure environment, where "owner" is
-- the cluster, so the menu also works in combat.
local STING_BUTTON_CLICK = [[
    if not self:GetAttribute("stingmenu") then return end
    local menu = owner:GetFrameRef("stingMenu")
    if button == "RightButton" then
        if menu:IsShown() then menu:Hide() else menu:Show() end
        return false
    end
    menu:Hide()
]]
local STING_CHOICE_CLICK = [[
    owner:GetFrameRef("stingButton"):SetAttribute("macrotext", self:GetAttribute("stingmacro"))
    owner:SetAttribute("sting", self:GetAttribute("sting"))
    owner:GetFrameRef("stingMenu"):Hide()
    return false
]]

function AB:BuildStingMenu()
    local container = self.container
    local menu = CreateFrame("Frame", "HelloHunterStingMenu", container, "SecureHandlerBaseTemplate")
    menu:SetFrameStrata("DIALOG"); menu:EnableMouse(true); menu:Hide(); self.stingMenu = menu
    local bg = menu:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05, 0.05, 0.08, 0.95)
    container:SetFrameRef("stingMenu", menu)
    self.stingChoices = {}
    for index in ipairs(ns.Abilities.stings) do
        local choice = createButton(menu, "Sting" .. index); self.stingChoices[index] = choice
        container:WrapScript(choice, "OnClick", STING_CHOICE_CLICK)
    end
    for _, button in ipairs(self.buttons) do container:WrapScript(button, "OnClick", STING_BUTTON_CLICK) end
end

function AB:RefreshStingMenu(stingSlot)
    local known = 0
    for index, choice in ipairs(self.stingChoices) do
        local ability = ns.Abilities.stings[index]
        local available = include(ability); applyAbility(choice, available and ability or nil); choice:SetShown(available)
        choice:SetAttribute("sting", ability.name); choice:SetAttribute("stingmacro", ns.Macros:For(ability))
        choice:ClearAllPoints(); choice:SetPoint("LEFT", self.stingMenu, "LEFT", GAP + known * (BUTTON + GAP), 0)
        if available then known = known + 1 end
    end
    local hasMenu = stingSlot ~= nil and known > 1
    for index, button in ipairs(self.buttons) do button:SetAttribute("stingmenu", hasMenu and index == stingSlot or nil) end
    self.stingButton = stingSlot and self.buttons[stingSlot] or nil
    if hasMenu then
        self.container:SetFrameRef("stingButton", self.stingButton)
        self.stingMenu:SetSize(known * (BUTTON + GAP) + GAP, BUTTON + GAP * 2)
        self.stingMenu:ClearAllPoints(); self.stingMenu:SetPoint("BOTTOM", self.stingButton, "TOP", 0, GAP)
    else self.stingMenu:Hide() end
    self.container:SetAttribute("sting", ns.Abilities:SelectedSting().name)
    self:ShowSelectedSting()
end

function AB:ShowSelectedSting()
    local selected = ns.Abilities:SelectedSting()
    for index, choice in ipairs(self.stingChoices) do choice.active:SetShown(ns.Abilities.stings[index] == selected) end
    if self.stingButton and self.stingButton.currentAbility ~= selected then applyAbility(self.stingButton, selected) end
end

-- Save a choice made in the menu; the secure click already changed the macro.
function AB:SyncSting()
    local chosen = self.container:GetAttribute("sting")
    if not chosen or chosen == ns.Abilities:SelectedSting().name then return end
    HelloHunterCharDB.sting = chosen; self:ShowSelectedSting()
end

function AB:ConfigureSecureMaps()
    if InCombatLockdown() then self.pendingRefresh = true; return end
    self:SyncSting()
    local slots, stingSlot = ns.Abilities:CombatMap(include)
    local used = 0
    for index, button in ipairs(self.buttons) do
        local ability = slots[index]; applyAbility(button, ability)
        button:SetAttribute("macrotext", ns.Macros:For(ability)); button:SetShown(ability ~= nil)
        if ability then used = index end
    end
    -- The third row appears only for builds with more than fourteen combat spells.
    self.container:SetHeight(clusterHeight(math.max(ROWS, math.ceil(used / COLS))))
    self:RefreshStingMenu(stingSlot)
    self.pendingRefresh = nil; self:RefreshControls(); self:RefreshUtility(); ns.Keybinds:RefreshLabels()
end

function AB:RefreshControls()
    if not self.controlButtons or InCombatLockdown() then return end
    local list = {}
    for _, ability in ipairs(ns.Abilities.control) do list[#list + 1] = ability end
    local _, race = UnitRace("player")
    for _, name in ipairs(ns.Abilities.racials[race] or {}) do list[#list + 1] = { name = name } end
    local slots = ns.Abilities:SlotMap(list, ns.Abilities.controlRows, include)
    for index, button in ipairs(self.controlButtons) do
        local ability = slots[index]; applyAbility(button, ability); button:SetAttribute("macrotext", ns.Macros:For(ability)); button:SetShown(ability ~= nil)
    end
    ns.Keybinds:Apply(); ns.Keybinds:RefreshLabels()
end

function AB:RefreshUtility()
    if not self.utilityButtons or InCombatLockdown() then return end
    local list = {}
    for _, ability in ipairs(ns.Abilities:UtilityList()) do if include(ability) then list[#list + 1] = ability end end
    local slots = ns.Abilities:UtilityMap(list, UTILITY_COLS)
    for index, button in ipairs(self.utilityButtons) do
        local ability = slots[index]; applyAbility(button, ability); button:SetAttribute("macrotext", ns.Macros:For(ability))
        button:SetShown(ability ~= nil); button:ClearAllPoints()
        local row, column = math.floor((index - 1) / UTILITY_COLS), (index - 1) % UTILITY_COLS
        button:SetPoint("TOPLEFT", self.utilityPanel, "TOPLEFT", column * (BUTTON + GAP), -row * (BUTTON + ROW_GAP))
    end
    ns.Keybinds:Apply(); ns.Keybinds:RefreshLabels()
end

function AB:UpdateUtilityPosition()
    local panel = self.utilityPanel
    if not panel then return end

    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", self.container, "TOPRIGHT", SECTION,
        self.utilityTopOffset or -(HEADER + SECTION))
end

function AB:BuildUtilityPanel(parent, topOffset)
    local panel = CreateFrame("Frame", "HelloHunterUtilityPanel", parent)
    panel:SetSize(UTILITY_COLS * BUTTON + (UTILITY_COLS - 1) * GAP,
        UTILITY_ROWS * BUTTON + (UTILITY_ROWS - 1) * ROW_GAP)
    self.utilityPanel = panel
    self.utilityTopOffset = topOffset
    self:UpdateUtilityPosition()
    self.utilityButtons = {}
    for index = 1, MAX_UTILITY do self.utilityButtons[index] = createButton(panel, "Utility" .. index) end
    panel:SetShown(HelloHunterCharDB.showUtility ~= false)
end

function AB:Build()
    if self.container then return end
    local controlHeight = gridHeight(ROWS)
    local container = CreateFrame("Frame", "HelloHunterCluster", UIParent, "SecureHandlerStateTemplate")
    container:SetSize(WIDTH, clusterHeight(ROWS)); container:SetClampedToScreen(true); container:SetMovable(true)
    container:RegisterForDrag("LeftButton"); container:SetScript("OnDragStart", function(self) if not HelloHunterCharDB.locked then self:StartMoving() end end)
    container:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); AB:SavePosition() end)
    self.container = container
    local moveBg = container:CreateTexture(nil, "BACKGROUND"); moveBg:SetAllPoints(); moveBg:SetColorTexture(0.15, 0.55, 0.85, 0.12); self.moveBg = moveBg

    local header = CreateFrame("Frame", nil, container); header:SetSize(WIDTH, HEADER); header:SetPoint("TOP")
    local mana = CreateFrame("StatusBar", nil, header); mana:SetSize(118, 13); mana:SetPoint("CENTER", 0, 5)
    mana:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar"); mana:SetStatusBarColor(0.2, 0.45, 1)
    local manaBg = mana:CreateTexture(nil, "BACKGROUND"); manaBg:SetAllPoints(); manaBg:SetColorTexture(0, 0, 0, 0.65)
    local manaText = mana:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); manaText:SetPoint("CENTER"); mana.label = manaText
    local rule = mana:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); rule:SetPoint("TOP", mana, "BOTTOM", 0, -1); mana.rule = rule
    self.manaBar = mana
    local autoShot = ns.AutoShot:Build(header); autoShot:SetPoint("LEFT", header, "LEFT", 0, 5)

    local petRow = CreateFrame("Frame", nil, container)
    petRow:SetSize(PET_SLOTS * PET_BUTTON + (PET_SLOTS - 1) * PET_GAP, PET_BUTTON)
    petRow:SetPoint("TOP", header, "BOTTOM", 0, -SECTION); self.petRow = petRow
    self.petButtons = {}
    for index = 1, PET_SLOTS do
        local button = createPetButton(petRow, index); self.petButtons[index] = button
        button:SetPoint("LEFT", petRow, "LEFT", (index - 1) * (PET_BUTTON + PET_GAP), 0)
    end
    local happiness = petRow:CreateTexture(nil, "ARTWORK")
    happiness:SetHeight(2); happiness:SetPoint("TOPLEFT", petRow, "BOTTOMLEFT", 0, -2)
    happiness:SetPoint("TOPRIGHT", petRow, "BOTTOMRIGHT", 0, -2); happiness:Hide(); self.happiness = happiness
    RegisterStateDriver(petRow, "visibility", "[@pet,exists] show; hide")

    local controlRow = CreateFrame("Frame", nil, container); controlRow:SetSize(COLS * BUTTON + (COLS - 1) * GAP, controlHeight)
    controlRow:SetPoint("TOP", petRow, "BOTTOM", 0, -SECTION); self.controlRow = controlRow
    self.controlButtons = {}
    for index = 1, MAX_SLOTS do
        local button = createButton(controlRow, "Control" .. index); self.controlButtons[index] = button
        local row, column = math.floor((index - 1) / COLS), (index - 1) % COLS
        button:SetPoint("TOPLEFT", controlRow, "TOPLEFT", column * (BUTTON + GAP), -row * (BUTTON + ROW_GAP))
    end

    self.buttons = {}
    local gridTop = -(HEADER + SECTION + PET_BUTTON + SECTION + controlHeight + SECTION)
    for index = 1, COMBAT_SLOTS do
        local button = createButton(container, "Action" .. index); self.buttons[index] = button
        local row, column = math.floor((index - 1) / COLS), (index - 1) % COLS
        button:SetPoint("TOPLEFT", container, "TOPLEFT", 20 + column * (BUTTON + GAP), gridTop - row * (BUTTON + ROW_GAP))
    end
    self:BuildStingMenu()
    self:BuildUtilityPanel(container, -(HEADER + SECTION))
    local range = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); range:SetPoint("BOTTOM", container, "TOP", 0, SECTION)
    self.rangeText = range
    self:UpdatePosition(); self:SetLocked(HelloHunterCharDB.locked ~= false)
    container:SetShown(HelloHunterCharDB.showBars ~= false)
    ns.CastBar:Build(container); self:ConfigureSecureMaps(); self:RefreshPetBar()
    container:SetScript("OnUpdate", function(_, elapsed)
        AB.elapsed = (AB.elapsed or 0) + elapsed
        if AB.elapsed >= 0.1 then AB.elapsed = 0; AB:Tick() end
    end)
    self:RegisterHelloUI()
end

function AB:RefreshSecureState() if self.container then self:ConfigureSecureMaps() end end

function AB:SavePosition()
    local point, _, relativePoint, x, y = self.container:GetPoint()
    HelloHunterCharDB.position = { point = point, relativePoint = relativePoint, x = x, y = y }
    self:UpdateUtilityPosition()
end

function AB:UpdatePosition()
    self.container:ClearAllPoints(); local position = HelloHunterCharDB.position
    if position then self.container:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    elseif self.helloUIIntegrated and HelloUIClassBarAPI and HelloUIClassBarAPI.GetAnchor then
        local point, relativeTo, relativePoint, x, y = HelloUIClassBarAPI.GetAnchor()
        if point then self.container:SetPoint(point, relativeTo, relativePoint, x, y)
        else self.container:SetPoint("CENTER", UIParent, "CENTER", 0, -120) end
    else self.container:SetPoint("CENTER", UIParent, "CENTER", 0, -120) end
    self:UpdateUtilityPosition()
end

function AB:RegisterHelloUI()
    local api = HelloUIClassBarAPI
    if not (api and api.Register and self.container) then return false end

    return api.Register(ADDON_NAME, self.container, function(integrated)
        self.helloUIIntegrated = integrated and true or false
        if not HelloHunterCharDB.position then self:UpdatePosition()
        else self:UpdateUtilityPosition() end
    end)
end

function AB:ResetPosition()
    if InCombatLockdown() then print("|cffabd473HelloHunter|r can't move the bars in combat."); return end
    HelloHunterCharDB.position = nil; self:UpdatePosition()
end

function AB:SetLocked(locked)
    HelloHunterCharDB.locked = locked and true or false
    if self.container then self.container:EnableMouse(not HelloHunterCharDB.locked); self.moveBg:SetShown(not HelloHunterCharDB.locked) end
end

function AB:SetVisible(visible)
    if InCombatLockdown() then print("|cffabd473HelloHunter|r can't toggle bars in combat."); return end
    HelloHunterCharDB.showBars = visible and true or false; self.container:SetShown(HelloHunterCharDB.showBars)
    ns.CastBar:SyncBlizzard(); ns.Keybinds:Apply()
end

function AB:SetUtilityVisible(visible)
    if InCombatLockdown() then print("|cffabd473HelloHunter|r can't toggle utility buttons in combat."); return end
    HelloHunterCharDB.showUtility = visible and true or false
    if self.utilityPanel then self.utilityPanel:SetShown(HelloHunterCharDB.showUtility) end
    ns.Keybinds:Apply()
end

local function spellRange(name)
    if not SpellInRange or not UnitExists("target") or not UnitCanAttack("player", "target") then return nil end
    local value = SpellInRange(name, "target")
    if value == true then return 1 elseif value == false then return 0 end
    return value
end

local function updateButton(button, result)
    local ability = button.currentAbility; if not ability then return end
    setHardGlow(button, result and result.hard or false); button.soft:SetShown(result and result.soft or false)
    button.active:SetShown(ability.rule == "aspect" and ns.Helper:Buff(ability.name) and true or false)
    local spellName = activeSpell(ability) or ability.name
    if ability.ammo and ns.Abilities:UsesAmmo() then
        local ammo = ns.Abilities:AmmoCount()
        button.itemCount:SetText(ammo)
        if ammo < ns.Abilities.LOW_AMMO then button.itemCount:SetTextColor(1, 0.25, 0.25) else button.itemCount:SetTextColor(1, 1, 1) end
        button.itemCount:Show()
    else button.itemCount:Hide() end
    local start, duration = GetSpellCooldown(spellName)
    if start and duration and duration > 0 then button.cooldown:SetCooldown(start, duration) else button.cooldown:Clear() end
    local usable, noPower = IsUsableSpell(spellName)
    if not usable and noPower then button.icon:SetVertexColor(0.55, 0.55, 0.9)
    elseif spellRange(spellName) == 0 then button.icon:SetVertexColor(0.9, 0.3, 0.3)
    elseif not usable then button.icon:SetVertexColor(0.5, 0.5, 0.5)
    else button.icon:SetVertexColor(1, 1, 1) end
end

local HAPPINESS_COLORS = { { 0.9, 0.2, 0.2 }, { 0.95, 0.8, 0.2 }, { 0.3, 0.9, 0.3 } }
function AB:RefreshHappiness()
    if not self.happiness then return end
    local color = HAPPINESS_COLORS[ns.Helper:PetHappiness() or 0]
    if color then self.happiness:SetColorTexture(color[1], color[2], color[3], 0.9); self.happiness:Show()
    else self.happiness:Hide() end
end

function AB:Tick()
    if not self.container then return end
    local combatShown = self.container:IsShown()
    local utilityShown = self.utilityPanel and self.utilityPanel:IsShown()
    if not combatShown and not utilityShown then return end
    self:SyncSting(); self:RefreshPetBar(); self:RefreshHappiness()
    local results = ns.Helper:Compute()
    for index, button in ipairs(self.petButtons) do
        local name = GetPetActionInfo(index)
        setHardGlow(button, name and results[name] and results[name].hard or false)
    end
    if combatShown then
        local mana, maximum = UnitPower("player", MANA), UnitPowerMax("player", MANA)
        self.manaBar:SetMinMaxValues(0, math.max(1, maximum)); self.manaBar:SetValue(mana); self.manaBar.label:SetText(mana)
        local five = ns.Mana:RuleRemaining(); self.manaBar.rule:SetText(five > 0 and ("5SR %.1f"):format(five) or "REGEN")
        for _, button in ipairs(self.buttons) do if button:IsShown() then updateButton(button, results[button.currentAbility and button.currentAbility.name]) end end
        for _, button in ipairs(self.controlButtons) do if button:IsShown() then updateButton(button, results[button.currentAbility and button.currentAbility.name]) end end
        local range = ns.Helper:RangeState()
        if not range then self.rangeText:SetText("")
        elseif range == "MELEE" then self.rangeText:SetText("MELEE"); self.rangeText:SetTextColor(1, 0.82, 0.2)
        elseif range == "RANGE" then self.rangeText:SetText("RANGE"); self.rangeText:SetTextColor(0.2, 1, 0.2)
        else self.rangeText:SetText("OUT"); self.rangeText:SetTextColor(1, 0.2, 0.2) end
    end
    if utilityShown then
        for _, button in ipairs(self.utilityButtons) do if button:IsShown() then updateButton(button, results[button.currentAbility and button.currentAbility.name]) end end
    end
    if hoveredButton and hoveredButton:IsVisible() then showButtonTooltip(hoveredButton) end
end

ns:On("PLAYER_LOGIN", function() if ns.enabled then AB:Build() end end)
ns:On("UNIT_POWER_UPDATE", function(unit) if unit == "player" then AB:Tick() end end)
ns:On("PLAYER_TARGET_CHANGED", function() AB:Tick() end)
ns:On("UNIT_AURA", function(unit) if unit == "player" or unit == "target" then AB:Tick() end end)
ns:On("SPELLS_CHANGED", function() AB:RefreshSecureState() end)
ns:On("PLAYER_TALENT_UPDATE", function() AB:RefreshSecureState() end)
ns:On("CHARACTER_POINTS_CHANGED", function() AB:RefreshSecureState() end)
ns:On("BAG_UPDATE_DELAYED", function() AB:RefreshSecureState() end)
ns:On("UNIT_HAPPINESS", function(unit) if unit == "pet" then AB:RefreshHappiness() end end)
ns:On("GROUP_ROSTER_UPDATE", function() AB:RefreshSecureState() end)
ns:On("UNIT_PET", function(unit) if unit == "player" then AB:RefreshSecureState() end end)
ns:On("PET_BAR_UPDATE", function() AB:RefreshPetBar(); AB:RefreshSecureState() end)
ns:On("PET_BAR_UPDATE_COOLDOWN", function() AB:RefreshPetBar() end)
ns:On("PET_BAR_UPDATE_USABLE", function() AB:RefreshPetBar() end)
ns:On("MODIFIER_STATE_CHANGED", function() AB:Tick() end)
ns:On("PLAYER_REGEN_ENABLED", function()
    if AB.pendingRefresh then AB:RefreshSecureState() else AB:RefreshControls(); AB:RefreshUtility() end
end)
