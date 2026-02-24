import SwiftUI

struct AddHuntView: View {
    @EnvironmentObject var huntStore: HuntStore
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var searchResults: [PokemonSearchResult] = []
    @State private var selectedPokemon: PokemonSearchResult?
    @State private var selectedGame: PokemonGame?
    @State private var isSearching = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Search Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Search Pokemon")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            
                            TextField("e.g., pikachu, charizard", text: $searchText)
                                .textFieldStyle(.plain)
                                .foregroundColor(.white)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .onChange(of: searchText) { _, newValue in
                                    performSearch(query: newValue)
                                }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "16213e"))
                        )
                    }
                    
                    // Search Results
                    if !searchResults.isEmpty {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(searchResults, id: \.id) { pokemon in
                                    Button {
                                        selectedPokemon = pokemon
                                        searchResults = []
                                        searchText = ""
                                    } label: {
                                        HStack {
                                            AsyncImage(url: URL(string: pokemon.sprite)) { image in
                                                image.resizable().aspectRatio(contentMode: .fit)
                                            } placeholder: {
                                                ProgressView()
                                            }
                                            .frame(width: 40, height: 40)
                                            
                                            Text(pokemon.name.capitalized)
                                                .foregroundColor(.white)
                                            
                                            Spacer()
                                            
                                            if selectedPokemon?.id == pokemon.id {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.yellow)
                                            }
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedPokemon?.id == pokemon.id 
                                                      ? Color.yellow.opacity(0.2) 
                                                      : Color(hex: "16213e"))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    
                    // Selected Pokemon Preview
                    if let pokemon = selectedPokemon {
                        VStack(spacing: 8) {
                            Text("Selected")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            AsyncImage(url: URL(string: pokemon.sprite)) { image in
                                image.resizable().aspectRatio(contentMode: .fit)
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 80, height: 80)
                            
                            Text(pokemon.name.capitalized)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding()
                    }
                    
                    // Game Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select Game")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(PokemonGame.allCases) { game in
                                    Button {
                                        selectedGame = game
                                    } label: {
                                        Text(game.displayName)
                                            .font(.subheadline)
                                            .foregroundColor(selectedGame == game ? Color(hex: "1a1a2e") : .white)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(
                                                Capsule()
                                                    .fill(selectedGame == game ? Color.yellow : Color(hex: "16213e"))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Start Hunt Button
                    Button {
                        guard let pokemon = selectedPokemon, let game = selectedGame else { return }
                        Task {
                            await huntStore.startHunt(
                                pokemonName: pokemon.name,
                                game: game.displayName,
                                spriteURL: pokemon.sprite
                            )
                            dismiss()
                        }
                    } label: {
                        Text("Start Hunt")
                            .font(.headline)
                            .foregroundColor(Color(hex: "1a1a2e"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedPokemon == nil || selectedGame == nil)
                    .opacity(selectedPokemon != nil && selectedGame != nil ? 1 : 0.5)
                }
                .padding()
            }
            .navigationTitle("New Hunt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: "1a1a2e"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.yellow)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func performSearch(query: String) {
        guard query.count >= 2 else {
            searchResults = []
            return
        }
        
        isSearching = true
        
        Task {
            let results = await huntStore.searchPokemon(query: query)
            await MainActor.run {
                searchResults = results
                isSearching = false
            }
        }
    }
}
