//
//  StandardMonsterView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/11/25.
//

import SwiftUI

struct StandardMonsterView: View {
    @ObservedObject var battleDeck: BattleDeck
    @ObservedObject var studentDeck: StudentDeck
    @Binding var selectedBattle: Battle?
    var monsterDeck: MonsterDeck

    @State private var dmg: Int = 0
    @State private var selectedStudent: String = ""

    func attack(attackDmg: Int) {
        guard let initialBattle = selectedBattle else { return }
        var battle = initialBattle
        var damage = attackDmg

        func nextMonster() {
            let team = battle.team
            let monster = battle.monster
            battleDeck.remBattle(team: team)

            let nextMonster = monsterDeck.nextMonster(monster: monster)
            let newBattle = Battle(monster: nextMonster, team: team)
            battleDeck.addBattle(battle: newBattle)

            selectedBattle = battleDeck.battles.last
            battle = battleDeck.battles.last!

            studentDeck.resetScores(teamName: battle.team.name)
        }

        if battle.leftoverDmg(damage: damage) >= 0 {
            damage = battle.leftoverDmg(damage: damage)
            nextMonster()
        }

        if let targetId = selectedBattle?.id,
           let idx = battleDeck.battles.firstIndex(where: { $0.id == targetId }) {
            battleDeck.battles[idx].addDmg(dmg: damage)
        }
        if let studentIdx = studentDeck.indexOf(name: selectedStudent) {
            studentDeck.students[studentIdx].updateScore(num: damage)
        }
        battleDeck.archive()
        studentDeck.archive()
    }

    var body: some View {
        GeometryReader { geo in
            if let battle = selectedBattle {
                MonsterHeaderView(
                    battle: battle,
                    studentDeck: studentDeck,
                    dmg: $dmg,
                    selectedStudent: $selectedStudent,
                    screenSize: geo.size
                )
                .onChange(of: dmg) { newValue in
                    if newValue != 0 {
                        attack(attackDmg: newValue)
                        dmg = 0
                    }
                }
            } else {
                VStack {
                    Spacer()
                    Image(systemName: "bolt.shield.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.orange.opacity(0.4))
                    Text("No active battle")
                        .font(.title2)
                        .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))
                    Text("Create a team and monster to start")
                        .font(.subheadline)
                        .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.55))
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.95, blue: 0.93), Color(red: 0.92, green: 0.90, blue: 0.88)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
