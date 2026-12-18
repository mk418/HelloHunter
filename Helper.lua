local _, ns = ...
ns.Helper = {}
local H = ns.Helper
local GetAuraDataByIndex = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
local SpellInRange = IsSpellInRange or (C_Spell and C_Spell.IsSpellInRange)
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

local function aura(unit, filter, name)
    if GetAuraDataByIndex then
        for index = 1, 40 do
            local data = GetAuraDataByIndex(unit, index, filter); if not data then break end
            if not name or data.name == name then return data end
        end
        return nil
    end
    local getter = filter:find("HELPFUL") and UnitBuff or UnitDebuff
    for index = 1, 40 do
        local auraName, _, count, debuffType, duration, expiration, _, _, _, spellID = getter(unit, index, filter:find("PLAYER") and "PLAYER" or nil)
        if not auraName then break end
        if not name or auraName == name then
            return { name = auraName, applications = count, dispelName = debuffType, duration = duration, expirationTime = expiration, spellId = spellID }
        end
    end
end
local function remaining(data)
    if not data then return 0 end
    if not data.expirationTime or data.expirationTime == 0 then return math.huge end
    return math.max(0, data.expirationTime - GetTime())
end
local function hostileTarget()
    return UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target")
end
local function percent(unit, power)
    local maximum = power and UnitPowerMax(unit, power) or UnitHealthMax(unit)
    local current = power and UnitPower(unit, power) or UnitHealth(unit)
    return maximum and maximum > 0 and current / maximum * 100 or 100
end
local function offCooldown(name)
    local start, duration = GetSpellCooldown(name)
    return not start or not duration or duration <= 1.5 or start + duration <= GetTime()
end
local function affordable(name)
    local spellID = select(7, GetSpellInfo(name)); if not spellID or not GetSpellPowerCost then return true end
    for _, cost in ipairs(GetSpellPowerCost(spellID) or {}) do
        if (cost.cost or 0) > UnitPower("player", cost.type) then return false end
    end
    return true
end
local function inRange(name)
    if not SpellInRange or not GetSpellInfo(name) or not hostileTarget() then return nil end
    local value = SpellInRange(name, "target")
    if value == true then return 1 elseif value == false then return 0 end
    return value
end
local function ready(name) return GetSpellInfo(name) and offCooldown(name) and affordable(name) end

function H:Buff(name, unit) return aura(unit or "player", "HELPFUL", name) end
function H:Debuff(name, anySource)
    return hostileTarget() and aura("target", anySource and "HARMFUL" or "HARMFUL|PLAYER", name) or nil
end
function H:DebuffRemaining(name) return remaining(self:Debuff(name)) end
function H:PrimarySpell() return "Auto Shot" end

function H:ActiveAspect()
    for _, name in ipairs(ns.Abilities.aspects) do if self:Buff(name) then return name end end
end

-- Five-yard items, for hunters too low for Wing Clip. They need not be owned,
-- but the client must have their data, so several are requested up front.
local MELEE_ITEMS = { 8149, 15826, 16308, 17117 }
local ItemInRange = C_Item and C_Item.IsItemInRange
if C_Item and C_Item.RequestLoadItemDataByID then
    for _, itemID in ipairs(MELEE_ITEMS) do C_Item.RequestLoadItemDataByID(itemID) end
end

-- Raptor Strike lands on the next swing, so its own range check is no use here:
-- it can't tell melee from a distance. Wing Clip is a normal targeted strike.
local function inMelee()
    if GetSpellInfo("Wing Clip") then return inRange("Wing Clip") == 1 end
    if not ItemInRange then return false end
    for _, itemID in ipairs(MELEE_ITEMS) do if ItemInRange(itemID, "target") == true then return true end end
    return false
end

-- RANGE inside Auto Shot range (which has a minimum distance, so it rules out
-- melee), MELEE inside Wing Clip range, OUT otherwise (which includes the dead
-- zone between the two).
function H:RangeState()
    if not hostileTarget() then return nil end
    if inRange("Auto Shot") == 1 then return "RANGE" end
    if inMelee() then return "MELEE" end
    return "OUT"
end

-- Crowd control that damage breaks, whoever cast it. Wyvern Sting's sleep is
-- followed by a damage effect with the same name, which is safe to shoot.
local BREAKABLE = { "Wyvern Sting", "Freezing Trap Effect", "Scatter Shot" }
local WYVERN_DAMAGE = { [24131] = true, [24134] = true, [24135] = true }
function H:TargetIsControlled()
    for _, name in ipairs(BREAKABLE) do
        local data = self:Debuff(name, true)
        if data and not WYVERN_DAMAGE[data.spellId or 0] then return true end
    end
    return false
