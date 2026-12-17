# HelloHunter design

HelloHunter keeps the UI and secure-action architecture of HelloWarlock (itself a port of HelloMage) while making the underlying model Hunter-specific.

The combat cluster has three secure states: Beast Mastery, Marksmanship, and Survival. It can cycle states in combat without rewriting protected attributes. Each state owns a stable two-row spell map: the ranged rotation on row one, cooldowns, melee, and area damage on row two. Missing talents and unlearned ranks compact within their row.

The permanent control panel holds Feign Death, Disengage, the traps, Mend Pet, and the utility shots and stings, with the racial in the last slot. The attached utility panel holds aspects, pet management, Trueshot Aura, and Eagle Eye. The active aspect gets the same green border the pet row uses for its active action. Tracking spells are deliberately absent: HelloTracker owns them.

The header holds the mana bar with the five-second rule, the mode toggle, and the Auto Shot timer. The timer restarts on every Auto Shot `UNIT_SPELLCAST_SUCCEEDED` and rescales on `UNIT_RANGEDDAMAGE`, so haste mid-shot keeps the elapsed fraction. When Auto Shot stops, the shot in flight finishes before the bar hides.

The secure ten-slot pet row is unchanged from HelloWarlock, with a happiness strip underneath it: green happy, yellow content, red unhappy.

Shot buttons show the equipped ammo count, red under 200. Thrown weapons need no ammo, so they show no count.

Suggestions are intentionally conservative. The addon highlights the fighting aspect (Hawk, or Monkey before Hawk), and swaps out of Cheetah or Pack in combat. It also highlights Hunter's Mark and Serpent Sting on healthy targets and the spec's main shot. Mana is kept for stings below 20%. Multi-Shot is only suggested in a group, because solo it pulls whatever stands next to the target. In melee range it suggests Mongoose Bite and Counterattack procs, then Raptor Strike. Rapid Fire and Bestial Wrath glow softly in combat. Pet care covers Mend Pet below 40% pet health, Feed Pet out of combat when the pet isn't happy, and Revive Pet. The addon does not attempt Feign Death timing, trap placement, pet choice, threat management, or sting selection beyond Serpent Sting.
