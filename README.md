<img src="assets/icon.svg" width="64" height="64" alt="">

# Red Sun Shining on Stalliongrad

A submod for **Equestria at War** (Hearts of Iron IV 1.20.x) that reworks
**Stalliongrad** while the official EaW rework remains unfinished.

> **Status: M1 (Operation Crimson Snow / Crimson Army update).** The focus tree
> has been compacted and reorganized, the Party Line has a custom support-analysis
> screen, commit and post-election opposition mechanics, and the Nova Griffonia
> intervention works from the 50% socialist capitulation mark. The Stalliongrad
> army is now the **Crimson Army**, intervention is launched through **Operation
> Crimson Snow**, and the Nova Griffonia civil war has full SKVD and Supreme Soviet
> follow-up paths. The political game now continues past the first election with
> **mid-game Party Congresses** (1011 and 1015) and a full **Vasiliy second-stage
> tree**, the Second Five-Year Plan. Altidiya, Sinister and Dark Wing remain
> lighter placeholder paths for now.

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
- **Mid-game Party Congresses.** A second Party Congress opens in **1011** and a
  third in **1015**. Each resets the balance around the sitting General
  Secretary (40% to their line, 20% to each rival), then rival delegations
  campaign every month. During the Congress you can **declare support** for any
  candidate and **campaign** for the one you back, or **convene the Congress**
  early; otherwise it resolves after 180 days. If the sitting leader's line wins,
  they stay. If a rival wins while you still back the sitting leader by a
  **narrow margin (under 10 points)**, the leader stays but adopts the winner's
  **party programme** and faction balance shifts. If the sitting leader loses by
  **10 points or more**, or a different candidate wins while you are backing
  another line, the winner **replaces the leader** using the existing leaders,
  portraits and ideologies (including Sinister's `STG_SIN` cosmetic tag) and
  their branch and second-stage tree becomes visible. All four leaders can win
  or lose these Congresses.
- **Vasiliy's second stage — The Second Five-Year Plan.** Once the first
  mid-game Congress has concluded, Vasiliy unlocks a 22-focus second-act tree
  below his existing branch: economic planning (Great Construction, Socialist
  Accumulation, Technical Intelligentsia, Reformed Gosplan, Second Plan
  Triumphant), party and constitution (Party Monolith, Cadre Policy, Supreme
  Soviet, Stalliongrad Constitution, General Secretary's Cult, Old Guard's
  Retirement), society and security (SKVD Shield, Socialist Legality, Friendship
  of the Peoples, Church and Revolution, New Soviet Pony, Party Press) and
  Socialism in One Country (Nova Griffonian Legacy, Prepare for the Storm, The
  Red Sun Shines On). Each focus grants a new national spirit. Second-stage
  trees for Altidiya, Sinister and Dark Wing are intentionally left for the next
  major pass.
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
- **New military tree.** The Stalliongrad army has been renamed the **Crimson
  Army** throughout (including EaW's existing references). The ground tree's
  centre branch opens with **"The Crimson Army, the Strongest in the World!"**
  and gives general army buffs. It has been expanded with a five-focus command
  trunk (officers, commissars, supply corps, the people in arms and **"The
  Crimson Army Bows to No One!"**), which unlocks only after the Nova Griffonian
  civil war has ended, plus deeper sub-branches for the infantry,
  tank and combined-arms paths. If Stalliongrad loses the Nova Griffonian civil
  war, the entire centre branch switches to an expanded **reclamation tree**
  that removes the maluses, purges defeatists, rebuilds arsenals and training
  grounds, and ends by restoring and improving the army's buffs. The left
  branch opens with **"Give the Stage to Masha"** (Infantry, special forces,
  artillery, and cheaper infantry/artillery/support equipment; Mass Assault or
  Superior Firepower). The right branch opens with **"Give the Stage to
  Veronika"** (Tanks and mechanized equipment cheaper, armour attack/defence,
  lower supply usage; Mobile Warfare or Grand Battleplan). The Balanced branch
  remains as the third mutually exclusive option (Grand Battleplan only, now
  with a combined-arms expansion). The navy splits into a large-fleet path
  (Battleship or Carrier doctrine) and a submarine path, with dockyards and
  dockyard output. The air force branch provides general air buffs for future
  expansion. Setting any branch/doctrine flag now immediately refreshes the
  focus layout.
- **Repeatable Crimson Army decisions.** A new **The Crimson Army** decision
  category provides repeatable **Field Exercises**, **Live-Fire Drills** and
  **Armoured Manoeuvres** (25 political power, 30-day cooldown, experience and
  a 90-day timed drill spirit) plus an **Army Modernization Programme**
  (50 political power, 120-day cooldown, experience and a 180-day timed
  modernisation spirit with production-cost discounts).
- **Operation Crimson Snow and Nova Griffonia.** The Nova Griffonian interaction
  focus takes one week and only unlocks when the Nova Griffonian civil war
  begins. Once the socialist republicans fall below 50% capitulation progress,
  the **Operation Crimson Snow** decision lets Stalliongrad:
  - annex any land it previously claimed, puppet the socialist republicans and
    join the war against the Junta if it claimed land;
  - join the war with no other gain if it claimed no land; or
  - decline to intervene.
  If Stalliongrad intervenes, the republican government becomes the **SKVD
  State** under **Danilka** (with his own leader portrait and the Prince of
  Terror trait) and switches to a small civil-war focus tree that grants
  buffs at the cost of stability. If the SKVD wins, two focuses appear under
  **The Nova Griffonian Question**: **Keep the SKVD Administration** or
  **Install the Nova Griffonian Supreme Soviet** (reusing Stalliongrad's
  Supreme Soviet portrait). The SKVD post-war tree conducts purges, develops
  Nova Griffonian chromium and oil and gives Stalliongrad resource rights, and
  has a small military branch. The Supreme Soviet path gets **A Nation in Ruin**
  — devastating penalties to construction speed, stability, consumer goods and
  factory output — and a ten-focus reconstruction tree that gradually amends
  the spirit until the nation is rebuilt. If the socialists capitulate after
  Stalliongrad intervenes, Stalliongrad white-peaces with the Junta, returns the
  annexed territory, gains **A Proud Army Humiliated** (stability, heavy war
  support and army-stat penalties) and can remove it through the Crimson Army's
  reclamation focuses.
- **Elections fixed.** Stalliongrad's elections are disabled at start so the
  vanilla/EaW election cycle can no longer trigger later after the opening
  election has concluded.
- **Reused art.** All focus icons are existing EaW or vanilla HOI4 sprites and
  all new national spirit pictures reuse EaW Stalliongrad idea art. Anything
  that is not original EaW art is treated as a placeholder.
- **Legacy IDs kept.** Focus IDs referenced by EaW's events, ideas, decisions,
  AI and other countries (`vasya_leader`, `darkwing_leader`, `elections`,
  `rocket_technology`, `STG_colleges_and_universities`, etc.) are preserved.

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

## What's in the rework

### Focus tree (`common/national_focus/STG.txt`)

179 focuses, tree `id = stalliongrad`, centred on Vasiliy's economy and
research: Altidiya's path is on the left, education and research sit between
her and Vasiliy, Sinister and Dark Wing are on the right, foreign policy is
below them, and the new military tree is detached into three separate army,
navy and air sections underneath. `allow_branch` hides the unchosen candidate
paths once the Party Congress picks a leader, hides the unchosen industrial
path once heavy/agrarian is chosen, switches the Crimson Army's centre branch
to the reclamation tree after a Nova Griffonian defeat, reveals the two
post-civil-war Nova Griffonian focuses, and keeps the tree uncluttered.
`mark_focus_tree_layout_dirty = yes` is now applied wherever an `allow_branch`
flag is set, so branches hide or appear immediately instead of after a reload.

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
- **Vasiliy second stage:** a 22-focus tree below `vasya_2` (unlocked after the
  first mid-game Congress) covering the Second Five-Year Plan, party and
  constitution, security and society, and Socialism in One Country.
- **New army tree:** Crimson Army pride centre trunk (expanded to "The
  Crimson Army Bows to No One!", gated after the Nova Griffonian civil war)
  with an expanded reclamation counterpart, then
  Infantry (Give the Stage to Masha, with Stalliongrad rifles, special forces
  and Mass Assault/Superior Firepower sub-branches), Tanks (Give the Stage to
  Veronika, with design bureaus, mechanized corps and Mobile
  Warfare/Grand Battleplan sub-branches) and Balanced (combined-arms
  expansion) paths.
- **New navy tree:** naval expansion, large fleet (Battleship or Carrier) vs
  submarines, dockyard rewards and dockyard output.
- **New air tree:** air force expansion, air superiority, Stallion Falcons and
  Red Sky Project.
- **Altidiya / Dark Wing / Sinister:** reworked opening and path focuses
  (placeholder-level for M1), with legacy focus IDs preserved so external EaW
  references still resolve.

### Systems

- `common/scripted_effects/rss_effects.txt` — Party Line shifts, commits and
  normalisation, opposition-resolution check, famine advance (path-aware),
  Gosplan progress, mid-game Congress setup/campaigns/winner determination and
  leader replacement/programme adoption, and the SKVD
  takeover/victory/Supreme Soviet transitions.
- `common/scripted_localisation/rss_scripted_localisation.txt` — dynamic Party
  Line balance and commitment readouts.
- `common/scripted_guis/rss_party_line_gui.txt` + `interface/rss_party_line_gui.gui`
  — the custom Party Line support-analysis panel embedded in the decision tab.
- `common/decisions/rss_decisions.txt` — 37 decisions: Party Line campaigns
  (20-day cooldown), commits, SKVD/opposition decisions, mid-game Congress
  declarations/campaigns and convening, famine relief, Gosplan projects,
  **Operation Crimson Snow** and the repeatable Crimson Army
  exercise/modernisation decisions.
- `common/decisions/categories/rss_decision_categories.txt` — five categories.
- `common/ideas/zzz_RSS_ideas.txt` — 145 new national spirits (palace, party,
  paths, expanded Crimson Army pride/branch/reclamation spirits, timed
  exercise/modernisation spirits, SKVD war/post-war, A Nation in Ruin stages,
  navy, air, foreign policy, the 22 Vasiliy second-stage spirits and four
  mid-game party programmes).
- `events/rss_events.txt` — 28 events in namespace `rss`: intro, Palace,
  Party Congress, leader ascension, Gosplan, Operation Crimson Snow (`rss.70`),
  Nova Griffonian humiliation/victory (`rss.71`/`rss.72`), famine-over, the
  four monthly rival-campaign events (`rss.80`-`rss.83`), and the mid-game
  Party Congress chain (`rss.100`-`rss.107`).
- `common/national_focus/rss_nova_griffonia.txt` — the SKVD civil-war tree, the
  SKVD post-war tree (purges, chromium/oil and resource rights, small military
  branch) and the Nova Griffonian Supreme Soviet reconstruction tree.
- `common/characters/GRF.txt`, `interface/rss_portraits.gfx` and
  `history/countries/GRF - Griffon.txt` — shadow of EaW's Nova Griffonian
  characters adding the `skvd_state` country-leader roles for Danilka and the
  Nova Griffonian Supreme Soviet, with placeholders reusing EaW art.
- `events/Stalliongrad.txt` — shadow of EaW's Stalliongrad events with the old
  automatic Altidiya retirement event (`stalliongrad.94`) disabled, so the
  legacy Supreme Soviet takeover and late election chain cannot fire.
- `common/ideologies/00_ideologies.txt` and
  `common/scripted_localisation/EAW_subideology_display_scripted_localisation.txt`
  — shadows of EaW's files adding the `skvd_state` subideology for the SKVD
  State.
- `common/on_actions/rss_on_actions.txt` — famine watcher, rival campaigns,
  mid-game Congress scheduling and monthly rival campaigning, Nova Griffonian
  capitulation/victory detection and monthly safety nets.
- `localisation/replace/english/rss_overrides_l_english.yml` — also overrides
  existing EaW text that referred to Stalliongrad's Red Army.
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
- `tools\install.ps1` — optional helper that automates copying the submod into
  your HOI4 `mod` folder.

## Known limitations / placeholders

- Altidiya, Sinister and Dark Wing paths are not yet full reworks and do not
  yet have second-stage trees of their own; Vasiliy's second stage is
  implemented. Mid-game Congresses can still replace the leader with any of the
  four.
- The air force tree is intentionally a general buff package to be expanded in
  a later update.
- All new focus icons reuse existing EaW or vanilla sprites; no custom focus
  art has been generated yet.
- New national spirit art reuses EaW Stalliongrad idea pictures.
- Some old EaW Stalliongrad events/decisions not fired by the new on_actions
  remain in the game files (they are inert unless triggered externally), and
  old EaW flavour events such as the T-20 tank event are still used. The old
  automatic Altidiya retirement event is explicitly disabled in the shadowed
  `events/Stalliongrad.txt`.

## Roadmap

- **M2:** full focus branches and second-stage trees for Sinister, Altidiya and
  Dark Wing; expanded foreign policy and military content; more famine and
  Palace events.
- **M3:** polish, balance, compatibility checks against other EaW submods, and
  optional original art where needed.
