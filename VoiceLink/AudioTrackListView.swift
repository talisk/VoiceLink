import SwiftUI

struct AudioTrackListView: View {
    @EnvironmentObject var audioManager: AudioManager
    @State private var editMode: EditMode = .active
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Tracks (\(audioManager.audioTracks.count))")
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Spacer()
                
                if !audioManager.audioTracks.isEmpty {
                    Text("Drag to reorder")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            List {
                ForEach(audioManager.audioTracks) { track in
                    AudioTrackRow(track: track, onDelete: {
                        audioManager.removeAudioTrack(track)
                    })
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                }
                .onMove(perform: audioManager.moveTrack)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.editMode, $editMode)
            .frame(height: min(CGFloat(audioManager.audioTracks.count) * 100, 300))
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
}

#Preview {
    AudioTrackListView()
        .environmentObject(AudioManager())
}
