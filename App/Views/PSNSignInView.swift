import SwiftUI
import WebKit

/// Sony's sign-in page in a web view. When it redirects back with a code we
/// swap it for the account ID and hand that back. Nothing else is stored.
///
/// Passkeys and third-party password managers (Dashlane etc.) don't work inside
/// an app's web view unless the app owns the website's domain, so there's also
/// a Safari route: sign in there, then paste the URL Sony redirects to. The app
/// opens that route by itself when the web view can't give a code, rather than
/// asking the user to pick.
struct PSNSignInView: View {
	let onAccountID: (String) -> Void
	@Environment(\.dismiss) private var dismiss
	@Environment(\.openURL) private var openURL
	@AppStorage("psnSignInUseSafari") private var useSafari = false
	/// The Safari route's URL arrives by copying it; this is what was pasted
	@State private var pasted = ""
	@State private var working = false
	@State private var error: String?
	/// The web view said it is stuck (a passkey page, a dead redirect)
	@State private var webViewStuck = false
	@State private var showingPaste = false

	var body: some View {
		NavigationStack {
			ZStack {
				VStack(spacing: 0) {
					PSNWebView(
						onRedirect: { code in Task { await finish(code: code) } },
						onStuck: { if !useSafari { webViewStuck = true } }
					)
					.overlay {
						if webViewStuck && !working {
							stuckBanner
						}
					}
					HStack(spacing: 12) {
						Button {
							openURL(PSNAuth.loginURL)
							showingPaste = true
						} label: {
							Label("Войти через Safari", systemImage: "safari")
								.font(.callout)
								.frame(maxWidth: .infinity)
						}
						Button {
							showingPaste = true
						} label: {
							Label("Вставить код", systemImage: "doc.on.clipboard")
								.font(.callout)
								.frame(maxWidth: .infinity)
						}
					}
					.padding(12)
					.background(.bar)
				}
				if working {
					Color.black.opacity(0.4).ignoresSafeArea()
					ProgressView("Получаю ID аккаунта…")
						.padding()
						.background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
				}
			}
			.navigationTitle("Вход в PSN")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
			}
			.sheet(isPresented: $showingPaste) {
				pasteSheet
			}
			.alert("Не удалось получить ID аккаунта", isPresented: .constant(error != nil)) {
				Button("ОК") { error = nil }
			} message: {
				Text(error ?? "")
			}
		}
	}

	/// Shown over the page when the web view can't finish the sign-in
	private var stuckBanner: some View {
		VStack(spacing: 10) {
			Image(systemName: "safari")
				.font(.largeTitle)
			Text("Не получается войти здесь?")
				.font(.headline)
			Text("Ключи доступа и менеджеры паролей не работают в окне внутри приложения. Войдите в Safari и вставьте полученный адрес — или вставьте один код.")
				.font(.footnote)
				.multilineTextAlignment(.center)
			HStack(spacing: 12) {
				Button("Открыть Safari") {
					openURL(PSNAuth.loginURL)
					showingPaste = true
				}
				.buttonStyle(.borderedProminent)
				Button("Вставить адрес") { showingPaste = true }
					.buttonStyle(.bordered)
			}
		}
		.padding(20)
		.background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
		.padding(24)
	}

	private var pasteSheet: some View {
		NavigationStack {
			Form {
				Section {
					Button {
						openURL(PSNAuth.loginURL)
					} label: {
						Label("Открыть вход в PSN в Safari", systemImage: "safari")
					}
				} footer: {
					Text("Войдите как обычно. Вы попадёте на пустую страницу или страницу с ошибкой на remoteplay.dl.playstation.net — так и должно быть. Скопируйте весь адрес из строки браузера и вернитесь сюда.")
				}

				Section {
					PasteButton(payloadType: String.self) { strings in
						guard let first = strings.first else { return }
						Task { @MainActor in
							pasted = first
							await submitPasted()
						}
					}
					TextField("Адрес вида https://remoteplay…?code=…", text: $pasted, axis: .vertical)
						.textInputAutocapitalization(.never)
						.autocorrectionDisabled()
						.keyboardType(.URL)
						.font(.callout.monospaced())
						.lineLimit(1...4)
					Button("Продолжить") { Task { await submitPasted() } }
						.disabled(pasted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
				} header: {
					Text("Адрес после входа")
				} footer: {
					Text("Код из адреса работает один раз и живёт несколько минут, поэтому вставляйте его сразу. Можно вставить и один код без адреса.")
				}
			}
			.navigationTitle("Вход через Safari")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { showingPaste = false } }
			}
			.onAppear {
				// Offer the clipboard straight away: it is what the Safari route produces
				if pasted.isEmpty, let clip = UIPasteboard.general.string,
					PSNAuth.code(fromPasted: clip) != nil
				{
					pasted = clip
				}
			}
		}
	}

	@MainActor
	private func submitPasted() async {
		guard let code = PSNAuth.code(fromPasted: pasted) else {
			error = L("Это не похоже на адрес после входа. Он должен начинаться с %@ и содержать code=…", PSNAuth.redirectPrefix)
			return
		}
		await finish(code: code)
	}

	@MainActor
	private func finish(code: String?) async {
		guard !working else { return }
		guard let code else {
			// A redirect without a code is what a declined or expired sign-in looks like
			error = PSNAuth.Failure.noCode.localizedDescription
			return
		}
		working = true
		do {
			let id = try await PSNAuth.accountID(forCode: code)
			showingPaste = false
			onAccountID(id)
			dismiss()
		} catch {
			self.error = error.localizedDescription
		}
		working = false
	}
}

private struct PSNWebView: UIViewRepresentable {
	let onRedirect: (String?) -> Void
	/// Called when the page ends up somewhere that will never produce a code
	let onStuck: () -> Void

	func makeCoordinator() -> Coordinator { Coordinator(onRedirect: onRedirect, onStuck: onStuck) }

	func makeUIView(context: Context) -> WKWebView {
		let config = WKWebViewConfiguration()
		// Fresh session every time; we only want the account ID
		config.websiteDataStore = .nonPersistent()
		let web = WKWebView(frame: .zero, configuration: config)
		web.navigationDelegate = context.coordinator
		web.load(URLRequest(url: PSNAuth.loginURL))
		return web
	}

	func updateUIView(_ uiView: WKWebView, context: Context) {}

	final class Coordinator: NSObject, WKNavigationDelegate {
		let onRedirect: (String?) -> Void
		let onStuck: () -> Void
		private var done = false

		init(onRedirect: @escaping (String?) -> Void, onStuck: @escaping () -> Void) {
			self.onRedirect = onRedirect
			self.onStuck = onStuck
		}

		func webView(
			_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
			decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
		) {
			guard let url = action.request.url, url.absoluteString.hasPrefix(PSNAuth.redirectPrefix) else {
				decisionHandler(.allow)
				return
			}
			decisionHandler(.cancel)
			guard !done else { return }
			done = true
			let code = PSNAuth.code(fromRedirect: url)
			let notify = onRedirect
			DispatchQueue.main.async { notify(code) }
		}

		func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
			reportStuck()
		}

		func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
			reportStuck()
		}

		/// Passkey pages and Sony's error page both leave the user with nowhere to go
		func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
			guard let url = webView.url?.absoluteString else { return }
			if url.contains("error") || url.contains("passkey") || url.contains("webauthn") {
				reportStuck()
			}
		}

		/// WebKit calls these off the main thread; the banner is SwiftUI state
		private func reportStuck() {
			let notify = onStuck
			DispatchQueue.main.async { notify() }
		}
	}
}