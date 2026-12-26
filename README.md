<img src="assets/icon.svg" width="64" height="64" alt="">

# Red Sun Shining on Stalliongrad

A submod for **Equestria at War** (Hearts of Iron IV 1.20.x) that fills in
Stalliongrad while the official EaW rework is still a ways off. The aim is to
keep as much of EaW's existing Stalliongrad art and all four leaders as
possible, and to build the new content around them rather than replacing
things that already work.

**Status: M1.** The focus tree has been reorganized, the Party Line has its own
support screen and post-election opposition mechanics, and the Nova Griffonian
intervention now kicks in from the 50% capitulation mark. Stalliongrad's army
is the Crimson Army, intervention runs through Operation Crimson Snow, and
Nova Griffonia has SKVD and Supreme Soviet follow-up paths. The political game
also carries on past the opening election with mid-game Party Congresses in
1011 and 1015 and a 22-focus second-stage tree for Vasiliy. Altidiya, Sinister
and Dark Wing are playable, but their paths are still fairly thin for now.

## How it fits together

The submod sits on top of Equestria at War without using `replace_path`. It
only shadows a handful of same-name Stalliongrad files — the focus tree,
on_actions, decisions, ideas, localisation and AI strategy plans — so the rest
of EaW is left alone. Localisation overrides for keys EaW already uses live in
`localisation/replace/english/`, which loads after EaW and takes priority.

All four of EaW's leaders are still around: Altidiya Revoltsova (Cultural
Revolution), Vasiliy Wheatin (Socialism in One Country), Sinister Serov
(Permanent Revolution) and Dark Wing (Pact with the Sun). EaW's old event that
retired Altidiya after a few years no longer fires.

## What's in M1

### The Party Line

Before you can campaign for anyone, you have to pick a side with a Commit
decision. That unlocks the campaign decision for your chosen line only, and
campaigning has a 20-day cooldown. The Party Line decision tab includes a
custom support-analysis panel showing each candidate's percentage, the current
balance, the 25% threshold for the Congress and whether you're committed yet.
While you're campaigning, timed events let the other candidates build support
of their own.

Once the opening Congress is over, you can Empower the SKVD and either convict
or marginalize the three defeated rivals. Resolving all three gives Stalliongrad
the Party United spirit.

### Mid-game Party Congresses

A second Party Congress opens in 1011 and a third in 1015. Each one resets the
balance around the sitting General Secretary (40% to their line, 20% to each
rival), and the rival delegations campaign every month while it's running. You
can declare support for any candidate and campaign for the one you want, or
convene the Congress early; otherwise it settles after 180 days.

If the sitting leader's line wins, they stay in charge. If a rival wins while
you're still backing the sitting leader by fewer than 10 points, the leader
stays but adopts the winner's party programme and the balance shifts. Lose by
10 points or more — or have a different candidate win while you're backing a
rival — and the winner actually replaces the leader. All four leaders can win
or lose these Congresses, using the existing portraits, leaders and ideologies
(Sinister keeps his `STG_SIN` cosmetic tag), and the winner's branch and
second-stage tree becomes visible.

### Vasiliy's Second Five-Year Plan

Once the first mid-game Congress wraps up, Vasiliy gets a 22-focus second act
below his existing branch. It's split into four rough groups:

- **Economic planning:** Great Construction, Socialist Accumulation, Technical
  Intelligentsia, Reformed Gosplan and Second Plan Triumphant.
- **Party and constitution:** Party Monolith, Cadre Policy, Supreme Soviet,
  Stalliongrad Constitution, General Secretary's Cult and Old Guard's
  Retirement.
- **Society and security:** SKVD Shield, Socialist Legality, Friendship of the
  Peoples, Church and Revolution, New Soviet Pony and Party Press.
- **Socialism in One Country:** Nova Griffonian Legacy, Prepare for the Storm
  and The Red Sun Shines On.

Each focus grants a new national spirit. Second-stage trees for Altidiya,
Sinister and Dark Wing haven't been written yet; they're pencilled in for the
next big pass.

### Industry, the Palace and the famine

The old Palace of the Soviets chain is still there and now feeds into the new
tree. The two weak Palace sub-focuses are gone. Finishing the Palace gives you
the Palace of the Soviets spirit with industrial, political power and stability
buffs.

