# Voltage Cricket — Design System & Architecture

## Overview
Voltage Cricket is a high-velocity, data-dense cricket analytics and live scorekeeping dashboard application. Built for passionate fans, tacticians, and live trackers, it balances instant at-a-glance readability under broad daylight or midnight stadium conditions with the rich statistical depth expected by cricket purists.

The visual direction merges **High-Contrast Modern Sports Dashboard** with tactical dark-mode ergonomics:
- **Atmospheric & Stadium-Infused:** Deep carbon navy grounds simulate night cricket under floodlights, allowing high-voltage fluorescent status cues to vibrate clearly on OLED panels.
- **Electric Precision:** High-voltage sports green acts as the primary interactive driver, while mint emerald signals live action and coral alerts signal wickets and boundary events instantly without cognitive load.
- **Micro-Engineered Density:** Information hierarchy is modular and compact. Visual noise is stripped down to functional data badges, dynamic ball-by-ball tickers, and high-legibility telemetry counters.

---

## Color Tokens

| Token Name | Hex Code | Purpose / Usage |
|---|---|---|
| `surface` | `#0C141C` | Canvas background for inactive views, outer viewports, and primary scaffold |
| `surface-dim` | `#0C141C` | Deepest pitch-black foundation |
| `surface-bright` | `#323A43` | Elevated highlights, subtle active indicators |
| `surface-container-lowest` | `#070F17` | Segmented tab tracks, input backgrounds, inset counters |
| `surface-container-low` | `#141C24` | Outer card wrapper, recessed modules |
| `surface-container` | `#182029` | Main interactive scorecard modules, player metric sheets, commentary cells |
| `surface-container-high` | `#232B33` | Hovered states, pill chips, micro-badges |
| `surface-container-highest` | `#2E363E` | Active chip borders, elevated avatars |
| `primary` | `#FCFFEC` | Crisp off-white text for scores, player names, primary headers |
| `primary-container` | `#B8F34A` | Electric Lime accent: active striker, boundary 4s & 6s, primary CTAs |
| `on-primary-container` | `#070F17` | Contrast foreground over Electric Lime badges |
| `secondary` | `#44DFAB` | Emerald Pulse: Live match states, active overs, partnership progress bars |
| `secondary-container` | `#00BF8E` | Teal accent badge fill |
| `error` | `#FFB4AB` | Light coral text |
| `error-container` | `#FF5C5C` / `#93000A` | Coral Alert: Wicket drops, review/DRS triggers, penalties |
| `on-surface` | `#DBE3EF` | Primary text and telemetry figures |
| `on-surface-variant` | `#C3C9B0` / `#8E9CAE` | Secondary bowling figures, strike rates, timestamps, labels |
| `outline` | `#8D937C` | Subtle dividers, inactive tab borders (`rgba(255, 255, 255, 0.08)`) |

---

## Typography Hierarchy

- **Space Grotesk (Headlines, Scores, Telemetry Badges, Team Codes):**
  - Geometric authority for run tallies (`214/4`), overs (`18.2 ov`), team acronyms (`IND`, `AUS`). Tabular numeral metrics prevent layout jitter during rapid ball-by-ball updates.
- **Chivo / Roboto (Body, Commentary, Player Bios):**
  - Crystal-clear rendering across ball-by-ball commentary streams, batting dismissal descriptions, and tabular scorecard grids.
- **Micro-labels (`label-sm`, `label-md`):**
  - Uppercase styling with relaxed letter spacing (`0.06em` to `0.08em`) to guarantee quick recognition on small screens.

---

## Core Application Screens

1. **Live Matches (`/live-matches`):**
   - Category filtering (`All Matches`, `Live (2)`, `T20 World Cup`, `IPL`, `Upcoming`, `Recent`).
   - Hero Live Match Cards with real-time scoreboards, required run rates, active striker and bowler telemetry, and dynamic ball ticker pills.
   - Quick "Match Center" link button.
   - Upcoming matches with reminder alerts.
   - Trending Highlights and Pulse videos.
   - Live Milestone Watch & Match Impact Voting.

2. **Match Center (`/match-center`):**
   - Detailed Live Match Broadcast Header with live status, win probability gauge (IND 94% vs AUS 6%).
   - Tab Navigation: Live Commentary, Scorecard, Wagon Wheel, Highlights, Lineups.
   - In-Progress Over Strip (Bowler vs Striker telemetry, current ball sequence pills).
   - Live Batting & Partnership Micro-Sheet with comparative run rate and contribution bar.
   - Cricinfo-grade Ball-by-Ball commentary feed with filter chips (All, Wickets, Boundaries).
   - Player of the Match contenders poll with live vote percentages.
   - Interactive fan reactions (🔥 MCG Roar, ⚡ Kohli Chase, Share).

3. **Standings (`/standings`):**
   - Tournament selector pill ("T20 World Cup 2026") and Live Table indicator.
   - Stage switcher tabs (`Super 8 • Grp 1`, `Super 8 • Grp 2`, `Group Stage`).
   - Qualification Legend: Semis (Top 2), Contention, Eliminated.
   - High-density standings table & cards with Rank, Team, Played, Won, Lost, NRR, Points, Form badges.
   - Expandable team details showing head-to-head records and upcoming fixtures.

4. **Player Stats (`/player-stats`):**
   - Instant search & team filtering (`ALL TEAMS`, `IND`, `AUS`, `SA`, `WI`, `ENG`, `PAK`).
   - Category chips: `Most Runs (Orange)`, `Wickets (Purple)`, `Highest SR`, `MVP Points`, `Most Sixes`.
   - Featured Player Spotlight (Virat Kohli: 542 runs, 90.33 avg, 148.6 SR, 92% boundary conversion gauge).
   - Top 5 Tournament Leaderboard with player avatars, teams, innings, and strike rates.
   - Smart Stats Analytics: Boundary vs Dot Ball efficiency bars, Impact Index Ratings, and Death-over Acceleration Zone (overs 16-20 run rate curves).

5. **Fixtures (`/fixtures`):**
   - Context strip with localized time zone indicator (`IST UTC +5:30`) and filters.
   - Horizontal interactive date scroller with daily tabs.
   - Live, Today, and Upcoming fixture cards with venue details, countdown timers, head-to-head records, and reminder toggles.
