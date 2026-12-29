import Foundation

/// App language selection.
/// The global flavor is always English (including fallback for non-English system languages),
/// while the domestic flavor is always Simplified Chinese. The system language does not
/// override the flavor choice.
enum PointaLanguage {
    static var code: String {
        let bundleID = Bundle.main.bundleIdentifier ?? ""
        if bundleID.contains(".global") {
            return "en"
        }
        return "zh-Hans"
    }

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"),
           let localized = Bundle(path: path) {
            return localized
        }
        return .main
    }
}

/// Looks up a localized string key in the flavor-selected language bundle.
/// Format specifiers use `%@` / `%d` and are applied with the POSIX locale.
func L10n(_ key: String, _ arguments: CVarArg...) -> String {
    let format = NSLocalizedString(key, bundle: PointaLanguage.bundle, comment: "")
    guard !arguments.isEmpty else {
        return format
    }
    return String(format: format, locale: Locale(identifier: "en_US_POSIX"), arguments: arguments)
}
