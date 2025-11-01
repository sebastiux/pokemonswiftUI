//
//  PokemonViewModel.swift
//  Pokemones
//
//  Created by alumnos on 16/10/25.
//


import Foundation
import SwiftUI

@MainActor
class PokemonViewModel: ObservableObject {
    @Published var randomPokemons: [Pokemon] = []
    @Published var selectedPokemons: [Pokemon] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingSelection = false
    
    private let service = PokemonService()
    
    func loadRandomPokemons() async {
        isLoading = true
        errorMessage = nil
        
        do {
            randomPokemons = try await service.fetchRandomPokemons()
            selectedPokemons = []
            showingSelection = true
        } catch {
            errorMessage = "Falla en carga de pokemon \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func togglePokemonSelection(_ pokemon: Pokemon) {
        if let index = selectedPokemons.firstIndex(where: { $0.id == pokemon.id }) {
            selectedPokemons.remove(at: index)
        } else if selectedPokemons.count < 3 {
            selectedPokemons.append(pokemon)
        }
    }
    
    func isPokemonSelected(_ pokemon: Pokemon) -> Bool {
        selectedPokemons.contains(where: { $0.id == pokemon.id })
    }
    
    func confirmSelection() {
        showingSelection = false
        // Here you can handle what happens after selection
    }
    
    func resetSelection() {
        selectedPokemons = []
        randomPokemons = []
        showingSelection = true
    }
}
