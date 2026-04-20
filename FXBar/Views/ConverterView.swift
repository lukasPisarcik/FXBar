import SwiftUI

struct ConverterView: View {
    @Bindable var viewModel: ConverterViewModel
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            if showSettings {
                SettingsView(dismiss: { showSettings = false })
            } else {
                converterContent
            }
        }
        .frame(width: 320)
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - Converter Content

    private var converterContent: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("FXBar")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)

                Spacer()

                // Settings button
                Button(action: { withAnimation(.easeInOut(duration: 0.2)) { showSettings = true } }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help("Settings")

                // Quit button
                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help("Quit FXBar")
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
            .padding(.bottom, 6)

            // From currency field
            CurrencyFieldView(
                label: "From",
                amount: $viewModel.fromAmount,
                currency: $viewModel.fromCurrency,
                currencies: viewModel.sortedCurrencies,
                isFocused: viewModel.editingField == .from,
                showCopyButton: false,
                onTap: { viewModel.editingField = .from }
            )
            .padding(.horizontal, 8)

            // Swap button
            SwapButton(action: { viewModel.swapCurrencies() })
                .padding(.vertical, 4)

            // To currency field
            CurrencyFieldView(
                label: "To",
                amount: $viewModel.toAmount,
                currency: $viewModel.toCurrency,
                currencies: viewModel.sortedCurrencies,
                isFocused: viewModel.editingField == .to,
                showCopyButton: true,
                onTap: { viewModel.editingField = .to }
            )
            .padding(.horizontal, 8)

            // Error banner
            if let error = viewModel.errorMessage {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.red)
                    Text(error)
                        .font(.system(size: 11))
                        .foregroundStyle(.red)
                        .lineLimit(2)
                    Spacer()
                    Button("Retry") { viewModel.refreshRates() }
                        .font(.system(size: 11, weight: .medium))
                        .buttonStyle(.plain)
                        .foregroundColor(.accentColor)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }

            Divider()
                .padding(.top, 8)

            // Rate info bar
            RateInfoBar(
                rateString: viewModel.rateDisplayString,
                lastUpdated: viewModel.lastUpdated,
                isStale: viewModel.isStaleData,
                isLoading: viewModel.isLoading,
                onRefresh: { viewModel.refreshRates() }
            )
            .padding(.bottom, 4)
        }
    }
}
