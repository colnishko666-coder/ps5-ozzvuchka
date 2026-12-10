import CoreVideo
import Foundation
import Observation
import QuartzCore

/// Decides when a recognised subtitle line is worth speaking.
///
/// OCR runs several times a second and reads the same line again and again, so
/// the raw stream is noisy: a line appears, gains a word, gains another, then
/// vanishes. Speaking every read would stutter; waiting for the line to vanish
/// would be far too late.
///
/// The rule here is: a line has to be read the same way `confirmations` times in
/// a row, and has to have been stable for `settleSeconds`, before it is spoken
/// once. Anything close to the line just spoken is dropped, which absorbs OCR
/// noise and the frame where a line is being replaced.
@Observable
final class DubController {
	var settings: DubSettings {
		didSet {
			guard settings != oldValue else { return }
			applySettings()
		}
	}

	/// The line currently believed to be on screen, for the overlay
	private(set) var capturedLine = ""
	/// The line being spoken right now
	private(set) var speakingLine: String?
	/// Last few lines, for the in-app log
	private(set) var recent: [String] = []
	/// Who is on screen right now, for the overlay
	private(set) var currentSpeaker: String?

	private let ocr = SubtitleOCR()
	private let voice = DubVoiceOutput()
	private let casting: SpeakerCasting

	/// Called with a new game-audio volume, 0...1, when the voice starts or stops
	var onDuckGameAudio: ((Float) -> Void)? {
		get { voice.onDuck }
		set { voice.onDuck = newValue }
	}

	/// Counting and timing state (OCR queue and main thread)
	private var stableLine = ""
	private var stableSince: CFTimeInterval = 0
	private var lastSpoken = ""
	private var lastSpokenAt: CFTimeInterval = 0

	init(settings: DubSettings) {
		self.settings = settings
		self.casting = SpeakerCasting(settings: settings)
		ocr.onLine = { [weak self] line, reads in
			DispatchQueue.main.async {
				self?.received(line, reads: reads)
			}
		}
		voice.onSpeaking = { [weak self] line in
			DispatchQueue.main.async { self?.speakingLine = line }
		}
		applySettings()
	}

	private func applySettings() {
		ocr.configure(
			region: settings.region, language: settings.subtitleLanguage,
			sampleMilliseconds: settings.sampleMilliseconds)
		voice.configure(settings)
		casting.update(settings)
		if settings.enabled, settings.readSubtitles {
			ocr.start()
		} else {
			ocr.stop()
			voice.stop()
			capturedLine = ""
			casting.reset()
		}
	}

	func start() {
		guard settings.enabled, settings.readSubtitles else { return }
		ocr.configure(
			region: settings.region, language: settings.subtitleLanguage,
			sampleMilliseconds: settings.sampleMilliseconds)
		ocr.start()
	}

	func stop() {
		ocr.stop()
		voice.stop()
		capturedLine = ""
		stableLine = ""
	}

	/// A decoded game frame. Cheap when dubbing is off.
	func offerFrame(_ pixelBuffer: CVPixelBuffer) {
		guard settings.enabled, settings.readSubtitles else { return }
		ocr.offer(pixelBuffer)
	}

	/// Speaks arbitrary text, for the "test the voice" buttons
	func preview(_ text: String, profile: VoiceProfile? = nil) {
		voice.speak(text, profile: profile ?? VoiceCatalog.fallback(preferred: settings.narratorVoiceID))
	}

	// MARK: - Deciding what to say (main thread)

	private func received(_ line: String, reads: Int) {
		guard settings.enabled, settings.readSubtitles else { return }
		let now = CACurrentMediaTime()

		// Nothing on screen. The next line that appears is new even if its words
		// match the one just spoken, which is how repeated dialogue works.
		guard !line.isEmpty else {
			capturedLine = ""
			stableLine = ""
			lastSpoken = ""
			return
		}
		capturedLine = line

		if line != stableLine {
			stableLine = line
			stableSince = now
			return
		}
		// The same line has to settle before it is spoken, so a line the game is
		// still writing is not read out half-finished
		guard reads >= settings.timing.confirmations,
			now - stableSince >= settings.settleSeconds
		else { return }

		guard !isRepeat(of: lastSpoken, line) else { return }
		// Two reads of the same line, a moment apart, are the same subtitle
		if now - lastSpokenAt < 0.25, isRepeat(of: lastSpoken, line) { return }

		lastSpoken = line
		lastSpokenAt = now

		let cast = casting.cast(line, at: now)
		currentSpeaker = cast.line.speaker
		guard !cast.line.text.isEmpty else { return }
		record(cast.line.text)
		voice.speak(cast.line.text, profile: cast.profile)
	}

	/// True when `line` says the same thing as `previous`: equal, or one is a
	/// prefix of the other, which is how a line grows word by word.
	private func isRepeat(of previous: String, _ line: String) -> Bool {
		guard !previous.isEmpty else { return false }
		if previous == line { return true }
		let a = previous.lowercased()
		let b = line.lowercased()
		if a.hasPrefix(b) || b.hasPrefix(a) { return true }
		// Long lines the recogniser shuffles slightly are still the same subtitle
		let common = a.commonPrefix(with: b).count
		return common >= max(12, min(a.count, b.count) * 3 / 4)
	}

	private func record(_ line: String) {
		recent.insert(line, at: 0)
		if recent.count > 30 { recent.removeLast(recent.count - 30) }
	}
}