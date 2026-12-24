<img src="assets/icon.svg" width="64" height="64" alt="">

# Red Sun Shining on Stalliongrad

A submod for **Equestria at War** (Hearts of Iron IV 1.20.x) that reworks
**Stalliongrad** while the official EaW rework remains unfinished.

> **Status: M1 (playtest feedback revision).** The focus tree has been compacted
> and reorganized, the Party Line has a custom support-analysis screen, commit
> and post-election opposition mechanics, the Nova Griffonia intervention works
> from the 50% socialist capitulation mark, and Vasiliy has separate heavy
> industrialization and agrarian paths plus new army, navy and air branches.
> Altidiya, Sinister and Dark Wing remain lighter placeholder paths for now.

## Features

- **Layer, don't wipe.** The submod depends on `Equestria at War` and never uses
  `replace_path`. It only shadows a handful of same-name files (Stalliongrad's
  focus tree, on_actions, decisions, ideas/localisation additions and AI
  strategy plans) so EaW's other content stays intact. Legacy EaW localisation
  keys we override live in `localisation/replace/english/`, which takes priority
  over EaW.
- **All four leaders remain:** Altidiya Revoltsova (Cultural Revolution),
  Vasiliy Wheatin (Socialism in One Country), Sinister Serov (Permanent
  Revolution) and Dark Wing (Pact with the Sun). EaW's event that killed off
  Altidiya after three years is no longer fired.
- **The Party Line.** You must first **choose one party line** with a Commit
  decision; that unlocks only that line's campaign decision. Campaign decisions
  have a **20-day cooldown** and shift support between the four lines. The Party
  Line decision tab embeds a **custom support-analysis panel** showing every
  candidate's percentage, the current balance, the 25% Congress threshold and
  your chosen-line status. While you campaign before the Congress, **timed
  events** let the other candidates build support of their own. The Congress
  event respects your choice. After the Congress, you can **Empower the SKVD**
  and either **convict** (using the SKVD) or **marginalize** each defeated rival;
  resolving all three opposition leaders grants the **Party United** spirit.
- **The Palace of the Soviets.** The old Palace construction chain is kept and
  integrated into the new tree. The two weak Palace sub-focuses were removed.
  Completing the Palace grants the **Palace of the Soviets** national spirit
  with industrial, political power and stability buffs.
- **The famine remains — and can be ended.** EaW's `severe_famine` stages are
  still in place at start. Famine relief decisions, collectivisation, Gosplan's
  agricultural project and food/humanitarian focuses advance the chain towards
  removal. **Heavy industrialization slows famine recovery** (one stage per two
  advances); **agrarian reform speeds it up** (two stages per advance). Once
  the last stage is gone, Stalliongrad is marked famine-free and the "End the
  Food Problem" / "Bread and Boots" content unlocks.
- **Two Vasiliy industrial paths.** Heavy industrialization boosts factory
  output and construction but lowers stability and political power gain; its
  military industry converts civilian factories into many military factories
  and dockyards, and the final heavy-industry focus restores and improves
  stability and political power gain. Agrarian reform gives stability and
  political power gain, more civilian factories, and only a small military
  industry, but a weaker overall industrial base. The industry tree is laid out
  as three side-by-side branches (heavy industry, military industry and
  agrarian reform) so no connector has to run through another path.
- **New military tree.** Ground forces split into Infantry (infantry/artillery
  buffs, higher experience loss; Mass Assault or Superior Firepower), Tanks
  (tank production cost, armour attack/defence, lower supply usage; Mobile
  Warfare or Grand Battleplan) and Balanced (weaker mixed buffs, Grand
  Battleplan only). The navy splits into a large-fleet path (Battleship or
  Carrier doctrine) and a submarine path, with dockyards and dockyard output.
  The air force branch provides general air buffs for future expansion.
- **Nova Griffonia.** The Nova Griffonian interaction focus takes only one
  week and only unlocks when the Nova Griffonian civil war begins. Once the
  socialist republicans fall
  below 50% capitulation progress, a decision event lets Stalliongrad:
  - annex any land it previously claimed, puppet the socialist republicans and
    join the war against the Junta if it claimed land;
  - join the war with no other gain if it claimed no land; or
  - decline to intervene.
- **Reused art.** All focus icons are existing EaW or vanilla HOI4 sprites and
  all new national spirit pictures reuse EaW Stalliongrad idea art. Anything
  that is not original EaW art is treated as a placeholder.
- **Legacy IDs kept.** Focus IDs referenced by EaW's events, ideas, decisions,
  AI and other countries (`vasya_leader`, `darkwing_leader`, `elections`,
  `rocket_technology`, `STG_colleges_and_universities`, etc.) are preserved.

## Installation

The submod is not on the Steam Workshop; install it as a local mod.

