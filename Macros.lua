local _, ns = ...
ns.Macros = {}
local M = ns.Macros

local function castLine(ability)
    if ability.rankOne then return "/cast [mod:ctrl] " .. ability.name .. "(Rank 1); " .. ability.name end
    if ability.target == "self" then return "/cast [@player] " .. ability.name end
    if ability.target == "friendly" then return "/cast [help,nodead] " .. ability.name .. "; [@player] " .. ability.name end
    return "/cast " .. ability.name
end

function M:For(ability)
    if not ability then return "" end
    -- "!" starts Auto Shot without toggling it off when it's already running.
    if ability.special == "autoshot" then return "#showtooltip Auto Shot\n/cast !Auto Shot" end
    local prefix = "#showtooltip " .. ability.name .. "\n"
    if ability.petAttack then prefix = prefix .. "/petattack [harm,nodead]\n" end
    return prefix .. castLine(ability)
end
