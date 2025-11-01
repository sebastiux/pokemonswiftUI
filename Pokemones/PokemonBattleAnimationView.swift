import SwiftUI

struct PokemonBattleAnimationView: View {
    let myTeam: TeamBattleData
    let opponentTeam: TeamBattleData
    let result: BattleAPIResponse
    let myTeamName: String
    @Environment(\.dismiss) var dismiss
    
    @State private var showMyPokemon = false
    @State private var showOpponentPokemon = false
    @State private var myHP: Double = 100
    @State private var opponentHP: Double = 100
    @State private var battleLog: [String] = []
    @State private var currentLogIndex = 0
    @State private var showAttackEffect = false
    @State private var attackFromPlayer = true
    @State private var battleComplete = false
    @State private var showResultScreen = false
    
    var didIWin: Bool {
        result.player1.teamName == myTeamName ? result.player1.isWinner : result.player2.isWinner
    }
    
    var myPokemon: PokemonBattleData {
        myTeam.pokemons[0]
    }
    
    var opponentPokemon: PokemonBattleData {
        opponentTeam.pokemons[0]
    }
    
    var body: some View {
        ZStack {
            // Background with sky gradient
            LinearGradient(
                colors: [
                    Color(red: 0.53, green: 0.81, blue: 0.92),
                    Color(red: 0.68, green: 0.85, blue: 0.90),
                    Color(red: 0.87, green: 0.92, blue: 0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Opponent Pokemon Area
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        // Opponent Info Box (más pequeña y elegante)
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(opponentPokemon.name.uppercased())
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                // HP Bar
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 4) {
                                        Text("HP")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                    
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(height: 6)
                                            
                                            Rectangle()
                                                .fill(opponentHP > 50 ? Color.green : opponentHP > 20 ? Color.yellow : Color.red)
                                                .frame(width: geo.size.width * (opponentHP / 100), height: 6)
                                                .animation(.easeInOut(duration: 0.5), value: opponentHP)
                                        }
                                        .cornerRadius(3)
                                    }
                                    .frame(height: 6)
                                }
                            }
                            
                            Text("Lv\(Int.random(in: 45...55))")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.75))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                                )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 5)
                        .padding(.trailing, 20)
                        
                        // Opponent Pokemon con mejor visualización
                        if showOpponentPokemon {
                            PokemonSpriteView(
                                spriteURL: opponentPokemon.sprite,
                                pokemonName: opponentPokemon.name,
                                isOpponent: true
                            )
                            .scaleEffect(attackFromPlayer && showAttackEffect ? 0.9 : 1.0)
                            .offset(x: attackFromPlayer && showAttackEffect ? -10 : 0)
                            .animation(.easeInOut(duration: 0.2), value: showAttackEffect)
                            .frame(width: 160, height: 160)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .opacity
                            ))
                        }
                    }
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Battle Platform - Opponent (mejorada)
                ZStack {
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [Color.green.opacity(0.4), Color.green.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 180, height: 40)
                        .blur(radius: 3)
                        .offset(y: 5)
                    
                    Ellipse()
                        .fill(Color.green.opacity(0.5))
                        .frame(width: 180, height: 30)
                }
                .offset(y: -30)
                
                Spacer()
                
                // My Pokemon Area
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        // My Pokemon con mejor visualización
                        if showMyPokemon {
                            PokemonSpriteView(
                                spriteURL: myPokemon.sprite,
                                pokemonName: myPokemon.name,
                                isOpponent: false
                            )
                            .scaleEffect(!attackFromPlayer && showAttackEffect ? 1.1 : 1.0)
                            .offset(x: !attackFromPlayer && showAttackEffect ? 10 : 0)
                            .animation(.easeInOut(duration: 0.2), value: showAttackEffect)
                            .frame(width: 200, height: 200)
                            .transition(.asymmetric(
                                insertion: .move(edge: .leading).combined(with: .opacity),
                                removal: .opacity
                            ))
                        }
                        
                        // My Info Box (más grande y detallada)
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(myPokemon.name.uppercased())
                                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                
                                // HP Bar con número
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 4) {
                                        Text("HP")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                        
                                        Text("\(Int(myHP))/100")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundColor(.white)
                                    }
                                    
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Rectangle()
                                                .fill(Color.white)
                                                .frame(height: 8)
                                            
                                            Rectangle()
                                                .fill(myHP > 50 ? Color.green : myHP > 20 ? Color.yellow : Color.red)
                                                .frame(width: geo.size.width * (myHP / 100), height: 8)
                                                .animation(.easeInOut(duration: 0.5), value: myHP)
                                        }
                                        .cornerRadius(4)
                                    }
                                    .frame(height: 8)
                                }
                            }
                            
                            Text("Lv\(Int.random(in: 45...55))")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.black.opacity(0.75))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                                )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 5)
                        .padding(.leading, 20)
                    }
                    
                    Spacer()
                }
                .padding(.bottom, 30)
                
                // Battle Platform - Player (mejorada)
                ZStack {
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [Color.brown.opacity(0.5), Color.brown.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 220, height: 50)
                        .blur(radius: 4)
                        .offset(y: 5)
                    
                    Ellipse()
                        .fill(Color.brown.opacity(0.6))
                        .frame(width: 220, height: 40)
                }
                .offset(y: -150)
                
                Spacer()
                
                // Battle Log Box (mejorada)
                VStack(alignment: .leading, spacing: 8) {
                    if currentLogIndex < battleLog.count {
                        Text(battleLog[currentLogIndex])
                            .font(.system(size: 15, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(height: 90)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black.opacity(0.85))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.blue.opacity(0.8), Color.blue.opacity(0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        )
                )
                .padding()
                .shadow(color: .black.opacity(0.5), radius: 10)
            }
            
            // Attack Effect mejorado
            if showAttackEffect {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.yellow, Color.orange, Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    ForEach(0..<8) { i in
                        Rectangle()
                            .fill(Color.yellow)
                            .frame(width: 4, height: 30)
                            .offset(y: -40)
                            .rotationEffect(.degrees(Double(i) * 45))
                    }
                }
                .position(
                    x: attackFromPlayer ? UIScreen.main.bounds.width * 0.7 : UIScreen.main.bounds.width * 0.3,
                    y: attackFromPlayer ? UIScreen.main.bounds.height * 0.3 : UIScreen.main.bounds.height * 0.6
                )
                .transition(.scale.combined(with: .opacity))
            }
            
            // Result Screen Overlay
            if showResultScreen {
                BattleResultOverlay(didWin: didIWin, result: result, myTeamName: myTeamName) {
                    dismiss()
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            // Log para debugging
            print("🎮 Batalla iniciando")
            print("👤 Mi Pokemon: \(myPokemon.name) - Sprite: \(myPokemon.sprite)")
            print("👤 Oponente: \(opponentPokemon.name) - Sprite: \(opponentPokemon.sprite)")
            startBattle()
        }
    }
    
    func startBattle() {
        withAnimation(.spring(duration: 0.5)) {
            showOpponentPokemon = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(duration: 0.5)) {
                showMyPokemon = true
            }
        }
        
        battleLog = [
            "¡Un \(opponentPokemon.name.uppercased()) salvaje apareció!",
            "¡Ve, \(myPokemon.name.uppercased())!",
            "\(myPokemon.name.uppercased()) usó ATAQUE!",
            "¡Es muy efectivo!",
            "\(opponentPokemon.name.uppercased()) usó PLACAJE!",
            didIWin ? "¡\(opponentPokemon.name.uppercased()) se debilitó!" : "¡\(myPokemon.name.uppercased()) se debilitó!",
            didIWin ? "¡Ganaste la batalla!" : "¡Perdiste la batalla!"
        ]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            nextBattleAction()
        }
    }
    
    func nextBattleAction() {
        guard currentLogIndex < battleLog.count else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation {
                    showResultScreen = true
                }
            }
            return
        }
        
        withAnimation {
            currentLogIndex += 1
        }
        
        if currentLogIndex == 2 || currentLogIndex == 4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                performAttack(fromPlayer: currentLogIndex == 2)
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            nextBattleAction()
        }
    }
    
    func performAttack(fromPlayer: Bool) {
        attackFromPlayer = fromPlayer
        
        withAnimation(.easeInOut(duration: 0.2)) {
            showAttackEffect = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showAttackEffect = false
            }
            
            let damage = Double.random(in: 15...30)
            withAnimation(.easeInOut(duration: 0.5)) {
                if fromPlayer {
                    opponentHP = max(0, opponentHP - damage)
                } else {
                    myHP = max(0, myHP - damage)
                }
            }
        }
    }
}

