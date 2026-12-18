# HelloHunter

HelloHunter is a lean, opinionated Hunter ability manager for World of Warcraft Classic Era. It follows the interaction model of HelloWarlock and HelloMage: compact secure action panels, automatic spell discovery while leveling, built-in bindings, a cast bar, and lightweight combat suggestions.

## Features

- One combat layout for every talent build. Talent spells such as Aimed Shot, Bestial Wrath, and Counterattack appear once you learn them.
- Combat and control panels that compact around unlearned spells and talents. The combat panel grows a third row only when a build has more than fourteen combat spells.
- Attached utility panel for aspects (the active one gets a green border), pet care, Trueshot Aura, and Eagle Eye. Tracking is left to HelloTracker.
- Integrated ten-slot pet action row with cooldown, active-action, autocast, and binding indicators, and a happiness strip underneath it.
- Auto Shot timer in the header. It turns red for the last half second, when moving delays the shot.
- Ammo count on the Auto Shot button, red under 200. Thrown weapons show no count.
- Range readout above the cluster: MELEE, RANGE, or OUT (which includes the dead zone).
- One sting button. Right-click it, in or out of combat, to choose Serpent, Viper, or Scorpid Sting. Wyvern Sting has its own button.
- Suggestions for aspects, Hunter's Mark, the chosen sting, Aimed and Arcane Shot, Auto Shot, melee procs, Rapid Fire, Bestial Wrath, Mend Pet, Feed Pet, and Revive Pet.
- Ctrl casts Rank 1 for supported spells unless that chord already belongs to a WoW binding, such as the default pet controls.
- Optional cast bar and HelloUI class-bar integration.

## Commands

- `/hhu config`: open settings
- `/hhu bars [on|off]` and `/hhu utility [on|off]`
- `/hhu castbar [on|off]`
- `/hhu pos [lock|unlock|reset]`
- `/hhu keys [clear|reset]`
- `/hhu reset`: reset saved settings and reload

## Development

Run `luacheck .` and `lua Tests/test_logic.lua`. In-client smoke testing is still required for protected combat behavior, pet spell availability, and Classic Era API differences.
