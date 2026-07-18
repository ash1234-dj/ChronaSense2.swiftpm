


 🩺 ChronaSense2

 A companion app for people living with diabetes and asthma

 📖 About the project

ChronaSense2 is a SwiftUI Playgrounds app built for the **Swift Student Challenge 2026**. It's designed as a friendly, day-to-day companion for two chronic conditions that get very little dedicated design attention on the App Store: **diabetes** and **asthma**.

Rather than being a clinical logging tool, ChronaSense2 tries to make self-management feel approachable — food choices are explored visually, breathing exercises are guided step by step, and trigger tracking is paired with plain-language education instead of jargon.

**A note on this submission:** this project was submitted to the Swift Student Challenge 2026, but it didn't make it through that round. It's shared here as-is — warts, TODOs, and all — because the build itself (17 screens, two full condition-tracking flows, and a from-scratch routing system) still represents a lot learned about SwiftUI, state management, and designing for health contexts. Feedback and PRs are very welcome.

---

## ✨ Features

### 🍭 Diabetes Mode
- **Food Selection** — a drag-and-explore food picker across Indian, international, snack, and drink categories, each tagged with carb counts
- **Glucose Spike Chart** — a CGM-style visualization estimating how a chosen food might affect blood sugar over time
- **Plate Transform** — a before/after view built around the diabetes plate method, to nudge better portioning choices
- **Victory & Plan screens** — positive reinforcement and a personalized follow-up plan after each session

### 🌬️ Asthma Mode
- **Trigger Selection** — an educational card-based picker for environmental, activity, allergen, and weather triggers, each with a severity rating and a short explainer
- **Asthma Companion Mode** — a guided 7-step daily protection journey (risk analysis → safety plan → medication reminder → guardian mode → emergency support → emotional support → learning)
- **Breathing Exercise Coach** — a guided breathing session with cycle tracking
- **Emergency Action Plan** — inhaler technique education paired with a puff counter for real emergencies
- **Medication Tracker** — logs inhaler use, doses, and refill reminders
- **Weekly Plan** — a streak-ring progress view with PDF export
- **Risk zones** — a simple green/yellow/red system (`AsthmaRiskZone`) to communicate day-to-day risk at a glance

### 🧭 Shared infrastructure
- **Centralized routing** — a single `AppRouter` (`ObservableObject`) drives a 17-case `AppRoute` enum, so every screen transition — onboarding, name entry, mode-specific flows, and back navigation — flows through one predictable source of truth
- **Local persistence** — trigger logs, breathing logs, and peak-flow logs are saved and loaded per user via `UserDefaults` and `Codable`, with helper stats like current streaks, most frequent triggers, and 7-day average peak flow
- **Mode-aware theming** — diabetes and asthma each get their own emoji, subtitle, and color palette, defined once in `SharedTypes.swift`

---

## 🏗️ Architecture

The app follows a lightweight **MVVM-ish, router-driven** structure — no third-party dependencies, just SwiftUI and Foundation.

