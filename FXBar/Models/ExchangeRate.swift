import Foundation

/// Internal model: cached exchange rates for a base currency
struct ExchangeRate: Codable {
    let base: String
    let date: String
    let rates: [String: Decimal]
    let fetchedAt: Date

    /// Get the rate for converting from base to the given currency code
    func rate(to currencyCode: String) -> Decimal? {
        if currencyCode == base { return 1 }
        return rates[currencyCode]
    }
}

// MARK: - Frankfurter v2 API Response Models

/// Single rate entry from `GET /v2/rates?base=XXX`
/// API returns: [{"date":"2026-04-20","base":"CZK","quote":"AED","rate":0.1779}, ...]
struct FrankfurterRateEntry: Codable {
    let date: String
    let base: String
    let quote: String
    let rate: Decimal
}

/// Single currency entry from `GET /v2/currencies`
/// API returns: [{"iso_code":"AED","iso_numeric":"784","name":"United Arab Emirates Dirham","symbol":"د.إ",...}, ...]
struct FrankfurterCurrencyEntry: Codable {
    let isoCode: String
    let name: String

    enum CodingKeys: String, CodingKey {
        case isoCode = "iso_code"
        case name
    }

    func toCurrency() -> Currency {
        Currency(code: isoCode, name: name)
    }
}
