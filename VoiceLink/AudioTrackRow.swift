import SwiftUI

struct AudioTrackRow: View {
    let track: AudioTrack
    var onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            iconView
            
            VStack(alignment: .leading, spacing: 6) {
                Text(track.fileName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                
                HStack(spacing: 12) {
                    Label(track.durationFormatted, systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Label(track.fileSizeFormatted, systemImage: "doc")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red.opacity(0.8))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var iconView: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
            
            Image(systemName: "music.note")
                .font(.title2)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    AudioTrackRow(track: AudioTrack(url: URL(fileURLWithPath: "/tmp/test.m4a")), onDelete: {})
}
