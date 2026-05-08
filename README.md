# DiskScope

DiskScope is a native macOS disk space visualizer and cleanup utility built with Swift 5.10+, SwiftUI, and MVVM.

## Quick Start

Run the app from the terminal:

```bash
swift run DiskScope
```

Or open the package in Xcode 16 and run the `DiskScope` executable target with `⌘R`.

If you want to verify the package before launching, use:

```bash
swift test
```

## What The App Does

When DiskScope launches, it discovers mounted volumes, shows them in the left sidebar, and waits for you to choose one. After you select a drive and click **Scan**, the app walks the filesystem recursively, builds a tree of files and folders, and renders the result as a radial sunburst chart.

The right inspector shows details for the selected or hovered node and includes the current trash collector staging area.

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

## Running In Xcode

1. Open the package in Xcode.
2. Choose the `DiskScope` scheme.
3. Press `⌘R`.
4. Select a drive from the sidebar and click **Scan**.

If Xcode reports a bundle identifier warning, clean the build folder and run again. The executable target now embeds app bundle metadata so the window tab system can identify the main bundle correctly.

## Troubleshooting

- If no drives appear, check that the volume is mounted and visible to Finder.
- If the app does not respond to drive clicks, click the row itself in the sidebar rather than only the text.
- If scanning is slow, start with a smaller volume or a top-level folder mounted as its own volume.
- If the app was previously built before these changes, clean derived data or run `swift test` once to force a fresh rebuild.

## Current Scope

The first pass includes drive detection, recursive scanning, tree modeling, a basic radial visualization, folder selection, hover interaction, and a trash workflow scaffold. The next iterations should deepen progress reporting, live volume refresh, richer inspector actions, and more advanced deletion handling.