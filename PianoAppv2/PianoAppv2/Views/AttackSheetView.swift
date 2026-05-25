//
//  AttackSheetView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 9/9/25.
//

import SwiftUI

struct AttackSheetView: View {
    @ObservedObject var battle: Battle
    @State var userInput: String = ""

    @Binding var dmg: Int
    @Binding var selectedStudent: String
    @Binding var showSheet: Bool

    var studentNames: [String]

    let gridNumbers = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"]
    ]

    var body: some View {
        VStack(spacing: 20) {

            // MARK: - Header
            HStack {
                VStack(alignment: .leading) {
                    Text("Deal Damage")
                        .font(Font.custom("PermanentMarker-Regular", size: 32))
                        .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.2))
                    Text("to \(battle.monster.name)")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
                Spacer()
                Button {
                    showSheet = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)

            // MARK: - Student Picker
            Menu {
                ForEach(studentNames, id: \.self) { student in
                    Button(student) {
                        selectedStudent = student
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "person.fill")
                        .foregroundColor(.orange)
                    Text(selectedStudent.isEmpty ? "Choose Student" : selectedStudent)
                        .font(.headline)
                        .foregroundColor(selectedStudent.isEmpty ? .secondary : Color(red: 0.15, green: 0.15, blue: 0.2))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(red: 0.95, green: 0.94, blue: 0.92))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(selectedStudent.isEmpty ? 0.2 : 0.5), lineWidth: 1.5)
                )
            }
            .padding(.horizontal)

            // MARK: - Keypad (only after student selected)
            if !selectedStudent.isEmpty {

                // Damage display
                Text(userInput.isEmpty ? "0" : userInput)
                    .font(Font.custom("PermanentMarker-Regular", size: 56))
                    .foregroundColor(userInput.isEmpty ? .secondary.opacity(0.4) : .orange)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(red: 0.96, green: 0.95, blue: 0.93))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                    )
                    .padding(.horizontal)

                // Number grid
                VStack(spacing: 12) {
                    ForEach(gridNumbers, id: \.self) { row in
                        HStack(spacing: 12) {
                            ForEach(row, id: \.self) { number in
                                keypadButton(number)
                            }
                        }
                    }
                    // Bottom row
                    HStack(spacing: 12) {
                        keypadButton("0")

                        Button {
                            userInput = String(userInput.dropLast())
                        } label: {
                            Image(systemName: "delete.left.fill")
                                .font(.title2)
                                .foregroundColor(Color(red: 0.8, green: 0.2, blue: 0.2))
                                .frame(maxWidth: .infinity)
                                .frame(height: 70)
                                .background(Color(red: 1, green: 0.92, blue: 0.9))
                                .cornerRadius(14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.red.opacity(0.2), lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.horizontal)

                // MARK: - Attack Button
                Button {
                    if let damage = Int(userInput) {
                        dmg = damage
                    }
                    showSheet = false
                } label: {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("ATTACK!")
                            .font(Font.custom("PermanentMarker-Regular", size: 28))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(
                        LinearGradient(
                            colors: [Color.orange, Color(red: 0.9, green: 0.4, blue: 0.1)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .disabled(userInput.isEmpty)
                .opacity(userInput.isEmpty ? 0.5 : 1)
                .padding(.horizontal)
            }

            Spacer()
        }
        .padding(.top, 24)
        .background(Color.white.ignoresSafeArea())
    }

    // MARK: - Keypad Button

    @ViewBuilder
    func keypadButton(_ number: String) -> some View {
        Button {
            userInput += number
        } label: {
            Text(number)
                .font(Font.custom("PermanentMarker-Regular", size: 28))
                .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                .frame(maxWidth: .infinity)
                .frame(height: 70)
                .background(Color(red: 0.96, green: 0.95, blue: 0.93))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                )
        }
    }
}
