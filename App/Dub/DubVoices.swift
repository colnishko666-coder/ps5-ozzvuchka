import AVFoundation
import Foundation

/// Whether a line belongs to a man or a woman.
enum VoiceGender: String, Codable, CaseIterable {
	case male, female

	var label: String {
		switch self {
		case .male: L("Мужской")
		case .female: L("Женский")
		}
	}
}

/// One way of speaking: a system voice, plus the pitch and speed it is used at.
///
/// iOS usually ships a single Russian voice, so the extra characters come from
/// using it at different pitches. Real voices downloaded in Settings ›
/// Accessibility › Spoken Content › Voices are picked up as well and sound
/// better than any pitch change.
struct VoiceProfile: Identifiable, Hashable {
	let id: String
	/// Shown in the voice pickers
	let name: String
	/// AVSpeechSynthesisVoice identifier; empty means the system default for ru-RU
	let baseIdentifier: String
	let gender: VoiceGender
	/// AVSpeechUtterance.pitchMultiplier, 0.5...2
	let pitch: Float
	/// Multiplies the speaking rate, so a character can talk faster or slower
	let rateScale: Float
}

/// Builds the list of voices the device can actually speak with.
enum VoiceCatalog {
	/// Sent once every launch; the system call is not free and the voices don't change
	private static var cache: [VoiceProfile]?

	static func all() -> [VoiceProfile] {
		if let cache { return cache }
		let profiles = build()
		cache = profiles
		return profiles
	}

	static func male() -> [VoiceProfile] { all().filter { $0.gender == .male } }
	static func female() -> [VoiceProfile] { all().filter { $0.gender == .female } }

	static func profile(id: String) -> VoiceProfile? {
		all().first { $0.id == id }
	}

	/// The first voice of a gender, or nil when the device has none
	static func first(_ gender: VoiceGender) -> VoiceProfile? {
		all().first { $0.gender == gender }
	}

	/// The voice to use when the choice is missing from the settings, e.g. after
	/// the voice it named was deleted in iOS
	static func fallback(preferred: String?) -> VoiceProfile? {
		if let preferred, let found = profile(id: preferred) { return found }
		// A real downloaded voice beats a pitch-shifted one
		return all().first { !$0.id.contains("#synth") } ?? all().first
	}

	private static func build() -> [VoiceProfile] {
		let bases = baseVoices()
		var male: [VoiceProfile] = []
		var female: [VoiceProfile] = []

		for base in bases {
			let gender = VoiceNames.gender(ofVoice: base.name) ?? .female
			let variants = gender == .male
				? [(1.0 as Float, ""), (0.86, " — ниже"), (1.14, " — выше")]
				: [(1.0 as Float, ""), (0.88, " — ниже"), (1.12, " — выше")]
			for (pitch, suffix) in variants {
				let profile = VoiceProfile(
					id: "\(base.identifier)#\(String(format: "%.2f", pitch))",
					name: base.name + suffix, baseIdentifier: base.identifier,
					gender: gender, pitch: pitch, rateScale: 1)
				if gender == .male { male.append(profile) } else { female.append(profile) }
			}
		}

		// Nobody installed a voice of that gender: make one from what is here, so
		// the picker still has something. It sounds like a shifted voice, not a
		// real one, hence the wording.
		if male.isEmpty, let base = bases.first {
			male = [
				VoiceProfile(
					id: "\(base.identifier)#synth-0.72", name: L("%@ — мужской", base.name),
					baseIdentifier: base.identifier, gender: .male, pitch: 0.72, rateScale: 0.97),
				VoiceProfile(
					id: "\(base.identifier)#synth-0.62", name: L("%@ — низкий мужской", base.name),
					baseIdentifier: base.identifier, gender: .male, pitch: 0.62, rateScale: 0.95),
			]
		}
		if female.isEmpty, let base = bases.first {
			female = [
				VoiceProfile(
					id: "\(base.identifier)#synth-1.30", name: L("%@ — женский", base.name),
					baseIdentifier: base.identifier, gender: .female, pitch: 1.3, rateScale: 1),
				VoiceProfile(
					id: "\(base.identifier)#synth-1.45", name: L("%@ — высокий женский", base.name),
					baseIdentifier: base.identifier, gender: .female, pitch: 1.45, rateScale: 1.02),
			]
		}

		// Best real voices first, then the shifted ones
		func rank(_ profile: VoiceProfile) -> Int {
			profile.id.contains("#synth") ? 0 : 1
		}
		male.sort { rank($0) > rank($1) }
		female.sort { rank($0) > rank($1) }
		return male + female
	}

