//
//  ImagePickerView.swift
//  PianoAppv2
//
//  Created by Rebecca Jackson on 5/10/25.
//

import SwiftUI
import PhotosUI

struct ImagePickerView: View {
    @ObservedObject var monsterDeck: MonsterDeck

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var selectedBundledAsset: String?
    @State private var name: String = ""
    @State private var artist: String = ""
    @State private var miniboss: Bool = false

    private var hasImage: Bool {
        selectedImageData != nil || selectedBundledAsset != nil
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                GameTextField(placeholder: "Monster Name", text: $name, icon: "bolt.shield.fill")
                if !miniboss {
                    GameTextField(placeholder: "Artist", text: $artist, icon: "paintbrush.fill")
                }
            }

            HStack {
                Toggle(isOn: $miniboss) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.purple)
                        Text("Mini Boss")
                            .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                    }
                }
                .tint(.purple)
            }
            .padding()
            .background(Color(red: 0.96, green: 0.95, blue: 0.93))
            .cornerRadius(10)

            // MARK: - Built-in Gallery
            VStack(alignment: .leading, spacing: 10) {
                Text("Built-in Monsters")
                    .font(.subheadline.bold())
                    .foregroundColor(Color(red: 0.3, green: 0.3, blue: 0.35))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Monster.bundledAssets, id: \.self) { assetName in
                            Button {
                                selectedBundledAsset = assetName
                                selectedImageData = nil
                                selectedItem = nil
                            } label: {
                                VStack(spacing: 6) {
                                    Image(assetName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                    Text(assetName)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                                .padding(6)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(selectedBundledAsset == assetName ? Color.orange.opacity(0.08) : Color.clear)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(selectedBundledAsset == assetName ? Color.orange : Color.clear, lineWidth: 2)
                                )
                            }
                        }
                    }
                }
            }

            // MARK: - Or Upload
            VStack(spacing: 10) {
                HStack {
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(height: 1)
                    Text("or upload your own")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(height: 1)
                }

                // Uploaded image preview
                if let data = selectedImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
                }

                PhotosPicker(selection: $selectedItem) {
                    Label(
                        selectedImageData == nil ? "Choose Photo" : "Change Photo",
                        systemImage: "photo.on.rectangle"
                    )
                    .font(.headline)
                    .foregroundColor(.orange)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.orange.opacity(0.08))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                    )
                }
                .onChange(of: selectedItem) { newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self) {
                            selectedImageData = data
                            selectedBundledAsset = nil
                        }
                    }
                }
            }

            // MARK: - Save
            Button {
                guard !name.isEmpty, hasImage else { return }

                let imgValue: String

                if let bundled = selectedBundledAsset {
                    imgValue = bundled
                } else if let data = selectedImageData {
                    let filename = UUID().uuidString + ".png"
                    let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(filename)
                    do {
                        try data.write(to: url)
                    } catch {
                        print("Could not save imageData")
                    }
                    imgValue = filename
                } else {
                    return
                }

                if miniboss {
                    let newMonster = MiniBoss(name: name, img: imgValue)
                    newMonster.archive()
                } else {
                    let newMonster = StandardMonster(name: name, img: imgValue, artist: artist)
                    monsterDeck.addMonster(monster: newMonster)
                    monsterDeck.archive()
                }

                name = ""
                artist = ""
                selectedImageData = nil
                selectedItem = nil
                selectedBundledAsset = nil
                miniboss = false
            } label: {
                Label("Save Monster", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.orange)
                    .cornerRadius(12)
            }
            .disabled(name.isEmpty || !hasImage)
            .opacity(name.isEmpty || !hasImage ? 0.5 : 1)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}
