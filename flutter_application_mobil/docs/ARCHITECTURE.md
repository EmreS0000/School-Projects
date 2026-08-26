# DiscoverMe — Architecture Overview

## High-level goals
- **Production-ready:** Clear separation of concerns, testable, maintainable.
- **Clean Architecture:** Independent layers (domain, data, presentation). Each feature contains its own three-layer stack.
- **Feature-based:** Files grouped by feature (auth, places, map, camera, settings) to keep related code together.
- **State management:** Riverpod (provider-style, easily testable, composition-friendly).
- **Offline-first:** Firestore as primary remote DB, local cache via Hive for offline access and faster reads.

## Folder structure (example)

lib/
 ├── core/
 │   ├── constants/    # app-wide constants (colors, sizes, keys)
 │   ├── error/        # failures, exceptions
 │   ├── utils/        # helpers (date formatting, validators)
 │   └── widgets/      # reusable UI widgets
 ├── features/
 │   ├── auth/
 │   │   ├── data/
 │   │   ├── domain/
 │   │   └── presentation/
 │   ├── places/
 │   │   ├── data/
 │   │   ├── domain/
 │   │   └── presentation/
 │   ├── map/
 │   ├── camera/
 │   └── settings/
 ├── app.dart         # app-level DI and routing
 └── main.dart        # app entry, bootstrapping

## Layer responsibilities
- **Presentation**
  - Widgets, pages, state providers (Riverpod provider & ViewModels).
  - Should contain no direct data source code — only use domain interfaces.

- **Domain**
  - Entities (domain models), Use cases / Interactors, and Repository interfaces.
  - Pure Dart; no external packages like Flutter or Firebase here.

- **Data**
  - Concrete implementations of repositories (Firestore, Hive), DTOs, mappers, and remote/local data sources.
  - Converts DTOs ↔ Entities.

## Why this design
- **Testability:** Domain is independent and easy to unit test.
- **Maintainability:** Feature files are collocated; scaling to more features is straightforward.
- **Separation of concerns:** Presentation focuses on UI, domain on business logic, data on persistence.

## Notes for reviewers / jury
- Each repository has two implementations: remote (Firestore) and local (Hive). A `SyncService` coordinates syncing changes when online.
- Permission checks (location, camera, storage) are handled centrally using `permission_handler`.
- Map interactions are abstracted behind a `MapService` so UI doesn't directly depend on Google Maps APIs.

