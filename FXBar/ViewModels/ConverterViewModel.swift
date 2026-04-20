import Foundation
import SwiftUI

enum EditingField {
    case from, to
}

@Observable
final class ConverterViewModel {
    // MARK: - State

    var fromCurrency: Currency {
        didSet {
            guard !isSwapping else { return }
            UserDefaults.standard.set(fromCurrency.code, forKey: Constants.lastFromCurrencyKey)
            convertCurrentField()
            refreshRatesIfNeeded()
        }
    }

    var toCurrency: Currency {
        didSet {
            guard !isSwapping else { return }
            UserDefaults.standard.set(toCurrency.code, forKey: Constants.lastToCurrencyKey)
            convertCurrentField()
            refreshRatesIfNeeded()
        }
    }

    var fromAmount: String = "1" {
        didSet {
            guard !isConverting, editingField == .from else { return }
            let sanitized = Self.sanitizeNumericInput(fromAmount)
            if sanitized != fromAmount {
                fromAmount = sanitized
                return
            }
            convert(from: .from)
        }
    }

    var toAmount: String = "" {
        didSet {
            guard !isConverting, editingField == .to else { return }
            let sanitized = Self.sanitizeNumericInput(toAmount)
            if sanitized != toAmount {
                toAmount = sanitized
                return
            }
            convert(from: .to)
        }
    }

    var editingField: EditingField = .from
    var isLoading: Bool = false
    var errorMessage: String?
    var availableCurrencies: [Currency] = []
    var lastUpdated: Date?
    var isStaleData: Bool = false

    /// Current exchange rate display string, e.g. "1 CZK = 0.04 EUR"
    var rateDisplayString: String {
        guard let rates = cacheService.rates(forBase: fromCurrency.code),
              let rate = rates.rate(to: toCurrency.code) else {
            return "—"
        }
        let rateStr = NumberFormatter.exchangeRate.string(from: rate as NSDecimalNumber) ?? "\(rate)"
        return "1 \(fromCurrency.code) = \(rateStr) \(toCurrency.code)"
    }

    // MARK: - Dependencies

    private let exchangeRateService: ExchangeRateService
    private let cacheService: CacheService
    private var fetchTask: Task<Void, Never>?

    /// Guards to prevent recursive didSet triggers
    private var isConverting = false
    private var isSwapping = false

    // MARK: - Init

    init(
        exchangeRateService: ExchangeRateService = .shared,
        cacheService: CacheService = CacheService()
    ) {
        self.exchangeRateService = exchangeRateService
        self.cacheService = cacheService

        // Restore last used currencies
        let fromCode = UserDefaults.standard.string(forKey: Constants.lastFromCurrencyKey)
            ?? Constants.defaultFromCurrency
        let toCode = UserDefaults.standard.string(forKey: Constants.lastToCurrencyKey)
            ?? Constants.defaultToCurrency

        self.fromCurrency = Constants.fallbackCurrencies.first { $0.code == fromCode }
            ?? Constants.fallbackCurrencies[0]
        self.toCurrency = Constants.fallbackCurrencies.first { $0.code == toCode }
            ?? Constants.fallbackCurrencies[1]

        self.availableCurrencies = cacheService.cachedCurrencies() ?? Constants.fallbackCurrencies
    }

    // MARK: - Public Methods

    /// Initial load — fetch currencies and rates
    func onAppear() {
        Task { @MainActor in
            await loadCurrencies()
            await fetchRates(for: fromCurrency.code)
            convert(from: .from)
        }
    }

    /// Swap the from and to currencies
    func swapCurrencies() {
        isSwapping = true
        let tempCurrency = fromCurrency
        let tempAmount = fromAmount

        fromCurrency = toCurrency
        toCurrency = tempCurrency

        isConverting = true
        fromAmount = toAmount
        toAmount = tempAmount
        isConverting = false

        // Persist
        UserDefaults.standard.set(fromCurrency.code, forKey: Constants.lastFromCurrencyKey)
        UserDefaults.standard.set(toCurrency.code, forKey: Constants.lastToCurrencyKey)
        isSwapping = false

        refreshRatesIfNeeded()
    }

    /// Manually refresh rates
    func refreshRates() {
        fetchTask?.cancel()
        fetchTask = Task { @MainActor in
            await fetchRates(for: fromCurrency.code, forceRefresh: true)
            convert(from: editingField)
        }
    }

