//
//  TeamDeckView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/29/25.
//

import SwiftUI

struct TeamDeckView: View {
    @ObservedObject var teamDeck: TeamDeck
    @ObservedObject var battleDeck: BattleDeck
    @ObservedObject var studentDeck: StudentDeck
    @State var selectedTeam: Team?
    @State var selectedStudent: Student?

    @State var studentName: String = ""
    @State var minHP: String = ""
    @State var maxHP: String = ""

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
                ForEach(teamDeck.teams, id: \.self) { team in
                    TeamCard(
                        team: team,
                        studentList: studentDeck.retStudentsByTeam(team: team.name),
                        isSelected: selectedTeam == team
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedTeam = (selectedTeam == team) ? nil : team
                        }
                    }
                }
            }

            if let team = selectedTeam {
                VStack(spacing: 16) {
                    Divider()

                    // Add student
                    HStack(spacing: 12) {
                        GameTextField(placeholder: "Student name", text: $studentName, icon: "person.badge.plus")
                        Button {
                            studentDeck.addStudent(name: studentName, teamName: team.name)
                            studentDeck.archive()
                            studentName = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.orange)
                        }
                        .disabled(studentName.isEmpty)
                    }

                    // Update HP
                    HStack(spacing: 12) {
                        GameTextField(placeholder: "Min HP", text: $minHP, icon: "heart", keyboard: .numberPad)
                        Button {
                            if let val = Int(minHP), !minHP.isEmpty {
                                team.minHP = val
                                teamDeck.archive()
                                minHP = ""
                            }
                        } label: {
                            Text("Set")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.orange)
                                .cornerRadius(8)
                        }

                        GameTextField(placeholder: "Max HP", text: $maxHP, icon: "heart.fill", keyboard: .numberPad)
                        Button {
                            if let val = Int(maxHP), !maxHP.isEmpty {
                                team.maxHP = val
                                teamDeck.archive()
                                maxHP = ""
                            }
                        } label: {
                            Text("Set")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.orange)
                                .cornerRadius(8)
                        }
                    }

                    // Remove student
                    HStack(spacing: 12) {
                        Menu {
                            ForEach(studentDeck.retStudentsByTeam(team: team.name), id: \.self) { student in
                                Button(student.name) {
                                    selectedStudent = student
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.red.opacity(0.7))
                                Text(selectedStudent?.name ?? "Select student to remove")
                                    .foregroundColor(selectedStudent == nil ? .secondary : Color(red: 0.15, green: 0.15, blue: 0.2))
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color(red: 1, green: 0.96, blue: 0.94))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.red.opacity(0.15), lineWidth: 1)
                            )
                        }

                        if selectedStudent != nil {
                            Button {
                                studentDeck.remStudent(name: selectedStudent!.name)
                                studentDeck.archive()
                                selectedStudent = nil
                            } label: {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.red)
                                    .padding(12)
                                    .background(Color(red: 1, green: 0.93, blue: 0.93))
                                    .cornerRadius(8)
                            }
                        }
                    }

                    // Delete team
                    Button {
                        teamDeck.remTeam(team: team)
                        teamDeck.archive()
                        battleDeck.remBattle(team: team)
                        battleDeck.archive()
                        selectedTeam = nil
                    } label: {
                        Label("Delete Team", systemImage: "trash")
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
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
                )
            }
        }
    }
}

// MARK: - Team Card

struct TeamCard: View {
    @ObservedObject var team: Team
    var studentList: [Student]
    var isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(team.name)
                    .font(.headline)
                    .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.orange)
                }
            }

            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.caption2)
                    .foregroundColor(.red.opacity(0.7))
                Text("\(team.minHP)–\(team.maxHP)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if !studentList.isEmpty {
                Text(studentList.map { $0.name }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? Color.orange.opacity(0.06) : Color.white)
                .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.orange.opacity(0.4) : Color.black.opacity(0.05), lineWidth: 1)
        )
    }
}
