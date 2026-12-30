import SwiftUI
import WebKit
import UIKit

enum SearchEngineOption: String, CaseIterable, Identifiable {
    case cocCoc = "Cốc Cốc"
    case google = "Google"

    var id: String { rawValue }

    func searchURL(for code: String) -> URL? {
        switch self {
        case .cocCoc:
            var components = URLComponents(string: "https://coccoc.com/search")
            components?.queryItems = [URLQueryItem(name: "query", value: code)]
            return components?.url
        case .google:
            var components = URLComponents(string: "https://www.google.com/search")
            components?.queryItems = [URLQueryItem(name: "q", value: code)]
            return components?.url
        }
    }
}

struct ContentView: View {
    @StateObject private var webStore = WebViewStore(
        homeURL: URL(string: "https://avscan.cc/")!,
        allowedHosts: ["avscan.cc", "www.avscan.cc"]
    )

    @State private var searchEngine: SearchEngineOption = .cocCoc
    @State private var showManualCodeSheet = false
    @State private var manualCodeInput = ""
    @State private var showCocCocAlert = false

    var body: some View {
        VStack(spacing: 0) {
            // Khu vực web chính (khóa ở avscan.cc)
            ZStack(alignment: .top) {
                LockedWebView(store: webStore)
                    .ignoresSafeArea(edges: .horizontal)

                if webStore.isLoading {
                    ProgressView(value: webStore.estimatedProgress)
                        .progressViewStyle(.linear)
                        .tint(Color(red: 0.22, green: 0.78, blue: 0.35))
                }
            }

            // Thanh chọn nhanh mã phim khi scan ra nhiều mã
            if !webStore.detectedCodes.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("Mã tìm được:")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)

                        ForEach(webStore.detectedCodes, id: \.self) { code in
                            let isSelected = (webStore.activeCode == code)
                            Button {
                                webStore.selectCode(code)
                            } label: {
                                Text(code)
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        isSelected
                                            ? Color(red: 0.20, green: 0.72, blue: 0.30)
                                            : Color.white.opacity(0.12)
                                    )
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .background(Color(red: 0.11, green: 0.12, blue: 0.15))
            }

            Divider()
                .background(Color.white.opacity(0.15))

            // Thanh điều khiển gọn phía dưới
            HStack(spacing: 10) {
                Button {
                    webStore.goHome()
                } label: {
                    Image(systemName: "house.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.12))
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }

                Button {
                    webStore.reload()
                } label: {
                    Image(systemName: webStore.isLoading ? "xmark" : "arrow.clockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.12))
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }

                // Nút sửa / nhập tay mã nếu cần
                Button {
                    manualCodeInput = webStore.activeCode ?? ""
                    showManualCodeSheet = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.12))
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }

                Spacer()

                // Nút Mở Cốc Cốc với mã phim đã tự động nhận diện
                Button {
                    openCodeInCocCoc()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 13, weight: .bold))
                        if let code = webStore.activeCode, !code.isEmpty {
                            Text("Cốc Cốc: \(code)")
                                .font(.system(size: 13, weight: .bold))
                                .lineLimit(1)
                        } else {
                            Text("Mở Cốc Cốc")
                                .font(.system(size: 14, weight: .semibold))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color(red: 0.20, green: 0.72, blue: 0.30))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(red: 0.08, green: 0.09, blue: 0.11))
        }
        .background(Color(red: 0.08, green: 0.09, blue: 0.11).ignoresSafeArea())
        .sheet(isPresented: $showManualCodeSheet) {
            NavigationView {
                Form {
                    Section(header: Text("Mã phim cần mở trên Cốc Cốc")) {
                        TextField("Ví dụ: ABC-123", text: $manualCodeInput)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled(true)
                    }

                    Section(header: Text("Trang tìm kiếm khi mở Cốc Cốc")) {
                        Picker("Công cụ tìm kiếm", selection: $searchEngine) {
                            ForEach(SearchEngineOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    Section {
                        Button {
                            let cleaned = manualCodeInput.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !cleaned.isEmpty {
                                webStore.selectCode(cleaned)
                                showManualCodeSheet = false
                                launchCocCoc(with: cleaned)
                            }
                        } label: {
                            HStack {
                                Spacer()
                                Text("Mở ngay trên Cốc Cốc")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                        .disabled(manualCodeInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .navigationTitle("Nhập / Sửa mã")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Đóng") {
                            showManualCodeSheet = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .alert("Không mở được Cốc Cốc", isPresented: $showCocCocAlert) {
            Button("Mở App Store") {
                if let storeURL = URL(string: "https://apps.apple.com/vn/app/c%E1%BB%91c-c%E1%BB%91c-tr%C3%ACnh-duy%E1%BB%87t-ch%E1%BA%B7n-qc/id1437873035") {
                    UIApplication.shared.open(storeURL)
                }
            }
            Button("Đóng", role: .cancel) {}
        } message: {
            Text("Hãy cài trình duyệt Cốc Cốc và đặt Cốc Cốc làm trình duyệt mặc định trong Cài đặt → Ứng dụng → Cốc Cốc để mở trực tiếp.")
        }
    }

    private func openCodeInCocCoc() {
        // Quét lại trang 1 lần ngay lúc bấm để chắc chắn lấy mã mới nhất (kể cả text đang bôi đen)
        webStore.extractLatestCode { latestCode in
            if let code = latestCode ?? webStore.activeCode, !code.isEmpty {
                launchCocCoc(with: code)
            } else {
                // Nếu chưa scan ra mã nào thì mở ô nhập nhanh (hoặc vẫn cho mở Cốc Cốc)
                manualCodeInput = ""
                showManualCodeSheet = true
            }
        }
    }

    private func launchCocCoc(with code: String) {
        guard let targetURL = searchEngine.searchURL(for: code) else { return }

        let stripped = targetURL.absoluteString
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")

        let candidates: [String] = [
            "coccocs://\(stripped)",
            "coccoc://\(stripped)",
            "coccocbrowser://\(stripped)"
        ]

        tryOpenNext(candidates, index: 0, fallbackURL: targetURL)
    }

    private func tryOpenNext(_ candidates: [String], index: Int, fallbackURL: URL) {
        guard index < candidates.count else {
            // Fallback mở qua trình duyệt mặc định của iOS
            // (Đặt Cốc Cốc làm trình duyệt mặc định trong Cài đặt iPhone -> mở thẳng vào Cốc Cốc)
            UIApplication.shared.open(fallbackURL, options: [:]) { success in
                if !success {
                    DispatchQueue.main.async {
                        showCocCocAlert = true
                    }
                }
            }
            return
        }

        guard let url = URL(string: candidates[index]) else {
            tryOpenNext(candidates, index: index + 1, fallbackURL: fallbackURL)
            return
        }

        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:]) { success in
                if !success {
                    tryOpenNext(candidates, index: index + 1, fallbackURL: fallbackURL)
                }
            }
        } else {
            tryOpenNext(candidates, index: index + 1, fallbackURL: fallbackURL)
        }
    }
}

final class WebViewStore: NSObject, ObservableObject {
    let homeURL: URL
    let allowedHosts: Set<String>
    let webView: WKWebView

    @Published var isLoading: Bool = true
    @Published var estimatedProgress: Double = 0
    @Published var currentURL: URL?
    @Published var detectedCodes: [String] = []
    @Published var activeCode: String?

    private var userLockedManualSelection = false
    private var progressObservation: NSKeyValueObservation?
    private var loadingObservation: NSKeyValueObservation?
    private var urlObservation: NSKeyValueObservation?

    private static let messageHandlerName = "avscanBridge"

    // Script tự động bắt mã phim khi scan xong, khi bấm nút Copy trên web, hoặc khi bôi đen chữ
    private static let detectorScript = """
    (function() {
        const IGNORED = new Set([
            'UTF-8', 'HTTP-1', 'HTTP-2', 'HTTP-3', 'SHA-1', 'SHA-256', 'ISO-8859',
            'MAX-WIDTH', 'MIN-WIDTH', 'FONT-SIZE', 'LINE-HEIGHT', 'Z-INDEX', 'AV-1', 'MP-4'
        ]);
        const CODE_REGEX = /\\b(?:FC2-?PPV-?\\d{5,8}|[A-Z]{2,6}-\\d{2,5}|[A-Z]\\d{2}-\\d{3,4})\\b/gi;

        function normalizeCode(raw) {
            if (!raw) return null;
            const upper = raw.trim().toUpperCase().replace(/\\s+/g, '');
            if (IGNORED.has(upper)) return null;
            return upper;
        }

        function scanCodes() {
            const text = (document.body && document.body.innerText) ? document.body.innerText : '';
            const matches = text.match(CODE_REGEX) || [];
            const seen = new Set();
            const result = [];
            for (const m of matches) {
                const norm = normalizeCode(m);
                if (norm && !seen.has(norm)) {
                    seen.add(norm);
                    result.push(norm);
                    if (result.length >= 12) break;
                }
            }
            return result;
        }

        function post(payload) {
            try {
                window.webkit.messageHandlers.avscanBridge.postMessage(payload);
            } catch (e) {}
        }

        // 1. Bắt trực tiếp khi bấm nút Copy trên trang web (không làm hiện popup xin quyền Paste của iOS)
        if (navigator.clipboard && navigator.clipboard.writeText) {
            const origWriteText = navigator.clipboard.writeText.bind(navigator.clipboard);
            navigator.clipboard.writeText = function(text) {
                if (typeof text === 'string' && text.trim().length > 0 && text.trim().length <= 40) {
                    post({ type: 'copied', value: text.trim() });
                }
                return origWriteText(text);
            };
        }

        document.addEventListener('copy', function() {
            const sel = window.getSelection ? window.getSelection().toString().trim() : '';
            if (sel && sel.length <= 40) {
                post({ type: 'copied', value: sel });
            }
        });

        // 2. Bắt chữ khi người dùng bôi đen trực tiếp
        document.addEventListener('selectionchange', function() {
            const sel = window.getSelection ? window.getSelection().toString().trim() : '';
            if (sel && sel.length >= 3 && sel.length <= 30) {
                const m = sel.match(CODE_REGEX);
                if (m && m[0]) {
                    post({ type: 'selected', value: normalizeCode(m[0]) });
                }
            }
        });

        // 3. Quét DOM tự động khi kết quả scan hiện ra
        let timer = null;
        function scheduleScan() {
            if (timer) clearTimeout(timer);
            timer = setTimeout(function() {
                post({ type: 'codes', values: scanCodes() });
            }, 450);
        }

        const observer = new MutationObserver(scheduleScan);
        window.addEventListener('DOMContentLoaded', function() {
            if (document.body) {
                observer.observe(document.body, { childList: true, subtree: true, characterData: true });
                scheduleScan();
            }
        });
        window.addEventListener('load', scheduleScan);

        window.__avscanExtractNow = function() {
            const sel = window.getSelection ? window.getSelection().toString().trim() : '';
            if (sel && sel.length >= 3 && sel.length <= 30) {
                const m = sel.match(CODE_REGEX);
                if (m && m[0]) return normalizeCode(m[0]);
            }
            const list = scanCodes();
            post({ type: 'codes', values: list });
            return list.length > 0 ? list[0] : '';
        };
    })();
    """

    init(homeURL: URL, allowedHosts: [String]) {
        self.homeURL = homeURL
        self.allowedHosts = Set(allowedHosts.map { $0.lowercased() })

        let contentController = WKUserContentController()
        let userScript = WKUserScript(
            source: Self.detectorScript,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        contentController.addUserScript(userScript)

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        self.webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        contentController.add(WeakScriptMessageHandler(delegate: self), name: Self.messageHandlerName)

        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.08, green: 0.09, blue: 0.11, alpha: 1)
        webView.scrollView.backgroundColor = UIColor(red: 0.08, green: 0.09, blue: 0.11, alpha: 1)

        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] _, change in
            DispatchQueue.main.async {
                self?.estimatedProgress = change.newValue ?? 0
            }
        }
        loadingObservation = webView.observe(\.isLoading, options: [.new]) { [weak self] _, change in
            DispatchQueue.main.async {
                self?.isLoading = change.newValue ?? false
            }
        }
        urlObservation = webView.observe(\.url, options: [.new]) { [weak self] _, change in
            DispatchQueue.main.async {
                self?.currentURL = change.newValue ?? nil
            }
        }

        // Tải sẵn trang web ngay khi mở app
        webView.load(URLRequest(url: homeURL))
    }

    func selectCode(_ code: String) {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        activeCode = trimmed
        userLockedManualSelection = true
        if !detectedCodes.contains(trimmed) {
            detectedCodes.insert(trimmed, at: 0)
        }
    }

    func extractLatestCode(completion: @escaping (String?) -> Void) {
        // Nếu người dùng đã tự chọn/bấm copy 1 mã cụ thể thì ưu tiên mã đó
        if userLockedManualSelection, let current = activeCode, !current.isEmpty {
            completion(current)
            return
        }

        webView.evaluateJavaScript("window.__avscanExtractNow ? window.__avscanExtractNow() : ''") { [weak self] result, _ in
            DispatchQueue.main.async {
                if let code = result as? String, !code.isEmpty {
                    self?.activeCode = code
                    completion(code)
                } else {
                    completion(self?.activeCode)
                }
            }
        }
    }

    func goHome() {
        userLockedManualSelection = false
        detectedCodes = []
        activeCode = nil
        webView.load(URLRequest(url: homeURL))
    }

    func reload() {
        if webView.isLoading {
            webView.stopLoading()
        } else {
            userLockedManualSelection = false
            webView.reload()
        }
    }

    private func isAllowed(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        if scheme == "about" || scheme == "blob" || scheme == "data" {
            return true
        }
        guard let host = url.host?.lowercased() else { return false }
        return allowedHosts.contains(host) || host.hasSuffix(".avscan.cc")
    }
}

extension WebViewStore: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let dict = message.body as? [String: Any],
              let type = dict["type"] as? String else { return }

        DispatchQueue.main.async {
            switch type {
            case "copied", "selected":
                if let value = dict["value"] as? String, !value.isEmpty {
                    self.selectCode(value)
                }
            case "codes":
                if let values = dict["values"] as? [String] {
                    self.detectedCodes = values
                    if !self.userLockedManualSelection {
                        self.activeCode = values.first
                    } else if let current = self.activeCode, !values.contains(current), values.isEmpty {
                        self.userLockedManualSelection = false
                        self.activeCode = nil
                    }
                }
            default:
                break
            }
        }
    }
}

extension WebViewStore: WKNavigationDelegate, WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        if navigationAction.targetFrame?.isMainFrame ?? true {
            if isAllowed(url) {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
        } else {
            decisionHandler(.allow)
        }
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if let url = navigationAction.request.url, isAllowed(url) {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

// Tránh retain cycle giữa WKUserContentController và WebViewStore
private final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler {
    weak var delegate: WKScriptMessageHandler?

    init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: message)
    }
}

struct LockedWebView: UIViewRepresentable {
    @ObservedObject var store: WebViewStore

    func makeUIView(context: Context) -> WKWebView {
        store.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