    /// Sorted currencies: pinned first, then alphabetical
    var sortedCurrencies: [Currency] {
        let pinned = availableCurrencies
            .filter { $0.isPinned }
            .sorted { a, b in
                let aIdx = Constants.pinnedCurrencyCodes.firstIndex(of: a.code) ?? Int.max
                let bIdx = Constants.pinnedCurrencyCodes.firstIndex(of: b.code) ?? Int.max
                return aIdx < bIdx
            }
        let rest = availableCurrencies
            .filter { !$0.isPinned }
            .sorted { $0.code < $1.code }
        return pinned + rest
    }

    // MARK: - Input Sanitization

    /// Sanitize numeric input: digits + one decimal point only, max 2 decimal places, no leading zeros
    static func sanitizeNumericInput(_ input: String) -> String {
        if input.isEmpty { return input }

        var result = ""
        var hasDecimal = false
        var decimalDigits = 0

        for char in input {
            if char.isNumber {
                if hasDecimal {
                    guard decimalDigits < 2 else { continue }
                    decimalDigits += 1
                }
                result.append(char)
            } else if (char == "." || char == ",") && !hasDecimal {
                hasDecimal = true
                result.append(".")
            }
            // All other characters silently dropped
        }

        // Remove leading zeros (but keep "0" and "0.")
        if result.count > 1 && result.first == "0" && result[result.index(after: result.startIndex)] != "." {
            result = String(result.drop(while: { $0 == "0" }))
            if result.isEmpty || result.first == "." {
                result = "0" + result
            }
        }

        return result
    }

    // MARK: - Private

    private func convertCurrentField() {
        convert(from: editingField)
    }

    private func convert(from field: EditingField) {
        guard let rates = cacheService.rates(forBase: fromCurrency.code) else { return }

        isConverting = true
        defer { isConverting = false }

        switch field {
        case .from:
            guard let amount = Decimal(string: fromAmount), amount > 0 else {
                toAmount = ""
                return
            }
            if fromCurrency.code == toCurrency.code {
                toAmount = fromAmount
                return
            }
            guard let rate = rates.rate(to: toCurrency.code) else { return }
            let converted = amount * rate
            toAmount = NumberFormatter.currencyAmount.string(from: converted as NSDecimalNumber) ?? ""

        case .to:
            guard let amount = Decimal(string: toAmount), amount > 0 else {
                fromAmount = ""
                return
            }
            if fromCurrency.code == toCurrency.code {
                fromAmount = toAmount
                return
            }
            guard let rate = rates.rate(to: toCurrency.code), rate > 0 else { return }
            let converted = amount / rate
            fromAmount = NumberFormatter.currencyAmount.string(from: converted as NSDecimalNumber) ?? ""
        }
    }

    private func refreshRatesIfNeeded() {
        if cacheService.isExpired(forBase: fromCurrency.code) {
            fetchTask?.cancel()
            fetchTask = Task { @MainActor in
                await fetchRates(for: fromCurrency.code)
            }
        }
    }

    private func loadCurrencies() async {
        if let cached = cacheService.cachedCurrencies(), !cached.isEmpty {
            availableCurrencies = cached
        }

        do {
            let currencies = try await exchangeRateService.fetchCurrencies()
            cacheService.storeCurrencies(currencies)
            availableCurrencies = currencies

            // Update from/to currency references with full data from API
            if let updatedFrom = currencies.first(where: { $0.code == fromCurrency.code }) {
                isSwapping = true
                fromCurrency = updatedFrom
                isSwapping = false
                UserDefaults.standard.set(fromCurrency.code, forKey: Constants.lastFromCurrencyKey)
            }
            if let updatedTo = currencies.first(where: { $0.code == toCurrency.code }) {
                isSwapping = true
                toCurrency = updatedTo
                isSwapping = false
                UserDefaults.standard.set(toCurrency.code, forKey: Constants.lastToCurrencyKey)
            }
        } catch {
            if availableCurrencies.isEmpty {
                availableCurrencies = Constants.fallbackCurrencies
            }
        }
    }

    private func fetchRates(for base: String, forceRefresh: Bool = false) async {
        if !forceRefresh,
           let cached = cacheService.rates(forBase: base),
           !cacheService.isExpired(forBase: base)
        {
            lastUpdated = cached.fetchedAt
            isStaleData = false
            return
        }

        // Show stale data while refreshing
        if let stale = cacheService.rates(forBase: base) {
            lastUpdated = stale.fetchedAt
            isStaleData = true
        }

        isLoading = true
        errorMessage = nil

        do {
            let rates = try await exchangeRateService.fetchLatestRates(base: base)
            cacheService.store(rates: rates)
            lastUpdated = rates.fetchedAt
            isStaleData = false
            isLoading = false
            convert(from: editingField)
        } catch {
            isLoading = false
            if cacheService.rates(forBase: base) == nil {
                errorMessage = error.localizedDescription
            }
        }
    }
}
