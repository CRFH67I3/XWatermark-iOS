import SwiftUI
import UIKit

struct EditorSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
        }
    }
}

struct ImagePreview: View {
    let image: UIImage?
    var emptyIcon = "photo"

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(uiColor: .separator), lineWidth: 0.5)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            } else {
                Image(systemName: emptyIcon)
                    .font(.system(size: 38, weight: .regular))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(4 / 3, contentMode: .fit)
    }
}

struct RotationDial: View {
    @Binding var angle: Double
    private let diameter: CGFloat = 132

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
                Circle()
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)

                ForEach(0..<24, id: \.self) { tick in
                    Capsule()
                        .fill(tick % 6 == 0 ? Color.primary.opacity(0.55) : Color.secondary.opacity(0.35))
                        .frame(width: tick % 6 == 0 ? 2 : 1, height: tick % 6 == 0 ? 10 : 5)
                        .offset(y: -(diameter / 2 - 12))
                        .rotationEffect(.degrees(Double(tick) * 15))
                }

                Capsule()
                    .fill(AppPalette.coral)
                    .frame(width: 4, height: diameter * 0.3)
                    .offset(y: -(diameter * 0.15))
                    .rotationEffect(.degrees(angle))

                Circle()
                    .fill(AppPalette.coral)
                    .frame(width: 20, height: 20)
                    .offset(y: -(diameter * 0.3))
                    .rotationEffect(.degrees(angle))

                Circle()
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    .frame(width: 12, height: 12)
                    .overlay {
                        Circle()
                            .stroke(Color(uiColor: .separator), lineWidth: 1)
                    }
            }
            .frame(width: diameter, height: diameter)
            .contentShape(Circle())
            .highPriorityGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        updateAngle(from: value.location)
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("水印方向")
            .accessibilityValue("\(Int(angle.rounded())) 度")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    angle = min(180, angle + 5)
                case .decrement:
                    angle = max(-180, angle - 5)
                @unknown default:
                    break
                }
            }

            HStack(spacing: 12) {
                Text("\(Int(angle.rounded()))°")
                    .font(.system(.title3, design: .rounded))
                    .monospacedDigit()
                Button("归零") {
                    angle = 0
                }
                .font(.caption.weight(.semibold))
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Text("按住圆盘拖动，调整水印文字的旋转方向")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func updateAngle(from location: CGPoint) {
        let dx = location.x - diameter / 2
        let dy = location.y - diameter / 2
        guard dx * dx + dy * dy > 16 else { return }

        var degrees = atan2(dy, dx) * 180 / .pi + 90
        if degrees > 180 {
            degrees -= 360
        }
        angle = degrees.rounded()
    }
}
