import AVFoundation
import SwiftUI

/// The dubbing page: what is read, where, who says it and how it sounds.
struct DubSettingsPage: View {
	@Binding var settings: DubSettings

	@State private var maleVoices: [VoiceProfile] = []
	@State private var femaleVoices: [VoiceProfile] = []

	private let sample = "Привет! Так будет звучать этот голос в игре."

	var body: some View {
		Section {
			Toggle("Озвучивать субтитры", isOn: $settings.enabled)
			if settings.enabled {
				Toggle("Читать с экрана игры", isOn: $settings.readSubtitles)
			}
		} footer: {
			Text("Озвучка читает субтитры прямо из картинки, которую присылает PS5, и говорит их по-русски поверх игры. Камера не используется.")
		}

		if settings.enabled && settings.readSubtitles {
			Section {
				Picker("Где искать текст", selection: $settings.region) {
					ForEach(SubtitleRegion.allCases) { region in
						Text(region.label).tag(region)
					}
				}
				Text(settings.region.detail)
					.font(.footnote)
					.foregroundStyle(.secondary)
				Picker("Язык субтитров", selection: $settings.subtitleLanguage) {
					ForEach(SubtitleLanguage.allCases) { language in
						Text(language.label).tag(language)
					}
				}
				Picker("Когда говорить", selection: $settings.timing) {
					ForEach(DubTiming.allCases) { timing in
						Text(timing.label).tag(timing)
					}
				}
				Text(settings.timing.detail)
					.font(.footnote)
					.foregroundStyle(.secondary)
			} header: {
				Text("Распознавание")
			}
		}

		Section {
			Toggle("Различать говорящих", isOn: $settings.detectSpeakers)
		} header: {
			Text("Говорящие")
		} footer: {
			Text("Если субтитр начинается с имени — «ДЖОН: Привет» или имя стоит строкой выше — озвучка даёт каждому персонажу свой голос: мужчине мужской, женщине женский. Один и тот же персонаж всегда говорит одним голосом, а двое мужчин в сцене звучат по-разному.")
		}

		if settings.detectSpeakers {
			Section {
				Picker("Мужской голос", selection: $settings.maleVoiceID) {
					Text("Подобрать сам").tag("")
					ForEach(maleVoices) { voice in
						Text(voice.name).tag(voice.id)
					}
				}
				if let chosen = maleVoices.first(where: { $0.id == settings.maleVoiceID }) {
					voicePreviewRow(chosen)
				}
				Stepper(value: $settings.malesPerGender, in: 1...max(1, maleVoices.count)) {
					Text("Мужских голосов в сцене: \(settings.malesPerGender)")
						.font(.callout)
				}
				Picker("Женский голос", selection: $settings.femaleVoiceID) {
					Text("Подобрать сам").tag("")
					ForEach(femaleVoices) { voice in
						Text(voice.name).tag(voice.id)
					}
				}
				if let chosen = femaleVoices.first(where: { $0.id == settings.femaleVoiceID }) {
					voicePreviewRow(chosen)
				}
				Stepper(value: $settings.femalesPerGender, in: 1...max(1, femaleVoices.count)) {
					Text("Женских голосов в сцене: \(settings.femalesPerGender)")
						.font(.callout)
				}
				Picker("Если имя не узнать", selection: $settings.unknownSpeaker) {
					ForEach(VoiceGender.allCases, id: \.self) { gender in
						Text(gender.label).tag(gender)
					}
				}
			} header: {
				Text("Голоса по полу")
			} footer: {
				Text("Из одного голоса iOS можно сделать несколько: озвучка меняет его высоту. Скачанные голоса — «Улучшенный» и «Премиум» в настройках iOS — звучат заметно лучше, чем изменение высоты, и подставляются первыми.")
			}
		}

		Section {
			Picker("Голос рассказчика", selection: $settings.narratorVoiceID) {
				Text("Лучший доступный").tag("")
				ForEach(maleVoices + femaleVoices) { voice in
					Text("\(voice.name) · \(voice.gender.label)").tag(voice.id)
				}
			}
			Button("Прослушать") {
				DubVoicePreview.speak(
					sample, profile: VoiceCatalog.fallback(preferred: settings.narratorVoiceID),
					settings: settings)
			}
			if maleVoices.isEmpty || femaleVoices.isEmpty {
				Text("Русские голоса не найдены. Добавьте голос в Настройки › Универсальный доступ › Устный контент › Голоса › Русский.")
					.font(.footnote)
			}
			VStack(alignment: .leading) {
				HStack {
					Text("Скорость речи")
					Spacer()
					Text(settings.rate.formatted(.number.precision(.fractionLength(2))) + "×")
						.foregroundStyle(.secondary)
						.monospacedDigit()
				}
				Slider(value: $settings.rate, in: 0.5...2, step: 0.05)
			}
			VStack(alignment: .leading) {
				HStack {
					Text("Громкость голоса")
					Spacer()
					Text(settings.volume.formatted(.percent.precision(.fractionLength(0))))
						.foregroundStyle(.secondary)
						.monospacedDigit()
				}
				Slider(value: $settings.volume, in: 0...1, step: 0.05)
			}
			VStack(alignment: .leading) {
				HStack {
					Text("Приглушать игру")
					Spacer()
					Text(settings.duckGameAudio.formatted(.percent.precision(.fractionLength(0))))
						.foregroundStyle(.secondary)
						.monospacedDigit()
				}
				Slider(value: $settings.duckGameAudio, in: 0...0.95, step: 0.05)
			}
		} header: {
			Text("Голос")
		} footer: {
			Text("Рассказчик говорит строки без имени. Приглушение опускает звук игры, пока говорит голос. Более качественные русские голоса скачиваются в настройках iOS.")
		}

		Section {
			Toggle("Показывать распознанную строку", isOn: $settings.showCapturedText)
		} header: {
			Text("Отладка")
		} footer: {
			Text("Строка появится внизу экрана во время игры. Помогает понять, правильно ли выбрана область субтитров.")
		}
		.onAppear(perform: loadVoices)
		.onChange(of: settings.maleVoiceID) { _, _ in loadVoices() }
		.onChange(of: settings.femaleVoiceID) { _, _ in loadVoices() }
	}

	/// A line with a play button, so a voice can be heard before the game starts
	private func voicePreviewRow(_ profile: VoiceProfile) -> some View {
		HStack {
			Text(profile.gender.label)
				.font(.footnote)
				.foregroundStyle(.secondary)
			Spacer()
			Button {
				DubVoicePreview.speak(sample, profile: profile, settings: settings)
			} label: {
				Label("Прослушать", systemImage: "play.circle")
					.font(.callout)
			}
			.buttonStyle(.plain)
			.foregroundStyle(.tint)
		}
	}

	private func loadVoices() {
		maleVoices = VoiceCatalog.male()
		femaleVoices = VoiceCatalog.female()
		// A saved voice that no longer exists would leave the picker blank
		if !settings.maleVoiceID.isEmpty, !maleVoices.contains(where: { $0.id == settings.maleVoiceID }) {
			settings.maleVoiceID = ""
		}
		if !settings.femaleVoiceID.isEmpty, !femaleVoices.contains(where: { $0.id == settings.femaleVoiceID }) {
			settings.femaleVoiceID = ""
		}
		if !settings.narratorVoiceID.isEmpty, VoiceCatalog.profile(id: settings.narratorVoiceID) == nil {
			settings.narratorVoiceID = ""
		}
	}
}