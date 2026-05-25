//
//  ContentView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/5/25.
//

import SwiftUI

enum SidebarItem: String, CaseIterable, Identifiable {
    case battle = "Battle"
    case teams = "Teams"
    case monsters = "Monsters"
    case battles = "Manage Battles"
    case backup = "Backup"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .battle: return "flame.fill"
        case .teams: return "person.3.fill"
        case .monsters: return "bolt.shield.fill"
        case .battles: return "list.bullet.rectangle.fill"
        case .backup: return "externaldrive.fill"
        }
    }
}

struct ContentView: View {
    @StateObject private var monsterDeck: MonsterDeck
    @StateObject private var teamDeck: TeamDeck
    @StateObject private var battleDeck: BattleDeck
    @StateObject private var studentDeck: StudentDeck
    @State var selectedBattle: Battle? = nil
    @State private var selectedTab: SidebarItem = .battle

    init() {
        let monsterDeck = MonsterDeck()
        let teamDeck = TeamDeck()
        let battleDeck = BattleDeck(monsterDeck: monsterDeck, teamDeck: teamDeck)
        let studentDeck = StudentDeck()

        _monsterDeck = StateObject(wrappedValue: monsterDeck)
        _teamDeck = StateObject(wrappedValue: teamDeck)
        _battleDeck = StateObject(wrappedValue: battleDeck)
        _studentDeck = StateObject(wrappedValue: studentDeck)
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detailView
        }
        .preferredColorScheme(.light)
        .tint(Color.orange)
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        List(SidebarItem.allCases, selection: $selectedTab) { item in
            Label(item.rawValue, systemImage: item.icon)
                .font(.headline)
                .padding(.vertical, 8)
                .tag(item)
        }
        .listStyle(.sidebar)
        .navigationTitle("Monster Lab")
    }

    // MARK: - Detail

    @ViewBuilder
    private var detailView: some View {
        switch selectedTab {
        case .battle:
            StandardMonsterView(
                battleDeck: battleDeck,
                studentDeck: studentDeck,
                selectedBattle: $selectedBattle,
                monsterDeck: monsterDeck
            )
        case .teams:
            TeamsManagementView(
                teamDeck: teamDeck,
                monsterDeck: monsterDeck,
                battleDeck: battleDeck,
                studentDeck: studentDeck
            )
        case .monsters:
            MonstersManagementView(monsterDeck: monsterDeck)
        case .battles:
            BattleDeckView(
                monsterDeck: monsterDeck,
                battleDeck: battleDeck,
                selectedBattle: $selectedBattle
            )
        case .backup:
            BackupSection(teamDeck: teamDeck)
        }
    }
}

// MARK: - Teams Management (combines AddTeam + TeamDeck views)

struct TeamsManagementView: View {
    @ObservedObject var teamDeck: TeamDeck
    @ObservedObject var monsterDeck: MonsterDeck
    @ObservedObject var battleDeck: BattleDeck
    @ObservedObject var studentDeck: StudentDeck

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                sectionHeader("Add New Team", icon: "plus.circle.fill")
                AddTeamCard(teamDeck: teamDeck, monsterDeck: monsterDeck, battleDeck: battleDeck)

                sectionHeader("Your Teams", icon: "person.3.fill")
                TeamDeckView(teamDeck: teamDeck, battleDeck: battleDeck, studentDeck: studentDeck)
            }
            .padding()
        }
        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
        .navigationTitle("Teams")
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
            Text(title)
                .font(.title2.bold())
                .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
            Spacer()
        }
    }
}

// MARK: - Monsters Management (combines ImagePicker + MonsterDeck views)

struct MonstersManagementView: View {
    @ObservedObject var monsterDeck: MonsterDeck

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                sectionHeader("Add New Monster", icon: "plus.circle.fill")
                ImagePickerView(monsterDeck: monsterDeck)

                sectionHeader("Your Monsters", icon: "bolt.shield.fill")
                MonsterDeckView(monsterDeck: monsterDeck)
            }
            .padding()
        }
        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
        .navigationTitle("Monsters")
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
            Text(title)
                .font(.title2.bold())
                .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
            Spacer()
        }
    }
}
