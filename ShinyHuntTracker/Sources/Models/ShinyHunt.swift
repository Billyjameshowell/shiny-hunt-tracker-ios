import Foundation

struct ShinyHunt: Identifiable, Codable, Equatable {
    var id: Int?
    let pokemonName: String
    let game: String
    let spriteURL: String
    var huntCount: Int
    let dateStarted: Date
    var completed: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case pokemonName = "pokemon_name"
        case game
        case spriteURL = "sprite_url"
        case huntCount = "hunt_count"
        case dateStarted = "date_started"
        case completed
    }

    init(id: Int? = nil, pokemonName: String, game: String, spriteURL: String, huntCount: Int = 0, dateStarted: Date = Date(), completed: Bool = false) {
        self.id = id
        self.pokemonName = pokemonName
        self.game = game
        self.spriteURL = spriteURL
        self.huntCount = huntCount
        self.dateStarted = dateStarted
        self.completed = completed
    }
}

enum PokemonGame: String, CaseIterable, Identifiable {
    case redBlue = "Red/Blue"
    case goldSilver = "Gold/Silver"
    case fireRedLeafGreen = "FireRed/LeafGreen"
    case rubySapphire = "Ruby/Sapphire"
    case diamondPearl = "Diamond/Pearl"
    case blackWhite = "Black/White"
    case xY = "X/Y"
    case sunMoon = "Sun/Moon"
    case swordShield = "Sword/Shield"
    case legendsArceus = "Legends: Arceus"
    case scarletViolet = "Scarlet/Violet"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var generation: Int {
        switch self {
        case .redBlue: return 1
        case .goldSilver: return 2
        case .fireRedLeafGreen, .rubySapphire: return 3
        case .diamondPearl: return 4
        case .blackWhite: return 5
        case .xY: return 6
        case .sunMoon: return 7
        case .swordShield, .legendsArceus: return 8
        case .scarletViolet: return 9
        }
    }
}

struct PokemonSearchResult: Codable {
    let name: String
    let sprite: String
    let id: Int

    var shinySprite: String {
        "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/shiny/\(id).png"
    }
}
