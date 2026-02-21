import SwiftUI

struct ContentView: View {
    @StateObject private var engine = NoiseEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.95, blue: 1.0),
                        Color(red: 0.94, green: 0.97, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                VStack(spacing: 24) {
                    volumeSection
                    soundList
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .navigationTitle("Lullaby")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var volumeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundStyle(Color(red: 0.45, green: 0.42, blue: 0.65))
                Text("Volume")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            Slider(value: Binding(
                get: { Double(engine.volume) },
                set: { engine.volume = Float($0) }
            ), in: 0.1...1.0)
            .tint(Color(red: 0.55, green: 0.48, blue: 0.78))
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var soundList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(SoundKind.allCases) { kind in
                    SoundRow(
                        kind: kind,
                        isPlaying: engine.isPlaying && engine.currentKind == kind,
                        onTap: { engine.toggle(kind: kind) }
                    )
                }
            }
        }
    }
}

struct SoundRow: View {
    let kind: SoundKind
    let isPlaying: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(isPlaying ? Color(red: 0.55, green: 0.48, blue: 0.78).opacity(0.25) : Color.white.opacity(0.8))
                        .frame(width: 52, height: 52)
                    Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                        .font(.title2)
                        .foregroundStyle(isPlaying ? Color(red: 0.55, green: 0.48, blue: 0.78) : Color(red: 0.45, green: 0.42, blue: 0.65))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.rawValue)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(kind.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
