# Mabuo Aop Core Chamber V2 Design

## Purpose

The Aop page should become the emotional and game-progression home base of Mabuo.

It is not a generic avatar profile page. It is **Aop Core Chamber**: the place where Paolo sees the companion who moves through the app with him, grows from real-life actions, unlocks new behaviors, and makes invisible compounding visible.

Aop is primarily a fun game character companion being upgraded. The same Aop shown in the Core Chamber is the Aop that accompanies Paolo across Today, Train, Fuel, and Stats.

## Product Identity

The page identity is **Aop Core Chamber**.

The vibe should feel like a futuristic character chamber and loadout room:

- aurora glass
- dark indigo/violet atmosphere
- soft glow
- lab/loadout-room surfaces
- clean RPG companion progression
- playful but still premium

The page should feel fun, not clinical. Aop is a character Paolo upgrades, not a literal body copy or a medical visualization.

## Header Rule

No final Mabuo page should rely on boring text-only headers.

The Aop header should feel like a chamber activation surface with visual feedback, character motion, stat pulses, chamber lights, growth charts, or unlock signals. MVP can use stable text, but the product direction is visual-first.

## Main Page: Aop Core Chamber

The default Aop page opens to the Core Chamber.

The top experience should seamlessly combine:

- large Aop showcase
- current progression state
- evolution path
- growth trajectory
- next unlock
- operator skill status

The page should not separate "look at character" from "see progression." The character is the progression.

## Core Chamber Hero

The Core Chamber hero should include:

- large Aop display
- current form
- current rank
- rebuilt percentage
- evolution path
- next unlock preview
- stat nodes
- consistency/growth trajectory line chart
- recent activity proof context

Example labels:

- `Comeback Mode`
- `Rank D`
- `18% rebuilt`
- `Next unlock: Fuel Scout`

The hero should make it clear that Aop evolves because Paolo puts in real work.

## Evolution Path

The Aop evolution path should show the broad comeback arc:

1. Comeback
2. Training
3. Locked-In
4. Pro

The current form should be highlighted. Future forms can be faint, locked, or partially revealed.

The path should be aspirational without pretending transformation happened before the data supports it.

## Stat Nodes

The Core Chamber should show the major Mabuo growth lanes as stat nodes:

- Strength
- Engine
- Fuel
- Recovery
- Discipline

These nodes should connect Aop's growth to actual app behavior. They can pulse or highlight when recent actions affect them.

## Growth Trajectory

The Core Chamber should include a consistency/growth trajectory line chart.

The chart should reflect real activity from the past week or recent weeks. It should show both consistency and inconsistency honestly.

The chart is not meant to shame. It should say:

- where the signal rose
- where the signal dropped
- where the rebuild is trending

This chart gives Aop a living relationship to Paolo's real behavior.

## Activity Proof Context

In addition to the line chart, the Core Chamber can show compact activity proof:

- workouts completed
- meals logged
- recovery check-ins
- streak changes
- recent XP gains
- recent unlocks

This should stay compact in the Core Chamber. Deeper accountability lives in Stats.

## Aop Across The App

Upgrades earned in the Aop page should affect how Aop appears and behaves across the whole app.

Aop upgrades can change:

- visual appearance
- equipped gear
- aura effects
- title
- idle/walk/celebration animations
- operator behaviors
- reminder style
- app-specific reactions

Examples:

- Unlock `Fuel Scout` and Aop becomes more useful during Fuel OS.
- Unlock `Training Spotter` and Aop can react during workouts.
- Unlock `Recovery Guard` and Aop can warn when recovery risk is high.
- Unlock `Screen Walker` and Aop can move more naturally around the UI edges.
- Unlock `Teleport` and Aop can transport to relevant UI zones.

The design principle is:

**The Aop Paolo upgrades in the Core Chamber is the same Aop that lives around the rest of Mabuo.**

## Operator Skills

Operator Skills are functional unlocks, not just cosmetics.

Approved Operator Skills:

- Fuel Scout
- Training Spotter
- Recovery Guard
- Streak Keeper
- Coach Bubble
- Screen Walker
- Teleport / transport
- Reminder Sense

These should live as unlockable items in the Aop progression system and Hidden Shop / Unlock Vault.

For MVP, Operator Skills can be represented as locked/unlocked cards with short behavior descriptions. They do not all need full behavior implementations immediately.

## Loadout Lab

Loadout Lab is a separate full-screen subpage inside the Aop section.

It should feel like entering a futuristic lab/loadout room where Paolo customizes what Aop currently uses.

Loadout Lab should include:

- equipped gear
- equipped aura
- equipped title
- active behavior style
- active animation style
- chamber style
- current operator skills

Loadout Lab is where unlocked items are equipped. It should be easily accessible from the Core Chamber and linked seamlessly with the Unlock Vault.

## Hidden Shop / Unlock Vault

The Hidden Shop / Unlock Vault is connected to Loadout Lab.

It should feel like discovering a chest or hidden vault inside the lab, not like opening a generic mobile game storefront.

The Unlock Vault includes:

- gear
- outfits
- accessories
- animations
- operator skills
- titles
- aura effects
- backgrounds / chambers

Items should be earned through real actions:

