import AVFoundation
import Foundation

/// Speaks Russian lines over the game audio.
///
/// Uses AVSpeechSynthesizer with a Russian voice. iOS ships a "standard" voice
/// and the user can add "enhanced" or "premium" ones in Settings › Accessibility
/// › Spoken Content › Voices, which sound considerably better; the best one
/// installed is picked automatically.
///
/// Speech is serialised: one line at a time, newest wins, and while the voice
/// talks the game audio is ducked so the line can be heard.
final class DubVoiceOutput: NSObject {
	/// How loud the game audio should be right now, 0...1. Called on the main thread.
	var onDuck: ((Float) -> Void)?
	/// What is being spoken, for the on-screen indicator
	var onSpeaking: ((String?) -> Void)?

	private let synthesizer = AVSpeechSynthesizer()
	/// Lines waiting to be spoken. Subtitle lines are short, so a small queue is enough.
	private var pending: [String] = []
	private var speaking = false
	private var settings = DubSettings()
	private var voice: AVSpeechSynthesisVoice?

	override init() {
		super.init()
		synthesizer.delegate = self
	}

	func configure(_ settings: DubSettings) {
		self.settings = settings
		voice = Self.voice(for: settings)
	}

	/// Russian voices the device offers, best first
	static func availableVoices() -> [DubVoice] {
		AVSpeechSynthesisVoice.speechVoices()
			.filter { $0.language.hasPrefix("ru") }
			.map {
				DubVoice(
					identifier: $0.identifier, name: $0.name, language: $0.language,
					quality: qualityName($0.quality))
			}
			.sorted { rank($0.quality) > rank($1.quality) }
	}

	private static func rank(_ quality: String) -> Int {
		switch quality {
		case "premium": 3
		case "enhanced": 2
		default: 1
		}
	}

	private static func qualityName(_ quality: AVSpeechSynthesisVoiceQuality) -> String {
		switch quality {
		case .premium: "premium"
		case .enhanced: "enhanced"
		default: "standard"
		}
	}

	private static func voice(for settings: DubSettings) -> AVSpeechSynthesisVoice? {
		if !settings.voiceIdentifier.isEmpty,
			let chosen = AVSpeechSynthesisVoice(identifier: settings.voiceIdentifier)
		{
			return chosen
		}
		// The best Russian voice installed, else whatever iOS picks for the language
		let russian = AVSpeechSynthesisVoice.speechVoices()
			.filter { $0.language.hasPrefix("ru") }
			.sorted { $0.quality.rawValue > $1.quality.rawValue }
		return russian.first ?? AVSpeechSynthesisVoice(language: "ru-RU")
	}

	/// Speaks a line. A line already queueing is dropped: a game that changes
	/// its subtitle faster than it can be read must not build a backlog.
	func speak(_ text: String) {
		let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !line.isEmpty else { return }
		pending.removeAll()
		pending.append(line)
		next()
	}

	func stop() {
		pending.removeAll()
		synthesizer.stopSpeaking(at: .immediate)
		finish()
	}

	private func next() {
		guard !speaking, let line = pending.first else { return }
		pending.removeFirst()
		speaking = true
		onDuck?(Float(max(0, 1 - settings.duckGameAudio)))
		onSpeaking?(line)

		let utterance = AVSpeechUtterance(string: line)
		utterance.voice = voice ?? AVSpeechSynthesisVoice(language: "ru-RU")
		utterance.volume = Float(settings.volume)
		utterance.rate = AVSpeechUtteranceDefaultSpeechRate * Float(max(0.5, min(2, settings.rate)))
		utterance.preUtteranceDelay = 0
		utterance.postUtteranceDelay = 0
		synthesizer.speak(utterance)
	}

	private func finish() {
		speaking = false
		onDuck?(1)
		onSpeaking?(nil)
		next()
	}
}

extension DubVoiceOutput: AVSpeechSynthesizerDelegate {
	func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
		finish()
	}

	func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
		finish()
	}
}

/// A throwaway voice, used by the "try it" button on the settings page.
enum DubVoicePreview {
	private static var shared: DubVoiceOutput?

	static func speak(_ text: String, settings: DubSettings) {
		let output: DubVoiceOutput
		if let existing = shared {
			output = existing
		} else {
			output = DubVoiceOutput()
			shared = output
		}
		output.configure(settings)
		output.speak(text)
	}
}