	private struct Base {
		let identifier: String
		let name: String
		let quality: Int
	}

	/// Russian voices installed on the device, best first
	private static func baseVoices() -> [Base] {
		let russian = AVSpeechSynthesisVoice.speechVoices()
			.filter { $0.language.hasPrefix("ru") }
			.map {
				Base(
					identifier: $0.identifier, name: $0.name,
					quality: $0.quality == .premium ? 3 : ($0.quality == .enhanced ? 2 : 1))
			}
			.sorted { $0.quality > $1.quality }
		if !russian.isEmpty { return russian }
		// No Russian voice at all: offer the language default so the pickers aren't empty
		if let fallback = AVSpeechSynthesisVoice(language: "ru-RU") {
			return [Base(identifier: fallback.identifier, name: fallback.name, quality: 1)]
		}
		return [Base(identifier: "", name: L("Системный голос"), quality: 1)]
	}

	/// The AVSpeechSynthesisVoice for a profile, resolved fresh each time
	static func voice(for profile: VoiceProfile) -> AVSpeechSynthesisVoice? {
		if !profile.baseIdentifier.isEmpty,
			let voice = AVSpeechSynthesisVoice(identifier: profile.baseIdentifier)
		{
			return voice
		}
		return AVSpeechSynthesisVoice(language: "ru-RU")
	}
}

/// Guesses the gender of a voice name or a character name.
enum VoiceNames {
	static func gender(ofVoice name: String) -> VoiceGender? {
		let key = normalise(name)
		if maleNames.contains(key) { return .male }
		if femaleNames.contains(key) { return .female }
		// "Russian (Russia)" style suffixes and numbered voices
		for word in key.split(whereSeparator: { !$0.isLetter }) {
			if maleNames.contains(String(word)) { return .male }
			if femaleNames.contains(String(word)) { return .female }
		}
		return nil
	}

	/// The gender of a character name from a subtitle line, when it can be told
	static func gender(ofSpeaker name: String) -> VoiceGender? {
		let key = normalise(name)
		guard key.count >= 2 else { return nil }
		if maleNames.contains(key) { return .male }
		if femaleNames.contains(key) { return .female }

		// "Джон Смит": try each word, last first, since the given name is usually first
		let words = key.split(whereSeparator: { !$0.isLetter && $0 != "-" }).map(String.init)
		for word in words {
			if maleNames.contains(word) { return .male }
			if femaleNames.contains(word) { return .female }
		}
		for word in words {
			if let guess = guess(byEnding: word) { return guess }
		}
		return nil
	}

	/// Russian names give themselves away by their ending; English ones mostly don't
	private static func guess(byEnding word: String) -> VoiceGender? {
		guard word.count >= 3 else { return nil }
		let cyrillic = word.unicodeScalars.allSatisfy { (0x0400...0x04FF).contains($0.value) }
		guard cyrillic else { return nil }
		if ["ова", "ева", "ёва", "ина", "ына", "ская", "цкая", "ая", "яя"].contains(where: word.hasSuffix) {
			return .female
		}
		if ["ов", "ев", "ёв", "ин", "ын", "ский", "цкий", "ой", "ый", "ий"].contains(where: word.hasSuffix) {
			return .male
		}
		if ["а", "я", "ия", "ья"].contains(where: word.hasSuffix) { return .female }
		// A consonant ending in Russian is a male given name far more often than not
		if let last = word.lowercased().last, !"аеёиоуыэюяь".contains(last) { return .male }
		return nil
	}

