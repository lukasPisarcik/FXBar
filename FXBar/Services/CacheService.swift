import Foundation

@Observable
final class CacheService {
    private var rateCache: [String: ExchangeRate] = [:]
    private var currencies: [Currency]?
    private let defaults: UserDefaults

    var lastUpdated: Date? {
        rateCache.values.map(\.fetchedAt).max()
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        loadFromDisk()
    }

    // MARK: - Rate Cache

    /// Get cached rates for a base currency, or nil if not cached
    func rates(forBase base: String) -> ExchangeRate? {
        rateCache[base]
    }

    /// Check if cached rates for a base are expired (uses user-configured interval)
    func isExpired(forBase base: String) -> Bool {
        guard let cached = rateCache[base] else { return true }
        let intervalMinutes = defaults.integer(forKey: "refreshIntervalMinutes")
        let ttl: TimeInterval = intervalMinutes > 0 ? TimeInterval(intervalMinutes * 60) : Constants.cacheTTL
        return Date().timeIntervalSince(cached.fetchedAt) > ttl
    }

    /// Store rates in both memory and disk
    func store(rates: ExchangeRate) {
        rateCache[rates.base] = rates
        saveToDisk()
    }

    // MARK: - Currency List Cache

    /// Get cached currency list
    func cachedCurrencies() -> [Currency]? {
        currencies
    }

    /// Store currency list
    func storeCurrencies(_ list: [Currency]) {
        currencies = list
        if let data = try? JSONEncoder().encode(list) {
            defaults.set(data, forKey: Constants.cachedCurrenciesKey)
        }
    }

    // MARK: - Persistence

    private func loadFromDisk() {
        // Load rates
        if let data = defaults.data(forKey: Constants.cachedRatesKey),
           let cached = try? JSONDecoder().decode([String: ExchangeRate].self, from: data) {
            rateCache = cached
        }

        // Load currencies
        if let data = defaults.data(forKey: Constants.cachedCurrenciesKey),
           let cached = try? JSONDecoder().decode([Currency].self, from: data) {
            currencies = cached
        }
    }

    private func saveToDisk() {
        if let data = try? JSONEncoder().encode(rateCache) {
            defaults.set(data, forKey: Constants.cachedRatesKey)
        }
    }
}
