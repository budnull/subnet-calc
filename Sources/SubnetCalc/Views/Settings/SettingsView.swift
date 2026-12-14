// SettingsView.swift
import SwiftUI

struct SettingsView: View {
    @State private var isDarkMode = false
    @State private var selectedLanguage = "en"
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.bottom, 8)
            
            Section(header: Text("Appearance")) {
                Toggle("Dark Mode", isOn: $isDarkMode)
                    .onChange(of: isDarkMode) { _, newValue in
                        if newValue {
                            UIApplication.shared.windows.first?.overrideUserInterfaceStyle = .dark
                        } else {
                            UIApplication.shared.windows.first?.overrideUserInterfaceStyle = .light
                        }
                    }
            }
            
            Section(header: Text("Language")) {
                Picker("Language", selection: $selectedLanguage) {
                    Text("English").tag("en")
                    Text("Italiano").tag("it")
                }
                .pickerStyle(.menu)
            }
            
            Section(header: Text("About")) {
                VStack(alignment: .leading) {
                    Text("SubnetCalc 1.0.2")
                        .font(.headline)
                    Text("Built with Swift 5.9\n\n© 2026 budnull")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
        .padding()
    }
}