1. Run the installer from the repository root:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tools\install.ps1
   ```

   This copies `red_sun_shining_on_stalliongrad` into your HOI4 `mod` folder.
   It does **not** touch your playsets or `dlc_load.json`.
2. Open the HOI4 launcher, create or edit a playset, and enable
   **Equestria at War** first, then **Red Sun Shining on Stalliongrad** below it
   (the submod declares EaW as a dependency).
3. Start a new game as Stalliongrad.

## What's in the rework

### Focus tree (`common/national_focus/STG.txt`)

111 focuses, tree `id = stalliongrad`, centred on Vasiliy's economy and
research: Altidiya's path is on the left, education and research sit between
her and Vasiliy, Sinister and Dark Wing are on the right, foreign policy is
below them, and the new military tree is detached into three separate army,
navy and air sections underneath. `allow_branch` hides the unchosen candidate
paths once the Party Congress picks a leader (with an immediate focus-tree
refresh), hides the unchosen industrial path once heavy/agrarian is chosen, and
keeps the tree uncluttered.

- **Opening:** The Palace of the Soviets, Party Line, Party Congress, Pioneer
  Movement, shared education/militarised schools and the new military plan.
- **Party Congress:** four mutually exclusive leader focuses gated by the
  Party Congress outcome.
- **Vasiliy Wheatin:** Five-Year Plan and Gosplan; Manifesto of Materialism;
  a sequential research chain (radar, Peterhoof Academy, Konzan Research
  Facility, electrification, Technological Revolution, rocketry, nuclear
  research); three side-by-side industry branches — **Heavy Industrialization**
  (steel, oil, aluminium, synthetic fuel and northern infrastructure),
  **Military Industry** (heavy or agrarian defence works depending on the path
  chosen) and **Agrarian Reform** (collectivisation, tractor stations, granaries,
  abundance and rural defence workshops); food problem and consumer goods; the
  full foreign policy branch.
- **New army tree:** army reorganization, then Infantry / Tanks / Balanced
  branches with their doctrine sub-options and military factory rewards.
- **New navy tree:** naval expansion, large fleet (Battleship or Carrier) vs
  submarines, dockyard rewards and dockyard output.
- **New air tree:** air force expansion, air superiority, Stallion Falcons and
  Red Sky Project.
- **Altidiya / Dark Wing / Sinister:** reworked opening and path focuses
  (placeholder-level for M1), with legacy focus IDs preserved so external EaW
  references still resolve.

### Systems

- `common/scripted_effects/rss_effects.txt` — Party Line shifts, commits and
  normalisation, opposition-resolution check, famine advance (path-aware) and
  Gosplan progress.
- `common/scripted_localisation/rss_scripted_localisation.txt` — dynamic Party
  Line balance and commitment readouts.
- `common/scripted_guis/rss_party_line_gui.txt` + `interface/rss_party_line_gui.gui`
  — the custom Party Line support-analysis panel embedded in the decision tab.
- `common/decisions/rss_decisions.txt` — 24 decisions: Party Line campaigns
  (20-day cooldown), commits, SKVD/opposition decisions, famine relief, Gosplan
  projects and the Nova Griffonia intervention decision.
- `common/decisions/categories/rss_decision_categories.txt` — four categories.
- `common/ideas/zzz_RSS_ideas.txt` — 47 new national spirits (palace, party,
  paths, army, navy, air, foreign policy).
- `events/rss_events.txt` — 18 events in namespace `rss`: intro, Palace,
  Party Congress, leader ascension, Gosplan, Nova Griffonia intervention
  (`rss.70`), famine-over and the four monthly rival-campaign events
  (`rss.80`-`rss.83`).
- `common/decisions/STG_decisions.txt` — shadow of EaW's Stalliongrad decisions
  with the Palace final decision wired to `rss.30` and a stale `purge` focus
  reference replaced with `rss_party_congress`.
- `common/on_actions/eaw_STG_on_actions.txt` — shadow of EaW's Stalliongrad
  on_actions: the old startup election event chain and Altidiya's death are
  removed; the new `rss` intro events are fired; peace/faction/government/
  peace-conference hooks are kept.
- `common/ai_strategy_plans/STG_*.txt` — historical (Vasiliy heavy industry) and
  alternate (Sinister and Dark Wing) AI plans retargeted to the new focus IDs.

### Localisation

- `localisation/english/rss_l_english.yml` — all new keys (UTF-8 with BOM).
- `localisation/replace/english/rss_overrides_l_english.yml` — overrides for
  legacy EaW Stalliongrad keys; the `replace` folder takes priority over EaW.

## Tooling

- `tools\validate_mod.ps1` — static validator (descriptors, no `replace_path`,
  brace balance, ASCII script files, localisation BOM/syntax including the
  override file, focus IDs, coordinates, icons, event/idea/decision/scripted-
  effect references, modifier names, AI plans, scripted GUI window). Exit code 0
  means all checks pass.
- `tools\smoke_test.ps1` — isolated in-game load test. Creates a temporary
  HOI4 user directory under `%TEMP%`, enables EaW + this submod, launches
  `hoi4.exe`, confirms both mods loaded and our files were parsed, then stops
  the game and prints the logs. Does not touch your normal playset.
- `tools\install.ps1` — copies the submod into your HOI4 `mod` folder.

## Known limitations / placeholders

- Altidiya, Sinister and Dark Wing paths are not yet full reworks.
- The air force tree is intentionally a general buff package to be expanded in
  a later update.
- All new focus icons reuse existing EaW or vanilla sprites; no custom focus
  art has been generated yet.
- New national spirit art reuses EaW Stalliongrad idea pictures.
- Some old EaW Stalliongrad events/decisions not fired by the new on_actions
  remain in the game files (they are inert unless triggered externally), and
  old EaW flavour events such as the T-20 tank event are still used.

## Roadmap

- **M2:** full focus branches for Sinister, Altidiya and Dark Wing; expanded
  foreign policy and military content; more famine and Palace events.
- **M3:** polish, balance, compatibility checks against other EaW submods, and
  optional original art where needed.
