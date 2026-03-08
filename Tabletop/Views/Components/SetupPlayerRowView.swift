import SwiftUI

struct SetupPlayerRowView: View {
    let index: Int
    @Binding var name: String
    let accent: Color

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(accent.opacity(0.9))
                .frame(width: 14, height: 14)

            Text("P\(index + 1)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 28, alignment: .leading)

            TextField("Player \(index + 1)", text: $name)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(.vertical, 10)
        }
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

#Preview {
    SetupPlayerRowView(index: 0, name: .constant("Aria"), accent: .red)
        .padding()
}
