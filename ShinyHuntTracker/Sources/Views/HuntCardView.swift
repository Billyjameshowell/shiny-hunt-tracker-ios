import SwiftUI

struct HuntCardView: View {
    let hunt: ShinyHunt
    @EnvironmentObject var huntStore: HuntStore
    @State private var showingDeleteAlert = false

    var body: some View {
        VStack(spacing: 12) {
            // Pokemon Sprite
            AsyncImage(url: URL(string: hunt.spriteURL)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                case .failure:
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                case .empty:
                    ProgressView()
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 100, height: 100)

            // Pokemon Name
            Text(hunt.pokemonName.capitalized)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            // Game
            Text(hunt.game)
                .font(.subheadline)
                .foregroundColor(.gray)

            // Counter
            HStack(spacing: 20) {
                Button {
                    Task {
                        await huntStore.decrementCount(for: hunt)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title)
                        .foregroundColor(.yellow)
                }
                .buttonStyle(.plain)
                .disabled(hunt.huntCount == 0)

                Text(hunt.huntCount.formatted())
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.yellow)
                    .frame(minWidth: 80)

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    Task {
                        await huntStore.incrementCount(for: hunt)
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                        .foregroundColor(.yellow)
                }
                .buttonStyle(.plain)
            }

            // Complete Button
            Button {
                Task {
                    await huntStore.toggleComplete(for: hunt)
                }
            } label: {
                Text(hunt.completed ? "✓ Caught!" : "Mark Caught")
                    .font(.headline)
                    .foregroundColor(hunt.completed ? Color(hex: "1a1a2e") : .green)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(hunt.completed ? Color.green : Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.green, lineWidth: 2)
                            )
                    )
            }
            .buttonStyle(.plain)

            // Delete Button
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Text("Delete")
                    .font(.caption)
                    .foregroundColor(.red.opacity(0.7))
            }
            .buttonStyle(.plain)
            .alert("Delete Hunt?", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    Task {
                        await huntStore.deleteHunt(hunt)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Remove the hunt for \(hunt.pokemonName.capitalized)? This can't be undone.")
            }

            // Date Started
            Text("Started: \(hunt.dateStarted.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption2)
                .foregroundColor(hunt.completed ? .green : .gray)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: hunt.completed
                            ? [Color(hex: "1a3a2e"), Color(hex: "16213e")]
                            : [Color(hex: "16213e"), Color(hex: "1a1a2e")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(hunt.completed ? Color.green.opacity(0.5) : Color.clear, lineWidth: 2)
        )
    }
}
