import Foundation

/// One line of dialogue, with the speaker taken off the front when there was one.
struct DubLine {
	/// "JOHN" when the line began with a name, else nil
	let speaker: String?
	/// What to say out loud
	let text: String
}

/// Works out who is talking, and which voice should say it.
///
/// Subtitles name the speaker in front of the line — "JOHN: Hello.", "МЭРИ — Да.",
/// or on the line above as a bare name. That name, plus how the game has used it
/// before, is enough to give each character a steady voice: the same man always
/// sounds male, and two men in the same scene don't sound alike, because each
/// distinct name is handed out one of several voices in turn.
final class SpeakerCasting {
	private var settings: DubSettings
	/// The voice each character name has been given, in the order it was met
	private var assigned: [String: String] = [:]
	/// Names in the order they first spoke, so the cast is stable across a scene
	private var order: [String] = []
	/// The last line's name, for games that print the name on its own line above
	private var pendingSpeaker: String?
	private var pendingSpeakerAt: CFTimeInterval = 0

	init(settings: DubSettings) {
		self.settings = settings
	}

	func update(_ settings: DubSettings) {
		// Voices may have changed; cast again from what has been seen so far
		if settings == self.settings { return }
		let castChanged = settings.maleVoiceID != self.settings.maleVoiceID
			|| settings.femaleVoiceID != self.settings.femaleVoiceID
			|| settings.malesPerGender != self.settings.malesPerGender
			|| settings.femalesPerGender != self.settings.femalesPerGender
		self.settings = settings
		if castChanged { recast() }
	}

	/// Clears the cast: a new scene, or a new stream
	func reset() {
		assigned.removeAll()
		order.removeAll()
		pendingSpeaker = nil
	}

	/// Splits a raw recognised line into speaker and words, and picks a voice for it.
	func cast(_ raw: String, at now: CFTimeInterval) -> (line: DubLine, profile: VoiceProfile?) {
		let parsed = Self.parse(raw)
		guard settings.detectSpeakers else {
			return (DubLine(speaker: nil, text: raw), narratorProfile())
		}

		// A line that is only a name ("JOHN") belongs to the next line
		if let name = parsed.bareName {
			pendingSpeaker = name
			pendingSpeakerAt = now
			return (DubLine(speaker: name, text: ""), nil)
		}

		// The name on its own line a moment ago applies to this one
		var speaker = parsed.speaker
		if speaker == nil, let pending = pendingSpeaker, now - pendingSpeakerAt < 2.5 {
			speaker = pending
		}
		if parsed.speaker != nil { pendingSpeaker = nil }

		let text = parsed.text
		guard let speaker, !text.isEmpty else {
			return (DubLine(speaker: nil, text: text), narratorProfile())
		}
		return (DubLine(speaker: speaker, text: text), profile(for: speaker))
	}

	// MARK: - Voices

	/// The voice for a character name, chosen once and then kept
	private func profile(for name: String) -> VoiceProfile? {
		let key = name.lowercased()
		if let id = assigned[key], let found = VoiceCatalog.profile(id: id) { return found }

		let gender = VoiceNames.gender(ofSpeaker: name) ?? settings.unknownSpeaker
		let pool = pool(for: gender)
		guard !pool.isEmpty else { return VoiceCatalog.fallback(preferred: settings.narratorVoiceID) }

		// Used voices first, then the rest; the gender keeps its own list, so two
		// characters of the same gender get different voices while there are any
		let usedIndices = Set(assigned.values.compactMap { id in pool.firstIndex { $0.id == id } })
		let index = pool.indices.first { !usedIndices.contains($0) } ?? (order.count % pool.count)
		let chosen = pool[index]
		assigned[key] = chosen.id
		order.append(key)
		return chosen
	}

	/// The voices a speaker of this gender may get, honouring the user's choice
	private func pool(for gender: VoiceGender) -> [VoiceProfile] {
		let all = gender == .male ? VoiceCatalog.male() : VoiceCatalog.female()
		guard !all.isEmpty else { return all }

		let chosenID = gender == .male ? settings.maleVoiceID : settings.femaleVoiceID
		if chosenID.isEmpty { return Array(all.prefix(max(1, size(for: gender)))) }

		// The chosen voice leads; the others of that gender follow it, so one game
		// can still have several men without them all being identical
		let lead = all.first { $0.id == chosenID }
		let rest = all.filter { $0.id != chosenID }
		return (lead.map { [$0] } ?? []) + Array(rest.prefix(max(0, size(for: gender) - 1)))
	}

	private func size(for gender: VoiceGender) -> Int {
		gender == .male ? settings.malesPerGender : settings.femalesPerGender
	}

	private func narratorProfile() -> VoiceProfile? {
		if !settings.narratorVoiceID.isEmpty, let found = VoiceCatalog.profile(id: settings.narratorVoiceID) {
			return found
		}
		return VoiceCatalog.fallback(preferred: nil)
	}

	private func recast() {
		let names = order
		assigned.removeAll()
		order.removeAll()
		for name in names { _ = profile(for: name) }
	}

	// MARK: - Parsing

	struct Parsed {
		/// A name followed by punctuation, as in "JOHN: Hello"
		var speaker: String?
		/// The whole line was just a name, as in a name printed above the line
		var bareName: String?
		/// Everything after the name
		var text: String

		init(speaker: String? = nil, bareName: String? = nil, text: String = "") {
			self.speaker = speaker
			self.bareName = bareName
			self.text = text
		}
	}

