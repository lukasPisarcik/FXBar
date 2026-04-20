import Foundation

struct Currency: Codable, Hashable, Identifiable {
    let code: String
    let name: String

    var id: String { code }

    /// Emoji flag derived from the currency code's country
    var flag: String {
        let countryCode = currencyToCountry[code] ?? String(code.prefix(2))
        let base: UInt32 = 127397
        return countryCode.uppercased().unicodeScalars.compactMap {
            UnicodeScalar(base + $0.value)
        }.map { String($0) }.joined()
    }

    /// Display string: "🇨🇿 CZK"
    var displayName: String {
        "\(flag) \(code)"
    }

    /// Full display: "🇨🇿 CZK - Czech Koruna"
    var fullDisplayName: String {
        "\(flag) \(code) - \(name)"
    }

    /// Whether this currency is in the pinned list
    var isPinned: Bool {
        Constants.pinnedCurrencyCodes.contains(code)
    }
}

// MARK: - Currency Code to Country Code mapping

/// Maps ISO 4217 currency codes to ISO 3166-1 alpha-2 country codes for flag emoji.
/// Most currencies share the first two letters with their country code, but not all.
private let currencyToCountry: [String: String] = [
    "EUR": "EU",
    "USD": "US",
    "GBP": "GB",
    "JPY": "JP",
    "CHF": "CH",
    "CAD": "CA",
    "AUD": "AU",
    "CZK": "CZ",
    "PLN": "PL",
    "HUF": "HU",
    "SEK": "SE",
    "NOK": "NO",
    "DKK": "DK",
    "CNY": "CN",
    "INR": "IN",
    "BRL": "BR",
    "MXN": "MX",
    "KRW": "KR",
    "SGD": "SG",
    "HKD": "HK",
    "TRY": "TR",
    "ZAR": "ZA",
    "NZD": "NZ",
    "THB": "TH",
    "ILS": "IL",
    "PHP": "PH",
    "RON": "RO",
    "BGN": "BG",
    "ISK": "IS",
    "IDR": "ID",
    "MYR": "MY",
    "TWD": "TW",
    "RUB": "RU",
    "ARS": "AR",
    "CLP": "CL",
    "COP": "CO",
    "PEN": "PE",
    "UAH": "UA",
    "EGP": "EG",
    "NGN": "NG",
    "KES": "KE",
    "VND": "VN",
    "BDT": "BD",
    "PKR": "PK",
    "LKR": "LK",
    "HRK": "HR",
]
