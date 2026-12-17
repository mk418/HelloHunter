local _, ns = ...
ns.AutoShot = {}
local AS = ns.AutoShot

AS.AUTO_SHOT = 75
-- The last half second of every Auto Shot is a cast: moving then delays the shot.
AS.CAST_WINDOW = 0.5

function AS:Build(parent)
    if self.bar then return end
    local bar = CreateFrame("StatusBar", "HelloHunter_AutoShot", parent)
    bar:SetSize(92, 8)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetStatusBarColor(0.67, 0.83, 0.45)
    local bg = bar:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.55)
    local label = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("TOP", bar, "BOTTOM", 0, -1); bar.label = label
    bar:SetScript("OnUpdate", function() AS:Update() end)
    bar:Hide()
    self.bar = bar
    return bar
end

-- Time left and the fraction of the shot elapsed, at `now`.
function AS:Progress(now)
    if not self.started then return nil end
    local elapsed = (now or GetTime()) - self.started
    return math.max(0, self.duration - elapsed), math.min(1, elapsed / self.duration)
end

function AS:Start(now)
    local speed = UnitRangedDamage("player")
    if not speed or speed <= 0 then return end
    self.started, self.duration = now or GetTime(), speed
    if self.bar then self.bar:SetMinMaxValues(0, speed); self.bar:SetValue(0); self.bar:Show() end
end

function AS:Update()
    if not self.bar then return end
    local left = self:Progress()
    if not left then return end
    self.bar:SetValue(self.duration - left)
    if left <= self.CAST_WINDOW then self.bar:SetStatusBarColor(0.95, 0.35, 0.25)
    else self.bar:SetStatusBarColor(0.67, 0.83, 0.45) end
    self.bar.label:SetText(left > 0 and ("%.1f"):format(left) or "")
    if left <= 0 and not self.repeating then self:Stop() end
end

function AS:Stop()
    self.started = nil
    if self.bar then self.bar:Hide() end
end

ns:On("START_AUTOREPEAT_SPELL", function() AS.repeating = true end)
ns:On("STOP_AUTOREPEAT_SPELL", function()
    AS.repeating = false
    if not AS.started or (AS:Progress() or 0) <= 0 then AS:Stop() end
end)
ns:On("UNIT_SPELLCAST_SUCCEEDED", function(unit, _, spellID)
    if unit == "player" and spellID == AS.AUTO_SHOT then AS:Start() end
end)
-- Haste (Rapid Fire, Quick Shots) changes the speed mid-shot; keep the elapsed fraction.
ns:On("UNIT_RANGEDDAMAGE", function(unit)
    if unit ~= "player" or not AS.started then return end
    local speed = UnitRangedDamage("player"); if not speed or speed <= 0 then return end
    local _, fraction = AS:Progress()
    AS.duration, AS.started = speed, GetTime() - fraction * speed
    if AS.bar then AS.bar:SetMinMaxValues(0, speed) end
end)
ns:On("PLAYER_REGEN_ENABLED", function() if not AS.repeating then AS:Stop() end end)
