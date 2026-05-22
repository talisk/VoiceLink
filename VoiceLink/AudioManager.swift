import Foundation
import AVFoundation
import Combine
import SwiftUI

class AudioManager: ObservableObject {
    @Published var audioTracks: [AudioTrack] = []
    @Published var selectedExportFormat: ExportFormat = .m4a
    @Published var isProcessing = false
    
    func addAudioTrack(from url: URL) {
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                // We don't stop accessing here because the AudioTrack will need it
            }
        }
        
        if let bookmarkData = try? url.bookmarkData(
            options: .minimalBookmark,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        ) {
            let track = AudioTrack(url: url, bookmarkData: bookmarkData)
            audioTracks.append(track)
        } else {
            let track = AudioTrack(url: url)
            audioTracks.append(track)
        }
    }
    
    func removeAudioTrack(_ track: AudioTrack) {
        if let bookmarkData = track.bookmarkData {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: bookmarkData,
                options: [],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) {
                url.stopAccessingSecurityScopedResource()
            }
        }
        audioTracks.removeAll { $0.id == track.id }
    }
    
    func moveTrack(from source: IndexSet, to destination: Int) {
        audioTracks.move(fromOffsets: source, toOffset: destination)
    }
    
    func clearAllTracks() {
        for track in audioTracks {
            if let bookmarkData = track.bookmarkData {
                var isStale = false
                if let url = try? URL(
                    resolvingBookmarkData: bookmarkData,
                    options: [],
                    relativeTo: nil,
                    bookmarkDataIsStale: &isStale
                ) {
                    url.stopAccessingSecurityScopedResource()
                }
            }
        }
        audioTracks.removeAll()
    }
    
    func mergeAndExport() async throws -> URL {
        isProcessing = true
        defer { isProcessing = false }
        
        return try await AudioService.shared.merge(
            tracks: audioTracks,
            format: selectedExportFormat
        )
    }
}
