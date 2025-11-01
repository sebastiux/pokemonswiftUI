import Foundation

struct Pokemon: Codable, Identifiable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let sprites: Sprites
    let types: [TypeElement]
    let stats: [Stat]
    let base_experience: Int?
    
    // Get 3 random stats and assign them to our custom names
    var battleStats: CustomBattleStats {
        // Get all base stats values
        let allStats = stats.map { $0.base_stat }
        
        // Randomly pick 3 different stats
        let shuffled = allStats.shuffled()
        let varo = shuffled[0]
        let inteligencia = shuffled[1]
        let barrio = shuffled[2]
        
        return CustomBattleStats(
            varo: varo,
            inteligencia: inteligencia,
            barrio: barrio
        )
    }
    
    // Calculate total battle power
    var totalBattlePower: Int {
        let stats = battleStats
        return (stats.varo * 3) + (stats.inteligencia * 1) + (stats.barrio * 4)
    }
    
    // Convert to battle-ready format for your API
    func toBattleFormat() -> PokemonBattleData {
        let customStats = battleStats
        return PokemonBattleData(
            id: id,
            name: name,
            sprite: sprites.front_default ?? sprites.other?.officialArtwork?.front_default ?? "",
            varo: customStats.varo,
            inteligencia: customStats.inteligencia,
            barrio: customStats.barrio,
            totalPower: totalBattlePower
        )
    }
    
    struct Sprites: Codable {
        let front_default: String?
        let back_default: String?
        let other: Other?
        
        struct Other: Codable {
            let officialArtwork: OfficialArtwork?
            
            enum CodingKeys: String, CodingKey {
                case officialArtwork = "official-artwork"
            }
        }
        
        struct OfficialArtwork: Codable {
            let front_default: String?
        }
    }
    
    struct TypeElement: Codable {
        let type: TypeInfo
    }
    
    struct TypeInfo: Codable {
        let name: String
    }
    
    struct Stat: Codable {
        let base_stat: Int
        let effort: Int
        let stat: StatInfo
    }
    
    struct StatInfo: Codable {
        let name: String
    }
}

// Custom battle stats structure
struct CustomBattleStats {
    let varo: Int
    let inteligencia: Int
    let barrio: Int
    
    var total: Int {
        (varo * 3) + (inteligencia * 1) + (barrio * 4)
    }
}

// Battle-ready data structure for your fighting API
struct PokemonBattleData: Codable {
    let id: Int
    let name: String
    let sprite: String
    let varo: Int
    let inteligencia: Int
    let barrio: Int
    let totalPower: Int
    
    // Convert to JSON for API
    func toJSON() -> Data? {
        try? JSONEncoder().encode(self)
    }
    
    // Convert to Dictionary for API
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "name": name,
            "sprite": sprite,
            "varo": varo,
            "inteligencia": inteligencia,
            "barrio": barrio,
            "totalPower": totalPower
        ]
    }
}

// Team structure for battle
struct TeamBattleData: Codable {
    let teamId: String
    let pokemons: [PokemonBattleData]
    let teamTotalPower: Int
    
    init(teamId: String = UUID().uuidString, pokemons: [PokemonBattleData]) {
        self.teamId = teamId
        self.pokemons = pokemons
        self.teamTotalPower = pokemons.reduce(0) { $0 + $1.totalPower }
    }
    
    func toJSON() -> Data? {
        try? JSONEncoder().encode(self)
    }
}
