//
//  UIApplication+ActiveScene.swift
//  letscheers
//
//  Copyright © 2026 leesam. All rights reserved.
//

import UIKit

extension UIApplication {
    /// Returns the active `UIWindowScene`, preferring `.foregroundActive`,
    /// then `.foregroundInactive`, and falling back to the first connected `UIWindowScene`.
    var activeWindowScene: UIWindowScene? {
        let windowScenes = connectedScenes.compactMap { $0 as? UIWindowScene }
        return windowScenes.first(where: { $0.activationState == .foregroundActive })
            ?? windowScenes.first(where: { $0.activationState == .foregroundInactive })
            ?? windowScenes.first
    }

    /// Returns the key window of the active `UIWindowScene`, falling back to its first window.
    var activeKeyWindow: UIWindow? {
        guard let scene = activeWindowScene else { return nil }
        return scene.windows.first(where: \.isKeyWindow) ?? scene.windows.first
    }

    /// Returns the top-most presented `UIViewController` on the active key window.
    var topMostViewController: UIViewController? {
        guard var controller = activeKeyWindow?.rootViewController else { return nil }
        while let presented = controller.presentedViewController {
            controller = presented
        }
        return controller
    }
}
