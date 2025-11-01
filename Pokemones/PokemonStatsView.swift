//
//  PokemonStatsView.swift
//  Pokemones
//
//  Created by alumnos on 16/10/25.
//


import SwiftUI

struct PokemonStatsView: View {
    let pokemon: Pokemon
    @State private var showStats = false
    
    var battleStats: CustomBattleStats {
        pokemon.battleStats
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                AsyncImage(url: URL(string: pokemon.sprites.front_default ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 60, height: 60)
                
                VStack(alignment: .leading) {
                    Text(pokemon.name.capitalized)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Poder de gallo: \(pokemon.totalBattlePower)")
                        .font(.headline)
                        .foregroundColor(.green)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Custom Stats
            VStack(spacing: 10) {
                StatRow(
                    name: "Varo",
                    value: battleStats.varo,
                    multiplier: 3,
                    color: .orange,
                    maxValue: 255
                )
                
                StatRow(
                    name: "Inteligencia",
                    value: battleStats.inteligencia,
                    multiplier: 1,
                    color: .blue,
                    maxValue: 255
                )
                
                StatRow(
                    name: "Barrio",
                    value: battleStats.barrio,
                    multiplier: 4,
                    color: .purple,
                    maxValue: 255
                )
            }
            
            // Total Calculation
            VStack(alignment: .leading, spacing: 4) {
                Text("Cálculo Total:")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("(\(battleStats.varo) × 3) + (\(battleStats.inteligencia) × 1) + (\(battleStats.barrio) × 4)")
                    .font(.caption)
                    .fontWeight(.medium)
                
                Text("= \(pokemon.totalBattlePower) puntos")
                    .font(.headline)
                    .foregroundColor(.green)
            }
            .padding(.top, 8)
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}

struct StatRow: View {
    let name: String
    let value: Int
    let multiplier: Int
    let color: Color
    let maxValue: Int
    
    var totalValue: Int {
        value * multiplier
    }
    
    var progress: Double {
        Double(value) / Double(maxValue)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(value) × \(multiplier) = \(totalValue)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 20)
                        .cornerRadius(10)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * progress, height: 20)
                        .cornerRadius(10)
                        .animation(.spring(), value: progress)
                }
            }
            .frame(height: 20)
        }
    }
}
