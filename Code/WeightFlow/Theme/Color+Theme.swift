import SwiftUI
import UIKit

// MARK: - Hex initializers

extension Color {
    /// Initialize a Color from a hex string (e.g. "0A0A0A" or "#34C759").
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

extension UIColor {
    /// Same hex parser as `Color.init(hex:)`, kept separate because the
    /// dynamic-provider variant below needs a `UIColor` that can read the
    /// current trait collection.
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255
        let g = CGFloat((rgb >> 8) & 0xFF) / 255
        let b = CGFloat(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}

extension Color {
    /// Build a color that resolves to `light` in light mode and `dark` in
    /// dark mode, evaluated against the live trait collection. Use for any
    /// color that's part of the app palette — the static tokens below are
    /// all built this way.
    static func dynamic(light: String, dark: String, alpha: CGFloat = 1) -> Color {
        Color(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(hex: hex).withAlphaComponent(alpha)
        })
    }
}

// MARK: - WeightFlow Palette (light + dark aware)

extension Color {
    // Surfaces
    static let wfBackground = dynamic(light: "F2F2F7", dark: "1C1C1E")
    static let wfCard       = dynamic(light: "FFFFFF", dark: "2C2C2E")
    static let wfLine       = dynamic(light: "E5E5EA", dark: "38383A")

    // Ink — text/icon hierarchy
    static let wfInk  = dynamic(light: "0A0A0A", dark: "F2F2F7")
    static let wfInk2 = dynamic(light: "3A3A3C", dark: "EBEBF5")
    /// Same hex in both modes — Apple uses the same mid-tone for secondary
    /// labels because it sits at AA contrast on either background.
    static let wfInk3 = dynamic(light: "8E8E93", dark: "8E8E93")
    static let wfInk4 = dynamic(light: "C7C7CC", dark: "48484A")

    /// Always-near-black surface used as the fill for primary CTAs paired
    /// with white foreground text. Deliberately NOT theme-aware: dark mode
    /// users still see a true-dark pill so the white label stays legible.
    /// (Pairing the dynamic `wfInk` here would make the button white-on-white.)
    static let wfInkSolid = Color(hex: "0A0A0A")

    // Brand
    static let wfGreen      = dynamic(light: "34C759", dark: "30D158")
    static let wfGreenDeep  = dynamic(light: "28A745", dark: "30D158")
    static let wfGreenSoft  = dynamic(light: "34C759", dark: "30D158", alpha: 0.12)

    static let wfBlue       = dynamic(light: "007AFF", dark: "0A84FF")

    /// Deeper indigo than `wfBlue` — used for the Trends "On track" callout
    /// gradient so it stands out from generic system-blue accents elsewhere.
    static let wfIndigo     = dynamic(light: "5B5BD6", dark: "7B7BFF")
    static let wfIndigoDeep = dynamic(light: "4038B5", dark: "5C5CD9")

    static let wfOrange     = dynamic(light: "FF9500", dark: "FF9F0A")
    static let wfOrangeSoft = dynamic(light: "FF9500", dark: "FF9F0A", alpha: 0.12)

    static let wfRed        = dynamic(light: "FF3B30", dark: "FF453A")
    static let wfRedSoft    = dynamic(light: "FF3B30", dark: "FF453A", alpha: 0.12)

    // Celebration gradient (MotivationView background)
    static let wfCelebrationGradientStart = dynamic(light: "F4FBF6", dark: "1E2A22")
    static let wfCelebrationGradientMid   = dynamic(light: "E8F5EE", dark: "1B2620")
    static let wfCelebrationGradientEnd   = dynamic(light: "D8F0E2", dark: "18221C")
}