# NovelEngine

`NovelEngine` is a SwiftUI-based interactive fiction engine for iPhone and iPad. It renders branching narrative scripts from JSON, plays them back in a chat-style interface, visualizes route graphs, and persists reader progress locally and through Firebase-backed cloud sync.

This repository is now positioned as an engine showcase rather than a single themed story. The app ships with two compact demo scripts so the codebase stays portfolio-friendly and easy to review.

## What It Demonstrates

- SwiftUI application architecture with shared observable state
- Data-driven narrative playback from bundled JSON resources
- Branching route graphs generated from story data with BFS traversal
- Resume-safe local persistence for engine state and chat session history
- Anonymous Firebase authentication with Firestore sync for cross-device progress
- Multi-track audio infrastructure for voice, background music, and sound effects
- Engine-level support for text, image, audio, options, background media, and unlockable collections

## Demo Scripts

- `novel.json`
  Product launch themed sample that highlights branching decisions and timeline generation
- `creative_studio_demo.json`
  Alternate sample with a different tone and route structure

The active bundled demo can be switched inside the app from `Settings`.

## Technical Notes

### Narrative Engine

The `NovelEngine` class loads a `Novel` model from JSON and exposes chapter, message, media, and collection lookup helpers. Runtime navigation is controlled by a chapter cursor plus message index, which lets the chat UI advance one payload at a time while still supporting resume and branch jumps.

### Timeline Generation

`TimelineViewModel` walks the chapter graph with breadth-first traversal, groups nodes by depth, and derives edge paths from option routes. That keeps the visualization generated directly from script structure instead of relying on manually-authored layout metadata.

### Persistence and Sync

`NovelEngineModel` acts as the app-level coordinator:

- loads the selected bundled demo or its local save
- persists the engine and chat session to the documents directory
- listens for Firebase auth state changes
- merges local and remote progress using a simple “newer snapshot wins” policy

### UI Surfaces

- `NovelView`: chat playback and branching choices
- `TimelineView`: generated route visualization
- `CollectionsView`: unlocked narrative items
- `SettingsView`: demo switching, cache reset, and sync diagnostics

## Stack

- SwiftUI
- Combine
- Firebase Auth
- Firestore
- Firebase App Check
- Xcode project with Swift Package Manager dependencies

## Project Structure

`/Users/tensorcraft/GitProjects/NovelEngine/NovelEngine`

- `NovelEngine.swift`: core script loader and cursor management
- `Models.swift`: JSON schema and app-side models
- `NovelEngineApp.swift`: shared app model, persistence, and sync orchestration
- `NovelView.swift`: interactive story playback
- `TimelineGraph.swift`: generated branching graph layout
- `SettingsView.swift`: bundled demo selection and reset flow

## Running Locally

1. Open [NovelEngine.xcodeproj](/Users/tensorcraft/GitProjects/NovelEngine/NovelEngine.xcodeproj).
2. Add a valid `GoogleService-Info.plist` if you want Firebase features enabled.
3. Build and run on an iOS simulator or device.

If Firebase is not configured, the local engine and bundled demos are still the main code paths to review.

## Preview

![Preview Video](/Users/tensorcraft/GitProjects/NovelEngine/preview/preview.gif)
