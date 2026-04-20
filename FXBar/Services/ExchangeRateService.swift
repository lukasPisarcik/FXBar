import Foundation

enum ExchangeRateError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case httpError(Int)
    case rateNotFound(String, String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to parse response: \(error.localizedDescription)"
        case .httpError(let code):
            return "Server error (HTTP \(code))"
        case .rateNotFound(let from, let to):
            return "Rate not found for \(from) → \(to)"
        }
    }
}

final class ExchangeRateService {
    static let shared = ExchangeRateService()

    private let session: URLSession
    private let baseURL: String

    init(session: URLSession = .shared, baseURL: String = Constants.apiBaseURL) {
        self.session = session
        self.baseURL = baseURL
    }

    /// Fetch latest rates for a given base currency.
    /// The Frankfurter v2 API returns an array of {date, base, quote, rate} entries.
    /// We collapse them into a single ExchangeRate with a [quote: rate] dictionary.
    func fetchLatestRates(base: String) async throws -> ExchangeRate {
        guard let url = URL(string: "\(baseURL)/rates?base=\(base)") else {
            throw ExchangeRateError.invalidURL
        }

        let data = try await fetchData(from: url)

        do {
            let entries = try JSONDecoder().decode([FrankfurterRateEntry].self, from: data)

            // Collapse the array into a dictionary keyed by quote currency
            var ratesDict: [String: Decimal] = [:]
            var date = ""
            for entry in entries {
                ratesDict[entry.quote] = entry.rate
                date = entry.date
            }

            return ExchangeRate(
                base: base,
                date: date,
                rates: ratesDict,
                fetchedAt: Date()
            )
        } catch {
            throw ExchangeRateError.decodingError(error)
        }
    }

    /// Fetch all available currencies.
    /// The Frankfurter v2 API returns an array of {iso_code, name, ...} entries.
    func fetchCurrencies() async throws -> [Currency] {
        guard let url = URL(string: "\(baseURL)/currencies") else {
            throw ExchangeRateError.invalidURL
        }

        let data = try await fetchData(from: url)

        do {
            let entries = try JSONDecoder().decode([FrankfurterCurrencyEntry].self, from: data)
            return entries.map { $0.toCurrency() }.sorted { $0.code < $1.code }
        } catch {
            throw ExchangeRateError.decodingError(error)
        }
    }

    /// Fetch a single conversion rate (used by App Intents)
    func fetchRate(from: String, to: String) async throws -> Decimal {
        let rates = try await fetchLatestRates(base: from)
        guard let rate = rates.rate(to: to) else {
            throw ExchangeRateError.rateNotFound(from, to)
        }
        return rate
    }

    // MARK: - Private

    private func fetchData(from url: URL) async throws -> Data {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw ExchangeRateError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ExchangeRateError.networkError(
                NSError(domain: "FXBar", code: -1, userInfo: [
                    NSLocalizedDescriptionKey: "Invalid response"
                ])
            )
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw ExchangeRateError.httpError(httpResponse.statusCode)
        }

        return data
    }
}
