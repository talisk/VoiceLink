import Foundation
import AVFoundation
import UniformTypeIdentifiers

struct AudioTrack: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let fileName: String
    private(set) var duration: TimeInterval
    private(set) var fileSize: Int64
    let bookmarkData: Data?
    
    init(url: URL, bookmarkData: Data? = nil) {
        self.url = url
        self.bookmarkData = bookmarkData
        self.fileName = url.lastPathComponent
        
        let asset = AVAsset(url: url)
        self.duration = asset.duration.seconds
        
        if let fileSize = try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64 {
            self.fileSize = fileSize
        } else {
            self.fileSize = 0
        }
    }
    
    static func == (lhs: AudioTrack, rhs: AudioTrack) -> Bool {
        lhs.id == rhs.id
    }
    
    var durationFormatted: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var fileSizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case wav = "WAV"
    case m4a = "M4A"
    case aiff = "AIFF"
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue
    }
    
    var fileExtension: String {
        rawValue.lowercased()
    }
    
    var contentType: UTType {
        switch self {
        case .wav:
            return .wav
        case .m4a:
            return .mpeg4Audio
        case .aiff:
            return .aiff
        }
    }
    
    var avFileType: AVFileType {
        switch self {
        case .wav:
            return .wav
        case .m4a:
            return .m4a
        case .aiff:
            return .aiff
        }
    }
    
    var audioSettings: [String: Any] {
        switch self {
        case .wav:
            return [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 2,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: false
            ]
        case .m4a:
            return [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 2,
                AVEncoderBitRateKey: 256000
            ]
        case .aiff:
            return [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 2,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: true
            ]
        }
    }
}
