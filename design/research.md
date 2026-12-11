# Research findings (stage 1, partial)

Genre: co-op/solo **restaurant roguelite** (PlateUp-like run structure) + **dive-to-gather, cook-at-night** loop (Dave the Diver-like). Researched 2026-12-09 with WebSearch. Mechanics are borrowed as genre conventions only; names, characters, art and setting are original.

## PlateUp (run structure, meta progression)
- A run is 15 days; each day has a Preparation phase and a Customer phase. Every few days the player picks one of two cards (menu complexity or customer modifiers). Sources differ on exact card timing.
- After day 15 the player can "franchise": keep 3 cards from the run into later runs. Harder start, more XP. Play also continues into Overtime until the restaurant loses.
- Customers share a patience bar; sources conflict on whether running out loses the run instantly or uses a life.
- Recipes and appliances unlock by player level and are picked at Headquarters; detail on XP rules was not found.
- Sources: https://wiki.plateupgame.com/gameplay/DailyOperations · https://wiki.plateupgame.com/gameplay/Customers · https://wiki.plateupgame.com/Cards · https://store.steampowered.com/app/1599600 · https://store.epicgames.com/achievements/plateup-a99631 · https://bloxodes.com/wiki/plateup/achievements · https://www.thegamer.com/plate-up-how-to-reach-day-15-final/

## Dave the Diver (gather loop)
- Dive by day, run the restaurant at night.
- Oxygen is the health bar; running out loses the haul except one item. Escape pods and O2 stations exist.
- Weight capacity slows the diver when exceeded; suit, tank and cargo box are upgraded together.
- Staff are hired to fix bottlenecks (slow food → cook, slow service → waiter).
- Sources: https://gamepressure.com/dave-the-diver/what-are-the-consequences-of-death/zb10d51 · https://www.gamepressure.com/dave-the-diver/tips-and-tricks/z310d77 · https://www.thegamer.com/dave-the-diver-beginner-tips-tricks/ · https://digitaltrends.com/gaming/dave-the-diver-tips-and-tricks

## Meta progression design (practitioner articles)
- Permanent rewards should add options (new content) rather than raw power, or skill stops mattering.
- Too weak feels pointless, too strong trivialises runs; separate run state from meta state.
- Death should be readable: the player should know what they did wrong.
- Sources: https://bugnet.io/blog/how-to-design-a-roguelite-meta-progression · https://www.gamebrief.net/glossary/meta-progression · https://www.gamedeveloper.com/design/the-pitfalls-of-meta-game-design

## Our differences (the twist)
- Three ingredient sources (sea, garden, market), real Thai seafood dishes.
- No staff at all: players are the staff; co-op friends replace hiring; appliances replace automation.
- Stars as the single restaurant life bar, fed by patience, wrong dishes, daily quota reviews and rent.
- Buoy drop-off points make the "lose everything on blackout" rule a decision, not a punishment.

## Not yet researched (done below)
- Top Roblox games in cooking / restaurant / fishing genres (saturation and gap). Do this in section 1.

## Roblox market: cooking, restaurant, fishing, diving (section 1, 2026-12-09)
Numbers come from third-party trackers that sample every few minutes. They are estimates and the sources do not always agree.

| Game | Type | Size (approx.) | What it does well | Weak spot / gap |
|---|---|---|---|---|
| Restaurant Tycoon 3 | Restaurant tycoon | ~5.7K CCU (Nov 2026) | Build and decorate your own restaurant | Idle tycoon, no gathering, little stake |
| Restaurant Tycoon 2 | Restaurant tycoon | ~900 CCU, 1.34M upvotes | Large catalog of decorations | Old, slow, no co-op pressure |
| Cook Burgers | Free-form cooking | n/a | Freedom, physics chaos | No goal or run structure |
| UnderCooked / SERVICE / Ultimate Cooking / Messy Kitchen | Overcooked-style co-op rush | small, several in beta | Kitchen panic with friends | Arena levels, no world, no reason to return |
| Fisch | Fishing RPG | ~60–80K CCU (late 2026) | Rarity collection, long progression | Fish only end up sold for coins |
| Fish It! | Casual fishing | ~270K CCU peak (Mar 2026) | Easy loop, very wide audience | Same: catch, sell, repeat |
| Abyss | Diving and harpoon | n/a | Oxygen as health, rare deep fish | Fish are sold to an NPC, not cooked |
| Dive Down | Diving | n/a | Catch turns into an aquarium | No stake, no cooking |

**What this tells us**
- Fishing is one of the largest casual genres on Roblox (Fish It!, Fisch), and every one of those games turns the catch into coins. None turns it into **dishes served to customers**. That is our gap.
- Restaurant games on Roblox split in two: idle tycoons (no stake) and Overcooked-style arenas (panic with no world and no meta). No one has a **roguelite run** (15 days, cards, star life bar).
- Co-op cooking games on Roblox are small and many are still in beta. That means demand exists but there is no clear leader yet.
- Decision: keep the genre as is. Pitch to fishing players ("what you catch becomes your menu") and to co-op groups ("4 friends run the same restaurant"). Keep the session short (one day about 10 minutes) because the Roblox audience is mostly casual.

Sources: https://dungeonpath.com/posts/pillar/roblox-cooking-restaurant-games-compared/ · https://www.sportskeeda.com/roblox-news/5-best-roblox-cooking-games · https://rowatcher.com/games/5750914919/fisch-soon/dying · https://www.rotrends.com/game/5750914919/Fisch-SOON · https://rowatcher.com/news/fish-it-reels-in-270k-players-inside-roblox-s-most-addictive-casual-game-of-2026 · https://contra.com/community/JOViX4zc-under-cooked-shipped-multiplayer-co-op-cooking · https://devforum.roblox.com/t/upcoming-restaurant-rush-game-looking-for-feedback/4812300 · https://www.roblox.com/games/13521722819/Cooking-Game-SERVICE · https://game8.co/games/Abyss-Roblox/archives/579782 · https://www.rosenberryrooms.com/how-to-play-dive-down-roblox/