- completed workouts
- logged meals
- protein consistency
- recovery check-ins
- streaks
- daily quests
- rank milestones
- special comeback milestones

MVP should avoid heavy currency complexity. Simple XP, rank, achievement, and lane-based unlock requirements are enough.

## Animation Library

The Animation Library lives inside or alongside the Unlock Vault as a category system.

Approved animation categories:

- idle
- walk / run
- train
- fuel scan
- point
- celebrate
- recovery
- sleep
- teleport
- ladder / screen-edge movement later

The library should show available and locked animations. Each animation should explain how it is unlocked and where it can appear in the app.

For MVP, the Animation Library can be a simple grid or list of animation cards using existing Aop sprite states.

## Interaction Model

Core flow:

1. Open Aop tab.
2. See Aop Core Chamber.
3. Review current form, growth trajectory, next unlock, and operator skills.
4. Tap `Loadout Lab` to customize equipped items.
5. From Loadout Lab, tap `Unlock Vault` to browse locked/unlocked items.
6. Unlock or equip an item.
7. Return to Core Chamber.
8. Aop's appearance or behavior updates across the app.

Subpage rules:

- Core Chamber is the default Aop page.
- Loadout Lab is a full-screen subpage.
- Unlock Vault is a full-screen subpage or nested full-screen experience from Loadout Lab.
- Animation Library is a category inside/alongside Unlock Vault.
- Navigation should feel seamless and glassy, not like leaving the Aop module.

## Data Needs

MVP data needed:

- current Aop form
- current rank
- body rebuilt percentage
- Strength XP
- Engine XP
- Fuel XP
- Recovery XP
- Discipline XP
- current equipped title
- current equipped aura
- current equipped gear/kit
- current equipped animation style
- current chamber style
- unlocked item IDs
- unlocked operator skill IDs
- recent reward/unlock events
- recent activity proof summary

Recommended model concepts:

- `AvatarState`
- `AvatarUnlock`
- `AopOperatorSkill`
- `AopLoadout`
- `AopUnlockCategory`
- `AopAnimationDefinition`
- `AopGrowthSnapshot`

These names can change if the existing SwiftData model already provides better local patterns.

## Sprite Production Anchor

Future Aop sprite production should use the approved base body master reference:

`mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png`

This asset is the anchor for future body, hair, outfit, gear, and animation consistency.

Sprite production rules:

- preserve the approved skin tone
- preserve the approved chibi proportions
- keep consistent frame dimensions
- keep consistent character height
- keep consistent foot baseline
- avoid scale drift across frames
- avoid outfit or anatomy inconsistency
- keep transparent backgrounds when possible

The base model should support future hairstyles, clothes, gear, accessories, and animation sets.

## Visual Design

Aop Core Chamber should use the established Mabuo aura glass language:

- deep dark background
- purple/indigo/violet aurora
- subtle cyan/magenta accents
- frosted panels
- thin glass borders
- soft shadows
- restrained glow
- readable typography

The page should feel more like a futuristic game character bay than a SaaS dashboard.

Avoid:

- generic avatar profile page
- childish shop UI
- bright arcade clutter
- boring text-only section headers
- social profile layout
- literal body-copy framing

## Future Lane: Metric-Informed Avatar Evolution

Metric-informed avatar evolution is approved as a future direction, not an MVP requirement.

Future optional personalization may allow a user to choose whether their pixel avatar reflects personal metrics such as:

- body composition
- weight trend
- strength level
- conditioning
- posture/mobility
- consistency
- recovery
- nutrition discipline
- user-selected measurements or photos

This must always be optional.

The avatar should remain a stylized pixel/chibi character, not a forced literal body copy.

Users should be able to keep Aop purely game-like if they prefer.

## Scope Boundaries

In scope for Aop Core Chamber V2:

- Core Chamber page direction
- large Aop showcase
- evolution path
- stat nodes
- growth trajectory chart
- activity proof context
- Loadout Lab direction
- Unlock Vault direction
- Animation Library direction
- Operator Skills as unlockable functional items
- sprite production anchor reference

Out of scope for MVP:

- full item economy
- paid shop
- real-money purchases
- complex currency systems
- fully generated personalized avatars
- body-metric-driven avatar rendering
- complete animation production for every state
- advanced AI behavior for every Operator Skill

## Acceptance Criteria

The Aop Core Chamber V2 implementation is accepted when:

- the Aop tab opens to Aop Core Chamber, not a generic avatar page
- the Core Chamber shows Aop and progression together in one seamless hero
- current form, rank, rebuilt percentage, next unlock, and stat nodes are visible
- the evolution path shows Comeback -> Training -> Locked-In -> Pro
- the page includes a growth trajectory or consistency chart
- Aop upgrades are represented as things that can affect the companion across the app
- Operator Skills appear as unlockable functional abilities
- Loadout Lab exists as a separate full-screen subpage or clearly scaffolded destination
- Unlock Vault / Shop exists as a connected destination or clearly scaffolded destination
- Animation Library is represented inside/alongside the unlock system
- MVP avoids heavy currency complexity
- future metric-informed avatar evolution is documented as optional and not part of MVP
- the approved base body master asset is referenced for future sprite consistency
- the page preserves Mabuo's aurora glass futuristic lab/loadout-room vibe