The famine is still a real problem at the start. EaW's `severe_famine` stages
remain, and you deal with them through relief decisions, collectivisation,
Gosplan's agricultural project and the food and humanitarian focuses. Heavy
industrialization slows recovery down (one stage per two advances), while
agrarian reform speeds it up (two stages per advance). Once the last stage is
gone Stalliongrad is marked famine-free and the "End the Food Problem" /
"Bread and Boots" content opens up.

Vasiliy's industry tree has two main roads. Heavy industrialization gives
factory output and construction speed but costs stability and political power
gain; its military industry subtree turns civilian factories into a lot of
military factories and some dockyards, and the last heavy-industry focus gives
back the stability and political power gain and then some. Agrarian reform
gives stability, political power gain and more civilian factories, with only a
small military industry and a weaker industrial base overall. The tree is laid
out as three side-by-side branches so the connectors don't run through other
focuses.

### The Crimson Army

Stalliongrad's army is called the Crimson Army now, including in EaW's existing
references. The centre of the ground tree starts with **"The Crimson Army, the
Strongest in the World!"** and hands out general army buffs. It continues into
a five-focus command trunk (officers, commissars, supply corps, the people in
arms and **"The Crimson Army Bows to No One!"**) that only unlocks after the
Nova Griffonian civil war has ended, plus deeper sub-branches for infantry,
tanks and combined arms.

If Stalliongrad loses the Nova Griffonian civil war, the whole centre branch
switches to a reclamation tree that clears the maluses, purges defeatists,
rebuilds arsenals and training grounds, and ends by restoring and improving the
army's buffs. On either side:

- The left branch opens with **"Give the Stage to Masha"** (Masha Norushkina):
  infantry, special forces, artillery and cheaper infantry/artillery/support
  equipment, with a choice between Mass Assault and Superior Firepower.
- The right branch opens with **"Give the Stage to Veronika"** (Veronika
  Kransova): cheaper tanks and mechanized equipment, armour attack and defence,
  lower supply usage, and a choice between Mobile Warfare and Grand Battleplan.
- The Balanced branch is the third mutually exclusive option, gets combined
  arms content and Grand Battleplan only.

"The Crimson Army, Unbroken!" at the end of the centre trunk now waits until the
SKVD government has won the Nova Griffonian civil war. The research chain under
the Materialist Manifesto has also been shortened so every focus on it takes 42
days.

The navy splits into a large-fleet path (Battleship or Carrier doctrine) and a
submarine path, with dockyards and dockyard output along the way. The air tree
is a general package of air buffs for now; it'll get fleshed out in a later
update. Changing any branch or doctrine flag refreshes the focus layout
immediately.

There's also a **The Crimson Army** decision category with repeatable Field
Exercises, Live-Fire Drills and Armoured Manoeuvres (25 political power, 30-day
cooldown, experience and a 90-day drill spirit), plus an Army Modernization
Programme (50 political power, 120-day cooldown, experience and a 180-day
modernisation spirit with production-cost discounts).

### Nova Griffonia and Operation Crimson Snow

The Nova Griffonian Question focus takes one week and only appears once the
Nova Griffonian civil war starts. When the socialist republicans drop below 50%
capitulation progress, the **Operation Crimson Snow** decision shows up. It
gives Stalliongrad three choices:

- If you claimed land earlier, annex it, puppet the socialist republicans and
  join the war against the Junta.
- If you didn't claim anything, join the war without any extra reward.
- Sit it out.

