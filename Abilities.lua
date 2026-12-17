local _, ns = ...
ns.Abilities = {}
local A = ns.Abilities
A.COLUMNS = 7
A.AMMO_SLOT = 0
A.RANGED_SLOT = 18
A.LOW_AMMO = 200

local function spell(name, options)
    options = options or {}; options.name = name; return options
end

-- Row one is the ranged rotation; row two is cooldowns, melee and area damage. Learned spells pack left per row.
A.combat = {
    beastmastery = {
        spell("Auto Shot", { special = "autoshot", ammo = true }), spell("Hunter's Mark", { rule = "mark" }),
        spell("Serpent Sting", { rule = "sting", rankOne = true, ammo = true }),
        spell("Arcane Shot", { rule = "arcane", rankOne = true, ammo = true }),
        spell("Multi-Shot", { rule = "multi", rankOne = true, ammo = true }),
        spell("Concussive Shot", { ammo = true }), spell("Bestial Wrath", { talentOnly = true, rule = "cooldown" }),
        spell("Rapid Fire", { rule = "cooldown" }), spell("Intimidation", { talentOnly = true }),
        spell("Raptor Strike", { rule = "melee", rankOne = true }), spell("Mongoose Bite", { rule = "melee" }),
        spell("Wing Clip", { rankOne = true }), spell("Volley", { ammo = true }),
    },
    marksmanship = {
        spell("Auto Shot", { special = "autoshot", ammo = true }), spell("Hunter's Mark", { rule = "mark" }),
        spell("Serpent Sting", { rule = "sting", rankOne = true, ammo = true }),
        spell("Aimed Shot", { talentOnly = true, rule = "aimed", ammo = true }),
        spell("Arcane Shot", { rule = "arcane", rankOne = true, ammo = true }),
        spell("Multi-Shot", { rule = "multi", rankOne = true, ammo = true }), spell("Rapid Fire", { rule = "cooldown" }),
        spell("Concussive Shot", { ammo = true }), spell("Scatter Shot", { talentOnly = true, ammo = true }),
        spell("Raptor Strike", { rule = "melee", rankOne = true }), spell("Mongoose Bite", { rule = "melee" }),
        spell("Wing Clip", { rankOne = true }), spell("Volley", { ammo = true }),
    },
    survival = {
        spell("Auto Shot", { special = "autoshot", ammo = true }), spell("Hunter's Mark", { rule = "mark" }),
        spell("Serpent Sting", { rule = "sting", rankOne = true, ammo = true }),
        spell("Arcane Shot", { rule = "arcane", rankOne = true, ammo = true }),
        spell("Multi-Shot", { rule = "multi", rankOne = true, ammo = true }),
        spell("Wyvern Sting", { talentOnly = true }), spell("Rapid Fire", { rule = "cooldown" }),
        spell("Raptor Strike", { rule = "melee", rankOne = true }), spell("Mongoose Bite", { rule = "melee" }),
        spell("Counterattack", { talentOnly = true, rule = "counter" }), spell("Wing Clip", { rankOne = true }),
        spell("Deterrence", { talentOnly = true }), spell("Concussive Shot", { ammo = true }), spell("Volley", { ammo = true }),
    },
}
A.combatRows = { beastmastery = { 7, 6 }, marksmanship = { 7, 6 }, survival = { 7, 7 } }

-- Row one escapes, traps and the pet heal; row two utility shots, with the racial filling the last slot.
A.control = {
    spell("Feign Death"), spell("Disengage", { rankOne = true }), spell("Freezing Trap"), spell("Frost Trap"),
    spell("Immolation Trap"), spell("Explosive Trap"), spell("Mend Pet", { rule = "mend", rankOne = true }),
    spell("Distracting Shot", { ammo = true }), spell("Viper Sting", { ammo = true }), spell("Scorpid Sting", { ammo = true }),
    spell("Tranquilizing Shot", { ammo = true }), spell("Scare Beast"), spell("Flare"),
}
A.controlRows = { 7, 7 }

