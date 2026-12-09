# Voltage Cricket (`velocity_app`)

A dark-themed, high-contrast **Flutter** live cricket scores and match analytics application built with Material 3, custom `CustomPainter` sports visualizations, physics-based micro-animations, and a reactive real-time match telemetry simulator.

---

## Overview

**Voltage Cricket** delivers a live matchday experience centered around an interactive T20 World Cup Final simulation (`IND` vs `AUS`) alongside tournament standings, upcoming fixtures, and player leaderboards. Every 5 seconds, the telemetry engine advances the match ball-by-ball—updating the score odometer, over strip, commentary feed, batter/bowler stats, and win-probability bar in real time.

---

## Key Features

- **Live Matches Hub (`LiveMatchesScreen`)**: Featured live match hero card with pulsing `LIVE` indicator, target equation, current/required run rates (`CRR` / `RRR`), animated score odometer, and quick navigation into the full Match Center.
- **Match Center (`MatchCenterScreen`)**: Deep-dive match view featuring:
  - **Win Probability Bar (`WinProbBar`)**: Live-updating win percentage split between both teams.
  - **Over Strip (`AnimatedBallStrip` & `BallBadge`)**: Ball-by-ball outcome pills (`•`, `1`, `4`, `6`, `W`) with distinct color coding.
  - **Interactive Wagon Wheel (`WagonWheel`)**: Custom `CustomPainter` shot map radiating from the batter's crease with tappable filters (`All`, `Sixes`, `Fours`, `Singles`).
  - **Run-Rate & Chase Momentum Chart (`RunRateChart`)**: Custom `CustomPainter` supporting **Worm** (cumulative runs comparison with wicket markers and death-over highlight) and **Manhattan** (over-by-over bar chart) modes.
  - **Live Commentary Feed**: Ball-by-ball narrative with delivery speed and boundary/wicket highlights.
- **Docked Mini-Scorecard (`MiniScorecard`)**: Spring-animated persistent mini-scorecard dock that appears when scrolling away from the top live card and expands back into the Match Center on tap.
- **Tournament Views**:
  - **Standings (`StandingsScreen`)**: Group points table with played, won, lost, net run rate (NRR), and points.
  - **Fixtures (`FixturesScreen`)**: Upcoming match schedule with venue, stage, and match timings.
  - **Player Stats (`PlayerStatsScreen`)**: Tournament batting and bowling leaderboards.
- **Splash & Motion System (`VoltageSplashOverlay`, `AppMotion`)**: Branded launch splash overlay, directional shared X-axis tab transitions (`220ms`), and damped spring curves (`stiffness: 380`, `damping: 28`).

---

## Tech Stack

- **Framework & Language**: Flutter, Dart (SDK `^3.13.7`)
- **UI & Design System**: Material 3 (`useMaterial3: true`), `google_fonts` (`^9.0.0`, Space Grotesk / Roboto fallback), `cupertino_icons` (`^1.0.8`)
- **State Management**: `ChangeNotifier` + `InheritedNotifier` (`LiveScoreProvider` & `LiveScoreScope`)
- **Data Visualization & Motion**: Flutter `CustomPainter`, `AnimationController`, `TickerProviderStateMixin`, custom damped spring curve (`_SpringCurve`)
- **Utilities & Testing**: `intl` (`^0.20.3`), `flutter_test`, `flutter_lints` (`^6.0.0`)

---

## Project Structure

