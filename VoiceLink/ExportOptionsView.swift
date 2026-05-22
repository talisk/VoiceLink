import SwiftUI

struct ExportOptionsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var audioManager: AudioManager
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var exportedFileURL: URL?
    @State private var showingShareSheet = false
    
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
                
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Export Options")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                        
                        formatSelectionSection
                        
                        infoSection
                        
                        Spacer()
                    }
                    .padding()
                }
                .safeAreaInset(edge: .bottom) {
                    exportButton
                        .padding()
                }
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = exportedFileURL {
                    ShareSheet(items: [url])
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil), presenting: errorMessage) { _ in
                Button("OK") { errorMessage = nil }
            } message: { errorMessage in
                Text(errorMessage)
            }
            .overlay {
                if isProcessing {
                    ProcessingOverlayView()
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About Exporting")
                .font(.headline)
                .foregroundStyle(.white)
            
            Text("Your audio files will be merged in the order they appear in the list. The merged file will be saved temporarily and then you can share it via AirDrop or save it to Files.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }
    
    private var formatSelectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Output Format")
                .font(.headline)
                .foregroundStyle(.white)
            
            VStack(spacing: 12) {
                ForEach(ExportFormat.allCases) { format in
                    FormatOptionRow(
                        format: format,
                        isSelected: audioManager.selectedExportFormat == format
                    )
                    .onTapGesture {
                        audioManager.selectedExportFormat = format
                    }
                }
            }
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }
    
    private var exportButton: some View {
        VStack(spacing: 16) {
            Button {
                startExport()
            } label: {
                HStack {
                    if isProcessing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                        Text("Export & Share")
                    }
                }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.green, Color.blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .foregroundStyle(.white)
            }
            .disabled(isProcessing)
            .buttonStyle(.plain)
        }
        .padding()
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
    }
    
    private func startExport() {
        Task {
            isProcessing = true
            defer { isProcessing = false }
            
            do {
                let url = try await audioManager.mergeAndExport()
                exportedFileURL = url
                showingShareSheet = true
            } catch {
                errorMessage = "Export failed: \(error.localizedDescription)"
            }
        }
    }
}

struct FormatOptionRow: View {
    let format: ExportFormat
    let isSelected: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(format.displayName)
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Text(formatDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? AnyShapeStyle(Color.blue.opacity(0.2)) : AnyShapeStyle(.ultraThinMaterial))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    private var formatDescription: String {
        switch format {
        case .wav:
            return "Lossless, high quality, large file size"
        case .m4a:
            return "Balanced quality and file size"
        case .aiff:
            return "Lossless, widely compatible"
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ExportOptionsView()
        .environmentObject(AudioManager())
}

struct ProcessingOverlayView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(2)
                
                Text("Merging and exporting...")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(40)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }
}
