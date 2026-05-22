import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var audioManager: AudioManager
    @State private var showingFileImporterPresented = false
    @State private var showingExportOptions = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.15),
                        Color(red: 0.15, green: 0.15, blue: 0.2)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    headerView
                    
                    if audioManager.audioTracks.isEmpty {
                        emptyStateView
                    } else {
                        AudioTrackListView()
                    }
                    
                    Spacer()
                    
                    if !audioManager.audioTracks.isEmpty {
                        actionButtonsView
                    }
                }
                .padding()
            }
            .navigationTitle("VoiceLink")
            .navigationBarTitleDisplayMode(.large)
            .fileImporter(
                isPresented: $showingFileImporterPresented,
                allowedContentTypes: [.audio],
                allowsMultipleSelection: true
            ) { result in
                handleFileImport(result: result)
            }
            .sheet(isPresented: $showingExportOptions) {
                ExportOptionsView()
            }
            .alert("Error", isPresented: .constant(errorMessage != nil), presenting: errorMessage) { _ in
                Button("OK") { errorMessage = nil }
            } message: { errorMessage in
                Text(errorMessage)
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Audio Merger")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                Text("Combine your audio files")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                showingFileImporterPresented = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "music.note.list")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .blue.opacity(0.3), radius: 20)
            
            VStack(spacing: 12) {
                Text("No Audio Files")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                
                Text("Tap the + button to import audio files to merge")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                showingFileImporterPresented = true
            } label: {
                Label("Import Audio", systemImage: "folder.badge.plus")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Capsule())
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
            
            Spacer()
        }
        .padding(.horizontal, 32)
    }
    
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            Button {
                mergeAndExport()
            } label: {
                HStack {
                    Image(systemName: "wand.and.stars")
                    Text("Merge & Export")
                }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.green, Color.blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Capsule())
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            
            Button(role: .destructive) {
                audioManager.clearAllTracks()
            } label: {
                HStack {
                    Image(systemName: "trash")
                    Text("Clear All")
                }
                .font(.subheadline)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
    
    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                audioManager.addAudioTrack(from: url)
            }
        case .failure(let error):
            errorMessage = "Failed to import files: \(error.localizedDescription)"
        }
    }
    
    private func mergeAndExport() {
        showingExportOptions = true
    }
}

#Preview {
    ContentView()
        .environmentObject(AudioManager())
}
