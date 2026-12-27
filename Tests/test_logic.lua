local state = {
    talents = { 0, 0, 0 }, known = {}, mana = 100, health = 100, targetHealth = 100,
    buffs = {}, debuffs = {}, petBuffs = {}, inCombat = false, grouped = false,
    ranks = {}, now = 100, cooldowns = {}, usable = {}, range = {}, autoShooting = false,
    pet = false, petDead = false, petHealth = 100, happiness = 3,
    targetMana = 100, rangedItem = 1, rangedSubclass = 2, ammo = 1000, rangedSpeed = 3,
}

Enum = { PowerType = { Mana = 0 } }
C_Spell = {}; C_UnitAuras = {}; C_Item = { IsItemInRange = function() return state.itemInRange end }
local spellIDs, spellNames, spellRanks, nextID = {}, {}, {}, 1000
local function auraEntries(unit)
    if unit == "player" then return state.buffs elseif unit == "pet" then return state.petBuffs end
    return state.debuffs
end
function C_UnitAuras.GetAuraDataByIndex(unit, index) return auraEntries(unit)[index] end
function GetSpellInfo(query)
    local name, rank = query:match("^(.-)%((Rank %d+)%)$"); name, rank = name or query, rank or state.ranks[name or query]
    if not state.known[name] then return nil end
    local key = rank and (name .. "(" .. rank .. ")") or name
    if not spellIDs[key] then nextID = nextID + 1; spellIDs[key], spellNames[nextID] = nextID, name end
    spellRanks[spellIDs[key]] = rank
    return name, nil, "icon-" .. name, nil, nil, nil, spellIDs[key]
end
function GetSpellSubtext(id) return spellRanks[id] end
function GetSpellPowerCost(id)
    if spellNames[id] == "Auto Shot" then return {} end
    return { { type = 0, cost = 20 } }
end
function GetSpellCooldown(name) local remaining = state.cooldowns[name]; if remaining then return state.now, remaining end; return 0, 0 end
function IsUsableSpell(name) return state.usable[name] ~= false end
function IsSpellInRange(name) return state.range[name] end
function IsAutoRepeatSpell() return state.autoShooting end
function GetTalentTabInfo(index) return "Tree", nil, state.talents[index] end
function UnitPower(unit) if unit == "target" then return state.targetMana end; return state.mana end
function UnitPowerMax(unit) if unit == "target" then return state.targetMana end; return 100 end
function UnitExists(unit) if unit == "pet" then return state.pet end; return unit == "target" end
function UnitIsDead(unit) if unit == "pet" then return state.petDead end; return false end
function UnitCanAttack() return true end
function UnitHealth(unit)
    if unit == "player" then return state.health elseif unit == "pet" then return state.petHealth end
    return state.targetHealth
end
function UnitHealthMax() return 100 end
function UnitAffectingCombat() return state.inCombat end
function InCombatLockdown() return state.inCombat end
function IsInGroup() return state.grouped end
function GetPetHappiness() return state.happiness end
function GetInventoryItemID(_, slot) if slot == 18 then return state.rangedItem end end
function GetInventoryItemCount(_, slot) if slot == 0 then return state.ammo end; return 0 end
function GetItemInfoInstant(id) return id, nil, nil, nil, "item-icon-" .. id, 2, state.rangedSubclass end
function UnitRangedDamage() return state.rangedSpeed end
function GetTime() return state.now end
function CreateFrame() return nil end
function UnitBuff() end
function UnitDebuff() end