-- Tracking is HelloTracker's; it is deliberately not repeated here.
A.utility = {
    spell("Aspect of the Hawk", { rule = "aspect" }), spell("Aspect of the Monkey", { rule = "aspect" }),
    spell("Aspect of the Cheetah", { rule = "aspect" }), spell("Aspect of the Pack", { rule = "aspect" }),
    spell("Aspect of the Beast", { rule = "aspect" }), spell("Aspect of the Wild", { rule = "aspect" }),
    spell("Trueshot Aura", { talentOnly = true }), spell("Eagle Eye"),
    spell("Call Pet"), spell("Dismiss Pet"), spell("Revive Pet", { rule = "revive" }), spell("Feed Pet", { rule = "feed" }),
    spell("Tame Beast"), spell("Beast Training"), spell("Beast Lore"), spell("Eyes of the Beast"),
}

A.aspects = {
    "Aspect of the Hawk", "Aspect of the Monkey", "Aspect of the Cheetah", "Aspect of the Pack",
    "Aspect of the Beast", "Aspect of the Wild",
}

A.racials = {
    Dwarf = { "Stoneform" }, NightElf = { "Shadowmeld" }, Orc = { "Blood Fury" },
    Tauren = { "War Stomp" }, Troll = { "Berserking" },
}

function A:List(mode) return self.combat[mode] or self.combat.beastmastery end
function A:CombatMap(mode, include) return self:SlotMap(self:List(mode), self.combatRows[mode], include) end
function A:SlotMap(list, rows, include)
    rows = rows or { 7, 7 }; local slots, dataIndex = {}, 1
    for rowIndex, rowSize in ipairs(rows) do
        local slotIndex = (rowIndex - 1) * self.COLUMNS + 1
        for index = dataIndex, dataIndex + rowSize - 1 do
            local ability = list[index]
            if ability and (not include or include(ability)) then slots[slotIndex] = ability; slotIndex = slotIndex + 1 end
        end
        dataIndex = dataIndex + rowSize
    end
    return slots
end
function A:UtilityList() return self.utility end
function A:UtilityMap(list) local slots = {}; for index, ability in ipairs(list) do slots[index] = ability end; return slots end

function A:IsAvailable(ability)
    if not ability then return false end
    if ability.hideIfKnown and GetSpellInfo(ability.hideIfKnown) then return false end
    return GetSpellInfo(ability.name) ~= nil
end
function A:ActiveSpell(ability)
    return ability and ability.name or nil
end
local function spellInfoWithRank(info)
    local rank, spellID = info[2], info[7]
    if (not rank or rank == "") and spellID then
        if GetSpellSubtext then rank = GetSpellSubtext(spellID)
        elseif C_Spell and C_Spell.GetSpellSubtext then rank = C_Spell.GetSpellSubtext(spellID) end
        if (not rank or rank == "") and GetSpellRank then rank = GetSpellRank(spellID) end
    end
    return info[1], rank, info[3], info[4], info[5], info[6], spellID
end
function A:SpellInfo(ability, controlHeld)
    local name = self:ActiveSpell(ability); if not name then return nil end
    if controlHeld and ability.rankOne then
        local info = { GetSpellInfo(name .. "(Rank 1)") }; if info[1] then return spellInfoWithRank(info) end
    end
    return spellInfoWithRank({ GetSpellInfo(name) })
end

-- Thrown weapons need no ammo, so there is no count to show.
function A:UsesAmmo()
    local itemID = GetInventoryItemID("player", self.RANGED_SLOT); if not itemID then return false end
    local _, _, _, _, _, classID, subclassID = GetItemInfoInstant(itemID)
    return not (classID == 2 and subclassID == 16)
end
function A:AmmoCount()
    return GetInventoryItemCount("player", self.AMMO_SLOT) or 0
end