end

-- The selected sting, when it is missing or about to run out. Casting it would
-- replace any other sting of ours, so one that is already up is left alone.
function H:StingToCast()
    local sting = ns.Abilities:SelectedSting().name
    if not GetSpellInfo(sting) then return nil end
    for _, name in ipairs(ns.Abilities.allStings) do
        if name ~= sting and self:Debuff(name) then return nil end
    end
    if sting == "Viper Sting" and (UnitPowerMax("target", MANA) <= 0 or UnitPower("target", MANA) <= 0) then return nil end
    return self:DebuffRemaining(sting) <= 2 and sting or nil
end

-- 1 unhappy, 2 content, 3 happy; nil without a living pet.
function H:PetHappiness()
    if not UnitExists("pet") or UnitIsDead("pet") or not GetPetHappiness then return nil end
    return (GetPetHappiness())
end

function H:Compute()
    local result = {}
    local manaPercent = percent("player", MANA)
    local targetPercent = hostileTarget() and percent("target") or 100
    local inCombat = UnitAffectingCombat and UnitAffectingCombat("player") or InCombatLockdown()
    local hasPet, petDead = UnitExists("pet"), UnitExists("pet") and UnitIsDead("pet")

    -- Pet care.
    if petDead and GetSpellInfo("Revive Pet") then result["Revive Pet"] = { hard = true, independent = true } end
    if hasPet and not petDead then
        if percent("pet") <= 40 and not self:Buff("Mend Pet", "pet") and ready("Mend Pet") then
            result["Mend Pet"] = { hard = true, independent = true }
        end
        local happiness = self:PetHappiness()
        if not inCombat and happiness and happiness < 3 and GetSpellInfo("Feed Pet") and not self:Buff("Feed Pet Effect", "pet") then
            result["Feed Pet"] = happiness == 1 and { hard = true, independent = true } or { soft = true, independent = true }
        end
    end

    -- Aspect: fight in Hawk (or Monkey before Hawk is learned). Cheetah and Pack daze in combat.
    local aspect = self:ActiveAspect()
    if hostileTarget() and (not aspect or (inCombat and (aspect == "Aspect of the Cheetah" or aspect == "Aspect of the Pack"))) then
        local fight = GetSpellInfo("Aspect of the Hawk") and "Aspect of the Hawk"
            or (GetSpellInfo("Aspect of the Monkey") and "Aspect of the Monkey")
        if fight then result[fight] = { hard = true } end
    end
    if not hostileTarget() then return result end

    local best
    local range, controlled = self:RangeState(), self:TargetIsControlled()
    if range == "MELEE" then
        if not controlled then
            if GetSpellInfo("Mongoose Bite") and IsUsableSpell("Mongoose Bite") and offCooldown("Mongoose Bite") then best = "Mongoose Bite"
            elseif ready("Raptor Strike") then best = "Raptor Strike" end
            if GetSpellInfo("Counterattack") and IsUsableSpell("Counterattack") and offCooldown("Counterattack") then
                result.Counterattack = { soft = true, independent = true }
            end
        end
    -- Hunter's Mark deals no damage and reaches further than any shot.
    elseif ready("Hunter's Mark") and not self:Debuff("Hunter's Mark", true) and targetPercent > 30
        and inRange("Hunter's Mark") ~= 0 then best = "Hunter's Mark"
    elseif range == "RANGE" and not controlled then
        local sting = targetPercent > 20 and self:StingToCast()
        local autoShooting = ns.AutoShot.repeating or (IsAutoRepeatSpell and IsAutoRepeatSpell("Auto Shot"))
        if not autoShooting and ready("Auto Shot") then best = "Auto Shot"
        elseif sting then best = sting
        elseif manaPercent > 20 and ready("Aimed Shot") then best = "Aimed Shot"
        elseif manaPercent > 20 and ready("Arcane Shot") then best = "Arcane Shot"
        -- Multi-Shot pulls whatever stands next to the target; only suggested in a group.
        elseif manaPercent > 20 and IsInGroup() and ready("Multi-Shot") then best = "Multi-Shot" end
    end
    if best and ready(best) then result[best] = { hard = true, optimal = true } end

    if inCombat then
        if ready("Rapid Fire") then result["Rapid Fire"] = { soft = true, independent = true } end
        if hasPet and not petDead and ready("Bestial Wrath") then result["Bestial Wrath"] = { soft = true, independent = true } end
    end
    return result
end
