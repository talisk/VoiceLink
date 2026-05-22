import Foundation
import AVFoundation

class AudioService {
    static let shared = AudioService()
    
    private init() {}
    
    func merge(tracks: [AudioTrack], format: ExportFormat) async throws -> URL {
        let composition = AVMutableComposition()
        
        guard let audioTrack = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            throw NSError(domain: "AudioService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create audio track"])
        }
        
        var insertTime = CMTime.zero
        
        for track in tracks {
            let url = track.url
            
            let didStartAccessing = url.startAccessingSecurityScopedResource()
            defer {
                if didStartAccessing {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            
            let asset = AVAsset(url: url)
            let duration = try await asset.load(.duration)
            let timeRange = CMTimeRangeMake(start: .zero, duration: duration)
            
            guard let assetTrack = try await asset.loadTracks(withMediaType: .audio).first else {
                continue
            }
            
            try audioTrack.insertTimeRange(
                timeRange,
                of: assetTrack,
                at: insertTime
            )
            
            insertTime = CMTimeAdd(insertTime, duration)
        }
        
        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("merged_audio_\(UUID().uuidString)")
            .appendingPathExtension(format.fileExtension)
        
        let presetName = exportPreset(for: format)
        
        guard let exportSession = AVAssetExportSession(
            asset: composition,
            presetName: presetName
        ) else {
            throw NSError(domain: "AudioService", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])
        }
        
        exportSession.outputURL = outputURL
        exportSession.outputFileType = format.avFileType
        
        await exportSession.export()
        
        if let error = exportSession.error {
            throw error
        }
        
        return outputURL
    }
    
    private func exportPreset(for format: ExportFormat) -> String {
        switch format {
        case .wav:
            return AVAssetExportPresetPassthrough
        case .m4a:
            return AVAssetExportPresetAppleM4A
        case .aiff:
            return AVAssetExportPresetPassthrough
        }
    }
}
