import AppIntents

struct CurrencyEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Currency")
    static var defaultQuery = CurrencyEntityQuery()

    var id: String
    var code: String
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(code) - \(name)")
    }

    init(code: String, name: String) {
        self.id = code
        self.code = code
        self.name = name
    }

    init(from currency: Currency) {
        self.id = currency.code
        self.code = currency.code
        self.name = currency.name
    }
}

struct CurrencyEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [CurrencyEntity] {
        let allCurrencies = try? await ExchangeRateService.shared.fetchCurrencies()
        let currencies = allCurrencies ?? Constants.fallbackCurrencies

        return currencies
            .filter { identifiers.contains($0.code) }
            .map { CurrencyEntity(from: $0) }
    }

    func suggestedEntities() async throws -> [CurrencyEntity] {
        let allCurrencies = try? await ExchangeRateService.shared.fetchCurrencies()
        let currencies = allCurrencies ?? Constants.fallbackCurrencies

        // Return pinned currencies first, then the rest
        let pinned = currencies.filter { Constants.pinnedCurrencyCodes.contains($0.code) }
        let rest = currencies.filter { !Constants.pinnedCurrencyCodes.contains($0.code) }

        return (pinned + rest).map { CurrencyEntity(from: $0) }
    }
}

extension CurrencyEntityQuery: EntityStringQuery {
    func entities(matching string: String) async throws -> [CurrencyEntity] {
        let allCurrencies = try? await ExchangeRateService.shared.fetchCurrencies()
        let currencies = allCurrencies ?? Constants.fallbackCurrencies

        let query = string.lowercased()
        return currencies
            .filter { $0.code.lowercased().contains(query) || $0.name.lowercased().contains(query) }
            .map { CurrencyEntity(from: $0) }
    }
}
