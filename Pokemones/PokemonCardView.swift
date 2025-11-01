//
//  PokemonCardView.swift
//  Pokemones
//
//  Created by alumnos on 16/10/25.
//


import SwiftUI

struct PokemonCardView: View {
    let pokemon: Pokemon
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // Pokemon Image
                AsyncImage(url: URL(string: pokemon.sprites.other?.officialArtwork?.front_default ?? pokemon.sprites.front_default ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                        .frame(width: 100, height: 100)
                }
                .frame(width: 120, height: 120)
                
                // Pokemon Info
                VStack(spacing: 4) {
                    Text("#\(String(format: "%03d", pokemon.id))")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(pokemon.name.capitalized)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    // Type badges
                    HStack(spacing: 4) {
                        ForEach(pokemon.types, id: \.type.name) { type in
                            TypeBadge(type: type.type.name)
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue.opacity(0.2) : Color(UIColor.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: isSelected ? 3 : 1)
                    )
            )
            .shadow(color: isSelected ? Color.blue.opacity(0.3) : Color.black.opacity(0.1), radius: isSelected ? 8 : 4)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

struct TypeBadge: View {
    let type: String
    
    var typeColor: Color {
        switch type {
        case "fire": return .red
        case "water": return .blue
        case "grass": return .green
        case "electric": return .yellow
        case "psychic": return .pink
        case "ice": return .cyan
        case "dragon": return .purple
        case "dark": return .black
        case "fairy": return .pink
        case "fighting": return .orange
        case "poison": return .purple
        case "ground": return .brown
        case "flying": return .mint
        case "bug": return .green
        case "rock": return .gray
        case "ghost": return .indigo
        case "steel": return .gray
        case "normal": return .gray
        default: return .gray
        }
    }
    
    var body: some View {
        Text(type.capitalized)
            .font(.caption2)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(typeColor)
            .cornerRadius(12)
    }
}