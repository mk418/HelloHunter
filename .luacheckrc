std = "lua51"
max_line_length = false
unused_args = false
exclude_files = { "Tests/**" }

ignore = {
    "211/ADDON_NAME",
    "432/self",
}

globals = {
    "HelloHunterDB",
    "HelloHunterCharDB",
    "SlashCmdList",
    "SLASH_HELLOHUNTER1",
    "SLASH_HELLOHUNTER2",
}

read_globals = {
    "CreateFrame", "UIParent", "GameTooltip", "GameTooltipTextRight1", "GameTooltip_Hide", "Settings", "ReloadUI",
    "ActionButtonSpellAlertMixin", "ActionButton_ShowOverlayGlow", "ActionButton_HideOverlayGlow",
    "RegisterStateDriver", "UnregisterStateDriver", "InCombatLockdown", "print", "C_Timer",
    "C_Spell", "C_Item", "C_UnitAuras", "Enum", "SetOverrideBindingClick", "ClearOverrideBindings",
    "HelloUIClassBarAPI",
    "GetMouseFocus", "GetMouseFoci", "IsShiftKeyDown", "IsControlKeyDown", "IsAltKeyDown",
    "GetSpellInfo", "GetSpellCooldown", "GetSpellPowerCost", "IsUsableSpell", "IsSpellInRange",
    "GetSpellSubtext", "GetSpellRank",
    "UnitCastingInfo", "UnitChannelInfo", "GetTalentTabInfo", "GetNumTalentTabs", "GetNumTalents",
    "GetTalentInfo", "UnitClass", "UnitRace", "UnitPower", "UnitPowerMax", "UnitExists",
    "UnitIsDead", "UnitCanAttack", "UnitHealth", "UnitHealthMax", "UnitBuff", "UnitDebuff",
    "UnitAffectingCombat", "IsInGroup", "IsInRaid", "GetInventoryItemLink", "GetItemCount",
    "GetItemInfoInstant", "GetRaidRosterInfo", "GetTime", "PlayerCastingBarFrame", "math", "table", "string", "pairs",
    "GetPetActionInfo", "GetPetActionCooldown", "GetPetHappiness", "UnitRangedDamage",
    "IsAutoRepeatSpell", "GetInventoryItemID", "GetInventoryItemCount", "GetBindingKey", "GetBindingAction",
    "ipairs", "select", "type", "tonumber", "unpack", "wipe",
}
