local _, ns = ...
ns.Mana = { lastSpend = 0 }
local Mana = ns.Mana
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

function Mana:RecordSpell(spellID)
    if not spellID or not GetSpellPowerCost then return false end
    local costs = GetSpellPowerCost(spellID)
    if not costs then return false end
    for _, cost in ipairs(costs) do
        if cost.type == MANA and (cost.cost or 0) > 0 then self.lastSpend = GetTime(); return true end
    end
    return false
end

function Mana:RuleRemaining(now)
    return math.max(0, 5 - ((now or GetTime()) - self.lastSpend))
end

ns:On("UNIT_SPELLCAST_SUCCEEDED", function(unit, _, spellID)
    if unit == "player" then Mana:RecordSpell(spellID) end
end)
