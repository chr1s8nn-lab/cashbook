import SwiftUI
import WebKit
import UIKit

struct ContentView: View {
    var body: some View {
        CashbookWebView()
            .ignoresSafeArea(.container, edges: .bottom)
    }
}

/// Stores the Cashbook state JSON in Application Support, inside the app
/// container. Nothing leaves the phone. The bundled web interface talks to
/// this through a small bridge with the same shape as the Android bridge,
/// so the exact same index.html runs on both platforms.
final class StateStore {
    static let shared = StateStore()
    private var fileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appendingPathComponent("cashbook-state.json")
    }
    func load() -> String {
        (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
    }
    func save(_ json: String) {
        try? json.write(to: fileURL, atomically: true, encoding: .utf8)
    }
}

final class Bridge: NSObject, WKScriptMessageHandler {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        if message.name == "saveState", let json = body["json"] as? String {
            StateStore.shared.save(json)
        } else if message.name == "shareText", let text = body["text"] as? String {
            let title = body["title"] as? String ?? "Cashbook"
            DispatchQueue.main.async {
                let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
                sheet.title = title
                guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else { return }
                var top = root
                while let presented = top.presentedViewController { top = presented }
                if let popover = sheet.popoverPresentationController {
                    popover.sourceView = top.view
                    popover.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
                }
                top.present(sheet, animated: true)
            }
        }
    }
}

struct CashbookWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let bridge = Bridge()
        config.userContentController.add(bridge, name: "saveState")
        config.userContentController.add(bridge, name: "shareText")

        // Give the web interface the saved state synchronously, exactly like
        // the Android bridge, then forward saves and shares to Swift.
        let saved = StateStore.shared.load()
        let literal = (try? JSONSerialization.data(withJSONObject: [saved]))
            .flatMap { String(data: $0, encoding: .utf8) } ?? "[\"\"]"
        let script = """
        window.AndroidBridge = {
          _state: \(literal)[0],
          loadState: function() { return this._state; },
          saveState: function(json) {
            this._state = json;
            window.webkit.messageHandlers.saveState.postMessage({json: json});
          },
          shareText: function(title, text) {
            window.webkit.messageHandlers.shareText.postMessage({title: title, text: text});
          }
        };
        """
        config.userContentController.addUserScript(
            WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.uiDelegate = context.coordinator
        webView.navigationDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.isOpaque = false
        webView.backgroundColor = .white
        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKUIDelegate, WKNavigationDelegate {
        // Keep every navigation inside the bundled page. Cashbook is offline.
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(navigationAction.request.url?.isFileURL == true ? .allow : .cancel)
        }
        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            presentAlert(message: message, confirm: false) { _ in completionHandler() }
        }
        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            presentAlert(message: message, confirm: true, done: completionHandler)
        }
        private func presentAlert(message: String, confirm: Bool, done: @escaping (Bool) -> Void) {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
                done(false); return
            }
            var top = root
            while let presented = top.presentedViewController { top = presented }
            let alert = UIAlertController(title: "Cashbook", message: message, preferredStyle: .alert)
            if confirm {
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in done(false) })
                alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in done(true) })
            } else {
                alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in done(true) })
            }
            top.present(alert, animated: true)
        }
    }
}
