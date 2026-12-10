import CoreGraphics
import Foundation
import Observation

/// Where on the picture the game draws its subtitles.
///
/// Games almost always put them in a band across the bottom of the screen, so
/// that is the default. The band is given as a fraction of the picture height
/// so it works at 720p and 1080p alike. Some games use a box ("letterbox") or
/// put the text higher, hence the presets.
enum SubtitleRegion: String, Codable, CaseIterable, Identifiable {
	/// Bottom 20% of the picture: the usual subtitle band
	case bottom
	/// Bottom 30%: games with two-line subtitles and speaker names
	case bottomTall
	/// Bottom third minus the lowest 5%, for games that draw their own bar
	case lowerThird
	/// The middle of the picture, for games with subtitles above the centre
	case center
	/// Everywhere, which is slower but never misses the text
	case wholeScreen

	var id: Self { self }
	var label: String {
		switch self {
		case .bottom: L("Нижняя полоса")
		case .bottomTall: L("Нижняя треть")
		case .lowerThird: L("Нижняя треть без края")
		case .center: L("Центр")
		case .wholeScreen: L("Весь экран")
		}
	}
	var detail: String {
		switch self {
		case .bottom: L("Обычное место субтитров в играх — работает в большинстве")
		case .bottomTall: L("Если в игре две строки или подпись говорящего")
		case .lowerThird: L("Если игра рисует свою полосу под субтитрами")
		case .center: L("Если субтитры выше центра экрана")
		case .wholeScreen: L("Медленнее, но находит текст где угодно")
		}
	}

	/// Normalised rectangle in Vision's coordinates: origin bottom-left, y up
	var normalizedRect: CGRect {
		switch self {
		case .bottom: CGRect(x: 0.02, y: 0.02, width: 0.96, height: 0.2)
		case .bottomTall: CGRect(x: 0.02, y: 0.02, width: 0.96, height: 0.3)
		case .lowerThird: CGRect(x: 0.02, y: 0.05, width: 0.96, height: 0.28)
		case .center: CGRect(x: 0.05, y: 0.25, width: 0.9, height: 0.5)
		case .wholeScreen: CGRect(x: 0, y: 0, width: 1, height: 1)
		}
	}
}

/// Which language the game's subtitles are written in.
enum SubtitleLanguage: String, Codable, CaseIterable, Identifiable {
	case english, russian, auto

	var id: Self { self }
	var label: String {
		switch self {
		case .english: L("Английский")
		case .russian: L("Русский")
		case .auto: L("Определять сам")
		}
	}
	/// Vision's recognition language codes, most likely first
	var recognitionLanguages: [String] {
		switch self {
		case .english: ["en-US"]
		case .russian: ["ru-RU"]
		case .auto: ["en-US", "ru-RU"]
		}
	}
}

/// How the Russian line is spoken.
enum DubTiming: String, Codable, CaseIterable, Identifiable {
	/// Start talking as soon as the line has been on screen for a moment
	case prompt
	/// Wait a little longer, in case the game is still revealing the line
	case relaxed

	var id: Self { self }
	var label: String {
		switch self {
		case .prompt: L("Сразу")
		case .relaxed: L("С паузой")
		}
	}
	/// How many matching reads in a row make a line "confirmed" before it is spoken
	var confirmations: Int {
		switch self {
		case .prompt: 2
		case .relaxed: 3
		}
	}
	var detail: String {
		switch self {
		case .prompt: L("Быстрее, иногда начнёт строку, которую игра ещё дописывает")
		case .relaxed: L("Ждёт, пока строка дорисуется целиком")
		}
	}
}

/// Everything the dubbing layer remembers between streams.
struct DubSettings: Codable, Equatable {
	var enabled = false
	/// Read subtitles off the picture and speak them in Russian
	var readSubtitles = true
	var region: SubtitleRegion = .bottom
	var subtitleLanguage: SubtitleLanguage = .english
	var timing: DubTiming = .prompt

