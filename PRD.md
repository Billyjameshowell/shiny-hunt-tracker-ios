# Shiny Hunt Tracker - iOS App PRD

## 1. Project Overview

**Project Name:** Shiny Hunt Tracker  
**Bundle Identifier:** com.howell.shinyhunttracker  
**Core Functionality:** Native iOS app to track Pokemon shiny hunting sessions with tap counters, game selection, and sync with existing web backend.  
**Target Users:** Pokemon players who hunt for shiny variants and want a mobile-first experience.  
**iOS Version Support:** iOS 16.0+

---

## 2. UI/UX Specification

### Screen Structure

| Screen | Purpose | Navigation |
|--------|---------|------------|
| **HuntListView** | Main dashboard showing all active/completed hunts | Root view in NavigationStack |
| **AddHuntView** | Modal sheet to search Pokemon and start new hunt | Presented as `.sheet` from HuntListView |

### Navigation Flow
```
HuntListView (Root)
    └── [+ Button] → AddHuntView (Sheet)
```

### Visual Design

#### Color Palette
| Color | Hex | Usage |
|-------|-----|-------|
| Background | `#1a1a2e` | Main app background |
| Card Background | `#16213e` | Hunt cards, input fields |
| Primary/Yellow | `#ffd700` | Accent, buttons, counters |
| Success Green | `#4ade80` | Completed hunts |
| Text Primary | `#ffffff` | Main text |
| Text Secondary | `#888888` | Subtitles, dates |

#### Typography
| Element | Font | Size | Weight |
|---------|------|------|--------|
| Nav Title | System | 34pt | Bold |
| Card Title | System | 22pt | Bold |
| Body | System | 17pt | Regular |
| Caption | System | 12pt | Regular |

#### Spacing
- Card padding: 20pt
- Card corner radius: 16pt
- Card spacing: 16pt vertical
- Screen margins: 16pt

### Views & Components

#### HuntListView
- **Navigation Bar:** Title "Shiny Hunt" with + button (top right)
- **Empty State:** Sparkle icon, "No hunts yet!" message, "Start a Hunt" button
- **List:** LazyVStack of HuntCardView components

#### HuntCardView (Reusable Component)
- **States:** Default, Completed (green border, green date text)
- **Layout:**
  ```
  ┌─────────────────────────────┐
  │        [Pokemon Sprite]     │  ← 100x100 AsyncImage
  │                             │
  │        Pokemon Name         │  ← Title2, Bold
  │        Game Name            │  ← Subheadline, Gray
  │                             │
  │   [−]    1,234    [+]      │  ← Counter with −/+ buttons
  │                             │
  │     [Mark Caught ✓]        │  ← Toggle button
  │                             │
  │         [Delete]           │  ← Destructive action
  │                             │
  │    Started: Jan 15, 2026   │  ← Caption, Gray/Green
  └─────────────────────────────┘
  ```
- **Interactions:**
  - Tap [+] increments counter (API call)
  - Tap [−] decrements counter (min 0)
  - Tap "Mark Caught" toggles completion
  - Tap "Delete" removes hunt (with confirmation)

#### AddHuntView (Modal Sheet)
- **Search Section:**
  - TextField with magnifying glass icon
  - Debounced search (300ms delay) → calls PokeAPI
  - Results shown in scrollable list (max 200pt height)
- **Selected Pokemon Preview:** Large sprite + name
- **Game Picker:** Horizontal scrolling chips (Gen 1-9)
- **Start Hunt Button:** Full-width gradient button (disabled until both selected)

---

## 3. Functionality Specification

### Core Features

| Priority | Feature | Description |
|----------|---------|-------------|
| P0 | View Hunts | Display all hunts from API in card grid |
| P0 | Start Hunt | Search Pokemon → Select Game → Create hunt |
| P0 | Increment Counter | Tap + to increase encounter count |
| P0 | Decrement Counter | Tap − to decrease (min 0) |
| P0 | Mark Complete | Toggle caught status |
| P0 | Delete Hunt | Remove hunt from database |
| P1 | Pull to Refresh | Pull down on list to reload |
| P1 | Offline Indicator | Show error banner on network failure |

### User Flows

#### Start New Hunt
1. Tap + button → AddHuntView opens
2. Type Pokemon name (min 2 chars)
3. Results appear (from PokeAPI)
4. Tap Pokemon to select
5. Scroll horizontally to select game
6. Tap "Start Hunt"
7. Sheet dismisses, new card appears at top

