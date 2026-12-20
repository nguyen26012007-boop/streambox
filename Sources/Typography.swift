import SwiftUI

/// Hệ thống phông chữ LyCute theo phong cách Netflix Sans (tiếng Việt chuẩn sắc nét):
/// - UI chính: Be Vietnam Pro (Regular / Medium / SemiBold / Bold / ExtraBold)
/// - Tiêu đề phim điện ảnh trên Hero & Poster: Anton (condensed đậm)
extension Font {
    static func lcRegular(_ size: CGFloat) -> Font {
        .custom("BeVietnamPro-Regular", size: size)
    }

    static func lcMedium(_ size: CGFloat) -> Font {
        .custom("BeVietnamPro-Medium", size: size)
    }

    static func lcSemiBold(_ size: CGFloat) -> Font {
        .custom("BeVietnamPro-SemiBold", size: size)
    }

    static func lcBold(_ size: CGFloat) -> Font {
        .custom("BeVietnamPro-Bold", size: size)
    }

    static func lcExtraBold(_ size: CGFloat) -> Font {
        .custom("BeVietnamPro-ExtraBold", size: size)
    }

    static func lcPosterTitle(_ size: CGFloat) -> Font {
        .custom("Anton-Regular", size: size)
    }
}
