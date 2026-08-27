# WeightFlow — iOS Concept Design Package

A complete iOS app design concept for **WeightFlow**, a weight tracking + habit-building app. All designs are self-contained HTML files with inline CSS, no build step required.

## What's included

| # | Screen | File | Description |
|---|--------|------|-------------|
| 1 | **Home Dashboard** | `weightflow-dashboard/index.html` | Greeting, current weight, streak, 30-day trend chart, goal ring |
| 2 | **Record Weight** | `weightflow-record/index.html` | Big numeric input, date/time, note, quick tags |
| 3 | **Weight Trends** | `weightflow-analytics/index.html` | KPI cards, time selector, smooth line chart, AI insights |
| 4 | **History** | `weightflow-history/index.html` | Calendar week strip, filters, grouped daily records |
| 5 | **Reminders** | `weightflow-settings/index.html` | Native iOS settings: reminders, goals, motivation, notification preview |
| 6 | **Celebration** | `weightflow-celebration/index.html` | Success moment with confetti, check, motivational quote |
| ⭐ | **Interactive Demo** | `weightflow-demo/index.html` | All 6 screens wired up — click through the full app flow |

## How to view

### Option 1 — Open the interactive demo
Open `weightflow-demo/index.html` in any modern browser. You'll see a launcher with 6 cards. Click any card to enter that screen, and use the tab bar / back arrows / CTAs to navigate between screens.

### Option 2 — View individual screens
Each screen is a standalone HTML. Open any `*/index.html` directly.

### Option 3 — Local server (if file:// is blocked)
```bash
cd weightflow-demo
python3 -m http.server 8000
# then visit http://localhost:8000
```

## Design system

- **Typography**: Outfit (300-800 weights), JetBrains Mono for code
- **Color**: 
  - Background `#F2F2F7` · Card `#FFFFFF` · Ink `#0A0A0A`
  - Green `#34C759` (positive) · Blue `#007AFF` (info) · Orange `#FF9500` (highlight) · Red `#FF3B30` (alert)
- **Surfaces**: 22px rounded cards, soft shadows `0 4px 16px -4px rgba(0,0,0,0.06)`
- **Numerics**: `font-variant-numeric: tabular-nums` on all numbers
- **Phone frame**: 390×844 (iPhone 14/15) with Dynamic Island, status bar, frosted tab bar, home indicator

## Navigation map

```
Launcher (menu)
  └─→ Home
        ├─→ Record [via CTA "Record Today's Weight"]
        │     └─→ Celebration [via "Complete Record"]
        │           ├─→ Home [via "Done"]
        │           └─→ Trends [via "View Your Progress"]
        ├─→ Trends [via Tab Bar]
        ├─→ History [via Tab Bar]
        └─→ Settings [via Tab Bar]
  └─→ Trends / History / Settings [via launcher]
        └─→ Home [via back arrow or Tab Bar "Home"]
  └─→ Celebration [via launcher, for review]
        └─→ Home [via "Done"]
```

## Keyboard shortcuts (in demo)

- `ESC` — return to launcher from any screen
