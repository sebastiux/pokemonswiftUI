import SwiftUI

struct BattleView: View {
    let myTeam: TeamBattleData
    @StateObject private var battleService = BattleService()
    @State private var opponentTeam: TeamBattleData?
    @State private var isSearching = false
    @State private var showBattleAnimation = false
    @State private var pollingTask: Task<Void, Never>?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Pokemon-style gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.4, green: 0.7, blue: 1.0),
                        Color(red: 0.9, green: 0.95, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Title with Pokemon style
                    Text("ARENA DE BATALLA")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 2, y: 2)
                        .padding(.top)
                    
                    // My Team Pokemon Card
                    PokemonTeamCard(team: myTeam, title: "TU CLIKA")
                        .padding(.horizontal)
                    
                    // VS Badge
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 80, height: 80)
                            .shadow(radius: 5)
                        
                        Text("VS")
                            .font(.system(size: 32, weight: .black))
                            .foregroundColor(.white)
                    }
                    .padding(.vertical, 20)
                    
                    // Opponent Area
                    if let opponent = opponentTeam {
                        PokemonTeamCard(team: opponent, title: "RIVAL")
                            .padding(.horizontal)
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        // Waiting for opponent
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 4)
                                    .frame(width: 100, height: 100)
                                
                                if isSearching {
                                    Circle()
                                        .trim(from: 0, to: 0.7)
                                        .stroke(Color.white, lineWidth: 4)
                                        .frame(width: 100, height: 100)
                                        .rotationEffect(.degrees(isSearching ? 360 : 0))
                                        .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isSearching)
                                }
                                
                                Image(systemName: "questionmark")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white)
                            }
                            
                            Text(isSearching ? "BUSCANDO RIVAL..." : "ESPERANDO...")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .frame(height: 200)
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    VStack(spacing: 15) {
                        if !isSearching {
                            Button(action: {
                                Task {
                                    await startSearching()
                                }
                            }) {
                                HStack {
                                    Image(systemName: "magnifyingglass")
                                    Text("BUSCAR PELEA")
                                        .fontWeight(.bold)
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color.red, Color.red.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(15)
                                .shadow(color: .red.opacity(0.5), radius: 5, y: 3)
                            }
                        } else {
                            Button(action: {
                                cancelSearch()
                            }) {
                                HStack {
                                    Image(systemName: "xmark.circle")
                                    Text("CANCELAR")
                                        .fontWeight(.bold)
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray)
                                .cornerRadius(15)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        cancelSearch()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Volver")
                        }
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    }
                }
            }
            .fullScreenCover(isPresented: $showBattleAnimation) {
                if let opponent = opponentTeam, let result = battleService.battleResult {
                    PokemonBattleAnimationView(
                        myTeam: myTeam,
                        opponentTeam: opponent,
                        result: result,
                        myTeamName: "Mi Clika"
                    )
                }
            }
            .alert("Error", isPresented: .constant(battleService.errorMessage != nil)) {
                Button("OK") {
                    battleService.errorMessage = nil
                }
            } message: {
                Text(battleService.errorMessage ?? "")
            }
        }
        .onDisappear {
            cancelSearch()
        }
    }
    private func startSearching() async {
        isSearching = true
        
        do {
            let response = try await battleService.findMatch(team: myTeam)
            
            if response.matched {
                if let result = battleService.battleResult {
                    let opponentData = result.player1.teamName == "Mi Clika" ? result.player2 : result.player1
                    
                    withAnimation {
                        // Ahora pokemons nunca es nil, solo puede estar vacío
                        if !opponentData.pokemons.isEmpty {
                            opponentTeam = TeamBattleData(pokemons: opponentData.pokemons)
                        } else {
                            // Fallback: crear pokemon genérico si el array está vacío
                            let genericPokemon = PokemonBattleData(
                                id: 0,
                                name: "Rival Pokemon",
                                sprite: "",
                                varo: 0,
                                inteligencia: 0,
                                barrio: 0,
                                totalPower: opponentData.totalPower
                            )
                            opponentTeam = TeamBattleData(pokemons: [genericPokemon])
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        showBattleAnimation = true
                        isSearching = false
                    }
                }
            } else if let battleId = response.battleId {
                startPolling(battleId: battleId)
            }
        } catch {
            battleService.errorMessage = "Error buscando pelea: \(error.localizedDescription)"
            isSearching = false
        }
    }
    
    private func startPolling(battleId: String) {
        print("🔍 Iniciando polling para battleId: \(battleId)")
        
        pollingTask = Task {
            var pollCount = 0
            let maxPolls = 60 // 2 minutos máximo
            
            while !Task.isCancelled && isSearching && pollCount < maxPolls {
                pollCount += 1
                
                do {
                    try await Task.sleep(nanoseconds: 2_000_000_000) // 2 segundos
                    
                    print("🔄 Polling intento \(pollCount)...")
                    
                    if let battleState = try await battleService.getBattle(battleId: battleId) {
                        print("✅ Estado recibido: \(battleState.status)")
                        
                        if battleState.status == "finished", let result = battleService.battleResult {
                            await MainActor.run {
                                print("🎉 Mostrando resultado en UI")
                                
                                let opponentData = result.player1.teamName == "Mi Clika" ? result.player2 : result.player1
                                
                                withAnimation {
                                    // Ahora pokemons nunca es nil, solo puede estar vacío
                                    if !opponentData.pokemons.isEmpty {
                                        opponentTeam = TeamBattleData(pokemons: opponentData.pokemons)
                                    } else {
                                        // Fallback: crear pokemon genérico si el array está vacío
                                        let genericPokemon = PokemonBattleData(
                                            id: 0,
                                            name: "Rival Pokemon",
                                            sprite: "",
                                            varo: 0,
                                            inteligencia: 0,
                                            barrio: 0,
                                            totalPower: opponentData.totalPower
                                        )
                                        opponentTeam = TeamBattleData(pokemons: [genericPokemon])
                                    }
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                    showBattleAnimation = true
                                    isSearching = false
                                }
                            }
                            break
                        } else {
                            print("⏳ Batalla aún en estado: \(battleState.status)")
                        }
                    } else {
                        print("⏳ Esperando match... intento \(pollCount)/\(maxPolls)")
                    }
                } catch is CancellationError {
                    print("❌ Polling cancelado")
                    break
                } catch {
                    print("⚠️ Error en polling: \(error.localizedDescription)")
                    
                    if pollCount > 10 {
                        await MainActor.run {
                            battleService.errorMessage = "Error conectando al servidor"
                            isSearching = false
                        }
                        break
                    }
                }
            }
            
            if pollCount >= maxPolls {
                await MainActor.run {
                    battleService.errorMessage = "Tiempo de espera agotado"
                    isSearching = false
                }
            }
        }
    }
    
    private func cancelSearch() {
        isSearching = false
        pollingTask?.cancel()
        
        if let battleId = battleService.currentBattleId {
            Task {
                try? await battleService.cancelSearch(battleId: battleId)
            }
        }
    }
}

struct PokemonTeamCard: View {
    let team: TeamBattleData
    let title: String
    
    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            HStack(spacing: 15) {
                ForEach(team.pokemons.prefix(3), id: \.id) { pokemon in
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.9))
                                .frame(width: 70, height: 70)
                            
                            AsyncImage(url: URL(string: pokemon.sprite)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 60, height: 60)
                        }
                        
                        Text(pokemon.name.capitalized)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                }
            }
            
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.yellow)
                Text("PODER: \(team.teamTotalPower)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.5))
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 3)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
    }
}
