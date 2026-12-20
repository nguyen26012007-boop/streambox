import SwiftUI

// MARK: - Authentic Netflix Pure OLED Black & Top Ambient Wash Backdrop

/// Nền đen thuần OLED (`#000000`) chuẩn Netflix iOS.
/// Riêng trang chủ truyền `ambientWash: true` để phủ dải màu trích xuất từ poster Hero ở nửa trên rồi hòa mượt vào đen tuyệt đối.
struct LiquidGlassBackdrop: View {
    var accent: Color = .clear
    var secondaryAccent: Color = .clear
    var ambientWash: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            if ambientWash {
                LinearGradient(
                    stops: [
                        .init(color: accent.opacity(0.68), location: 0.0),
                        .init(color: accent.opacity(0.36), location: 0.24),
                        .init(color: accent.opacity(0.12), location: 0.44),
                        .init(color: Color.black, location: 0.62),
                        .init(color: Color.black, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Netflix Surface Styling Modifiers (Tương thích ngược các tên modifier hiện có)

struct LiquidGlassModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    var tint: Color = Color(hex: "262626")
    var tintOpacity: Double = 1.0
    var darkBackdrop: Double = 0.85
    var shadowRadius: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .background(
                shape.fill(Color(hex: "1A1A1A").opacity(max(0.78, darkBackdrop)))
            )
            .clipShape(shape)
            .overlay(
                shape.strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
            )
    }
}

/// Hiệu ứng nhấn gọn sắc nét chuẩn Netflix iOS.
struct LiquidGlassPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

extension View {
    func liquidGlassCapsule(
        tint: Color = Color(hex: "2B2B2B"),
        tintOpacity: Double = 0.9,
        darkBackdrop: Double = 0.88,
        shadowRadius: CGFloat = 0
    ) -> some View {
        self
            .background(Capsule(style: .continuous).fill(Color(hex: "262626").opacity(0.88)))
            .clipShape(Capsule(style: .continuous))
            .overlay(Capsule(style: .continuous).strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8))
    }

    func liquidGlassCard(
        cornerRadius: CGFloat = 8,
        tint: Color = Color(hex: "1A1A1A"),
        tintOpacity: Double = 1.0,
        darkBackdrop: Double = 0.95,
        shadowRadius: CGFloat = 0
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
        size: CGFloat = 36,
        tint: Color = Color(hex: "1C1C1C"),
        tintOpacity: Double = 0.82,
        darkBackdrop: Double = 0.78
    ) -> some View {
        self
            .frame(width: size, height: size)
            .background(Circle().fill(Color.black.opacity(0.68)))
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8))
    }
}
