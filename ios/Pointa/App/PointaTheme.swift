import SwiftUI
import UIKit

// pointa design tokens v1 · 「一指之间 / One Clear Point」
// Generated from work/pos-design/ui/tokens.json (2026-12-17, pointa @80b2202).
// Integrated by the iOS Phase 1B implementation (branch ios/phase1b-en).

extension Color {
    // MARK: paper / surfaces
    /// paper #FAF7F1 (was pointaCanvas #FBF9F4)
    static let pointaCanvas = Color(red: 250 / 255, green: 247 / 255, blue: 241 / 255)
    /// cream deep #F3EEE5
    static let pointaCreamDeep = Color(red: 243 / 255, green: 238 / 255, blue: 229 / 255)
    static let pointaSurface = Color.white
    /// greenSoft #E3F0EA
    static let pointaGreenSoft = Color(red: 227 / 255, green: 240 / 255, blue: 234 / 255)
    /// greenTint #F0F7F3
    static let pointaGreenTint = Color(red: 240 / 255, green: 247 / 255, blue: 243 / 255)

    // MARK: text
    /// ink #1B1A17 (was #1A1917)
    static let pointaInk = Color(red: 27 / 255, green: 26 / 255, blue: 23 / 255)
    /// inkSoft #45413A
    static let pointaInkSoft = Color(red: 69 / 255, green: 65 / 255, blue: 58 / 255)
    /// muted #6B6458 (was #797162; 5.47:1 on paper)
    static let pointaMuted = Color(red: 107 / 255, green: 100 / 255, blue: 88 / 255)
    /// onGreen #F2F8F5 (white 72% on green was 4.22:1 → use this instead)
    static let pointaOnGreen = Color(red: 242 / 255, green: 248 / 255, blue: 245 / 255)

    // MARK: brand (green = action/trust)
    /// green #0C6B4F (was #0E6B4F; keeping the old green is also AA-valid)
    static let pointaGreen = Color(red: 12 / 255, green: 107 / 255, blue: 79 / 255)
    /// greenDeep #0A5440
    static let pointaGreenDeep = Color(red: 10 / 255, green: 84 / 255, blue: 64 / 255)

    // MARK: signal orange — marks / hangup / brand dot only
    /// orange #FF4D2E — annotations, hangup glyph, brand dot (3.31:1 with white → graphics only)
    static let pointaOrange = Color(red: 255 / 255, green: 77 / 255, blue: 46 / 255)
    /// legacy alias kept so existing Color.pointaCoral call sites keep compiling.
    /// For error TEXT use Color.pointaError, not this.
    static let pointaCoral = Color.pointaOrange
    /// orangeDeep #C43C20 — orange text (4.89:1 on paper)
    static let pointaOrangeDeep = Color(red: 196 / 255, green: 60 / 255, blue: 32 / 255)
    /// orangeSoft #FDECE7
    static let pointaOrangeSoft = Color(red: 253 / 255, green: 236 / 255, blue: 231 / 255)

    // MARK: semantic
    /// error #B3261E (6.11:1 on paper)
    static let pointaError = Color(red: 179 / 255, green: 38 / 255, blue: 30 / 255)
    /// errorSoft #FBEAE7
    static let pointaErrorSoft = Color(red: 251 / 255, green: 234 / 255, blue: 231 / 255)
    /// warning #8A5A00
    static let pointaWarning = Color(red: 138 / 255, green: 90 / 255, blue: 0 / 255)
    /// success #0E7A57
    static let pointaSuccess = Color(red: 14 / 255, green: 122 / 255, blue: 87 / 255)

    // MARK: lines
    /// line #E7E1D6 (decorative only, 1.3:1 on white)
    static let pointaLine = Color(red: 231 / 255, green: 225 / 255, blue: 214 / 255)
    /// lineStrong #CFC7B8
    static let pointaLineStrong = Color(red: 207 / 255, green: 199 / 255, blue: 184 / 255)