	/// Finds a speaker name at the front of a subtitle line.
	///
	/// Games separate the name from the line in a handful of ways — "JOHN:",
	/// "JOHN —", "JOHN.", "[JOHN]", "JOHN (angry):" — so those are tried in turn,
	/// and only accepted when what follows looks like a sentence rather than a
	/// continuation of the same name.
	static func parse(_ raw: String) -> Parsed {
		let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !line.isEmpty else { return Parsed(text: raw) }

		// Bracket and colon forms first: the most reliable
		for separator in [":", "："] {
			if let range = line.range(of: String(separator)) {
				let head = String(line[line.startIndex..<range.lowerBound])
					.trimmingCharacters(in: .whitespaces)
				if let name = cleanName(head), looksLikeName(name) {
					let rest = String(line[range.upperBound...]).trimmingCharacters(in: .whitespaces)
					if !rest.isEmpty { return Parsed(speaker: name, text: rest) }
					return Parsed(bareName: name, text: "")
				}
			}
		}

		// "[JOHN] Hello" and "[JOHN]"
		if line.hasPrefix("["), let close = line.firstIndex(of: "]") {
			let head = String(line[line.index(after: line.startIndex)..<close])
			let rest = String(line[line.index(after: close)...]).trimmingCharacters(in: .whitespaces)
			if let name = cleanName(head), looksLikeName(name) {
				return rest.isEmpty ? Parsed(bareName: name, text: "") : Parsed(speaker: name, text: rest)
			}
		}

		// "JOHN — Hello" and "JOHN – Hello"
		for dash in ["—", "–"] {
			if let range = line.range(of: " \(dash) ") ?? line.range(of: String(dash)) {
				let head = String(line[line.startIndex..<range.lowerBound])
					.trimmingCharacters(in: .whitespaces)
				let rest = String(line[range.upperBound...]).trimmingCharacters(in: .whitespaces)
				if !rest.isEmpty, let name = cleanName(head), looksLikeName(name) {
					return Parsed(speaker: name, text: rest)
				}
			}
		}

		// "JOHN. Hello there" — a full stop right after the first word, and the
		// sentence carries on: the name was capitalised as a label
		if let dot = line.firstIndex(of: "."),
			line.distance(from: line.startIndex, to: dot) <= 20
		{
			let head = String(line[line.startIndex..<dot])
			let rest = String(line[line.index(after: dot)...]).trimmingCharacters(in: .whitespaces)
			// Only when the name is set off as a label, not "Mr. Smith arrived":
			// the head must be a name this app actually knows, since a full stop
			// after a short word is far too easy to get wrong
			let words = head.split(separator: " ")
			if !rest.isEmpty, words.count <= 2, rest.first?.isUppercase == true,
				let name = cleanName(head), VoiceNames.gender(ofSpeaker: name) != nil
			{
				return Parsed(speaker: name, text: rest)
			}
		}

		// A whole short line that is only a name. Only accepted for a name the app
		// knows: everyone shouts in games, and "WAIT!" is not a character
		if let name = cleanName(line), line.split(separator: " ").count <= 3,
			VoiceNames.gender(ofSpeaker: name) != nil
		{
			return Parsed(bareName: name, text: "")
		}
		return Parsed(text: line)
	}

	/// Strips punctuation and anything in brackets, and rejects the obvious non-names
	private static func cleanName(_ head: String) -> String? {
		var name = head.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters))
		// "JOHN (angry)" and "JOHN, quietly"
		if let bracket = name.firstIndex(where: { $0 == "(" || $0 == "," }) {
			name = String(name[name.startIndex..<bracket]).trimmingCharacters(in: .whitespaces)
		}
		guard !name.isEmpty, name.count <= 32 else { return nil }
		let letters = name.unicodeScalars.filter { CharacterSet.letters.contains($0) }
		guard !letters.isEmpty else { return nil }
		// A name is one to three words, and not a whole sentence
		let words = name.split(separator: " ")
		guard words.count <= 3 else { return nil }
		// Numbers and times ("12:30", "Chapter 2") are not speakers
		if name.contains(where: { $0.isNumber }) { return nil }
		let lowered = name.lowercased()
		if stopWords.contains(lowered) { return nil }
		// A single lowercase word is far more likely a subtitle artifact than a name
		if words.count == 1, name.first?.isLowercase == true { return nil }
		// Shouting is everywhere in games; all-caps words longer than a name are not names
		if words.count > 2, name.allSatisfy({ !$0.isLowercase }), name.count > 20 { return nil }
		return name
	}

	/// The name must actually look like one: either a known name, or a capitalised word
	private static func looksLikeName(_ name: String) -> Bool {
		if VoiceNames.gender(ofSpeaker: name) != nil { return true }
		// Must start with a capital letter (or be Cyrillic all-caps)
		guard let first = name.first else { return false }
		if first.isLowercase { return false }
		let words = name.split(separator: " ")
		return words.allSatisfy { word in
			guard let f = word.first else { return false }
			return !f.isLowercase
		}
	}

	/// Words that look like a label but are part of the line
	private static let stopWords: Set<String> = [
		"chapter", "part", "act", "scene", "note", "warning", "hint", "tutorial", "objective",
		"глава", "часть", "акт", "заметка", "внимание", "подсказка", "задание", "цель",
		"new", "новое", "новый",
	]
}