	/// Voice profile ids (see VoiceCatalog); empty means "pick automatically"
	var narratorVoiceID = ""
	var maleVoiceID = ""
	var femaleVoiceID = ""
	/// Tell speakers apart by the name in front of the line ("JOHN: …")
	var detectSpeakers = true
	/// Which voice speaks when no name can be recognised
	var unknownSpeaker: VoiceGender = .female
	/// How many distinct voices each gender is spread over, so a crowd doesn't
	/// sound like one person
	var malesPerGender = 2
	var femalesPerGender = 2

	/// Settings saved before the voice catalog existed: one choice, no speakers
	var migratedFromSingleVoice = false

	init() {}

	init(from decoder: Decoder) throws {
		let c = try decoder.container(keyedBy: CodingKeys.self)
		enabled = try c.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
		readSubtitles = try c.decodeIfPresent(Bool.self, forKey: .readSubtitles) ?? true
		region = try c.decodeIfPresent(SubtitleRegion.self, forKey: .region) ?? .bottom
		subtitleLanguage = try c.decodeIfPresent(SubtitleLanguage.self, forKey: .subtitleLanguage) ?? .english
		timing = try c.decodeIfPresent(DubTiming.self, forKey: .timing) ?? .prompt
		narratorVoiceID = try c.decodeIfPresent(String.self, forKey: .narratorVoiceID) ?? ""
		maleVoiceID = try c.decodeIfPresent(String.self, forKey: .maleVoiceID) ?? ""
		femaleVoiceID = try c.decodeIfPresent(String.self, forKey: .femaleVoiceID) ?? ""
		detectSpeakers = try c.decodeIfPresent(Bool.self, forKey: .detectSpeakers) ?? true
		unknownSpeaker = try c.decodeIfPresent(VoiceGender.self, forKey: .unknownSpeaker) ?? .female
		malesPerGender = try c.decodeIfPresent(Int.self, forKey: .malesPerGender) ?? 2
		femalesPerGender = try c.decodeIfPresent(Int.self, forKey: .femalesPerGender) ?? 2
		volume = try c.decodeIfPresent(Double.self, forKey: .volume) ?? 0.9
		duckGameAudio = try c.decodeIfPresent(Double.self, forKey: .duckGameAudio) ?? 0.65
		rate = try c.decodeIfPresent(Double.self, forKey: .rate) ?? 1.05
		showCapturedText = try c.decodeIfPresent(Bool.self, forKey: .showCapturedText) ?? false
		quietStart = try c.decodeIfPresent(Bool.self, forKey: .quietStart) ?? false
		sampleMilliseconds = try c.decodeIfPresent(Int.self, forKey: .sampleMilliseconds) ?? 250
		settleSeconds = try c.decodeIfPresent(Double.self, forKey: .settleSeconds) ?? 0.55
	}
	/// 0...1, speaks over the game audio
	var volume: Double = 0.9
	/// 0...1, how far the game audio drops while the voice talks. 0 keeps it as is
	var duckGameAudio: Double = 0.65
	/// 0.5...2, speaking rate
	var rate: Double = 1.05

	/// Show the recognised line on top of the stream, for tuning the region
	var showCapturedText = false
	/// Turn the very first recognitions into a log instead of speech
	var quietStart = false

	/// Sampling and confirmation knobs that most people never touch
	var sampleMilliseconds: Int = 250
	var settleSeconds: Double = 0.55
}

/// Persists the dubbing settings, the way `SettingsStore` persists the stream ones.
@Observable
final class DubSettingsStore {
	var settings: DubSettings {
		didSet { save() }
	}

	@ObservationIgnored private let key = "dubSettings"

	init() {
		if let data = UserDefaults.standard.data(forKey: key),
			let decoded = try? JSONDecoder().decode(DubSettings.self, from: data)
		{
			settings = decoded
		} else {
			settings = DubSettings()
		}
	}

	private func save() {
		if let data = try? JSONEncoder().encode(settings) {
			UserDefaults.standard.set(data, forKey: key)
		}
	}
}
