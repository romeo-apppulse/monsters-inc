//
//  MonsterHeaderView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/11/25.
//

import SwiftUI

struct MonsterHeaderView: View {
    @ObservedObject var battle: Battle
    @ObservedObject var studentDeck: StudentDeck
    @Binding var dmg: Int
    @Binding var selectedStudent: String
    var screenSize: CGSize

    @State private var showSheet = false

    var rankedStudents: [RankedStudent] {
        sortedStudents.ranked()
    }

    var podiumStudents: [RankedStudent] {
        rankedStudents.filter { $0.rank < 3 }
    }

    var remainingStudents: [RankedStudent] {
        rankedStudents.filter { $0.rank >= 3 }
    }

    var sortedStudents: [Student] {
        studentDeck.retStudentsByTeam(team: battle.team.name)
            .sorted { $0.score > $1.score }
    }

    var studentNames: [String] {
        studentDeck.retStudentsByTeam(team: battle.team.name)
            .map { $0.name }
    }

    private var imageHeight: CGFloat {
        screenSize.height * 0.45
    }

    private var hpBarWidth: CGFloat {
        screenSize.width * 0.85
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                monsterSection
                hpBarSection
                    .padding(.top, 16)
                leaderboardSection
                    .padding(.top, 28)
            }
            .padding(.bottom, 40)
        }
        .onTapGesture {
            showSheet = true
        }
        .sheet(isPresented: $showSheet) {
            AttackSheetView(
                battle: battle,
                dmg: $dmg,
                selectedStudent: $selectedStudent,
                showSheet: $showSheet,
                studentNames: studentNames
            )
            .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Monster Section

    private var monsterSection: some View {
        VStack(spacing: 8) {
            Text(battle.team.name)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.orange)
                .textCase(.uppercase)
                .tracking(2)

            Text(battle.monster.name)
                .font(Font.custom("PermanentMarker-Regular", size: min(screenSize.width * 0.08, 56)))
                .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))

            if let uiImage = battle.monster.loadImage() {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: imageHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
                    .padding(.horizontal)
            }

            if let std = battle.monster as? StandardMonster, !std.artist.isEmpty {
                Text("Art by \(std.artist)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
    }

    // MARK: - HP Bar

    private var hpBarSection: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("HP")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(battle.dmg) / \(battle.hp)")
                    .font(Font.custom("PermanentMarker-Regular", size: 18))
                    .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
            }
            .frame(width: hpBarWidth)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.9, green: 0.9, blue: 0.88))
                    .frame(width: hpBarWidth, height: 36)

                RoundedRectangle(cornerRadius: 12)
                    .fill(hpGradient)
                    .frame(width: max(hpBarWidth * battle.dmgPercent(), 0), height: 36)
                    .animation(.easeInOut(duration: 0.5), value: battle.dmg)

                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
                    .frame(width: hpBarWidth, height: 36)
            }
            .shadow(color: hpGlowColor.opacity(0.2), radius: 6)

            HStack {
                Text("\(Int(battle.dmgPercent() * 100))% damage dealt")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(battle.hp - battle.dmg) remaining")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(width: hpBarWidth)
        }
    }

    private var hpGradient: LinearGradient {
        let pct = battle.dmgPercent()
        if pct > 0.75 {
            return LinearGradient(colors: [Color(red: 0.9, green: 0.2, blue: 0.2), .orange], startPoint: .leading, endPoint: .trailing)
        } else if pct > 0.4 {
            return LinearGradient(colors: [.orange, Color(red: 1, green: 0.75, blue: 0.2)], startPoint: .leading, endPoint: .trailing)
        } else {
            return LinearGradient(colors: [Color(red: 0.3, green: 0.8, blue: 0.4), Color(red: 0.4, green: 0.9, blue: 0.6)], startPoint: .leading, endPoint: .trailing)
        }
    }

    private var hpGlowColor: Color {
        let pct = battle.dmgPercent()
        if pct > 0.75 { return .red }
        if pct > 0.4 { return .orange }
        return .green
    }

    // MARK: - Leaderboard

    private var leaderboardSection: some View {
        VStack(spacing: 20) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundColor(Color(red: 0.85, green: 0.65, blue: 0.1))
                    .font(.title3)
                Text("Leaderboard")
                    .font(Font.custom("PermanentMarker-Regular", size: 30))
                    .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
            }

            PodiumView(students: podiumStudents)

            if !remainingStudents.isEmpty {
                LeaderboardListView(students: remainingStudents)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        )
        .padding(.horizontal)
    }
}