// NUEVO: Componente mejorado para mostrar sprites
struct PokemonSpriteView: View {
    let spriteURL: String
    let pokemonName: String
    let isOpponent: Bool
    
    var body: some View {
        ZStack {
            // Glow effect
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
            
            // Pokemon Image
            if !spriteURL.isEmpty, let url = URL(string: spriteURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .scaleEffect(1.5)
                    case .success(let image):
                        image
                            .resizable()
                            .interpolation(.none) // Pixel art style
                            .aspectRatio(contentMode: .fit)
                    case .failure(_):
                        // Fallback to placeholder
                        PokemonPlaceholder(name: pokemonName, isOpponent: isOpponent)
                    @unknown default:
                        PokemonPlaceholder(name: pokemonName, isOpponent: isOpponent)
                    }
                }
            } else {
                // No URL provided
                PokemonPlaceholder(name: pokemonName, isOpponent: isOpponent)
            }
        }
    }
}

// Placeholder mejorado cuando no hay sprite
struct PokemonPlaceholder: View {
    let name: String
    let isOpponent: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            isOpponent ? Color.red.opacity(0.3) : Color.blue.opacity(0.3),
                            isOpponent ? Color.red.opacity(0.6) : Color.blue.opacity(0.6)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 120, height: 120)
            
            VStack(spacing: 8) {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.white)
                
                Text(name.prefix(3).uppercased())
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
        }
    }
}

