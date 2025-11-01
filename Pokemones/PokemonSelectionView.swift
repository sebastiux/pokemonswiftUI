//
//  PokemonSelectionView.swift
//  Pokemones
//
//  Created by alumnos on 16/10/25.
//


import SwiftUI

struct PokemonSelectionView: View {
    @StateObject private var viewModel = PokemonViewModel()
    @State private var showingTeam = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(colors: [Color.red.opacity(0.1), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    if viewModel.isLoading {
                        ProgressView("Cargando Pokemon...")
                            .font(.title2)
                            .padding()
                    } else if viewModel.showingSelection && !viewModel.randomPokemons.isEmpty {
                        // Selection counter
                        HStack {
                            Text("Elige 3 Gallazos")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Text("\(viewModel.selectedPokemons.count)/3")
                                .font(.title3)
                                .foregroundColor(viewModel.selectedPokemons.count == 3 ? .green : .gray)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal)
                        
                        // Pokemon Grid
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                ForEach(viewModel.randomPokemons) { pokemon in
                                    PokemonCardView(
                                        pokemon: pokemon,
                                        isSelected: viewModel.isPokemonSelected(pokemon),
                                        action: {
                                            viewModel.togglePokemonSelection(pokemon)
                                        }
                                    )
                                    .disabled(viewModel.selectedPokemons.count >= 3 && !viewModel.isPokemonSelected(pokemon))
                                    .opacity(viewModel.selectedPokemons.count >= 3 && !viewModel.isPokemonSelected(pokemon) ? 0.5 : 1.0)
                                }
                            }
                            .padding()
                        }
                        
                        // Action Buttons
                        HStack(spacing: 16) {
                            Button(action: {
                                Task {
                                    await viewModel.loadRandomPokemons()
                                }
                            }) {
                                Label("Nuevo Pokémon", systemImage: "arrow.clockwise")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.orange)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            
                            Button(action: {
                                viewModel.confirmSelection()
                                showingTeam = true
                            }) {
                                Label("Confirmar Clika", systemImage: "checkmark.circle.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(viewModel.selectedPokemons.count == 3 ? Color.green : Color.gray)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            .disabled(viewModel.selectedPokemons.count != 3)
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                        
                    } else if !viewModel.showingSelection && !viewModel.selectedPokemons.isEmpty {
                        TeamView(pokemons: viewModel.selectedPokemons) {
                            viewModel.resetSelection()
                            Task {
                                await viewModel.loadRandomPokemons()
                            }
                        }
                    } else {
                        // Initial state
                        VStack(spacing: 20) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 60))
                                .foregroundColor(.red)
                            
                            Text("Listo para la pelea?")
                                .font(.title)
                                .fontWeight(.bold)
                            
                            Button(action: {
                                Task {
                                    await viewModel.loadRandomPokemons()
                                }
                            }) {
                                Text("Cacha tu pokemon")
                                    .font(.headline)
                                    .padding()
                                    .frame(width: 200)
                                    .background(Color.red)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Clikas Pokemon")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct TeamView: View {
    let pokemons: [Pokemon]
    let onReset: () -> Void
    @StateObject private var battleService = BattleService()
    @State private var showingBattleData = false
    @State private var showingBattle = false
    @State private var teamBattleData: TeamBattleData?
    
    var teamTotalPower: Int {
        pokemons.reduce(0) { $0 + $1.totalBattlePower }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Team Header
                VStack(spacing: 8) {
                    Text("Tu clika")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("El poder de tu clika es: \(teamTotalPower)")
                        .font(.title2)
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                }
                .padding(.bottom)
                
                // Pokemon Cards with Stats
                ForEach(pokemons) { pokemon in
                    PokemonStatsView(pokemon: pokemon)
                }
                
                // Battle and Action Buttons
                VStack(spacing: 12) {
                    // Go to Battle Arena
                    Button(action: {
                        teamBattleData = battleService.prepareTeamForBattle(pokemons)
                        showingBattle = true
                    }) {
                        Label("Ir a la Arena", systemImage: "figure.boxing")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(
                                    colors: [Color.purple, Color.purple.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .shadow(color: Color.purple.opacity(0.3), radius: 5, x: 0, y: 3)
                    }
                    
                    // ← ELIMINADO EL BOTÓN "Listo para el desorden"
                    
                    Button(action: onReset) {
                        Text("Crea Nueva Clika")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .padding(.top)
            }
            .padding()
        }
        .fullScreenCover(isPresented: $showingBattle) {
            if let battleData = teamBattleData {
                BattleView(myTeam: battleData)
            }
        }
    }
}
// View to display battle-ready data
struct BattleDataView: View {
    let teamData: TeamBattleData
    @State private var copiedToClipboard = false
    
    var jsonString: String {
        if let data = teamData.toJSON(),
           let string = String(data: data, encoding: .utf8) {
            return string
        }
        return "{}"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Team Summary
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Team ID: \(teamData.teamId)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text("Total Power: \(teamData.teamTotalPower)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Pokemon Details
                    ForEach(teamData.pokemons, id: \.id) { pokemon in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(pokemon.name.capitalized)
                                .font(.headline)
                            
                            HStack(spacing: 20) {
                                Label("\(pokemon.varo)", systemImage: "flame.fill")
                                    .foregroundColor(.orange)
                                
                                Label("\(pokemon.inteligencia)", systemImage: "brain")
                                    .foregroundColor(.blue)
                                
                                Label("\(pokemon.barrio)", systemImage: "house.fill")
                                    .foregroundColor(.purple)
                            }
                            .font(.caption)
                            
                            Text("Power: \(pokemon.totalPower)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(radius: 2)
                    }
                    
                    // JSON Data
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Battle Data (JSON)")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button(action: {
                                UIPasteboard.general.string = jsonString
                                copiedToClipboard = true
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    copiedToClipboard = false
                                }
                            }) {
                                Image(systemName: copiedToClipboard ? "checkmark.circle.fill" : "doc.on.doc")
                                    .foregroundColor(copiedToClipboard ? .green : .blue)
                            }
                        }
                        
                        ScrollView(.horizontal) {
                            Text(jsonString)
                                .font(.system(.caption, design: .monospaced))
                                .padding()
                                .background(Color.black)
                                .foregroundColor(.green)
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Datos de Pelea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salir") {
                        // Dismiss
                    }
                }
            }
        }
    }
}
