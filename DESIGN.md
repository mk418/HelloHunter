# HelloHunter design

HelloHunter keeps the UI and secure-action architecture of HelloWarlock (itself a port of HelloMage) while making the underlying model Hunter-specific.

The combat cluster has one layout for every talent build. Hunters mix talent trees, and unlearned talent spells already drop out, so separate Beast Mastery, Marksmanship, and Survival layouts added a toggle without adding information. Row one holds the ranged rotation; cooldowns, melee, crowd control, defence, and area damage follow on row two. Missing talents and unlearned ranks compact within their row. A 51-point build can learn up to five talent spells (16 in all), so the second group spills into a third row, and the cluster grows by one row, only when it has more than seven entries. The layout is rebuilt only out of combat.

The permanent control panel holds Feign Death, Disengage, the traps, Mend Pet, and the utility shots, with the racial last. The attached utility panel holds aspects, pet management, Trueshot Aura, and Eagle Eye. The active aspect gets the same green border the pet row uses for its active action. Tracking spells are deliberately absent: HelloTracker owns them.

A hunter can keep only one sting on a target, so Serpent, Viper, and Scorpid Sting share one button. Right-clicking it opens a secure menu that works in combat; picking a sting changes the button without casting and is saved per character. The menu needs at least two learned stings. Wyvern Sting is crowd control with a long cooldown and keeps its own button.

The header holds the mana bar with the five-second rule and the Auto Shot timer. The timer restarts on every Auto Shot `UNIT_SPELLCAST_SUCCEEDED` and rescales on `UNIT_RANGEDDAMAGE`, so haste mid-shot keeps the elapsed fraction. When Auto Shot stops, the shot in flight finishes before the bar hides.

The secure ten-slot pet row is unchanged from HelloWarlock, with a happiness strip underneath it: green happy, yellow content, red unhappy.

The Auto Shot button shows the equipped ammo count, red under 200. The other shots share that ammo, so they don't repeat it. Thrown weapons need no ammo, so they show no count.

Suggestions are intentionally conservative. The addon highlights the fighting aspect (Hawk, or Monkey before Hawk), and swaps out of Cheetah or Pack in combat. It also highlights Hunter's Mark and the chosen sting on healthy targets and the main shot: Aimed Shot once learned, otherwise Arcane Shot. Viper Sting is only suggested on targets with mana, and no sting is suggested while another of the player's stings, including Wyvern Sting, is on the target. Mana is kept for stings below 20%. Multi-Shot is only suggested in a group, because solo it pulls whatever stands next to the target. Only in melee range does it suggest Mongoose Bite and Counterattack procs, then Raptor Strike. Melee range is read from Wing Clip, or from five-yard items before it is learned; Raptor Strike lands on the next swing and its own range check is unreliable. Rapid Fire and Bestial Wrath glow softly in combat. Pet care covers Mend Pet below 40% pet health, Feed Pet out of combat when the pet isn't happy, and Revive Pet. The addon does not attempt Feign Death timing, trap placement, pet choice, threat management, or which sting to choose.
