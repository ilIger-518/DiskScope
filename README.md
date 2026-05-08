# DiskScope

DiskScope is a native macOS disk space visualizer and cleanup utility built with Swift 5.10+, SwiftUI, and MVVM.

## Architecture

The package is split into modular targets:

- `Core`: disk discovery, shared error types, and app-wide services.
- `Models`: drive and filesystem models.
- `Utilities`: formatting and URL helpers.
- `Scanning`: recursive filesystem scanning, caching, and scan orchestration.
- `Visualization`: radial layout math, segment modeling, and hit testing.
- `FileOperations`: trash workflow and file actions.
- `Permissions`: bookmark and access helpers.
- `ViewModels`: observable application state and orchestration.
- `UI`: SwiftUI shell, sidebar, inspector, and visualization views.
- `DiskScopeApp`: macOS entry point.

## Data Flow

Mounted drives are discovered in `Core`, then the selected volume is scanned by `Scanning/FileScanner`. The resulting `FileNode` tree is passed into `Visualization/SunburstLayoutEngine`, which produces ring segments for the SwiftUI canvas. `ViewModels/AppViewModel` connects drive selection, scanning, hover state, and the deletion collector. `UI/AppShellView` binds everything together.

## Scanning Strategy

The scanner walks directories recursively with `FileManager`, skips hidden items unless requested, avoids package descent, and prevents symbolic-link loops by tracking visited standardized paths. Scanning is asynchronous and uses task groups for child enumeration.

## Visualization Math

The sunburst layout assigns the root a full circle. Each child segment receives an angular span proportional to its byte size, and each depth adds a new ring with a fixed thickness. Hit testing converts pointer coordinates into polar coordinates and matches the point against segment angle and radius bounds.

## Performance Notes

- Tree data is built lazily and cached by URL.
- Child scans are parallelized while keeping each branch isolated.
- UI state updates are routed through the view models so the canvas can stay responsive.

## Build and Test

```bash
swift test
```

Open the package in Xcode 16, then run the `DiskScope` executable scheme.

## Current Scope

The first pass includes drive detection, recursive scanning, tree modeling, a basic radial visualization, folder selection, hover interaction, and a trash workflow scaffold. The next iterations should deepen progress reporting, live volume refresh, richer inspector actions, and more advanced deletion handling.