// Result Overlay ya existente (sin cambios)
struct BattleResultOverlay: View {
    let didWin: Bool
    let result: BattleAPIResponse
    let myTeamName: String
    let onDismiss: () -> Void
    
    @State private var scale: CGFloat = 0
    @State private var showDetails = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                ZStack {
                    Circle()
                        .fill(didWin ? Color.yellow : Color.gray)
                        .frame(width: 150, height: 150)
                        .shadow(color: didWin ? .yellow : .gray, radius: 20)
                    
                    Image(systemName: didWin ? "trophy.fill" : "xmark.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }
                .scaleEffect(scale)
                .onAppear {
                    withAnimation(.spring(duration: 0.8, bounce: 0.6)) {
                        scale = 1.0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        withAnimation {
                            showDetails = true
                        }
                    }
                }
                
                if showDetails {
                    VStack(spacing: 15) {
                        Text(didWin ? "¡VICTORIA!" : "DERROTA")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                            .foregroundColor(didWin ? .yellow : .red)
                            .shadow(color: .black, radius: 2)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text(result.player1.teamName)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("\(result.player1.totalPower)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(result.player1.isWinner ? .green : .red)
                            }
                            
                            Divider()
                                .background(Color.white)
                            
                            HStack {
                                Text(result.player2.teamName)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("\(result.player2.totalPower)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(result.player2.isWinner ? .green : .red)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white, lineWidth: 2)
                                )
                        )
                        .padding(.horizontal)
                        
                        Button(action: onDismiss) {
                            Text("CONTINUAR")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.blue)
                                )
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding()
        }
    }
}
