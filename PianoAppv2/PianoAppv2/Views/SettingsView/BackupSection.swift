//
//  BackupSection.swift
//  PianoAppv2
//
//  Settings UI for: recovered-team warning, manual export, manual restore.
//

import SwiftUI
import UniformTypeIdentifiers

struct BackupSection: View {
    @ObservedObject var teamDeck: TeamDeck

    @State private var showExporter = false
    @State private var showImporter = false
    @State private var exportDocument: BackupDocument?
    @State private var statusMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack {
                    Image(systemName: "externaldrive.fill")
                        .foregroundColor(.orange)
                    Text("Backup & Restore")
                        .font(.title2.bold())
                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                    Spacer()
                }

                // Warning banner
                if !teamDeck.recoveredTeamNames.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text("Teams need attention")
                                .font(.headline)
                                .foregroundColor(Color(red: 0.7, green: 0.4, blue: 0))
                        }
                        ForEach(teamDeck.recoveredTeamNames, id: \.self) { name in
                            Text("• \(name) — missing HP values")
                                .font(.subheadline)
                                .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))
                        }
                        Text("Re-enter Min/Max HP for these teams, then restart the app.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(red: 1, green: 0.97, blue: 0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                            )
                    )
                }

                // Export
                Button {
                    do {
                        let data = try BackupManager.makeExportData()
                        exportDocument = BackupDocument(data: data)
                        showExporter = true
                    } catch {
                        statusMessage = "Could not prepare backup: \(error.localizedDescription)"
                    }
                } label: {
                    Label("Export Backup", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.orange)
                        .cornerRadius(14)
                }

                // Restore
                Button {
                    showImporter = true
                } label: {
                    Label("Restore from Backup", systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.orange.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                        )
                }

                if let msg = statusMessage {
                    Text(msg)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
                        .cornerRadius(10)
                }
            }
            .padding()
        }
        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
        .navigationTitle("Backup")
        .fileExporter(
            isPresented: $showExporter,
            document: exportDocument,
            contentType: .json,
            defaultFilename: "PianoAppBackup-\(BackupDocument.timestampForFilename()).json"
        ) { result in
            switch result {
            case .success:
                statusMessage = "Backup saved successfully."
            case .failure(let error):
                statusMessage = "Export failed: \(error.localizedDescription)"
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.json]
        ) { result in
            switch result {
            case .success(let url):
                do {
                    try BackupManager.restore(from: url)
                    statusMessage = "Restore complete. Restart the app to load restored data."
                } catch {
                    statusMessage = "Restore failed: \(error.localizedDescription)"
                }
            case .failure(let error):
                statusMessage = "Could not open file: \(error.localizedDescription)"
            }
        }
    }
}

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }

    static func timestampForFilename() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd-HHmmss"
        return f.string(from: Date())
    }
}
