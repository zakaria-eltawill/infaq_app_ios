import SwiftUI

/// Developer-only switcher (triple-tap the logo): role, data scenario, simulated failure. Not part of the web UI,
/// so its labels are developer text, not product copy.
struct DevMenu: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var mock = MockBackend.shared

    var body: some View {
        NavigationStack {
            Form {
                Section("Role") {
                    Picker("Role", selection: $mock.role) {
                        Text("MEMBER").tag(Role.member); Text("COMMITTEE").tag(Role.committee); Text("ADMIN").tag(Role.admin)
                    }.pickerStyle(.segmented)
                }
                Section("Data") {
                    Picker("Scenario", selection: $mock.scenario) { ForEach(MockBackend.Scenario.allCases) { Text($0.rawValue).tag($0) } }
                    Toggle("Fail next request (500)", isOn: $mock.failNext)
                }
                Section("Theme") {
                    Picker("Theme", selection: Binding(get: { app.theme }, set: { app.theme = $0 })) {
                        Text("System").tag(ThemePreference.system); Text("Light").tag(ThemePreference.light); Text("Dark").tag(ThemePreference.dark)
                    }.pickerStyle(.segmented)
                }
                Section {
                    Button("Apply & reload") {
                        Task { app.user = mock.user; app.paths = [:]; app.tab = .home; app.reloadToken = UUID(); dismiss() }
                    }
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            .navigationTitle("Developer")
        }
    }
}