    // MARK: dark call / pointer-lens scene
    /// dark #0E0E0D
    static let pointaDark = Color(red: 14 / 255, green: 14 / 255, blue: 13 / 255)
    /// darkSurface #1C1C1A
    static let pointaDarkSurface = Color(red: 28 / 255, green: 28 / 255, blue: 26 / 255)
    /// onDark #F5F2EA
    static let pointaOnDark = Color(red: 245 / 255, green: 242 / 255, blue: 234 / 255)
    /// onDarkMuted #B9B3A7
    static let pointaOnDarkMuted = Color(red: 185 / 255, green: 179 / 255, blue: 167 / 255)
}

// MARK: - Spacing (4pt grid)
enum PointaSpace {
    static let x1: CGFloat = 4
    static let x2: CGFloat = 8
    static let x3: CGFloat = 12
    static let x4: CGFloat = 16
    static let x5: CGFloat = 20
    static let x6: CGFloat = 24
    static let x7: CGFloat = 32
    static let x8: CGFloat = 40
    static let x9: CGFloat = 48
    static let x10: CGFloat = 64
    static let screenX: CGFloat = 24
    static let cardPadding: CGFloat = 20
    static let cardGap: CGFloat = 14
    static let sectionGap: CGFloat = 28
}

// MARK: - Radius
enum PointaRadius {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let input: CGFloat = 14
    static let lg: CGFloat = 22
    static let xl: CGFloat = 26
    static let pill: CGFloat = 999
}

// MARK: - Touch / sizes
enum PointaTouch {
    /// iOS minimum hit target — do not go below this for tappable controls.
    static let minTarget: CGFloat = 44
    static let buttonHeight: CGFloat = 52
    static let compactButtonHeight: CGFloat = 50
    static let controlCircle: CGFloat = 56
    static let roomCodeFontSize: CGFloat = 46
    static let keypadKeyHeight: CGFloat = 60
    static let slotHeight: CGFloat = 64
}

// MARK: - Typography (Dynamic Type aware)
enum PointaFont {
    /// Scales a custom size with the user's Dynamic Type setting.
    /// Prefer SwiftUI text styles or `@ScaledMetric(relativeTo:)` where possible;
    /// this helper exists so existing `.font(.system(size: N, weight: .bold))`
    /// call sites can migrate with a one-line change:
    ///   `.font(.system(size: 28, weight: .bold))` → `.font(PointaFont.scaled(28, weight: .bold, relativeTo: .title1))`
    static func scaled(
        _ size: CGFloat,
        weight: Font.Weight = .regular,
        relativeTo textStyle: UIFont.TextStyle = .body
    ) -> Font {
        let metrics = UIFontMetrics(forTextStyle: textStyle)
        return .system(size: metrics.scaledValue(for: size), weight: weight)
    }

    // Design scale (base sizes at default Dynamic Type):
    // display 34/42 bold · title1 28/36 bold · title2 22/30 bold · title3 18/26 semibold
    // body 16/24 regular · bodyStrong 16/24 semibold · label 14/20 semibold
    // caption 13/18 medium · micro 11/14 bold (Latin only) · roomCode 46/56 semibold monospacedDigit
}

// MARK: - SF Symbols mapping (design → SF Symbol)
enum PointaSymbol {
    static let back = "chevron.left"
    static let chevronRight = "chevron.right"
    static let learnerHand = "hand.raised"          // replaces questionmark circle on the learner card
    static let teacherPen = "pencil"
    static let share = "square.and.arrow.up"
    static let copy = "doc.on.doc"
    static let mic = "mic"
    static let micOff = "mic.slash"
    static let hangup = "phone.down"                // or "phone.down.fill"
    static let backspace = "delete.left"
    static let check = "checkmark"
    static let shield = "checkmark.shield"
    static let book = "book"
    static let eye = "eye"
    static let controls = "slider.horizontal.3"
    static let pointerLens = "pip.enter"
    static let alert = "exclamationmark.triangle"
    static let stop = "stop.circle"
    static let info = "info.circle"
}

// MARK: - Optional convenience modifiers for new/reworked views
extension View {
    /// White card: surface + 1px line + radius 22 + padding 20 + soft shadow.
    func pointaCard(radius: CGFloat = PointaRadius.lg, padding: CGFloat = PointaSpace.cardPadding) -> some View {
        self
            .padding(padding)
            .background(Color.pointaSurface)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.pointaLine, lineWidth: 1)
            )
            .shadow(color: Color.pointaInk.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
