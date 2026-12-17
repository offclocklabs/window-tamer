import SwiftUI
import AppKit

enum WBTheme {
    static let windowBackground = Color(red: 0.055, green: 0.061, blue: 0.075)
    static let sidebar = Color(red: 0.073, green: 0.080, blue: 0.098)
    static let paneHeader = Color(red: 0.105, green: 0.116, blue: 0.140)
    static let paneBody = Color(red: 0.066, green: 0.074, blue: 0.091)
    static let gap = Color(red: 0.043, green: 0.048, blue: 0.059)
    static let border = Color.white.opacity(0.09)
    static let strongBorder = Color.white.opacity(0.18)

    static let nsWindowBackground = NSColor(srgbRed: 0.055, green: 0.061, blue: 0.075, alpha: 1)
    static let nsPaneHeader = NSColor(srgbRed: 0.105, green: 0.116, blue: 0.140, alpha: 1)
    static let nsPaneBody = NSColor(srgbRed: 0.066, green: 0.074, blue: 0.091, alpha: 1)
    static let nsGap = NSColor(srgbRed: 0.043, green: 0.048, blue: 0.059, alpha: 1)
}
