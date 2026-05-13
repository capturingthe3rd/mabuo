# Mabuo Usable Beta Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the phone-installed Mabuo build more usable by adding HealthKit read plumbing, an AI-ready nutrition estimate seam, and safer workout logging.

**Architecture:** Keep the app local-first. Health data enters through `HealthSnapshotProviding`, nutrition vision estimates enter through `MealAnalysisService`, and workout logging stays in `CoachService` so SwiftUI only calls clear service actions.

**Tech Stack:** SwiftUI, SwiftData, XCTest, HealthKit, Xcode automatic signing.

---

### Task 1: HealthKit Read Foundation

**Files:**
- Modify: `RebuildMode/Services/FutureUtilityServices.swift`
- Modify: `RebuildMode/Features/Today/TodayView.swift`
- Modify: `RebuildMode/Features/Today/TodayActivityDock.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj`
- Create: `RebuildMode/RebuildMode.entitlements`
- Test: `RebuildModeTests/RebuildModeTests.swift`

- [ ] Add `HealthDailySnapshot` display helpers for steps, active energy, sleep, resting heart rate, workout minutes, and a conservative readiness score.
- [ ] Add a `SystemHealthSnapshotProvider` that requests read permission and fetches same-day HealthKit quantities when available.
- [ ] Add HealthKit entitlement and health usage descriptions.
- [ ] Show real health values in Today when authorization/data is available, while keeping graceful fallback values.

### Task 2: AI-Ready Nutrition Estimate Seam

**Files:**
- Modify: `RebuildMode/Services/MealAnalysisService.swift`
- Test: `RebuildModeTests/MealAnalysisServiceTests.swift`

- [ ] Add `MealVisualEstimate` to represent future AI output: title, calories, protein, carbs, fat, confidence, assumptions, and detected foods.
- [ ] Allow `analyzeMeal` to accept a visual estimate while preserving the current local mock fallback.
- [ ] Mark AI-backed estimates clearly in the confidence label and guidance.

### Task 3: Workout Logging Safety

**Files:**
- Modify: `RebuildMode/Services/CoachService.swift`
- Modify: `RebuildMode/Features/Coach/TrainingCockpitView.swift`
- Test: `RebuildModeTests/CoachServiceTests.swift`

- [ ] Add a service method to remove the latest logged set for an exercise.
- [ ] Add an in-cockpit Undo control when an exercise has logged sets.
- [ ] Keep workout completion state accurate if a set is removed.

### Task 4: Verification

**Files:**
- Test suite only.

- [ ] Run the iPhone 15 Pro Max simulator test suite.
- [ ] Build the app for simulator.
- [ ] Report whether the real-device build should be reinstalled after this slice.
