import CoreVideo
import Foundation
import QuartzCore
import Vision

/// Reads the line the game is showing from a video frame.
///
/// The PS5 stream arrives as decoded `CVPixelBuffer`s; this pulls the subtitle
/// band out of one, runs Vision's text recogniser on it and reports what it
/// read. Everything happens on its own serial queue, so the decode thread only
/// pays for handing over a retained buffer.
///
/// Recognition is throttled: a new frame is taken every `interval` seconds,
/// which is many times more often than a game changes a line but cheap enough
/// to stay far away from the video's frame rate.
final class SubtitleOCR {
	/// Called on the OCR queue with the line that was read, and how many times
	/// in a row the same line has now been seen.
	var onLine: ((String, Int) -> Void)?

	private let queue = DispatchQueue(label: "ozz.dub.ocr", qos: .userInitiated)
	/// Guards the fields the video thread reads: it never waits on the OCR work,
	/// only on this lock for the length of a few comparisons
	private let gate = NSLock()
	private var busy = false
	private var lastSample: CFTimeInterval = 0
	private var interval: CFTimeInterval = 0.25
	private var region: CGRect = SubtitleRegion.bottom.normalizedRect
	private var languages: [String] = ["en-US"]
	/// Read on the OCR queue only, written under `gate` so `offer` can see it
	private var running = false

	/// The line seen last time and how many reads in a row matched it
	private var candidate = ""
	private var candidateReads = 0
	/// Bumped when the settings change so a stale request is ignored
	private var generation = 0

	func configure(region: SubtitleRegion, language: SubtitleLanguage, sampleMilliseconds: Int) {
		queue.async { [weak self] in
			guard let self else { return }
			self.region = region.normalizedRect
			self.languages = language.recognitionLanguages
			self.interval = max(0.1, Double(sampleMilliseconds) / 1000)
			self.gate.lock()
			self.generation += 1
			self.lastSample = 0
			self.gate.unlock()
		}
	}

	func start() {
		queue.async { [weak self] in
			guard let self else { return }
			self.gate.lock()
			self.running = true
			self.lastSample = 0
			self.gate.unlock()
			self.candidate = ""
			self.candidateReads = 0
		}
	}

	func stop() {
		queue.async { [weak self] in
			guard let self else { return }
			self.gate.lock()
			self.running = false
			self.gate.unlock()
			self.candidate = ""
			self.candidateReads = 0
		}
	}

	/// Hands a decoded frame over. Cheap: only a retain, and only when the
	/// throttle says this frame is due.
	func offer(_ pixelBuffer: CVPixelBuffer) {
		let now = CACurrentMediaTime()
		gate.lock()
		guard now - lastSample >= interval, !busy else {
			gate.unlock()
			return
		}
		lastSample = now
		busy = true
		let generation = self.generation
		gate.unlock()

		// A local reference keeps the buffer alive until the OCR work is done;
		// CoreVideo objects are managed by ARC in Swift, so no explicit retain
		queue.async { [weak self, pixelBuffer] in
			guard let self else { return }
			defer {
				self.gate.lock()
				self.busy = false
				self.gate.unlock()
			}
			self.gate.lock()
			let live = self.running && generation == self.generation
			self.gate.unlock()
			guard live else { return }
			self.recognise(pixelBuffer)
		}
	}

	// MARK: - Recognition (OCR queue)

	private func recognise(_ pixelBuffer: CVPixelBuffer) {
		let request = VNRecognizeTextRequest()
		request.recognitionLevel = .accurate
		request.usesLanguageCorrection = true
		request.recognitionLanguages = languages
		request.regionOfInterest = region
		// Games draw clean, high-contrast text, so the default minimum is fine
		request.minimumTextHeight = 0.008

		let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
		do {
			try handler.perform([request])
		} catch {
			return
		}

		let read = Self.line(from: request.results ?? [])
		guard !read.isEmpty else {
			// The subtitle went away; the dubbing layer needs to know, so the same
			// words showing up later count as a new line and get spoken again
			candidate = ""
			candidateReads = 0
			onLine?("", 0)
			return
		}
		if read == candidate {
			candidateReads += 1
		} else {
			candidate = read
			candidateReads = 1
		}
		onLine?(read, candidateReads)
	}

	/// Joins the recognised fragments in reading order, dropping the ones that
	/// are too short or too unsure to be a subtitle line.
	private static func line(from observations: [VNRecognizedTextObservation]) -> String {
		struct Piece {
			let text: String
			let box: CGRect
		}
		var pieces: [Piece] = []
		for observation in observations {
			guard let best = observation.topCandidates(1).first else { continue }
			// Confident enough to be text rather than a texture or HUD noise
			guard best.confidence >= 0.35 else { continue }
			let text = best.string.trimmingCharacters(in: .whitespacesAndNewlines)
			guard text.count >= 2 else { continue }
			pieces.append(Piece(text: text, box: observation.boundingBox))
		}
		guard !pieces.isEmpty else { return "" }
		// Vision's y grows upwards: the topmost line of a subtitle band comes first
		pieces.sort { $0.box.midY > $1.box.midY }
		// At most three lines; a fourth is almost always other on-screen text
		let joined = pieces.prefix(3).map(\.text).joined(separator: " ")
		return normalise(joined)
	}

	/// Collapses whitespace and drops characters the recogniser invents at edges
	private static func normalise(_ text: String) -> String {
		let collapsed = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
		return collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "|-–—_•·. "))
	}
}
