# Context.md — How this project works

> The first thing an agent reads. Keep it current; stale context is worse than none.

## Stack
Swift · SwiftUI · **iOS 17.6+, iPhone only** (`TARGETED_DEVICE_FAMILY = 1`, no Catalyst) · SwiftData (persistence + image cache L2) · no third-party SPM packages. Image layer uses UIKit/AppKit (`#if canImport`). Xcode project: `Testing App/Testing App.xcodeproj`, scheme `Testing App`.

## Commands
Path and scheme both contain a space — quote them every time.
- Install: none — no external deps; open `Testing App/Testing App.xcodeproj` in Xcode.
- Run / dev: Xcode ⌘R, or `swift-dev`→ios-debugger-agent (XcodeBuildMCP).
- Test: `xcodebuild test -project "Testing App/Testing App.xcodeproj" -scheme "Testing App" -destination 'platform=iOS Simulator,name=iPhone 16e'`
- Lint / format: none configured.
- Build: `xcodebuild build -project "Testing App/Testing App.xcodeproj" -scheme "Testing App" -destination 'generic/platform=iOS Simulator'`

## Architecture
MVVM (pre-ViewModel stage — add ViewModels as views grow). Entry point: `Testing App/Presentation Layer/Routing/Testing_AppApp.swift` (`@main`) → `ContentView`. Two layers: **Presentation Layer/** (SwiftUI routing, currently App + ContentView) and **Domain Layer/** (five `@Model` product types behind `ProductDisplayable`) and **Data Layer/** (`DataStoreService` owns the store lifecycle → `DIContainer` composition root → generic SwiftData repositories: `SwifDataRepository` protocol, `PersistenceStack`, `Repository+CRUD`, `EntityCache`, `DataLayerError`). **Image Caching/** is an `actor ImageCaching` singleton: L1 `NSCache` (~100 MB) over L2 SwiftData-backed `ImageRepository` (`ImageModel`), with in-flight `Task` deduplication per URL.

## Conventions
- Layered folders: `Presentation Layer/` vs `Data Layer/`
- SwiftData access is `@MainActor`; the repository layer is `public`
- `///` doc comments on protocols and types
- Unit tests use **Swift Testing** (`@Test` / `#expect`); UI tests use XCTest — do not mix

## Gotchas
- **Stale headers**: several files carry `//  MixtapeApp` / `//  theordeal` file headers — ignore for provenance
- `PersistenceStack.container`/`context` are **non-Optional**: the init throws instead, so holding a stack means the store is open. Do not reintroduce optional-context branches
- **Only `DataStoreService` opens a store.** Never construct a `PersistenceStack` or `ModelContainer` elsewhere; `DIContainer.init(stack:)` is non-throwing and takes an already-open stack
- Tests/previews use `PersistenceStack(modelTypes:)` (memory-only) or `DataStoreService.inMemory()` — never the on-disk store
- **Deployment target is 17.6 across the project** (project level + app + both test targets) — keep them aligned when adding a target
