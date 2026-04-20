import SwiftUI

struct RateInfoBar: View {
    let rateString: String
    let lastUpdated: Date?
    let isStale: Bool
    let isLoading: Bool
    let onRefresh: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            // Rate display
            Text(rateString)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            Spacer()

            // Last updated / stale indicator
            if isLoading {
                ProgressView()
                    .controlSize(.small)
            } else if let date = lastUpdated {
                HStack(spacing: 4) {
                    if isStale {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.orange)
                    }
                    Text(relativeTimeString(from: date))
                        .font(.system(size: 10))
                        .foregroundStyle(isStale ? Color.orange : Color.gray)
                }
            }

            // Refresh button
            Button(action: onRefresh) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("Refresh rates")
            .disabled(isLoading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private func relativeTimeString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days)d ago"
        }
    }
}
