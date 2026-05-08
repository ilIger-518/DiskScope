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

1. Open the package in Xcode with `open . -a Xcode` from the workspace root.
2. Wait for package dependencies to resolve.
3. Choose the `DiskScope` scheme from the scheme selector.
4. Press `⌘R` to build and run.
5. Select a drive from the sidebar and click **Scan**.

The app includes an entitlements file (`DiskScope.entitlements`) with the sandbox disabled for local debugging. This allows filesystem enumeration during development.

### Xcode Build Settings

If you encounter code-signing issues, ensure:
- **Code Signing Style**: Automatic (or Manual if you prefer)
- **Team**: Your development team
- The entitlements file should be automatically picked up by Xcode

If you see "Bundle identifier not found" warnings on first run, clean the build folder (`⇧⌘K`) and rebuild.

## Troubleshooting

### Exit Code 9 (App Killed During Scan)

If the app exits with code 9 or you see `FileIDTreeGetVRefNumForDevice` errors:
- This is a sandbox/filesystem access violation. The app is being terminated by the OS.
- **Solution**: Ensure you're running from Xcode with automatic code signing enabled. The `DiskScope.entitlements` file disables the app sandbox for debugging.
- **Alternative**: Run from the terminal with `swift run DiskScope`, which bypasses Xcode's code-signing and sandbox restrictions.

### Scan Progress Not Updating (Manual Refresh Required)

If you must click **Refresh** to see progress updates:
- This is typically resolved by building with the latest code changes.
- Run `swift test` once to force a full rebuild.
- Ensure the progress overlay is visible during scanning (it shows at the top of the canvas).
- The overlay updates every time a file or folder is processed.

### Scan Completes but Window is Empty

If the scan finishes but shows "Select a drive" again:
- This usually occurs when the app is killed mid-scan (exit code 9).
- Check the console output in Xcode for `FileIDTreeGetVRefNumForDevice` errors.
- Try scanning a smaller directory first (e.g., your Home folder instead of the entire drive).
- Clean derived data and rebuild: `rm -rf ~/Library/Developer/Xcode/DerivedData` then run `swift test`.

### No Drives Appearing in Sidebar

- Verify volumes are mounted and visible in Finder.
- The app queries `FileManager.mountedVolumeURLs()`; external drives and network shares should appear.
- Click **Refresh** to manually poll for newly mounted volumes.

### App Does Not Respond to Drive Selection Clicks

- Ensure you click on the drive row itself, not just the text.
- Rows are highlighted with a light blue background when selected.
- A "Selected" badge appears next to the drive name.

## Current Scope

The first pass includes drive detection, recursive scanning, tree modeling, a basic radial visualization, folder selection, hover interaction, and a trash workflow scaffold. The next iterations should deepen progress reporting, live volume refresh, richer inspector actions, and more advanced deletion handling.