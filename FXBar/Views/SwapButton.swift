import SwiftUI

struct SwapButton: View {
    let action: () -> Void
    @State private var rotation: Double = 0

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                rotation += 180
            }
            action()
        }) {
            Image(systemName: "arrow.up.arrow.down")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(rotation))
                .frame(width: 32, height: 32)
                .background(.quaternary, in: Circle())
        }
        .buttonStyle(.plain)
        .help("Swap currencies")
    }
}
