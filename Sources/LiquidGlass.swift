import SwiftUI

// MARK: - iOS 26 Liquid Glass Design System (tương thích mượt từ iOS 16+)

/// Hiệu ứng phản chiếu kính lỏng (Liquid Glass): nền khúc xạ ultraThinMaterial,
/// vệt sáng phản chiếu mép trên và viền specular chéo tinh tế.
struct LiquidGlassModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    var tint: Color = .white
    var tintOpacity: Double = 0.08
    var darkBackdrop: Double = 0.34
    var shadowRadius: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(Color.black.opacity(darkBackdrop))
                    shape.fill(
                        LinearGradient(
                            colors: [
                                tint.opacity(tintOpacity + 0.10),
                                tint.opacity(tintOpacity * 0.25),
                                Color.clear,
                                tint.opacity(tintOpacity * 0.5)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    // Vệt sáng phản xạ mép trên đặc trưng Liquid Glass
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.24),
                                Color.white.opacity(0.05),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                }
            )
            .clipShape(shape)
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.46),
                            Color.white.opacity(0.10),
                            Color.white.opacity(0.05),
                            Color.white.opacity(0.26)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
            )
            .shadow(color: Color.black.opacity(0.45), radius: shadowRadius, x: 0, y: shadowRadius * 0.5)
    }
}

/// Hiệu ứng bấm đàn hồi nhẹ như kính lỏng khi chạm.
struct LiquidGlassPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.955 : 1.0)
            .brightness(configuration.isPressed ? 0.07 : 0.0)
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

extension View {
    func liquidGlassCapsule(
        tint: Color = .white,
        tintOpacity: Double = 0.08,
        darkBackdrop: Double = 0.32,
        shadowRadius: CGFloat = 12
    ) -> some View {
        modifier(LiquidGlassModifier(
            shape: Capsule(style: .continuous),
            tint: tint,
            tintOpacity: tintOpacity,
            darkBackdrop: darkBackdrop,
            shadowRadius: shadowRadius
        ))
    }

    func liquidGlassCard(
        cornerRadius: CGFloat = 14,
        tint: Color = .white,
        tintOpacity: Double = 0.06,
        darkBackdrop: Double = 0.42,
        shadowRadius: CGFloat = 10
    ) -> some View {
        modifier(LiquidGlassModifier(
            shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
            tint: tint,
            tintOpacity: tintOpacity,
            darkBackdrop: darkBackdrop,
            shadowRadius: shadowRadius
        ))
    }

    func liquidGlassCircle(
        size: CGFloat = 38,
        tint: Color = .white,
        tintOpacity: Double = 0.09,
        darkBackdrop: Double = 0.36
    ) -> some View {
        self
            .frame(width: size, height: size)
            .modifier(LiquidGlassModifier(
                shape: Circle(),
                tint: tint,
                tintOpacity: tintOpacity,
                darkBackdrop: darkBackdrop,
                shadowRadius: 8
            ))
    }
}
