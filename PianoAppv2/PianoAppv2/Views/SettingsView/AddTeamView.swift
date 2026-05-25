//
//  AddTeamView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/29/25.
//

import SwiftUI

struct AddTeamCard: View {
    @ObservedObject var teamDeck: TeamDeck
    @ObservedObject var monsterDeck: MonsterDeck
    @ObservedObject var battleDeck: BattleDeck

    @State private var name: String = ""
    @State private var minHP: String = ""
    @State private var maxHP: String = ""

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                GameTextField(placeholder: "Team Name", text: $name, icon: "person.3.fill")
                GameTextField(placeholder: "Min HP", text: $minHP, icon: "heart", keyboard: .numberPad)
                GameTextField(placeholder: "Max HP", text: $maxHP, icon: "heart.fill", keyboard: .numberPad)
            }

            Button {
                guard !name.isEmpty, !minHP.isEmpty, !maxHP.isEmpty,
                      !monsterDeck.monsters.isEmpty else { return }

                let newTeam = Team(name: name, minHP: Int(minHP)!, maxHP: Int(maxHP)!)
                teamDeck.addTeam(team: newTeam)
                teamDeck.archive()

                let newBattle = Battle(monster: monsterDeck.monsters.first ?? StandardMonster(), team: newTeam)
                battleDeck.addBattle(battle: newBattle)
                battleDeck.archive()

                name = ""
                minHP = ""
                maxHP = ""
            } label: {
                Label("Create Team", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.orange)
                    .cornerRadius(12)
            }
            .disabled(name.isEmpty || minHP.isEmpty || maxHP.isEmpty || monsterDeck.monsters.isEmpty)
            .opacity(name.isEmpty || minHP.isEmpty || maxHP.isEmpty ? 0.5 : 1)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Reusable Game-Styled TextField

struct GameTextField: View {
    var placeholder: String
    @Binding var text: String
    var icon: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 20)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))
        }
        .padding()
        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }
}
