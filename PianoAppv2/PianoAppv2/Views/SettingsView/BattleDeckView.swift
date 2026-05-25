//
//  BattleDeckView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/29/25.
//

import SwiftUI

struct BattleDeckView: View {
    @ObservedObject var monsterDeck: MonsterDeck
    @ObservedObject var battleDeck: BattleDeck
    @Binding var selectedBattle: Battle?
    @State var hp: String = ""
    @State var dmg: String = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "list.bullet.rectangle.fill")
                        .foregroundColor(.orange)
                    Text("Active Battles")
                        .font(.title2.bold())
                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                    Spacer()
                }
                .padding(.horizontal)

                // Edit panel
                if selectedBattle != nil {
                    HStack(spacing: 12) {
                        GameTextField(placeholder: "HP", text: $hp, icon: "heart.fill", keyboard: .numberPad)
                        Button {
                            if let newHP = Int(hp), !hp.isEmpty {
                                selectedBattle?.hp = newHP
                                battleDeck.archive()
                                hp = ""
                            }
                        } label: {
                            Text("Set HP")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color.orange)
                                .cornerRadius(8)
                        }

                        GameTextField(placeholder: "DMG", text: $dmg, icon: "flame.fill", keyboard: .numberPad)
                        Button {
                            if let newDMG = Int(dmg), !dmg.isEmpty {
                                selectedBattle?.dmg = newDMG
                                battleDeck.archive()
                                dmg = ""
                            }
                        } label: {
                            Text("Set DMG")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color.orange)
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                    )
                    .padding(.horizontal)
                }

                // Battle cards
                ForEach(battleDeck.battles, id: \.self) { battle in
                    BattleCard(battle: battle, isSelected: selectedBattle == battle)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedBattle = (selectedBattle == battle) ? nil : battle
                            }
                        }
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
        .navigationTitle("Manage Battles")
    }
}

struct BattleCard: View {
    @ObservedObject var battle: Battle
    var isSelected: Bool

    var body: some View {
        HStack(spacing: 16) {
            if let uiImage = battle.monster.loadImage() {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(red: 0.94, green: 0.93, blue: 0.91))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.secondary)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(battle.team.name)
                    .font(.headline)
                    .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))
                Text("vs \(battle.monster.name)")
                    .font(.subheadline)
                    .foregroundColor(.orange)

                // Mini HP bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.92, green: 0.91, blue: 0.89))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [.orange, .red.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * battle.dmgPercent())
                    }
                }
                .frame(height: 6)

                Text("\(battle.dmg)/\(battle.hp) HP")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.orange)
                    .font(.title3)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? Color.orange.opacity(0.05) : Color.white)
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.orange.opacity(0.4) : Color.clear, lineWidth: 1)
        )
    }
}
