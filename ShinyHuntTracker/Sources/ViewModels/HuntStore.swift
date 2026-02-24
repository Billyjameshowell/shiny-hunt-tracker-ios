import Foundation
import SwiftUI

@MainActor
class HuntStore: ObservableObject {
    @Published var hunts: [ShinyHunt] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let api = APIService()
    
    // MARK: - Load Hunts
    
    func loadHunts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            hunts = try await api.fetchHunts()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Create Hunt
    
    func startHunt(pokemonName: String, game: String, spriteURL: String) async {
        do {
            let newHunt = try await api.createHunt(
                pokemonName: pokemonName,
                game: game,
                spriteURL: spriteURL
            )
            hunts.insert(newHunt, at: 0)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Update Hunt Count
    
    func incrementCount(for hunt: ShinyHunt) async {
        guard let id = hunt.id else { return }
        
        // Optimistic update
        if let index = hunts.firstIndex(where: { $0.id == id }) {
            hunts[index].huntCount += 1
        }
        
        do {
            _ = try await api.updateHuntCount(id: id, count: hunt.huntCount + 1)
        } catch {
            // Revert on failure
            if let index = hunts.firstIndex(where: { $0.id == id }) {
                hunts[index].huntCount = hunt.huntCount
            }
            errorMessage = error.localizedDescription
        }
    }
    
    func decrementCount(for hunt: ShinyHunt) async {
        guard let id = hunt.id, hunt.huntCount > 0 else { return }
        
        // Optimistic update
        if let index = hunts.firstIndex(where: { $0.id == id }) {
            hunts[index].huntCount -= 1
        }
        
        do {
            _ = try await api.updateHuntCount(id: id, count: hunt.huntCount - 1)
        } catch {
            // Revert on failure
            if let index = hunts.firstIndex(where: { $0.id == id }) {
                hunts[index].huntCount = hunt.huntCount
            }
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Toggle Complete
    
    func toggleComplete(for hunt: ShinyHunt) async {
        guard let id = hunt.id else { return }
        
        // Optimistic update
        if let index = hunts.firstIndex(where: { $0.id == id }) {
            hunts[index].completed.toggle()
        }
        
        do {
            _ = try await api.toggleComplete(id: id, completed: !hunt.completed)
        } catch {
            // Revert on failure
            if let index = hunts.firstIndex(where: { $0.id == id }) {
                hunts[index].completed = hunt.completed
            }
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Delete Hunt
    
    func deleteHunt(_ hunt: ShinyHunt) async {
        guard let id = hunt.id else { return }
        
        // Optimistic update
        hunts.removeAll { $0.id == id }
        
        do {
            try await api.deleteHunt(id: id)
        } catch {
            errorMessage = error.localizedDescription
            // Reload to restore state
            await loadHunts()
        }
    }
    
    // MARK: - Search
    
    func searchPokemon(query: String) async -> [PokemonSearchResult] {
        guard query.count >= 2 else { return [] }
        
        do {
            return try await api.searchPokemon(query: query)
        } catch {
            errorMessage = error.localizedDescription
            return []
        }
    }
}
