# Mabuo

Mabuo is a native iOS prototype for an AI-powered athlete operating system and fitness comeback companion.

It combines:

- Today command dashboard
- AI-shaped coaching
- Workout logging and timers
- Photo-first meal guidance
- Habit and progression systems
- Aop, a living companion/operator sprite that reflects progress

The current build is a simulator-first MVP. It does not include production API keys, cloud services, HealthKit authorization, MusicKit authorization, or account infrastructure yet.

## Project Structure

- `RebuildMode/` - SwiftUI app source. The product name in-app is Mabuo; internal Xcode names still use the original working title.
- `RebuildModeTests/` - XCTest coverage for rewards, coach logic, meal analysis, Aop overlay behavior, and theme assumptions.
- `RebuildMode.xcodeproj/` - Xcode project.
- `docs/` - product, architecture, implementation, and feasibility notes.
- `mockups/` - visual references, Aop sprite work, and design artifacts.
- `CLAUDE_CODE_HANDOFF.md` and `SESSION_HANDOFF_*.md` - continuation notes for future AI coding sessions.

## Run Locally

Open `RebuildMode.xcodeproj` in Xcode and run the `RebuildMode` scheme on an iOS simulator.

Command-line build:

```bash
xcodebuild -project RebuildMode.xcodeproj \
  -scheme RebuildMode \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .build/DerivedData \
  build CODE_SIGNING_ALLOWED=NO
```

## Public Repo Safety

This repo intentionally ignores local build products, simulator data, provisioning files, local environment files, and Codex scratch previews.

Before publishing publicly:

```bash
rg -n --hidden -S "(api[_-]?key|apikey|secret|password|token|bearer|client_secret|private_key|BEGIN (RSA|OPENSSH|PRIVATE)|sk-[A-Za-z0-9]|ghp_[A-Za-z0-9])" .
```

Review any matches before pushing.
