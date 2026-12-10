import Foundation
import ObjectiveC
import Observation

/// The language the interface is drawn in.
///
/// The app ships with Russian and English strings and defaults to Russian,
/// whatever the phone is set to: the dubbing layer speaks Russian, so that is
/// the language its owner reads.
enum AppLanguage: String, CaseIterable, Identifiable {
	/// Follow the phone's own language
	case system
	case russian
	case english

	var id: String { rawValue }

	/// Names are shown in their own language, as iOS does in its language lists
	var label: String {
		switch self {
		case .system: "Как в системе"
		case .russian: "Русский"
		case .english: "English"
		}
	}

	/// The .lproj folder to read, or nil for the app's development language
	var code: String? {
		switch self {
		case .system: nil
		case .russian: "ru"
		case .english: "en"
		}
	}
}

/// Remembers the chosen language and switches the app over to it.
///
/// SwiftUI resolves every `Text("…")` through `Bundle.main`, so rather than
/// teaching four hundred call sites to look elsewhere, `Bundle.main` is pointed
/// at the chosen `.lproj` once at launch. `LanguageBundle` below is that pointer.
@Observable
final class LanguageStore {
	var language: AppLanguage {
		didSet {
			guard language != oldValue else { return }
			UserDefaults.standard.set(language.rawValue, forKey: Self.key)
			LanguageBundle.select(language)
		}
	}

	@ObservationIgnored private static let key = "appLanguage"

	init() {
		let stored = UserDefaults.standard.string(forKey: Self.key)
		language = stored.flatMap(AppLanguage.init(rawValue:)) ?? .russian
		LanguageBundle.select(language)
	}
}
/// Sends every localized lookup to the chosen language's bundle.
private final class LanguageBundle: Bundle, @unchecked Sendable {
	/// Set once at launch and by the language picker, both on the main thread
	static var current: Bundle = .main

	static func select(_ language: AppLanguage) {
		let code = language.code ?? Self.systemCode()
		if let path = Bundle.main.path(forResource: code, ofType: "lproj"),
			let bundle = Bundle(path: path)
		{
			current = bundle
		} else {
			// English lives in the development language, so the main bundle is already right
			current = .main
		}
	}

	/// The phone's language, when the interface follows it
	private static func systemCode() -> String {
		let preferred = Locale.preferredLanguages.first ?? "en"
		return String(preferred.prefix(2))
	}

	override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
		let bundle = Self.current
		guard bundle !== self else {
			return super.localizedString(forKey: key, value: value, table: tableName)
		}
		return bundle.localizedString(forKey: key, value: value, table: tableName)
	}
}

/// Localises a string that is not a `Text` literal: labels built in code, values
/// handed to a `String` parameter, and the like.
func L(_ key: String) -> String {
	NSLocalizedString(key, comment: "")
}

/// Localises a sentence with values filled in. `%@` stands for a text value,
/// `%lld` for a whole number.
func L(_ key: String, _ arguments: CVarArg...) -> String {
	String(format: NSLocalizedString(key, comment: ""), arguments: arguments)
}

extension Bundle {
	/// Sends `Bundle.main`'s localised lookups to the chosen language. Called once.
	static func installLanguageOverride() {
		_ = object_setClass(Bundle.main, LanguageBundle.self)
	}
}
