//
//  PokemonService.swift
//  Pokemones
//
//  Created by alumnos on 16/10/25.
//


import Foundation
import Combine

class PokemonService: ObservableObject {
    private let baseURL = "https://pokeapi.co/api/v2"
    private var cancellables = Set<AnyCancellable>()
    
    func fetchRandomPokemons(count: Int = 5) async throws -> [Pokemon] {
        // Pokemon IDs range from 1 to 1010 (as of Gen 9)
        let maxPokemonId = 1010
        let randomIds = (1...count).map { _ in Int.random(in: 1...maxPokemonId) }
        
        var pokemons: [Pokemon] = []
        
        for id in randomIds {
            let pokemon = try await fetchPokemon(id: id)
            pokemons.append(pokemon)
        }
        
        return pokemons
    }
    
    func fetchPokemon(id: Int) async throws -> Pokemon {
        guard let url = URL(string: "\(baseURL)/pokemon/\(id)") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let pokemon = try JSONDecoder().decode(Pokemon.self, from: data)
        return pokemon
    }
}