	private static func normalise(_ text: String) -> String {
		text.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
			.lowercased()
			.replacingOccurrences(of: "ё", with: "е")
	}

	// MARK: - Name lists

	private static let maleNames: Set<String> = [
		// English
		"james", "john", "robert", "michael", "william", "david", "richard", "joseph", "thomas",
		"charles", "christopher", "daniel", "matthew", "anthony", "mark", "donald", "steven",
		"paul", "andrew", "joshua", "kenneth", "kevin", "brian", "george", "timothy", "ronald",
		"edward", "jason", "jeffrey", "ryan", "jacob", "gary", "nicholas", "eric", "jonathan",
		"stephen", "larry", "justin", "scott", "brandon", "benjamin", "samuel", "gregory",
		"alexander", "frank", "patrick", "raymond", "jack", "dennis", "jerry", "tyler", "aaron",
		"adam", "henry", "nathan", "douglas", "zachary", "peter", "kyle", "walter", "ethan",
		"jeremy", "harold", "keith", "christian", "roger", "noah", "gerald", "carl", "terry",
		"sean", "austin", "arthur", "lawrence", "jesse", "dylan", "bryan", "joe", "jordan",
		"billy", "bruce", "albert", "willie", "gabriel", "logan", "alan", "juan", "wayne",
		"roy", "ralph", "randy", "eugene", "vincent", "russell", "elijah", "louis", "bobby",
		"philip", "johnny", "bradley", "mason", "lucas", "marcus", "tom", "bob", "bill", "rick",
		"nick", "dan", "sam", "ben", "alex", "mike", "steve", "jake", "chris", "matt", "tim",
		"ted", "tommy", "danny", "jimmy", "eddie", "charlie", "fred", "harry", "oliver",
		"liam", "noah", "jacob", "mason", "logan", "ethan", "james", "aiden", "lucas", "jack",
		"owen", "caleb", "nathan", "isaac", "connor", "hunter", "eli", "max", "leo", "oscar",
		"victor", "hugo", "felix", "miles", "wesley", "cole", "wyatt", "grant", "dean",
		// Russian and Slavic, Latin transliteration
		"dmitri", "dmitry", "ivan", "sergei", "sergey", "nikolai", "nikolay", "oleg", "andrei",
		"andrey", "alexei", "alexey", "maxim", "maksim", "pavel", "boris", "vladimir", "yuri",
		"yury", "viktor", "victor", "roman", "artem", "artemiy", "timur", "denis", "konstantin",
		"igor", "lev", "gleb", "matvei", "matvey", "yaroslav", "filipp", "arkady", "stepan",
		"anton", "grigory", "semyon", "semen", "vasily", "taras", "vitaly", "vadim", "kirill",
		"ilya", "ilia", "petr", "rodion", "savva", "yakov", "egor", "zakhar", "bogdan",
		"vsevolod", "vyacheslav", "gennady", "georgy", "german", "daniil", "evgeny", "platon",
		"rostislav", "ruslan", "saveily", "stanislav", "timofey", "fedor", "eduard", "valery",
		"valentin", "vladislav", "arseny", "arkadiy", "mikhail", "nikita", "vanya",
		// Russian, Cyrillic
		"александр", "алексей", "андрей", "антон", "аркадий", "арсений", "артем", "артём",
		"богдан", "борис", "вадим", "валентин", "валерий", "василий", "виктор", "виталий",
		"владимир", "владислав", "всеволод", "вячеслав", "геннадий", "георгий", "герман",
		"глеб", "григорий", "даниил", "денис", "дмитрий", "евгений", "егор", "захар", "иван",
		"игорь", "илья", "кирилл", "константин", "лев", "леонид", "максим", "марк", "матвей",
		"михаил", "никита", "николай", "олег", "павел", "петр", "пётр", "платон", "роман",
		"ростислав", "руслан", "савелий", "семен", "семён", "сергей", "станислав", "степан",
		"тимофей", "тимур", "федор", "фёдор", "филипп", "эдуард", "юрий", "яков", "ярослав",
		"джон", "джек", "майк", "стив", "том", "боб", "билл", "рик", "ник", "дэн", "сэм",
		"бен", "алекс", "ван", "хантер", "логан", "майкл", "роберт", "дэвид", "джеймс",
		"уильям", "ричард", "джозеф", "томас", "чарльз", "генри", "гарри", "оливер",
	]

