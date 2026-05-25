//
//  MonsterDeckView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/29/25.
//

import SwiftUI

struct MonsterDeckView: View {
    @ObservedObject var monsterDeck: MonsterDeck
    @State var selectedMonster: StandardMonster?

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 16)], spacing: 16) {
                ForEach(monsterDeck.monsters, id: \.self) { monster in
                    MonsterCard(monster: monster, isSelected: selectedMonster == monster)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedMonster = (selectedMonster == monster) ? nil : monster
                            }
                        }
                }
            }

            if selectedMonster != nil {
                Button {
                    monsterDeck.remMonster(monster: selectedMonster!)
                    monsterDeck.archive()
                    selectedMonster = nil
                } label: {
                    Label("Delete Monster", systemImage: "trash")
                        .font(.subheadline.bold())
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color(red: 1, green: 0.94, blue: 0.94))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.red.opacity(0.2), lineWidth: 1)
                        )
                }
            }
        }
    }
}

struct MonsterCard: View {
    var monster: StandardMonster
    var isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            if let uiImage = monster.loadImage() {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 140, height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.94, green: 0.93, blue: 0.91))
                    .frame(width: 140, height: 140)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.secondary)
                    )
            }

            Text(monster.name)
                .font(.caption.bold())
                .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))
                .lineLimit(1)

            if !monster.artist.isEmpty {
                Text(monster.artist)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? Color.orange.opacity(0.06) : Color.white)
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.orange.opacity(0.5) : Color.black.opacity(0.05), lineWidth: 1)
        )
    }
}
