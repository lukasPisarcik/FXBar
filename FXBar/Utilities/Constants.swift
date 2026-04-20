import Foundation

enum Constants {
    static let apiBaseURL = "https://api.frankfurter.dev/v2"
    static let cacheTTL: TimeInterval = 3600 // 60 minutes
    static let cachedRatesKey = "cachedExchangeRates"
    static let cachedCurrenciesKey = "cachedCurrencies"
    static let lastFromCurrencyKey = "lastFromCurrency"
    static let lastToCurrencyKey = "lastToCurrency"

    static let defaultFromCurrency = "CZK"
    static let defaultToCurrency = "EUR"

    /// Pinned currencies shown at the top of pickers
    static let pinnedCurrencyCodes = ["CZK", "EUR", "USD", "GBP"]

    /// Fallback currencies when API is unavailable on first launch
    static let fallbackCurrencies: [Currency] = [
        Currency(code: "CZK", name: "Czech Koruna"),
        Currency(code: "EUR", name: "Euro"),
        Currency(code: "USD", name: "US Dollar"),
        Currency(code: "GBP", name: "British Pound"),
        Currency(code: "JPY", name: "Japanese Yen"),
        Currency(code: "CHF", name: "Swiss Franc"),
        Currency(code: "CAD", name: "Canadian Dollar"),
        Currency(code: "AUD", name: "Australian Dollar"),
        Currency(code: "PLN", name: "Polish Zloty"),
        Currency(code: "HUF", name: "Hungarian Forint"),
        Currency(code: "SEK", name: "Swedish Krona"),
        Currency(code: "NOK", name: "Norwegian Krone"),
        Currency(code: "DKK", name: "Danish Krone"),
        Currency(code: "CNY", name: "Chinese Yuan"),
        Currency(code: "INR", name: "Indian Rupee"),
        Currency(code: "BRL", name: "Brazilian Real"),
        Currency(code: "MXN", name: "Mexican Peso"),
        Currency(code: "KRW", name: "South Korean Won"),
        Currency(code: "SGD", name: "Singapore Dollar"),
        Currency(code: "HKD", name: "Hong Kong Dollar"),
        Currency(code: "TRY", name: "Turkish Lira"),
        Currency(code: "ZAR", name: "South African Rand"),
        Currency(code: "NZD", name: "New Zealand Dollar"),
        Currency(code: "THB", name: "Thai Baht"),
        Currency(code: "ILS", name: "Israeli Shekel"),
        Currency(code: "PHP", name: "Philippine Peso"),
        Currency(code: "RON", name: "Romanian Leu"),
        Currency(code: "BGN", name: "Bulgarian Lev"),
        Currency(code: "ISK", name: "Icelandic Krona"),
        Currency(code: "IDR", name: "Indonesian Rupiah"),
    ]
}
