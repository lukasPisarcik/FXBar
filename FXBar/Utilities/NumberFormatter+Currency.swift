import Foundation

extension NumberFormatter {
    /// Formatter for currency amounts (2 decimal places, no grouping)
    static let currencyAmount: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = ""
        return formatter
    }()

    /// Formatter for exchange rates (up to 6 decimal places)
    static let exchangeRate: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 6
        return formatter
    }()
}