```text
lib/
├── main.dart                          # App entry point, Material 3 dark theme, LiveScoreScope, splash overlay
├── main_screen.dart                   # Root tab scaffold, X-axis tab transitions, mini-scorecard dock, Match Center
├── data/
│   └── mock_cricket_data.dart         # Seeded match, commentary, fixtures, standings, and player datasets
├── models/
│   ├── commentary_model.dart          # Ball-by-ball commentary entry model
│   ├── fixture_model.dart             # Upcoming fixture model
│   ├── match_model.dart               # Match, BatterModel, and BowlerModel definitions
│   ├── player_model.dart              # Player leaderboard stats model
│   └── standing_model.dart            # Tournament points table row model
├── screens/
│   ├── live_matches_screen.dart       # Live match hero card & match list
│   ├── match_center_screen.dart       # Full scorecard, charts, wagon wheel & live commentary
│   ├── fixtures_screen.dart           # Upcoming fixtures schedule
│   ├── standings_screen.dart          # Tournament standings table
│   └── player_stats_screen.dart       # Batting & bowling stats leaderboards
├── services/
│   └── live_score_provider.dart       # ChangeNotifier simulating 5-second ball-by-ball live telemetry
├── theme/
│   ├── app_colors.dart                # Dark surfaces (#0C141C), Electric Lime (#B8F34A), Emerald (#44DFAB), Coral (#FF5C5C)
│   ├── app_motion.dart                # Duration tokens, cubic-bezier standard curve, and spring physics curve
│   └── app_typography.dart            # Space Grotesk score & headline styles with fallback font handling
└── widgets/
    ├── animated_ball_strip.dart       # Animated current-over ball-by-ball strip
    ├── animated_odometer_text.dart    # Rolling odometer digit transition for live scores
    ├── app_header.dart                # Top VOLTAGE brand header
    ├── ball_badge.dart                # Styled ball outcome pill
    ├── bottom_nav_bar.dart            # Custom 4-tab bottom navigation bar
    ├── live_pulse_dot.dart            # Pulsing live indicator dot
    ├── mini_scorecard.dart            # Docked live score bar
    ├── run_rate_chart.dart            # CustomPainter Worm & Manhattan run-rate chart
    ├── voltage_splash_overlay.dart    # Animated launch splash screen
    ├── wagon_wheel.dart               # CustomPainter interactive radial shot map
    └── win_prob_bar.dart              # Animated team win-probability bar
```

---

## How It Works (End-to-End Flow)

1. **Initialization (`lib/main.dart`)**:
   - Configures a transparent status bar and dark system navigation bar.
   - Instantiates `LiveScoreProvider(autoStart: true)` and wraps `MaterialApp` in `LiveScoreScope` (`InheritedNotifier`) so any descendant widget can subscribe to live match updates.
   - Renders `MainScreen` behind `VoltageSplashOverlay`, which dismisses automatically upon completion.

2. **Live Telemetry Simulation (`lib/services/live_score_provider.dart`)**:
   - Seeds initial state from `MockCricketData.liveFinalMatch` and `MockCricketData.initialCommentary`.
   - A periodic `Timer` fires every 5 seconds (or manually via `tickNow()` in tests), cycling through realistic ball snapshots (`_TickSnapshot`).
   - Each tick updates the team score, overs, chase equation, win probabilities, striker/non-striker figures, bowler spell, current over balls, and prepends a new `CommentaryModel` entry before calling `notifyListeners()`.

3. **Navigation & Docked Scorecard (`lib/main_screen.dart`)**:
   - Manages the 4 primary tabs (**Live**, **Fixtures**, **Standings**, **Stats**) with directional X-axis slide animations (`AppMotion.durationTabSlide` / `AppMotion.curveStandard`).
   - Tracks scroll offset to slide the `MiniScorecard` in and out using `AppMotion.curveSpring`.
   - Opens `MatchCenterScreen` when a match card or the mini-scorecard is tapped.

4. **Custom Visualizations (`lib/widgets/wagon_wheel.dart`, `lib/widgets/run_rate_chart.dart`)**:
   - Both charts use `CustomPainter` driven by `AnimationController`s for smooth initial draw and mode/filter transitions without external charting dependencies.

---

## Getting Started

### Prerequisites

- **Flutter SDK** (matching Dart SDK `^3.13.7`)
- Android Studio / Xcode / Chrome / Windows desktop toolchain depending on your target platform

### Installation & Running

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Ragu15CSE/Velocity_App.git
   cd Velocity_App
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Running Tests

The widget test suite in `test/widget_test.dart` verifies branding, deterministic `LiveScoreProvider(autoStart: false)` odometer ticks, and navigation flows:

```bash
flutter test
```