local ns = { eventHandlers = {} }
function ns:On(event, handler)
    self.eventHandlers[event] = self.eventHandlers[event] or {}; self.eventHandlers[event][#self.eventHandlers[event] + 1] = handler
end
local function fire(event, ...) for _, handler in ipairs(ns.eventHandlers[event] or {}) do handler(...) end end
assert(loadfile("Abilities.lua"))("HelloHunter", ns)
assert(loadfile("Macros.lua"))("HelloHunter", ns)
HelloHunterCharDB = {}
assert(loadfile("Helper.lua"))("HelloHunter", ns)
assert(loadfile("Mana.lua"))("HelloHunter", ns)
assert(loadfile("AutoShot.lua"))("HelloHunter", ns)

local function expect(value, message) if not value then error(message, 2) end end
local function learn(...)
    state.known = {}; for index = 1, select("#", ...) do state.known[select(index, ...)] = true end
end
local function aura(name, remaining)
    return { name = name, duration = 30, expirationTime = state.now + (remaining or 30) }
end
local function contains(list, name)
    for _, ability in ipairs(list) do if ability.name == name then return true end end
end

-- Layout: one list for every talent build
local rows = ns.Abilities.combatRows
expect(rows[1] <= 7, "the ranged rotation fits row one")
expect(rows[1] + rows[2] == #ns.Abilities:List(), "row sizes cover the whole list")
expect(#ns.Abilities:List() <= ns.Abilities.COMBAT_SLOTS, "the list fits three rows")
learn("Auto Shot", "Hunter's Mark", "Serpent Sting", "Arcane Shot", "Multi-Shot", "Concussive Shot",
    "Rapid Fire", "Raptor Strike", "Mongoose Bite", "Wing Clip", "Volley")
local known = function(ability) return state.known[ability.name] end
local map = ns.Abilities:CombatMap(known)
expect(map[1].name == "Auto Shot" and map[2].name == "Hunter's Mark", "Auto Shot and Hunter's Mark lead the layout")
expect(map[4].name == "Arcane Shot" and map[7] == nil, "unlearned Aimed Shot compacts row one")
expect(map[8].name == "Rapid Fire" and map[12].name == "Volley" and map[13] == nil, "no talents: two rows")
state.known["Aimed Shot"] = true
map = ns.Abilities:CombatMap(known)
expect(map[4].name == "Aimed Shot" and map[7].name == "Concussive Shot", "Aimed Shot goes before Arcane Shot")
-- 0/21/30 learns five talent spells: one more than two rows hold.
for _, name in ipairs({ "Scatter Shot", "Deterrence", "Counterattack", "Wyvern Sting" }) do state.known[name] = true end
map = ns.Abilities:CombatMap(known)
expect(map[14] and map[15] and map[16].name == "Volley" and map[17] == nil, "a full build spills into row three")
for _, name in ipairs({ "Bestial Wrath", "Intimidation", "Wyvern Sting", "Counterattack", "Deterrence", "Scatter Shot" }) do
    expect(contains(ns.Abilities:List(), name), name .. " is in the shared layout")
end
local control = {}; for _, ability in ipairs(ns.Abilities.control) do control[#control + 1] = ability end
expect(#control == 11, "control leaves room for the racial")
for _, name in ipairs({ "Find Herbs", "Track Beasts", "Track Humanoids" }) do
    expect(not contains(ns.Abilities.utility, name), name .. " belongs to HelloTracker")
end

-- Macros
expect(ns.Macros:For(ns.Abilities:List()[1]) == "#showtooltip Auto Shot\n/cast !Auto Shot",
    "Auto Shot never toggles itself off")
expect(ns.Macros:For({ name = "Serpent Sting", rankOne = true }) ==
    "#showtooltip Serpent Sting\n/cast [mod:ctrl] Serpent Sting(Rank 1); Serpent Sting", "Ctrl casts Rank 1")
expect(ns.Macros:For({ name = "Freezing Trap" }) == "#showtooltip Freezing Trap\n/cast Freezing Trap", "plain cast")

-- Ammo
for _, list in ipairs({ ns.Abilities:List(), ns.Abilities.control, ns.Abilities.utility }) do
    for _, ability in ipairs(list) do
        expect((ability.ammo or false) == (ability.name == "Auto Shot"), "only Auto Shot shows the ammo count: " .. ability.name)
    end
end
expect(ns.Abilities:UsesAmmo() and ns.Abilities:AmmoCount() == 1000, "bows and guns count ammo")
state.rangedSubclass = 16; expect(not ns.Abilities:UsesAmmo(), "thrown weapons need no ammo")
state.rangedSubclass, state.rangedItem = 2, nil; expect(not ns.Abilities:UsesAmmo(), "no ranged weapon, no ammo count")
state.rangedItem = 1

-- Suggestions: ranged priority
learn("Auto Shot", "Hunter's Mark", "Serpent Sting", "Arcane Shot", "Multi-Shot", "Aimed Shot", "Raptor Strike",
    "Mongoose Bite", "Counterattack", "Rapid Fire", "Bestial Wrath", "Aspect of the Hawk", "Aspect of the Monkey",
    "Aspect of the Cheetah", "Mend Pet", "Feed Pet", "Revive Pet")
state.range = { ["Auto Shot"] = 1, ["Raptor Strike"] = 0 }
local result = ns.Helper:Compute()
expect(result["Aspect of the Hawk"] and result["Hunter's Mark"] and result["Hunter's Mark"].optimal,
    "missing aspect and Hunter's Mark come first")
state.buffs = { aura("Aspect of the Hawk") }; state.debuffs = { aura("Hunter's Mark") }
result = ns.Helper:Compute()
expect(not result["Aspect of the Hawk"] and result["Auto Shot"].optimal, "Auto Shot follows the mark")
ns.AutoShot.repeating = true; expect(not ns.Helper:Compute()["Auto Shot"], "the autorepeat event also means Auto Shot is running")
ns.AutoShot.repeating = nil; state.autoShooting = true; result = ns.Helper:Compute()
expect(not result["Auto Shot"] and result["Serpent Sting"].optimal, "Serpent Sting follows Auto Shot")
-- Out of shot range or in the dead zone: only Hunter's Mark
state.range = { ["Auto Shot"] = 0 }; result = ns.Helper:Compute()
expect(not result["Serpent Sting"] and not result["Arcane Shot"] and not result["Aimed Shot"], "no shots out of range")
state.autoShooting = false; expect(not ns.Helper:Compute()["Auto Shot"], "no Auto Shot out of range")
state.debuffs = {}; expect(ns.Helper:Compute()["Hunter's Mark"].optimal, "Hunter's Mark reaches past shot range")
state.range["Hunter's Mark"] = 0; expect(not ns.Helper:Compute()["Hunter's Mark"], "no mark beyond its own range")
state.range = { ["Auto Shot"] = 1, ["Raptor Strike"] = 0 }
-- Crowd control that damage breaks
for _, name in ipairs({ "Wyvern Sting", "Freezing Trap Effect", "Scatter Shot" }) do
    state.debuffs = { aura("Hunter's Mark"), aura(name) }; result = ns.Helper:Compute()
    for _, shot in ipairs({ "Auto Shot", "Serpent Sting", "Aimed Shot", "Arcane Shot" }) do
        expect(not result[shot], "no " .. shot .. " while " .. name .. " holds")
    end
end
state.debuffs = { aura("Scatter Shot") }; expect(ns.Helper:Compute()["Hunter's Mark"], "marking a controlled target is safe")
local wyvernDamage = aura("Wyvern Sting"); wyvernDamage.spellId = 24131
state.debuffs = { aura("Hunter's Mark"), wyvernDamage }
expect(ns.Helper:Compute()["Auto Shot"], "shoot once Wyvern Sting's sleep is over")
state.autoShooting = true
state.debuffs = { aura("Hunter's Mark"), aura("Serpent Sting") }
-- The chosen sting: one per hunter per target
expect(ns.Abilities:SelectedSting().name == "Serpent Sting", "Serpent Sting is the default")
HelloHunterCharDB.sting = "Viper Sting"
expect(ns.Abilities:SelectedSting().name == "Serpent Sting", "an unlearned choice falls back to Serpent Sting")
state.known["Viper Sting"] = true
local stingMap, stingSlot = ns.Abilities:CombatMap(known)
expect(stingSlot == 3 and stingMap[3].name == "Viper Sting", "the chosen sting takes the sting slot")
result = ns.Helper:Compute(); expect(not result["Viper Sting"], "never replace another sting of ours")
state.debuffs = { aura("Hunter's Mark") }
result = ns.Helper:Compute(); expect(result["Viper Sting"].optimal and not result["Serpent Sting"], "suggest the chosen sting")
state.targetMana = 0; expect(not ns.Helper:Compute()["Viper Sting"], "no Viper Sting on a target without mana")
state.targetMana = 100; state.debuffs = { aura("Hunter's Mark"), aura("Wyvern Sting") }
expect(not ns.Helper:Compute()["Viper Sting"], "leave Wyvern Sting alone")
state.debuffs = { aura("Hunter's Mark"), aura("Viper Sting", 1) }
expect(ns.Helper:Compute()["Viper Sting"], "refresh the chosen sting before it runs out")
HelloHunterCharDB.sting = nil; state.debuffs = { aura("Hunter's Mark"), aura("Serpent Sting") }
result = ns.Helper:Compute(); expect(result["Aimed Shot"] and result["Aimed Shot"].optimal, "Aimed Shot leads when learned")
state.known["Aimed Shot"] = nil
result = ns.Helper:Compute(); expect(result["Arcane Shot"] and result["Arcane Shot"].optimal, "without Aimed Shot, Arcane Shot")
state.cooldowns["Arcane Shot"] = 5
state.grouped = true; result = ns.Helper:Compute()
expect(result["Multi-Shot"] and result["Multi-Shot"].optimal, "grouped: Multi-Shot")
state.grouped = false; result = ns.Helper:Compute()
for _, shot in ipairs({ "Auto Shot", "Arcane Shot", "Multi-Shot" }) do expect(not result[shot], "Auto Shot running: nothing to press") end
state.cooldowns, state.autoShooting = {}, false
state.mana = 10; result = ns.Helper:Compute()
expect(result["Auto Shot"] and not result["Arcane Shot"], "low mana saves mana for stings")
state.mana, state.autoShooting = 100, true
state.targetHealth = 15; state.debuffs = {}; result = ns.Helper:Compute()
expect(not result["Hunter's Mark"] and not result["Serpent Sting"] and result["Arcane Shot"], "no mark or sting on a dying target")
state.targetHealth = 100

-- Suggestions: melee. Raptor Strike claims to be in range everywhere, so it must not decide.
state.known["Wing Clip"] = true
state.range = { ["Auto Shot"] = 0, ["Raptor Strike"] = 1, ["Wing Clip"] = 1 }; state.usable = { ["Mongoose Bite"] = false, Counterattack = false }
result = ns.Helper:Compute(); expect(result["Raptor Strike"] and result["Raptor Strike"].optimal, "melee: Raptor Strike")
state.usable = {}; result = ns.Helper:Compute()
expect(result["Mongoose Bite"].optimal and result.Counterattack and result.Counterattack.soft, "dodge and parry procs win")
expect(ns.Helper:RangeState() == "MELEE", "range state: melee")
state.debuffs = { aura("Freezing Trap Effect") }; result = ns.Helper:Compute()
expect(not result["Mongoose Bite"] and not result["Raptor Strike"] and not result.Counterattack, "no melee on a trapped target")
state.debuffs = {}
state.range = { ["Auto Shot"] = 0, ["Raptor Strike"] = 1, ["Wing Clip"] = 0 }; expect(ns.Helper:RangeState() == "OUT", "range state: dead zone or out")
expect(not ns.Helper:Compute()["Raptor Strike"], "no Raptor Strike out of melee")
state.range = { ["Auto Shot"] = 1, ["Raptor Strike"] = 1, ["Wing Clip"] = 0 }
expect(ns.Helper:RangeState() == "RANGE" and not ns.Helper:Compute()["Raptor Strike"], "no Raptor Strike at range")
state.known["Wing Clip"] = nil; state.range = { ["Auto Shot"] = 0, ["Raptor Strike"] = 1 }
expect(ns.Helper:RangeState() == "OUT" and not ns.Helper:Compute()["Raptor Strike"], "before Wing Clip: too far")
state.itemInRange = true; expect(ns.Helper:RangeState() == "MELEE", "before Wing Clip: items detect melee")
state.itemInRange = nil

-- Aspects in combat
state.inCombat = true; state.buffs = { aura("Aspect of the Cheetah") }; state.range = { ["Auto Shot"] = 1 }
result = ns.Helper:Compute()
expect(result["Aspect of the Hawk"], "Cheetah in combat: switch to Hawk")
expect(result["Rapid Fire"] and result["Rapid Fire"].soft, "Rapid Fire is a soft cooldown in combat")
expect(not result["Bestial Wrath"], "no Bestial Wrath without a pet")

-- Pet care
state.buffs = { aura("Aspect of the Hawk") }; state.pet = true; state.petHealth = 30
result = ns.Helper:Compute()
expect(result["Mend Pet"] and result["Mend Pet"].hard and result["Bestial Wrath"], "low pet: Mend Pet; pet out: Bestial Wrath")
state.petBuffs = { aura("Mend Pet") }; result = ns.Helper:Compute(); expect(not result["Mend Pet"], "no second Mend Pet")
state.inCombat, state.petHealth, state.petBuffs, state.happiness = false, 100, {}, 1
result = ns.Helper:Compute(); expect(result["Feed Pet"] and result["Feed Pet"].hard, "unhappy pet: feed it")
state.happiness = 2; result = ns.Helper:Compute(); expect(result["Feed Pet"].soft, "content pet: soft reminder")
state.petBuffs = { aura("Feed Pet Effect") }; result = ns.Helper:Compute(); expect(not result["Feed Pet"], "already eating")
state.inCombat, state.petBuffs = true, {}; result = ns.Helper:Compute(); expect(not result["Feed Pet"], "no feeding in combat")
expect(ns.Helper:PetHappiness() == 2, "happiness read for a living pet")
state.petDead = true; result = ns.Helper:Compute()
expect(result["Revive Pet"] and ns.Helper:PetHappiness() == nil, "dead pet: Revive Pet, no happiness")
state.petDead, state.inCombat = false, false

-- Auto Shot timer
local AS = ns.AutoShot
state.now = 200; fire("START_AUTOREPEAT_SPELL"); fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 75)
local left = AS:Progress(); expect(left == 3, "timer starts at ranged speed")
state.now = 201.5; left = AS:Progress(); expect(left == 1.5, "timer counts down")
state.rangedSpeed = 2; fire("UNIT_RANGEDDAMAGE", "player")
left = AS:Progress(); expect(math.abs(left - 1) < 1e-9, "haste keeps the elapsed fraction")
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 2973)
expect(math.abs(AS:Progress() - 1) < 1e-9, "other spells don't reset the timer")
fire("STOP_AUTOREPEAT_SPELL"); expect(AS.started, "stopping mid-shot lets the current shot finish")
state.now = 203; fire("STOP_AUTOREPEAT_SPELL"); expect(not AS.started, "finished shot with Auto Shot off: timer gone")

-- Five-second rule
state.now = 300; ns.Mana.lastSpend = 0
expect(ns.Mana:RecordSpell(select(7, GetSpellInfo("Arcane Shot"))), "mana shots start the five-second rule")
expect(not ns.Mana:RecordSpell(select(7, GetSpellInfo("Auto Shot"))), "Auto Shot costs no mana")
state.now = 302; expect(ns.Mana:RuleRemaining() == 3, "five-second rule countdown should track mana spend")

-- Default bindings
ns.ADDON_NAME = "HelloHunter"
assert(loadfile("Keybinds.lua"))("HelloHunter", ns)
local function loadBindings(saved)
    HelloHunterCharDB = saved; fire("ADDON_LOADED", "HelloHunter"); return HelloHunterCharDB.keybinds
end
local function oldControls() return { "ALT-1", "ALT-2", "ALT-3", "ALT-4", "ALT-5", "ALT-6", "ALT-7", "ALT-8" } end
local keys = loadBindings({})
expect(keys.control[9] == "ALT-9" and keys.control[10] == "ALT-0", "new characters bind Alt-9 and Alt-0")
expect(#keys.control == #ns.Abilities.control + 1, "every control spell and the racial has a default key")
keys = loadBindings({ keybinds = { control = oldControls() } })
expect(keys.control[9] == "ALT-9" and keys.control[10] == "ALT-0", "saved bindings gain the new defaults")
expect(keys.control[11] == "ALT--" and keys.control[12] == "ALT-=", "saved bindings gain the last two defaults")
keys.control[9] = nil; keys = loadBindings(HelloHunterCharDB)
expect(keys.control[9] == nil, "a binding cleared after the upgrade stays cleared")
local custom = oldControls(); custom[10] = "F"
keys = loadBindings({ keybinds = { control = custom, utility = { "ALT-9" } } })
expect(keys.control[9] == nil and keys.control[10] == "F", "the upgrade keeps custom bindings")
keys = loadBindings({ keybinds = { action = {}, control = {}, utility = {} } })
expect(next(keys.control) == nil, "cleared bindings stay cleared")

print("HelloHunter logic tests passed")
