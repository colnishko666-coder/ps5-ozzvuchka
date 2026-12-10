import AVFoundation
import Foundation

/// Speaks Russian lines over the game audio.
///
/// Uses AVSpeechSynthesizer with a Russian voice. iOS ships a "standard" voice
/// and the user can add "enhanced" or "premium" ones in Settings › Accessibility
/// › Spoken Content › Voices, which sound considerably better; those are picked
/// up automatically and offered first.
///
/// A line can be spoken by any of several voices (see VoiceCatalog), so a man
/// and a woman in the same scene don't sound the same. Speech is serialised:
/// one line at a time, newest wins, and while the voice talks the game audio is
/// ducked so the line can be heard.
final class DubVoiceOutput: NSObject {
	/// How loud the game audio should be right now, 0...1. Called on the main thread.
	var onDuck: ((Float) -> Void)?
	/// What is being spoken and by which voice, for the on-screen indicator
	var onSpeaking: ((String?) -> Void)?

	/// A line waiting for its turn, with the voice that should say it
	private struct Pending {
		let text: String
		let profile: VoiceProfile?
	}

	private let synthesizer = AVSpeechSynthesizer()
	/// Lines waiting to be spoken. Subtitle lines are short, so a small queue is enough.
	private var pending: [Pending] = []
	private var speaking = false
	private var settings = DubSettings()

	override init() {
		super.init()
		synthesizer.delegate = self
	}

	func configure(_ settings: DubSettings) {
		self.settings = settings
	}

	/// Speaks a line in the given voice. A line already queueing is dropped: a
	/// game that changes its subtitle faster than it can be read must not build
	/// a backlog.
	func speak(_ text: String, profile: VoiceProfile?) {
		let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !line.isEmpty else { return }
		pending.removeAll()
		pending.append(Pending(text: line, profile: profile))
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
		onSpeaking?(line.text)

		let utterance = AVSpeechUtterance(string: line.text)
		utterance.voice = line.profile.flatMap(VoiceCatalog.voice(for:)) ?? AVSpeechSynthesisVoice(language: "ru-RU")
		utterance.volume = Float(settings.volume)
		utterance.rate = AVSpeechUtteranceDefaultSpeechRate
			* Float(max(0.5, min(2, settings.rate)))
			* (line.profile?.rateScale ?? 1)
		// -1...1, where 0 is the voice's normal pitch; 1 means no change
		utterance.pitchMultiplier = max(0.5, min(2, line.profile?.pitch ?? 1))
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

/// A throwaway voice, used by the "try it" buttons on the settings page.
enum DubVoicePreview {
	private static var shared: DubVoiceOutput?

	static func speak(_ text: String, profile: VoiceProfile?, settings: DubSettings) {
		let output: DubVoiceOutput
		if let existing = shared {
			output = existing
		} else {
			output = DubVoiceOutput()
			shared = output
		}
		output.configure(settings)
		output.speak(text, profile: profile)
	}
}