Intervening turns the republican government into the **SKVD State** under
**Danilka** (he has his own leader portrait and the Prince of Terror trait) and
gives them a small civil-war focus tree that trades stability for wartime
buffs. If the SKVD wins, two focuses appear under The Nova Griffonian Question:
**Keep the SKVD Administration** or **Install the Nova Griffonian Supreme
Soviet** (which reuses Stalliongrad's Supreme Soviet portrait).

The SKVD post-war tree is small for now: purges, developing Nova Griffonian
chromium and oil, resource rights for Stalliongrad and a short military branch.
The Supreme Soviet path gets **A Nation in Ruin**, a nasty set of penalties to
construction speed, stability, consumer goods and factory output, plus a
ten-focus reconstruction tree that chips away at it until the country is back
on its feet.

If the socialists capitulate after Stalliongrad intervenes, Stalliongrad
white-peaces with the Junta, gives back the annexed land and picks up **A Proud
Army Humiliated** — stability and war support penalties and debuffs to army
stats — which can be removed through the Crimson Army's reclamation focuses.

### The Great War

When the Changeling Lands declare war on Equestria, a new Great War branch
appears on the right of the focus tree. It opens with **The Great War Has Begun**
and then lets you pick one of three routes:

- **Stand with Equestria:** send Equestria infantry, support and artillery
  equipment, give it a small core-defence spirit, and then join the war on its
  side in exchange for Equestria handing over the disputed borderlands.
- **Stalliongrad Stands Apart:** boost Stalliongrad's war production, stockpile
  equipment for the Crimson Army, and unlock **Operation Setting Sun** (war with
  Equestria) and **Operation Northern Storm** (war with the Changeling Lands) in
  The Great War decision tab. Neither decision is required, and you can take
  either one or both; each gives a 180-day attack and movement speed buff.
- **A Deal with the Changelings:** sabotage Equestrian supply lines and railways,
  then negotiate a partition of northeast Equestria with Queen Chrysalis's court.
  The negotiations are an event chain with three levels of territorial demand;
  demanding more lowers the chance that the Changelings accept. If they refuse,
  a decision can reopen talks, and once a deal is agreed the **The Partition of
  Equestria** focus declares war on Equestria and transfers the agreed states to
  Stalliongrad. This route is only available if the SKVD administration in Nova
  Griffonia was kept after the civil war (and not replaced by the Supreme Soviet).

### Odds and ends

- Stalliongrad's elections are switched off at the start, so EaW's old election
  cycle can't fire later after the opening election has already happened.
- All new focus icons are existing EaW or vanilla sprites, and all new national
  spirit pictures reuse EaW's Stalliongrad idea art. Anything that isn't
  original EaW art is a placeholder.
- Legacy focus IDs that EaW's events, ideas, decisions, AI and other countries
  still point at (`vasya_leader`, `darkwing_leader`, `elections`,
  `rocket_technology`, `STG_colleges_and_universities`, and so on) are kept.

## Installation

The submod is not on the Steam Workshop; install it as a local mod by copying
the files into your Hearts of Iron IV `mod` folder.

1. Open your Hearts of Iron IV user mod folder:
   - `Documents\Paradox Interactive\Hearts of Iron IV\mod`
   - If you use OneDrive, it may be under
     `OneDrive\Documents\Paradox Interactive\Hearts of Iron IV\mod`

   Create the `mod` folder if it does not exist.
2. Copy **both** of these from the root of this repository into that `mod`
   folder:
   - `red_sun_shining_on_stalliongrad.mod`
   - the `red_sun_shining_on_stalliongrad` folder

   Your `mod` folder should end up with
   `mod\red_sun_shining_on_stalliongrad.mod` and
   `mod\red_sun_shining_on_stalliongrad\descriptor.mod`.
3. Open the HOI4 launcher, create or edit a playset, and enable
   **Equestria at War** first, then **Red Sun Shining on Stalliongrad** below it
   (the submod declares EaW as a dependency).
4. Start a new game as Stalliongrad.

To update, delete the copied `red_sun_shining_on_stalliongrad` folder and
`.mod` file and copy the new versions from the repository.

## Where everything lives

- `common/national_focus/STG.txt` — the 193-focus Stalliongrad tree. Vasiliy's
  economy and research sit in the middle, Altidiya is on the left with
  education/research between them, Sinister and Dark Wing are on the right,
  foreign policy is below, the Great War branch is on the far right, and the
  army, navy and air trees are detached underneath. `allow_branch` hides paths
  you haven't picked, switches the Crimson Army centre to the reclamation tree
  after a defeat, reveals the post-civil-war Nova Griffonian focuses, and uses
  `mark_focus_tree_layout_dirty = yes` so the layout updates without a reload.
- `common/national_focus/rss_nova_griffonia.txt` — the SKVD civil-war tree,
  the SKVD post-war tree and the Nova Griffonian Supreme Soviet reconstruction
  tree.
- `common/scripted_effects/rss_effects.txt` — Party Line shifts, commits and
  normalisation, opposition cleanup, famine progress, Gosplan progress,
  mid-game Congress setup, campaigns, winner checks, leader replacement and
  programme adoption, and the SKVD handovers.
- `common/scripted_localisation/rss_scripted_localisation.txt`,
  `common/scripted_guis/rss_party_line_gui.txt` and
  `interface/rss_party_line_gui.gui` — the Party Line balance readouts and the
  custom support-analysis panel in the decision tab.
- `common/decisions/rss_decisions.txt` — 40 decisions, in six categories.
- `common/decisions/categories/rss_decision_categories.txt` — the six
  decision categories.
- `common/ideas/zzz_RSS_ideas.txt` — 150 new national spirits.
- `events/rss_events.txt` — 33 events in the `rss` namespace: the intro,
  Palace, Party Congress, leader ascension, Gosplan, Operation Crimson Snow
  (`rss.70`), Nova Griffonian humiliation/victory (`rss.71`/`rss.72`),
  famine-over, the monthly rival-campaign events (`rss.80`–`rss.83`), the
  mid-game Congress chain (`rss.100`–`rss.107`) and the Great War outbreak and
  partition negotiation chain (`rss.120`–`rss.123`, `rss.200`).
- `common/characters/GRF.txt`, `interface/rss_portraits.gfx` and
  `history/countries/GRF - Griffon.txt` — shadow of EaW's Nova Griffonian
  characters, adding the `skvd_state` leader roles for Danilka and the Nova
  Griffonian Supreme Soviet with placeholder portraits.
- `events/Stalliongrad.txt` — shadow of EaW's Stalliongrad events with the old
  automatic Altidiya retirement event (`stalliongrad.94`) disabled.
- `common/ideologies/00_ideologies.txt` and
  `common/scripted_localisation/EAW_subideology_display_scripted_localisation.txt`
  — shadows of EaW's files adding the `skvd_state` subideology.
- `common/on_actions/rss_on_actions.txt` — Great War outbreak detection (war
  declaration, war entry and monthly fallback), famine watcher, rival campaigns,
  mid-game Congress scheduling, Nova Griffonian capitulation/victory detection
  and monthly safety nets.
- `common/decisions/STG_decisions.txt` — shadow of EaW's Stalliongrad decisions
  with the Palace final decision wired to `rss.30` and a stale `purge` focus
  reference swapped for `rss_party_congress`.
- `common/on_actions/eaw_STG_on_actions.txt` — shadow of EaW's Stalliongrad
  on_actions: the old startup election chain and Altidiya's death are removed,
  the new `rss` intro events are fired, and the peace/faction/government/
  peace-conference hooks are kept.
- `common/ai_strategy_plans/STG_*.txt` — historical (Vasiliy heavy industry)
  and alternate (Sinister and Dark Wing) AI plans pointed at the new focus IDs.
- `localisation/english/rss_l_english.yml` — all the new localisation keys.
- `localisation/replace/english/rss_overrides_l_english.yml` — overrides for
  legacy EaW Stalliongrad text (including references to the old Red Army).

## Tools

Three PowerShell scripts live in `tools\`:

- `validate_mod.ps1` — quick static check before a playtest. It checks the
  descriptors, that `replace_path` isn't used, brace balance, ASCII script
  files, localisation BOM/syntax, focus IDs and coordinates, icons, and every
  reference between events, ideas, decisions, scripted effects and AI plans.
  Exit code 0 means it all passed.
- `smoke_test.ps1` — loads the game in a throwaway user directory under
  `%TEMP%` with EaW and this submod enabled, then checks the logs to make sure
  both mods loaded and our files parsed. It closes the game when it's done and
  doesn't touch your normal playset.
- `install.ps1` — optional helper that does the copying in the Installation
  section for you.

## Known issues and placeholders

- Altidiya, Sinister and Dark Wing don't have second-stage trees yet. Mid-game
  Congresses can still put any of the four leaders in charge.
- The air tree is mostly a placeholder buff package at the moment.
- No custom focus icons have been drawn yet; everything reuses EaW or vanilla
  sprites, and new national spirit art reuses EaW's Stalliongrad idea pictures.
- A few old EaW Stalliongrad events and decisions that the new on_actions don't
  fire are still sitting in the files. They're inert unless something triggers
  them, and older flavour events like the T-20 tank event still work as before.
- The old automatic Altidiya retirement event is explicitly disabled in the
  shadowed `events/Stalliongrad.txt`.

## Roadmap

- **M2:** full focus branches and second-stage trees for Sinister, Altidiya and
  Dark Wing, plus more foreign policy, military content, famine and Palace
  events.
- **M3:** polish, balance and compatibility passes, and original art where it's
  actually needed.

Thanks to the Equestria at War team for the original Stalliongrad content, art
and of course the mod itself.
