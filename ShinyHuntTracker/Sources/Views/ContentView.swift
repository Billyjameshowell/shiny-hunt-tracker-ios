import SwiftUI

struct ContentView: View {
    @EnvironmentObject var huntStore: HuntStore
    @State private var showingAddHunt = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                if huntStore.isLoading && huntStore.hunts.isEmpty {
                    ProgressView()
                        .tint(.white)
                } else if huntStore.hunts.isEmpty {
                    emptyState
                } else {
                    huntList
                }

                if let message = huntStore.errorMessage {
                    errorBanner(message: message)
                        .zIndex(1)
                }
            }
            .navigationTitle("✨ Shiny Hunt")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color(hex: "1a1a2e"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddHunt = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.yellow)
                    }
                }
            }
            .sheet(isPresented: $showingAddHunt) {
                AddHuntView()
            }
            .task {
                await huntStore.loadHunts()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.yellow.opacity(0.6))

            Text("No hunts yet!")
                .font(.title2)
                .foregroundColor(.white)

            Text("Start hunting for your first shiny!")
                .font(.subheadline)
                .foregroundColor(.gray)

            Button {
                showingAddHunt = true
            } label: {
                Text("Start a Hunt")
                    .font(.headline)
                    .foregroundColor(Color(hex: "1a1a2e"))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
            }
            .padding(.top, 8)
        }
    }

    private var huntList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(huntStore.hunts) { hunt in
                    HuntCardView(hunt: hunt)
                }
            }
            .padding()
        }
        .refreshable {
            await huntStore.loadHunts()
        }
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color(hex: "1a1a2e"))
            Text(message)
                .font(.caption)
                .foregroundColor(Color(hex: "1a1a2e"))
                .lineLimit(2)
            Spacer()
            Button {
                huntStore.errorMessage = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.bold())
                    .foregroundColor(Color(hex: "1a1a2e"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.yellow)
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}
