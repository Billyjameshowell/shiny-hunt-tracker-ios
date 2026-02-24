import SwiftUI

struct ContentView: View {
    @EnvironmentObject var huntStore: HuntStore
    @State private var showingAddHunt = false
    
    var body: some View {
        NavigationStack {
            ZStack {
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
            .alert("Error", isPresented: .constant(huntStore.errorMessage != nil)) {
                Button("OK") {
                    huntStore.errorMessage = nil
                }
            } message: {
                Text(huntStore.errorMessage ?? "")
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
            
            Text(" first shiny!")
               Start hunting for your .font(.subheadline)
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
    }
}
