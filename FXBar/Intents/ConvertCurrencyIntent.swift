import AppIntents

struct ConvertCurrencyIntent: AppIntent {
    static var title: LocalizedStringResource = "Convert Currency"
    static var description: IntentDescription = IntentDescription("Convert an amount between two currencies")

    @Parameter(title: "Amount")
    var amount: Double

    @Parameter(title: "From Currency")
    var fromCurrency: CurrencyEntity

    @Parameter(title: "To Currency")
    var toCurrency: CurrencyEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Convert \(\.$amount) \(\.$fromCurrency) to \(\.$toCurrency)")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let rate = try await ExchangeRateService.shared.fetchRate(
            from: fromCurrency.code,
            to: toCurrency.code
        )

        let converted = Decimal(amount) * rate
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let convertedStr = formatter.string(from: converted as NSDecimalNumber) ?? "\(converted)"
        let amountStr = formatter.string(from: Decimal(amount) as NSDecimalNumber) ?? "\(amount)"
        let result = "\(amountStr) \(fromCurrency.code) = \(convertedStr) \(toCurrency.code)"

        return .result(dialog: IntentDialog(stringLiteral: result))
    }
}