	private static let femaleNames: Set<String> = [
		// English
		"mary", "patricia", "jennifer", "linda", "elizabeth", "barbara", "susan", "jessica",
		"sarah", "karen", "nancy", "lisa", "betty", "margaret", "sandra", "ashley", "kimberly",
		"emily", "donna", "michelle", "carol", "amanda", "dorothy", "melissa", "deborah",
		"stephanie", "rebecca", "sharon", "laura", "cynthia", "kathleen", "amy", "angela",
		"shirley", "anna", "brenda", "pamela", "emma", "nicole", "helen", "samantha",
		"katherine", "christine", "debra", "rachel", "carolyn", "janet", "catherine", "maria",
		"heather", "diane", "ruth", "julie", "olivia", "joyce", "virginia", "victoria", "kelly",
		"lauren", "christina", "joan", "evelyn", "judith", "megan", "andrea", "cheryl",
		"hannah", "jacqueline", "martha", "gloria", "teresa", "ann", "sara", "madison",
		"frances", "kathryn", "janice", "jean", "abigail", "alice", "julia", "judy", "sophia",
		"grace", "denise", "amber", "doris", "marilyn", "danielle", "beverly", "isabella",
		"theresa", "diana", "natalie", "brittany", "charlotte", "marie", "kayla", "alexis",
		"lori", "mia", "chloe", "ella", "lily", "zoe", "ruby", "stella", "nora", "hazel",
		"ivy", "rose", "daisy", "fiona", "claire", "brooke", "paige", "quinn", "sadie",
		"maya", "leah", "naomi", "tara", "erica", "monica", "alicia", "veronica", "vanessa",
		// Russian and Slavic, Latin transliteration
		"milena", "katya", "katia", "svetlana", "natasha", "natalia", "olga", "irina", "elena",
		"alena", "alyona", "alina", "tanya", "tatiana", "yulia", "julia", "yuliana", "ksenia",
		"anastasia", "daria", "darya", "masha", "vera", "nadezhda", "lyudmila", "ljudmila",
		"galina", "valentina", "zoya", "larisa", "marina", "polina", "sofia", "sofya",
		"viktoria", "ekaterina", "evgenia", "oksana", "alla", "inna", "lidiya", "raisa",
		"regina", "rimma", "tamara", "zhanna", "antonina", "alevtina", "vasilisa", "karina",
		"kristina", "milana", "nika", "nonna", "stella", "vladislava", "yana", "zarina",
		"sveta", "nina", "luba", "lyuba", "lubov", "lidia", "oksanka", "olesya", "toma",
		// Russian, Cyrillic
		"анна", "алла", "алина", "алиса", "алёна", "алена", "анастасия", "ангелина",
		"антонина", "валентина", "валерия", "варвара", "василиса", "вера", "вероника",
		"виктория", "влада", "владислава", "галина", "дарья", "диана", "ева", "евгения",
		"екатерина", "елена", "елизавета", "жанна", "зинаида", "зоя", "инна", "ирина",
		"карина", "кира", "кристина", "ксения", "лариса", "лидия", "лилия", "любовь",
		"людмила", "маргарита", "марина", "мария", "марья", "милана", "надежда", "наталья",
		"наталия", "нина", "нонна", "оксана", "олеся", "ольга", "полина", "раиса", "регина",
		"римма", "светлана", "соня", "софья", "софия", "станислава", "стелла", "таисия",
		"тамара", "татьяна", "ульяна", "эвелина", "эльвира", "эмма", "юлия", "яна",
		"ярослава", "милена", "катя", "наташа", "таня", "юля", "лена", "оля", "ира",
		"света", "маша", "даша", "настя", "люда", "галя", "зоя", "рая", "соня", "надя",
		"мэри", "джейн", "элизабет", "сара", "эмили", "люси", "кейт", "элис", "джулия",
	]

}
