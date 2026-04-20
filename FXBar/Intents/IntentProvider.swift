import AppIntents

struct FXBarShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ConvertCurrencyIntent(),
            phrases: [
                "Convert currency in \(.applicationName)",
                "Currency conversion with \(.applicationName)",
            ],
            shortTitle: "Convert Currency",
            systemImageName: "dollarsign.arrow.circlepath"
        )
    }
}
