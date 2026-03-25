//
//  ContentView.swift
//  OpenAIExample
//
//  Created by Quanpeng Yang on 3/24/26.
//

import SwiftUI

struct ContentView: View {
    @State private var appData = ApplicationData.shared
    @State private var position = ScrollPosition(idType: String.self)
    @State private var inProgress: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                if appData.response.characters.isEmpty {
                    Text("Responses will appear here after you send a prompt.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                } else {
                    Text(appData.response)
                        .padding()
                        .textSelection(.enabled)
                        .id("textID")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .frame(minHeight: 220)
            .background(Color.gray.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scrollPosition($position)

            VStack(alignment: .leading, spacing: 12) {
                if appData.bundledImageData != nil {
                    Image(ApplicationData.bundledImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                        )
                } else {
                    Text("Add an image asset named \"\(ApplicationData.bundledImageName)\" to Assets.xcassets to display it here and send it to OpenAI.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                TextField("Insert Prompt", text: $appData.prompt)
                    .textFieldStyle(.roundedBorder)
                    .disabled(inProgress)

                Button("Send") {
                    inProgress = true
                    Task {
                        if !appData.prompt.isEmpty || appData.bundledImageData != nil {
                            // Insert prompt in chat box with bold formatting
                            if !appData.prompt.isEmpty {
                                var newPrompt = AttributedString("\(appData.prompt)\n\n")
                                newPrompt.font = .system(size: 16, weight: .bold)
                                appData.response.append(newPrompt)
                            }

                            if appData.bundledImageData != nil {
                                var imageTag = AttributedString("[Bundled image: \(ApplicationData.bundledImageName)]\n\n")
                                imageTag.font = .system(size: 14, weight: .semibold)
                                appData.response.append(imageTag)
                            }
                            
                            // Send prompt to model
                            await appData.sendPrompt()
                            inProgress = false
                        } else {
                            inProgress = false
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .buttonStyle(.borderedProminent)
                .disabled(inProgress || (appData.prompt.isEmpty && appData.bundledImageData == nil))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        // Automatically scroll to the bottom when the AI response updates
        .onChange(of: appData.response) {
            position.scrollTo(edge: .bottom)
        }
    }
}
