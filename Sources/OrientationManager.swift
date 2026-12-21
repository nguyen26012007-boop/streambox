import SwiftUI
import UIKit

/// Quản lý xoay màn hình tự động trên iOS 16+:
/// - Bình thường (Trang chủ, Chi tiết, Tìm kiếm...): khóa dọc (.portrait) gọn gàng chuẩn Netflix.
/// - Khi bấm xem video (PlayerView / YouTubeTrailerSheetView): tự động mở khóa và xoay ngang (.landscapeRight / .landscape).
final class OrientationManager {
    static var orientationLock: UIInterfaceOrientationMask = .portrait

    static func enterLandscapePlayer() {
        setOrientation(.landscape, preferredGeometry: .landscapeRight)
    }

    static func exitToPortrait() {
        setOrientation(.portrait, preferredGeometry: .portrait)
    }

    static func setOrientation(
        _ mask: UIInterfaceOrientationMask,
        preferredGeometry: UIInterfaceOrientationMask? = nil
    ) {
        let apply = {
            orientationLock = mask
            let targetMask = preferredGeometry ?? mask

            let scenes = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }

            for scene in scenes {
                for window in scene.windows {
                    notifySupportedOrientationsChanged(from: window.rootViewController)
                }
                let prefs = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: targetMask)
                scene.requestGeometryUpdate(prefs) { _ in }
            }
        }

        if Thread.isMainThread {
            apply()
        } else {
            DispatchQueue.main.async(execute: apply)
        }
    }

    private static func notifySupportedOrientationsChanged(from controller: UIViewController?) {
        guard let vc = controller else { return }
        vc.setNeedsUpdateOfSupportedInterfaceOrientations()
        if let presented = vc.presentedViewController {
            notifySupportedOrientationsChanged(from: presented)
        }
        for child in vc.children {
            notifySupportedOrientationsChanged(from: child)
        }
    }
}

final class LyCuteAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        OrientationManager.orientationLock
    }
}