```
ChronaSense2.swiftpm/
├── Package.swift              # Swift Package Manager manifest (Swift tools 6.0, iOS 16+)
├── .swiftpm/                  # Swift Playgrounds project metadata
└── diabeties/                 # App source (yes, the folder predates the final name!)
    ├── MyApp.swift             # @main entry point → ContentView
    ├── ContentView.swift       # Root view; switches over all 17 AppRoute cases
    ├── AppRouter.swift         # Centralized @MainActor navigation router
    ├── SharedTypes.swift       # Single source of truth for shared models & enums
    ├── DataMananger.swift      # UserDefaults-backed persistence for asthma logs & stats
    │
    ├── OnboardingView.swift    # First-run welcome flow
    ├── IntroView.swift         # Mode selection (Diabetes vs Asthma)
    ├── NameInputView.swift     # Personalization step
    │
    ├── FoodSelectionView.swift     # 🍭 Food picker
    ├── DashboardView.swift         # 🍭 Main diabetes dashboard
    ├── SpikeChartView.swift        # 🍭 Glucose spike visualization
    ├── PlateTransformView.swift    # 🍭 Plate method before/after
    ├── VictoryScreen.swift         # 🍭 Positive reinforcement
    ├── PlanScreen.swift            # 🍭 Personalized plan
    │
    ├── AsthmaTriggerSelection.swift   # 🌬️ Trigger picker with education
    ├── AsthmaDashboardView.swift      # 🌬️ Main asthma dashboard
    ├── AsthmaCompanionMode.swift      # 🌬️ 7-step daily protection journey
    ├── AsthmaTriggerGuard.swift       # 🌬️ Trigger guard view
    ├── BreathingExcerciseView.swift   # 🌬️ Guided breathing coach
    ├── EmergencyActionPlanView.swift  # 🌬️ Inhaler technique + puff counter
    ├── MedicationTrackerView.swift    # 🌬️ Inhaler/dose/refill tracker
    ├── AsthmaPlanScreen.swift         # 🌬️ Weekly plan + streak ring + PDF export
    ├── AsthmaVictoryScreen.swift      # 🌬️ Positive reinforcement
    └── PatternTrainingView.swift      # 🌬️ Supplementary pattern training
```

**Navigation flow at a glance:**

```
Onboarding → Intro (choose mode) → Name Input
                                        │
              ┌─────────────────────────┴─────────────────────────┐
              ▼                                                    ▼
      🍭 Diabetes Track                                    🌬️ Asthma Track
   Dashboard → Food Selection                        Dashboard → Trigger Selection
   → Spike Chart → Plate Transform                   → Companion Mode / Breathing
   → Victory → Plan Screen                            → Emergency Plan / Medication
                                                       → Victory → Weekly Plan
```

---

## 🛠️ Tech stack

| Layer | Technology |
|---|---|
| Language | Swift 6.0 |
| UI Framework | SwiftUI |
| State management | `ObservableObject`, `@Published`, `@StateObject`, `@AppStorage` |
| Persistence | `UserDefaults` + `Codable` (JSON encode/decode) |
| Project format | Swift Playgrounds App (`.swiftpm`) |
| Target platform | iOS 16.0+ (iPhone & iPad, portrait and landscape) |

---

## 🚀 Getting started

1. Clone the repository:
   ```bash
   git clone https://github.com/ash1234-dj/ChronaSense2.swiftpm.git
   ```
2. Open `ChronaSense2.swiftpm` in **Swift Playgrounds** (iPad/Mac) or **Xcode 16+**.
3. Build and run on an iOS 16+ simulator or device.

No external dependencies or package installs required — it's a self-contained SwiftUI Playgrounds app.

---

 💡 What I learned building this

- Designing a **single centralized router** to manage 17 distinct screens across two completely different user journeys, without the navigation logic turning into spaghetti
- Modeling real health-adjacent data (triggers, severities, risk zones, food carb loads) in a way that's `Codable` and persists cleanly
- Balancing an app that's genuinely educational (trigger explainers, inhaler technique guidance) with one that still feels warm and encouraging rather than clinical
- That shipping a polished multi-flow SwiftUI app solo, on a deadline, is hard — and that a rejection from a challenge round doesn't erase what got built

---

 🎓 About the Swift Student Challenge

ChronaSense2 was submitted to Apple's [**Swift Student Challenge 2026**](https://developer.apple.com/swift-student-challenge/). It wasn't selected to advance in that round — but it's published here openly, both as a portfolio piece and in case any part of the routing pattern, health-data modeling, or screen designs are useful to someone else building in this space.

---

 📄 License

No license has been specified yet for this repository. All rights are reserved by the author unless a license is added.

---

<div align="center">

Made with ☕, SwiftUI, and a lot of `enum AppRoute` cases.

</div>
