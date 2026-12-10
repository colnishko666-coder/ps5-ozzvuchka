import AVFoundation
import SwiftUI

/// The dubbing page: what is read, where, how it sounds, and a live log.
struct DubSettingsPage: View {
	@Binding var settings: DubSettings

	@State private var voices: [DubVoice] = []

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
			if voices.isEmpty {
				Text("Русские голоса не найдены. Добавьте голос в Настройки › Универсальный доступ › Устный контент › Голоса › Русский.")
					.font(.footnote)
			} else {
				Picker("Голос", selection: $settings.voiceIdentifier) {
					Text("Лучший доступный").tag("")
					ForEach(voices) { voice in
						Text(voice.name).tag(voice.identifier)
					}
				}
				Button("Прослушать") {
					DubVoicePreview.speak(
						"Привет! Это голос, которым я буду озвучивать игру.", settings: settings)
				}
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
			Text("Приглушение опускает звук игры, пока говорит голос. Более качественные русские голоса скачиваются в настройках iOS.")
		}

		Section {
			Toggle("Показывать распознанную строку", isOn: $settings.showCapturedText)
		} header: {
			Text("Отладка")
		} footer: {
			Text("Строка появится внизу экрана во время игры. Помогает понять, правильно ли выбрана область субтитров.")
		}
		.onAppear {
			voices = DubVoiceOutput.availableVoices()
		}
	}
}