import Foundation

class BattleService: ObservableObject {
    private let baseURL = "https://pokeserver.netlify.app/.netlify/functions"
    
    @Published var isBattling = false
    @Published var battleResult: BattleAPIResponse?
    @Published var errorMessage: String?
    @Published var currentBattleId: String?
    
    // Prepare team data for battle API
    func prepareTeamForBattle(_ pokemons: [Pokemon]) -> TeamBattleData {
        let battleTeam = pokemons.map { $0.toBattleFormat() }
        return TeamBattleData(pokemons: battleTeam)
    }
    
    // Find match usando el servidor Netlify
    func findMatch(team: TeamBattleData) async throws -> MatchResponse {
        guard let url = URL(string: "\(baseURL)/find-match") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        let battleData: [String: Any] = [
            "teamName": "Mi Clika",
            "pokemons": team.pokemons.map { pokemon in
                [
                    "id": pokemon.id,
                    "name": pokemon.name,
                    "sprite": pokemon.sprite,
                    "varo": pokemon.varo,
                    "inteligencia": pokemon.inteligencia,
                    "barrio": pokemon.barrio,
                    "totalPower": pokemon.totalPower
                ]
            },
            "totalPower": team.teamTotalPower
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: battleData)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            print("❌ Error en find-match: Status code \(statusCode)")
            throw URLError(.badServerResponse)
        }
        
        let matchResponse = try JSONDecoder().decode(MatchResponse.self, from: data)
        print("✅ Match response: matched=\(matchResponse.matched), battleId=\(matchResponse.battleId ?? "nil")")
        
        if matchResponse.matched, let result = matchResponse.result {
            await MainActor.run {
                self.battleResult = BattleAPIResponse(
                    battleId: matchResponse.battleId ?? "",
                    winner: result.winner,
                    winnerPower: result.winnerPower,
                    loserPower: result.loserPower,
                    scoreDifference: result.scoreDifference,
                    player1: result.player1,
                    player2: result.player2
                )
            }
        } else {
            await MainActor.run {
                self.currentBattleId = matchResponse.battleId
            }
        }
        
        return matchResponse
    }
    
    // Obtener estado de batalla (para polling)
    func getBattle(battleId: String) async throws -> BattleState? {
        guard let url = URL(string: "\(baseURL)/get-battle?battleId=\(battleId)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode == 404 {
            print("⏳ Batalla aún no lista (404)")
            return nil
        }
        
        if !(200...299).contains(httpResponse.statusCode) {
            print("❌ Error HTTP: \(httpResponse.statusCode)")
            throw URLError(.badServerResponse)
        }
        
        let battleState = try JSONDecoder().decode(BattleState.self, from: data)
        print("📊 Estado de batalla: \(battleState.status)")
        
        if battleState.status == "finished", let result = battleState.result {
            print("🏆 Batalla terminada! Ganador: \(result.winner)")
            await MainActor.run {
                self.battleResult = BattleAPIResponse(
                    battleId: battleId,
                    winner: result.winner,
                    winnerPower: result.winnerPower,
                    loserPower: result.loserPower,
                    scoreDifference: result.scoreDifference,
                    player1: result.player1,
                    player2: result.player2
                )
            }
        }
        
        return battleState
    }
    
    // Cancelar búsqueda
    func cancelSearch(battleId: String) async throws {
        guard let url = URL(string: "\(baseURL)/cancel-search") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let cancelData: [String: String] = ["battleId": battleId]
        request.httpBody = try JSONSerialization.data(withJSONObject: cancelData)
        
        _ = try await URLSession.shared.data(for: request)
    }
}

// MARK: - Modelos

struct MatchResponse: Codable {
    let battleId: String?
    let matched: Bool
    let status: String?
    let result: BattleResult?
}

struct BattleState: Codable {
    let battleId: String
    let status: String
    let createdAt: String?
    let matchedAt: String?
    let result: BattleResult?
}

struct BattleResult: Codable {
    let winner: String
    let winnerPower: Int
    let loserPower: Int
    let scoreDifference: Int
    let player1: PlayerResult
    let player2: PlayerResult
}

struct PlayerResult: Codable {
    let teamName: String
    let totalPower: Int
    let isWinner: Bool
    let pokemons: [PokemonBattleData]
    
    enum CodingKeys: String, CodingKey {
        case teamName, totalPower, isWinner, pokemons
    }
    
    // Decoder personalizado que maneja cuando pokemons no existe
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        teamName = try container.decode(String.self, forKey: .teamName)
        totalPower = try container.decode(Int.self, forKey: .totalPower)
        isWinner = try container.decode(Bool.self, forKey: .isWinner)
        // Si pokemons no existe o falla al decodificar, usar array vacío
        pokemons = (try? container.decode([PokemonBattleData].self, forKey: .pokemons)) ?? []
    }
    
    // Encoder normal
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(teamName, forKey: .teamName)
        try container.encode(totalPower, forKey: .totalPower)
        try container.encode(isWinner, forKey: .isWinner)
        try container.encode(pokemons, forKey: .pokemons)
    }
}

struct BattleAPIResponse {
    let battleId: String
    let winner: String
    let winnerPower: Int
    let loserPower: Int
    let scoreDifference: Int
    let player1: PlayerResult
    let player2: PlayerResult
}

struct TeamRegistrationResponse: Codable {
    let success: Bool
    let teamId: String
    let message: String
}
