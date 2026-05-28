import SwiftUI
import WebKit

// AppMint remote launch configuration. Leave blank — the build worker injects a URL
// via text replacement. When blank the app behaves as a normal native app.
let REMOTE_CONFIG_URL = ""

// MARK: - Launch gate

/// Decides between the native app and a full-screen WebView depending on REMOTE_CONFIG_URL.
struct LaunchGate<Native: View>: View {
    @ViewBuilder var native: () -> Native

    var body: some View {
        if let url = URL(string: REMOTE_CONFIG_URL), !REMOTE_CONFIG_URL.isEmpty {
            RemoteWebContainer(url: url, fallback: { AnyView(native()) })
                .ignoresSafeArea()
        } else {
            native()
        }
    }
}

private struct RemoteWebContainer: View {
    let url: URL
    let fallback: () -> AnyView

    @State private var failed = false
    @State private var loaded = false

    var body: some View {
        if failed {
            fallback()
        } else {
            ZStack {
                Palette.bg.ignoresSafeArea()
                RemoteWebView(url: url, onFail: { failed = true }, onLoaded: { loaded = true })
                    .opacity(loaded ? 1 : 0)
            }
        }
    }
}

private struct RemoteWebView: UIViewRepresentable {
    let url: URL
    let onFail: () -> Void
    let onLoaded: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFail: onFail, onLoaded: onLoaded) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true

        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = true

        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        web.load(request)
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let onFail: () -> Void
        let onLoaded: () -> Void
        init(onFail: @escaping () -> Void, onLoaded: @escaping () -> Void) {
            self.onFail = onFail
            self.onLoaded = onLoaded
        }

        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationResponse: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if navigationResponse.isForMainFrame,
               let http = navigationResponse.response as? HTTPURLResponse,
               http.statusCode >= 400 {
                decisionHandler(.cancel)
                onFail()
                return
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            onLoaded()
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            onFail()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            onFail()
        }

        // Keep popups inside the same WebView.
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }
    }
}
