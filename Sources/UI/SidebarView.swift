import SwiftUI
import Models
import Utilities

public struct SidebarView: View {
    public let drives: [DriveInfo]
    @Binding public var selectedDrive: DriveInfo?
    public let onRefresh: () -> Void
    public let onScan: () -> Void
    @Binding public var searchText: String
    @Binding public var minimumSizeFilter: Int64

    public init(
        drives: [DriveInfo],
        selectedDrive: Binding<DriveInfo?>,
        onRefresh: @escaping () -> Void,
        onScan: @escaping () -> Void,
        searchText: Binding<String>,
        minimumSizeFilter: Binding<Int64>
    ) {
        self.drives = drives
        _selectedDrive = selectedDrive
        self.onRefresh = onRefresh
        self.onScan = onScan
        _searchText = searchText
        _minimumSizeFilter = minimumSizeFilter
    }

    public var body: some View {
        VStack(spacing: 12) {
            TextField("Search files", text: $searchText)
                .textFieldStyle(.roundedBorder)

            Picker("Minimum size", selection: $minimumSizeFilter) {
                Text("Any").tag(Int64(0))
                Text("100 MB").tag(Int64(100 * 1024 * 1024))
                Text("1 GB").tag(Int64(1024 * 1024 * 1024))
            }
            .pickerStyle(.menu)

            List {
                Section("Drives") {
                    ForEach(drives) { drive in
                        driveRow(for: drive)
                        .buttonStyle(.plain)
                        .contentShape(Rectangle())
                        .listRowBackground(selectedDrive?.id == drive.id ? Color.accentColor.opacity(0.12) : Color.clear)
                    }
                }
            }
        }
        .toolbar {
            Button("Refresh", action: onRefresh)
            Button("Scan", action: onScan)
        }
    }

    @ViewBuilder
    private func driveRow(for drive: DriveInfo) -> some View {
        Button {
            selectedDrive = drive
        } label: {
            let isSelected = selectedDrive?.id == drive.id

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(drive.name)
                        .font(.headline)

                    if isSelected {
                        Text("Selected")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.18), in: Capsule())
                    }
                }

                Text("\(FileSizeFormatter.string(from: drive.usedCapacity)) used of \(FileSizeFormatter.string(from: drive.totalCapacity))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
