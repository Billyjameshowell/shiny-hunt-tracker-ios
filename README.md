# Shiny Hunt Tracker iOS (SwiftUI Scaffold)

Native iOS scaffold for Shiny Hunt Tracker, built with SwiftUI + MVVM.

## Repo Purpose
This project is the iOS app foundation and handoff package for continued development.

## What's Included
- SwiftUI app scaffold
- MVVM structure
- API service layer targeting existing backend
- Core models and views
- Full product requirements doc (`PRD.md`)

## Project Structure
- `ShinyHuntTracker/Sources/App` – app entry
- `ShinyHuntTracker/Sources/Views` – UI screens/components
- `ShinyHuntTracker/Sources/ViewModels` – state + actions
- `ShinyHuntTracker/Sources/Models` – data models
- `ShinyHuntTracker/Sources/Services` – networking
- `ShinyHuntTracker/Sources/Extensions` – helpers
- `PRD.md` – full handoff spec

## Build Steps
1. Install XcodeGen
   ```bash
   brew install xcodegen
   ```
2. Generate Xcode project
   ```bash
   xcodegen generate
   ```
3. Open in Xcode
   ```bash
   open ShinyHuntTracker.xcodeproj
   ```
4. Run on simulator/device

## Backend
Current API target:
- https://shiny-hunt-tracker.fly.dev/api

## Owner
- Billyjameshowell
