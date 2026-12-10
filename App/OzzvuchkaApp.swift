import ChiakiKit
import SwiftUI
import os

let logSubsystem = Bundle.main.bundleIdentifier ?? "ozzvuchka"
let log = AppLog(subsystem: logSubsystem, category: "app")
let chiakiLog = AppLog(subsystem: logSubsystem, category: "chiaki")

@main
struct OzzvuchkaApp: App {
	@UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
	@State private var consoles = ConsoleStore()
	@State private var settings = SettingsStore()
	@State private var dubSettings = DubSettingsStore()
	@State private var bitrateMemory = BitrateMemory()
	@State private var language = LanguageStore()

	init() {
		// Every localized lookup goes to the chosen language's bundle, so do this
		// before anything draws
		Bundle.installLanguageOverride()
		ChiakiLib.initialise()
	}

	var body: some Scene {
		WindowGroup {
			ConsoleListView()
				.environment(consoles)
				.environment(settings)
				.environment(dubSettings)
				.environment(bitrateMemory)
				.environment(language)
				// Switching language rebuilds the tree, so every label is read again
				.id(language.language)
				.preferredColorScheme(.dark)
				.background {
					// Track the window shape so orientation follows fold/unfold
					GeometryReader { geo in
						Color.clear
							.onAppear { AppDelegate.windowSizeChanged(geo.size) }
							.onChange(of: geo.size) { _, size in AppDelegate.windowSizeChanged(size) }
					}
					.ignoresSafeArea()
				}
		}
	}
}

/// Orientation is left to iOS: Info.plist allows portrait and both landscapes on
/// every screen, so the stream can turn either way. While streaming the screen is
/// held in landscape by the stream view itself.
final class AppDelegate: NSObject, UIApplicationDelegate {
	fileprivate static var streaming = false

	func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
		UIDevice.current.beginGeneratingDeviceOrientationNotifications()
		return true
	}

	static func setStreaming(_ value: Bool) {
		streaming = value
	}

	static func windowSizeChanged(_ size: CGSize) {
		guard size.width > 0, size.height > 0 else { return }
		DeviceLayout.noteWindowSize(size)
	}
}

enum ChiakiLib {
	private static let once: Void = {
		ck_set_log_callback({ _, level, message in
			guard let message else { return }
			let text = String(cString: message)
			if level & 1 != 0 {
				chiakiLog.error("\(text, privacy: .public)")
			} else {
				chiakiLog.info("\(text, privacy: .public)")
			}
		}, nil)
		let err = ck_lib_init()
		if err != 0 {
			log.error("chiaki lib init failed: \(err)")
		}
	}()

	static func initialise() {
		_ = once
	}
}
