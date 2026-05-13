# PAC Adaptive Command System Design

## Purpose

Reframe Mabuo from an AI companion avatar app into a voice-native training command system.

PAC remains the emotional and intelligent center of the product, but PAC should no longer be expressed primarily through an avatar dashboard, companion room, or character management feature. Mabuo should feel like a premium fitness operating system: professional coach judgment wrapped in a restrained, futuristic interface.

The core product promise:

```text
Mabuo is the command center. PAC is the intelligence running through it.
```

This keeps the existing direction of leveling up, rebuilding, and progressing, while changing the execution from a normal AI companion into an app-wide coach operating system.

## Product North Star

PAC should eventually feel voice-native.

The user should be able to wear AirPods, open Mabuo, start a session, and have PAC come online in the background. PAC should greet the user, load the day, run the session, manage key cues, and respond to voice commands or quick taps without pulling focus away from training.

The first product version does not need perfect always-listening behavior or full sensor-based automation. It does need to establish the correct interaction model:

- PAC is present across the whole app.
- Voice is the long-term primary interface.
- Touch remains the fallback and confirmation layer.
- PAC speaks sparingly by default.
- The UI behaves like a live command surface, not a companion dashboard.

## Positioning

PAC should feel like a hybrid of:

- a professional coach who knows training, recovery, nutrition, and consistency
- a Jarvis-style operating system that is always aware of the current context
- an Apple-style Siri presence that is minimal, polished, and non-character-like

PAC should not feel like:

- a pet
- a mascot
- a chatbot with gym tips
- a character the user has to manage
- a noisy motivational coach that interrupts too often

Default PAC behavior should be low-interruption and high-awareness.

## Core Experience

When the user opens Mabuo, PAC comes online with a small Siri-like status orb and a short professional greeting. The dashboard loads as a live command center showing today's training, readiness, progress status, nutrition or recovery signals, and the best next action.

PAC stays quietly present throughout the app. It can speak, listen, think, time, log, or review depending on context. The user can respond through voice or simple touch controls.

During workouts, PAC should stay mostly quiet. It handles transitions, rest timers, set logging prompts, key milestones, and short readiness cues while the user stays focused on training and music.

## Navigation

The primary app structure should become:

- **Today / Command Center:** main entry point, daily brief, readiness, next action, PAC online state
- **Train:** live sessions, plans, timers, logging, exercise flow, PAC coaching cues
- **Fuel:** meal scan, nutrition timeline, recovery fuel guidance, PAC analysis
- **Progress:** rank, performance trends, comeback signals, milestones, PAC reviews
- **Profile / Settings:** goals, coaching style, voice mode, privacy, listening controls, Health integrations

The Avatar Dashboard should be removed as a primary destination. Any useful value from the old avatar system should be absorbed into PAC presence, progression, and visual identity.

Avatar-related screens such as chambers, vaults, or loadout-style surfaces should not be part of the core navigation unless they are later reframed as optional cosmetic archive or legacy content. They should not define the main product experience.

## PAC Visual Presence

PAC should have a small, Apple-style Siri presence: a glowing orb or waveform that communicates system state without becoming a character.

The PAC orb can appear in headers, command surfaces, workout controls, meal analysis, progress reviews, and onboarding. It should be subtle by default and more expressive only when PAC is active.

Core states:

- **Online:** PAC is available and aware of context
- **Listening:** PAC is receiving voice input
- **Thinking:** PAC is processing or preparing guidance
- **Speaking:** PAC is giving a voice or text cue
- **Timing:** PAC is managing a rest timer or session interval
- **Logging:** PAC is recording a set, meal insight, or progress event
- **Reviewing:** PAC is analyzing trends or summarizing a session
- **Muted / Quiet:** PAC is available but not speaking

Visual style:

- soft luminous orb or waveform
- glassy light and gentle motion
- minimal footprint
- no mascot body
- no avatar dashboard framing
- restrained and premium rather than loud sci-fi

## PAC Behavior By Context

### Today / Command Center

PAC gives a short daily brief:

- readiness
- main training priority
- nutrition or recovery note
- best next action
- rank or progress signal when relevant

PAC can greet the user as the command center loads. The orb pulses during boot/loading and settles when the system is ready.

### Onboarding

PAC guides setup and learns:

- goal
- schedule
- training experience
- constraints and injury history
- coaching intensity preference
- voice and privacy settings
- preferred name

Onboarding should establish that PAC is the user's training intelligence, not an avatar companion.

### Train

PAC runs workouts in quiet Jarvis mode by default.

