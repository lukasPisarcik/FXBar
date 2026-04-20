import AppKit
import SwiftUI

struct CurrencyFieldView: View {
    let label: String
    @Binding var amount: String
    @Binding var currency: Currency
    let currencies: [Currency]
    let isFocused: Bool
    let showCopyButton: Bool
    let onTap: () -> Void

    @State private var showCopied = false

    var body: some View {
        HStack(spacing: 8) {
            // Amount text field
            TextField("0.00", text: $amount)
                .textFieldStyle(.plain)
                .font(.system(size: 24, weight: .medium, design: .rounded))
                .multilineTextAlignment(.leading)
                .onTapGesture { onTap() }

            // Copy button (shown only for the output field)
            if showCopyButton && !amount.isEmpty {
                Button(action: copyToClipboard) {
                    Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(showCopied ? .green : .secondary)
                        .frame(width: 24, height: 24)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.plain)
                .help("Copy amount")
            }

            // Currency picker
            Menu {
                // Pinned currencies section
                let pinned = currencies.filter { $0.isPinned }
                if !pinned.isEmpty {
                    ForEach(pinned) { curr in
                        Button(action: { currency = curr }) {
                            HStack {
                                Text(curr.fullDisplayName)
                                if curr.code == currency.code {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                    Divider()
                }

                // All other currencies
                let rest = currencies.filter { !$0.isPinned }
                ForEach(rest) { curr in
                    Button(action: { currency = curr }) {
                        HStack {
                            Text(curr.fullDisplayName)
                            if curr.code == currency.code {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(currency.flag)
                        .font(.system(size: 18))
                    Text(currency.code)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isFocused ? Color.accentColor.opacity(0.05) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isFocused ? Color.accentColor.opacity(0.3) : Color.secondary.opacity(0.15),
                            lineWidth: 1
                        )
                )
        )
    }

    private func copyToClipboard() {
        let formatted = "\(amount) \(currency.code)"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(formatted, forType: .string)

        withAnimation(.easeInOut(duration: 0.2)) {
            showCopied = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showCopied = false
            }
        }
    }
}
