import SwiftUI

struct TypographySheet: View {
    @Environment(ReaderSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                // MARK: Text Size
                Section(header: Text("Text Size")) {
                    Slider(value: $settings.fontSize, in: 14...32, step: 1) {
                        Text("Font Size")
                    }
                    .accessibilityLabel("Font Size")
                    .accessibilityValue("\(Int(settings.fontSize)) points")

                    Text("Preview — the quick brown fox.")
                        .font(settings.font)
                        .kerning(settings.letterSpacing)
                        .lineSpacing(settings.lineSpacing)
                        .foregroundStyle(settings.theme.foreground)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                        .accessibilityLabel("Text preview at current settings")
                }

                // MARK: Spacing
                Section("Spacing") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Line Spacing")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Slider(value: $settings.lineSpacing, in: 0...16, step: 1) {
                            Text("Line Spacing")
                        }
                        .accessibilityLabel("Line Spacing")
                        .accessibilityValue("\(Int(settings.lineSpacing)) points")
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Letter Spacing")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Slider(value: $settings.letterSpacing, in: 0...4, step: 0.5) {
                            Text("Letter Spacing")
                        }
                        .accessibilityLabel("Letter Spacing")
                        .accessibilityValue(String(format: "%.1f points", settings.letterSpacing))
                    }
                }

                // MARK: Appearance
                Section(
                    header: Text("Appearance"),
                    footer: Text("Easy-Read uses a rounded, slightly bolder face with generous spacing — a more comfortable choice for many readers, including those with dyslexia.")
                ) {
                    Picker("Theme", selection: $settings.theme) {
                        ForEach(ReaderTheme.allCases) { theme in
                            Text(theme.label).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Theme")

                    Toggle("Easy-Read Font", isOn: $settings.easyReadFont)
                        .accessibilityLabel("Easy-Read Font")
                        .accessibilityHint("Uses a rounded, slightly bolder face with generous spacing to improve readability")
                }
            }
            .navigationTitle("Typography")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Preview

#Preview {
    let container = Store.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return TypographySheet()
        .modelContainer(container)
        .environment(ReaderSettings())
}