#### Track Encounters
1. On HuntCardView, tap [+] button
2. Counter increments immediately (optimistic UI)
3. API call to update count
4. If API fails, revert to previous count and show error

#### Mark Complete
1. Tap "Mark Caught" button
2. Card gets green border
3. Date text turns green
4. Button text changes to "✓ Caught!"

### Data Handling

#### API Integration
- **Base URL:** `https://shiny-hunt-tracker.fly.dev/api`
- **Endpoints:**
  - `GET /hunts` - Fetch all hunts
  - `POST /hunts` - Create hunt
  - `PUT /hunts/:id` - Update hunt count or completed status
  - `DELETE /hunts/:id` - Delete hunt
  - `GET /pokemon/search?q=...` - Search Pokemon via PokeAPI proxy

#### Local State
- Use `@MainActor HuntStore: ObservableObject` for global state
- Optimistic updates for instant UI feedback
- Revert on API failure

### Architecture Pattern
**MVVM (Model-View-ViewModel)**
- **Model:** `ShinyHunt`, `PokemonSearchResult`
- **View:** SwiftUI views (`ContentView`, `HuntCardView`, `AddHuntView`)
- **ViewModel:** `HuntStore` (ObservableObject)
- **Service:** `APIService` (actor for thread safety)

### Error Handling
- Show `Alert` with error message on API failure
- Revert optimistic updates on failure
- Log errors to console for debugging

---

## 4. Technical Specification

### Dependencies
- **None required** - Pure SwiftUI + Foundation

### UI Framework
- **SwiftUI** (iOS 16+)

### Project Structure
```
ShinyHuntTracker/
├── Sources/
│   ├── App/
│   │   └── ShinyHuntTrackerApp.swift      # App entry point
│   ├── Models/
│   │   └── ShinyHunt.swift                 # Data models
│   ├── ViewModels/
│   │   └── HuntStore.swift                 # Observable state
│   ├── Views/
│   │   ├── ContentView.swift               # Main list
│   │   ├── HuntCardView.swift               # Individual hunt card
│   │   └── AddHuntView.swift                # Add new hunt modal
│   ├── Services/
│   │   └── APIService.swift                # Network layer
│   └── Extensions/
│       └── Color+Hex.swift                  # Hex color initializer
├── Resources/
│   └── Assets.xcassets/
│       ├── Contents.json
│       └── AppIcon.appiconset/
├── project.yml                              # XcodeGen config
└── README.md
```

### Asset Requirements
- **App Icon:** 1024x1024 (can use sparkle emoji for MVP)
- **SF Symbols Used:**
  - `sparkles` - Empty state
  - `plus.circle.fill` - Add button
  - `minus.circle.fill` - Decrement
  - `plus.circle.fill` - Increment
  - `checkmark.circle.fill` - Selected state
  - `magnifyingglass` - Search icon

### Build & Run
1. Install XcodeGen: `brew install xcodegen`
2. Generate project: `xcodegen generate`
3. Open `ShinyHuntTracker.xcodeproj` in Xcode
4. Select iPhone simulator
5. Press ⌘R to run

---

## 5. Existing Web Backend

The app connects to an existing deployed backend:

- **URL:** https://shiny-hunt-tracker.fly.dev
- **Database:** PostgreSQL on Fly.io
- **API:** REST endpoints (see Functionality section)
- **Pokemon Data:** Proxy to PokeAPI (https://pokeapi.co)

The web version (Node.js + Express) is in the sibling directory `/shiny-hunt-tracker/` and can continue running alongside the iOS app.

---

## 6. Future Enhancements (Out of Scope)

- Push notifications for hunt reminders
- Haptic feedback on increment
- Statistics dashboard (total hunts, completion rate)
- Export/import hunt data
- Widget for iOS home screen

---

## 7. Success Criteria

- [ ] App builds successfully for iOS Simulator
- [ ] User can search and select any Pokemon
- [ ] User can select from all Pokemon games (Gen 1-9)
- [ ] New hunts appear in list immediately
- [ ] Counter increments/decrements correctly
- [ ] Completed hunts show visual distinction
- [ ] Data persists across app restarts (synced with backend)
- [ ] Error states handled gracefully