PAC should handle:

- session start
- exercise transitions
- rest timer endings
- key milestones
- set confirmation
- session completion
- quick mental preparation before hard blocks

Early versions can use quick taps and explicit confirmations for set logging. Later versions can use HealthKit, motion, heart-rate changes, and workout context to infer set starts, set endings, and readiness changes.

### Fuel

PAC interprets meals and links them to training goals.

Examples of useful guidance:

- protein coverage
- low fuel before hard training
- recovery meal quality
- hydration or timing reminders
- simple course correction for the next meal

Tone should be direct and calm. Avoid lectures.

### Progress

PAC explains patterns in plain language:

- strength movement
- consistency
- recovery
- body composition direction
- comeback signals
- training rank or status progression

This is where leveling should feel meaningful. Progression should be about the user becoming stronger, more consistent, and more capable, not about upgrading an avatar.

### Recovery

PAC watches recovery signals:

- sleep
- soreness
- energy
- HR and HRV when available
- training load
- recent missed or completed sessions

PAC can recommend intensity adjustments while preserving the user's momentum. Recovery guidance should feel like strategy, not punishment.

### Settings

Settings should include PAC controls:

- voice mode
- coaching intensity
- listening behavior
- privacy controls
- connected health permissions
- notification preferences

## PAC Voice Modes

Default mode should be balanced and Jarvis-like: brief, aware, and quiet unless something matters.

Suggested modes:

- **Minimal:** essential cues only
- **Balanced:** default Jarvis-style guidance
- **Coach Mode:** more active coaching, encouragement, and technique reminders

Balanced should be the default.

## Voice-Native Roadmap

Mabuo should be designed now so voice can become primary later.

Phase 1 should establish:

- app-wide PAC state
- PAC orb
- text prompts
- quick actions
- contextual guidance
- session timers and logging prompts
- clear voice/privacy settings

Phase 2 should add:

- spoken PAC cues
- speech-to-text commands
- tap-to-talk or wake control
- audio ducking behavior around music
- voice responses during workouts
- stronger session summaries

Phase 3 should add:

- HealthKit and sensor-informed workout awareness
- heart-rate and motion-based set inference
- adaptive rest and readiness logic
- more natural back-and-forth coaching
- deeper memory of user preferences, constraints, and progress patterns

The design should never rely on the avatar returning to create PAC's personality. PAC's personality should come from timing, voice, judgment, memory, and interface behavior.

## Leveling System

Keep the concept of leveling up, but reframe it around athlete progression.

Progression can include:

- rank
- comeback phase
- consistency streaks
- strength milestones
- recovery discipline
- nutrition consistency
- plan adherence
- performance signals
- unlocked insights or advanced features

Avoid making progression depend on avatar cosmetics as a primary reward loop.

## Implementation Direction

Treat this as a product pivot, not a full rewrite.

Keep:

- current Today/dashboard foundation
- workout and training program foundation
- Fuel foundation
- Progress foundation
- leveling/progression concept
- existing sleek glass/system visual language

Change:

- remove Avatar Dashboard as a primary navigation destination
- replace avatar-centered identity with PAC orb/status presence
- make Today the main command center
- thread PAC prompts and state through every major feature
- shift leveling from avatar upgrades toward athlete rank, consistency, performance, recovery, and milestones
- rename or reframe user-facing AOP/avatar language where it conflicts with the PAC command-system direction

First technical phase:

- introduce a shared PAC command presence model
- create reusable PAC orb UI
- update navigation to remove the avatar destination
- update Today into a stronger command center
- add contextual PAC panels and prompts to Train, Fuel, Progress, Recovery, and Settings
- preserve old avatar assets/code where useful, but stop surfacing them as the main experience

Second technical phase:

- add voice session behavior
- add HealthKit-driven workout signals where possible
- add smarter auto-logging and adaptive coaching
- add deeper PAC memory and personality controls

## Success Criteria

This pivot is successful when:

- opening Mabuo feels like PAC coming online
- the user understands PAC is present across the whole app
- the app no longer feels centered on an avatar dashboard
- workouts feel guided without being interrupted
- progression feels tied to the user's real training evolution
- voice feels like the obvious future of the product
- touch interactions still work cleanly when voice is unavailable or unwanted

## Open Product Constraints

The first implementation should avoid promising full always-listening behavior until privacy, battery, App Store review, and iOS background audio constraints are understood.

The experience should support explicit user control over when PAC listens and speaks. The long-term product can feel voice-native without being careless about consent or privacy.
