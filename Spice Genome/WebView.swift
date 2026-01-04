import SwiftUI
import WebKit

struct WebViewScreen: View {
    let url: String
    @State private var didFail = false
    @State private var isLoading = true
    @State private var showBackButton = false
    @StateObject private var webViewManager = WebViewManager()
    
    var body: some View {
        ZStack {
            if didFail {
                MainTabView()
                    .onAppear {
                        print("❌ [WebView] Failed - Showing game")
                    }
            } else {
                if let webURL = URL(string: url) {
                    // WebView with Safe Area
                    VStack(spacing: 0) {
                        // Top Safe Area Spacer
                        Color.black
                            .frame(height: 0)
                            .edgesIgnoringSafeArea(.top)
                        
                        // WebView
                        ManagedWebView(
                            url: webURL,
                            didFail: $didFail,
                            isLoading: $isLoading,
                            manager: webViewManager
                        ) { loadedURL in
                            StorageManager.shared.savedUrl = loadedURL
                        }
                    }
                    
                    // Beautiful Small Back Button
                    if showBackButton || webViewManager.canGoBack {
                        VStack {
                            HStack {
                                Button(action: {
                                    print("⬅️ [WebView] Back button tapped")
                                    webViewManager.goBack()
                                }) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(width: 36, height: 36)
                                        .background(
                                            LinearGradient(
                                                colors: [
                                                    Color(red: 0.2, green: 0.5, blue: 1.0),
                                                    Color(red: 0.1, green: 0.4, blue: 0.9)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .clipShape(Circle())
                                        .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                        )
                                }
                                .padding(.leading, 16)
                                .padding(.top, 8)
                                .transition(.scale.combined(with: .opacity))
                                
                                Spacer()
                            }
                            
                            Spacer()
                        }
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: showBackButton)
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: webViewManager.canGoBack)
                    }
                    
                    // Loading Indicator
                    if isLoading {
                        ZStack {
                            // Semi-transparent background
                            Color.black.opacity(0.4)
                                .ignoresSafeArea()
                            
                            // Custom Loading Card
                            VStack(spacing: 20) {
                                // Spinning loader
                                ZStack {
                                    Circle()
                                        .stroke(Color.white.opacity(0.2), lineWidth: 3)
                                        .frame(width: 50, height: 50)
                                    
                                    Circle()
                                        .trim(from: 0, to: 0.7)
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    Color(hex: "00d4ff"),
                                                    Color(hex: "0099ff")
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                                        )
                                        .frame(width: 50, height: 50)
                                        .rotationEffect(.degrees(isLoading ? 360 : 0))
                                        .animation(
                                            Animation.linear(duration: 1)
                                                .repeatForever(autoreverses: false),
                                            value: isLoading
                                        )
                                }
                                
                                // ✅ APP NAME BELOW LOADING
                                VStack(spacing: 6) {
                                    Text("Spice Genome")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text("Loading...")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(35)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(hex: "1a1a2e").opacity(0.95))
                                    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
                            )
                        }
                    }
                   
                } else {
                    MainTabView()
                        .onAppear {
                            print("❌ [WebView] Invalid URL - Showing game")
                        }
                }
            }
        }
        .onAppear {
            print("\n🌐 [WebView] ==================== WEBVIEW OPENED ====================")
            print("🔗 [WebView] URL: \(url)")
            
            // Show back button after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                print("⏰ [WebView] 3 seconds passed - enabling back button")
                showBackButton = true
            }
        }
    }
}

class WebViewManager: ObservableObject {
    @Published var webView: WKWebView?
    @Published var canGoBack = false
    private var urlHistory: [String] = []
    
    func updateNavigationState() {
        guard let webView = webView else { return }
        DispatchQueue.main.async {
            let newState = webView.canGoBack
            if self.canGoBack != newState {
                self.canGoBack = newState
                print("🔄 [WebView] Navigation state updated: canGoBack = \(newState)")
            }
        }
    }
    
    func addToHistory(url: String) {
        urlHistory.append(url)
        print("📚 [WebView] URL History count: \(urlHistory.count)")
    }
    
    func goBack() {
        guard let webView = webView else {
            print("❌ [WebView] Cannot go back - webView is nil")
            return
        }
        
        if webView.canGoBack {
            print("✅ [WebView] Going back using WebView history")
            webView.goBack()
        } else if urlHistory.count > 1 {
            print("✅ [WebView] Going back using manual history")
            let previousURL = urlHistory[urlHistory.count - 2]
            if let url = URL(string: previousURL) {
                webView.load(URLRequest(url: url))
                urlHistory.removeLast()
            }
        } else {
            print("⚠️ [WebView] No history - closing WebView")
            NotificationCenter.default.post(name: NSNotification.Name("CloseWebView"), object: nil)
        }
    }
}

struct ManagedWebView: UIViewRepresentable {
    let url: URL
    @Binding var didFail: Bool
    @Binding var isLoading: Bool
    @ObservedObject var manager: WebViewManager
    let onURLLoaded: (String) -> Void
    
    func makeUIView(context: Context) -> WKWebView {
        print("🔧 [WebView] Creating WKWebView...")
        
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        config.allowsInlineMediaPlayback = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        
        if #available(iOS 14.0, *) {
            config.preferences.isFraudulentWebsiteWarningEnabled = true
            print("✅ [WebView] Fraud protection enabled")
        }
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.bounces = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        
        manager.webView = webView
        print("✅ [WebView] WKWebView created and configured")
        
        print("📡 [WebView] Loading URL...")
        webView.load(URLRequest(url: url))
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: ManagedWebView
        
        init(_ parent: ManagedWebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            print("🔄 [WebView] Started loading...")
            DispatchQueue.main.async {
                self.parent.isLoading = true
                self.parent.manager.updateNavigationState()
            }
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("✅ [WebView] Finished loading")
            if let url = webView.url {
                print("🔗 [WebView] Current URL: \(url.absoluteString)")
                parent.manager.addToHistory(url: url.absoluteString)
            }
            print("📊 [WebView] Can go back: \(webView.canGoBack)")
            
            DispatchQueue.main.async {
                self.parent.isLoading = false
                self.parent.manager.updateNavigationState()
            }
            
            if let url = webView.url?.absoluteString {
                parent.onURLLoaded(url)
            }
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ [WebView] Navigation failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.parent.isLoading = false
            }
            
            let nsError = error as NSError
            if nsError.code != NSURLErrorNotConnectedToInternet &&
               nsError.code != NSURLErrorTimedOut {
                print("🎮 [WebView] Critical error - fallback to game")
                DispatchQueue.main.async {
                    self.parent.didFail = true
                }
            }
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ [WebView] Provisional navigation failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.parent.isLoading = false
            }
            
            let nsError = error as NSError
            if nsError.code != NSURLErrorNotConnectedToInternet &&
               nsError.code != NSURLErrorTimedOut {
                print("🎮 [WebView] Critical error - fallback to game")
                DispatchQueue.main.async {
                    self.parent.didFail = true
                }
            }
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            
            print("🔗 [WebView] Navigation request: \(url.absoluteString)")
            
            let scheme = url.scheme?.lowercased() ?? ""
            
            if scheme != "http" && scheme != "https" && scheme != "about" && scheme != "data" {
                print("🌍 [WebView] External scheme detected: \(scheme)")
                if UIApplication.shared.canOpenURL(url) {
                    print("✅ [WebView] Opening externally")
                    UIApplication.shared.open(url)
                }
                decisionHandler(.cancel)
                return
            }
            
            decisionHandler(.allow)
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            guard let response = navigationResponse.response as? HTTPURLResponse else {
                decisionHandler(.allow)
                return
            }
            
            print("📥 [WebView] Response code: \(response.statusCode)")
            
            // FILE DOWNLOAD DETECTION
            let contentType = response.allHeaderFields["Content-Type"] as? String ?? ""
            let contentDisposition = response.allHeaderFields["Content-Disposition"] as? String ?? ""
            
            print("📄 [Download] Content-Type: \(contentType)")
            if !contentDisposition.isEmpty {
                print("📄 [Download] Content-Disposition: \(contentDisposition)")
            }
            
            let isDownloadableFile =
                contentType.contains("application/pdf") ||
                contentType.contains("application/zip") ||
                contentType.contains("application/msword") ||
                contentType.contains("application/vnd.ms-excel") ||
                contentType.contains("application/vnd.openxmlformats") ||
                contentType.contains("application/octet-stream") ||
                (contentType.contains("image/") && !contentType.contains("text/html")) ||
                contentDisposition.contains("attachment")
            
            if isDownloadableFile, let url = navigationResponse.response.url {
                print("📥 [Download] File download detected!")
                print("📥 [Download] URL: \(url.absoluteString)")
                print("📥 [Download] Starting download...")
                
                self.downloadFile(from: url, contentType: contentType)
                
                decisionHandler(.cancel)
                return
            }
            
            // 404 handling
            if response.statusCode == 404 {
                print("❌ [WebView] 404 Not Found - fallback to game")
                DispatchQueue.main.async {
                    self.parent.didFail = true
                }
                decisionHandler(.cancel)
                return
            }
            
            decisionHandler(.allow)
        }
        
        // FILE DOWNLOAD IMPLEMENTATION
        private func downloadFile(from url: URL, contentType: String) {
            print("💾 [Download] Downloading file from: \(url.lastPathComponent)")
            
            let task = URLSession.shared.downloadTask(with: url) { localURL, response, error in
                if let error = error {
                    print("❌ [Download] Download failed: \(error.localizedDescription)")
                    return
                }
                
                guard let localURL = localURL else {
                    print("❌ [Download] No local URL")
                    return
                }
                
                print("✅ [Download] File downloaded successfully")
                print("📁 [Download] Local path: \(localURL.path)")
                
                let fileName = url.lastPathComponent
                let tempDir = FileManager.default.temporaryDirectory
                let destinationURL = tempDir.appendingPathComponent(fileName)
                
                do {
                    if FileManager.default.fileExists(atPath: destinationURL.path) {
                        try FileManager.default.removeItem(at: destinationURL)
                    }
                    
                    try FileManager.default.moveItem(at: localURL, to: destinationURL)
                    print("✅ [Download] File moved to: \(destinationURL.path)")
                    
                    DispatchQueue.main.async {
                        self.presentShareSheet(for: destinationURL, fileName: fileName)
                    }
                    
                } catch {
                    print("❌ [Download] File move failed: \(error.localizedDescription)")
                }
            }
            
            task.resume()
            print("⏳ [Download] Download task started...")
        }
        
        // SHARE SHEET PRESENTATION
        private func presentShareSheet(for fileURL: URL, fileName: String) {
            print("📤 [Download] Presenting share sheet for: \(fileName)")
            
            let activityVC = UIActivityViewController(
                activityItems: [fileURL],
                applicationActivities: nil
            )
            
            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = self.parent.manager.webView
                popover.sourceRect = CGRect(x: 100, y: 100, width: 0, height: 0)
            }
            
            guard let rootVC = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow })?.rootViewController else {
                print("❌ [Download] Cannot find root view controller")
                return
            }
            
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            
            topVC.present(activityVC, animated: true) {
                print("✅ [Download] Share sheet presented")
            }
        }
        
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url {
                print("🪟 [WebView] New window: \(url.absoluteString)")
                webView.load(URLRequest(url: url))
            }
            return nil
        }
        
        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            print("⚠️ [WebView] JS alert: \(message)")
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler()
            })
            
            if let rootVC = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow })?.rootViewController {
                rootVC.present(alert, animated: true)
            } else {
                completionHandler()
            }
        }
        
        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            print("❓ [WebView] JS confirm: \(message)")
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(true)
            })
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                completionHandler(false)
            })
            
            if let rootVC = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow })?.rootViewController {
                rootVC.present(alert, animated: true)
            } else {
                completionHandler(false)
            }
        }
    }
}


import Foundation

class StorageManager {
    static let shared = StorageManager()
    
    private let defaults = UserDefaults.standard
    private let savedUrlKey = "savedUrl"
    private let pushTokenKey = "pushToken"
    
    var savedUrl: String? {
        get {
            let url = defaults.string(forKey: savedUrlKey)
            print("💾 [Storage] Reading savedUrl: \(url ?? "nil")")
            return url
        }
        set {
            defaults.set(newValue, forKey: savedUrlKey)
            print("💾 [Storage] Saving savedUrl: \(newValue ?? "nil")")
        }
    }
    
    var pushToken: String? {
        get {
            let token = defaults.string(forKey: pushTokenKey)
            if let token = token {
                print("💾 [Storage] Reading pushToken: \(token.prefix(20))...")
            } else {
                print("💾 [Storage] Reading pushToken: nil")
            }
            return token
        }
        set {
            defaults.set(newValue, forKey: pushTokenKey)
            if let newValue = newValue {
                print("💾 [Storage] Saving pushToken: \(newValue.prefix(20))...")
            } else {
                print("💾 [Storage] Saving pushToken: nil")
            }
        }
    }
    
    func clearAll() {
        print("🗑️ [Storage] Clearing all data")
        defaults.removeObject(forKey: savedUrlKey)
        defaults.removeObject(forKey: pushTokenKey)
        print("✅ [Storage] All data cleared")
    }
}

import UserNotifications
import UIKit

class PushNotificationManager: NSObject {
    static let shared = PushNotificationManager()
    
    var onTokenReceived: ((String) -> Void)?
    
    func requestPermission() {
        print("📱 [Push] Requesting notification permission...")
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("❌ [Push] Permission error: \(error.localizedDescription)")
                return
            }
            
            if granted {
                print("✅ [Push] Permission GRANTED")
                DispatchQueue.main.async {
                    print("📱 [Push] Registering for remote notifications (APNs)...")
                    UIApplication.shared.registerForRemoteNotifications()
                }
            } else {
                print("❌ [Push] Permission DENIED by user")
            }
        }
    }
    
    func handleDeviceToken(_ deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("✅ [Push] Device token received from APNs")
        print("📱 [Push] Token (first 40 chars): \(token.prefix(40))...")
        print("📱 [Push] Token length: \(token.count) characters")
        
        StorageManager.shared.pushToken = token
        print("💾 [Push] Token saved to UserDefaults")
        
        onTokenReceived?(token)
        print("📤 [Push] Token sent to callback for API request")
    }
}

import Foundation

struct APIRequest: Codable {
    let appId: String
    let pushToken: String
}

struct APIResponse: Codable {
    let success: Bool?
    let link: String?
    let url: String?
    
    var webViewURL: String? {
        return link ?? url
    }
}

class APIService {
    static let shared = APIService()
    
    private let apiURL = "https://icy-silence-759d.victorlysak.workers.dev/"
    
    func fetchWebViewURL(pushToken: String, completion: @escaping (String?) -> Void) {
        print("\n🌐 [API] ==================== API REQUEST ====================")
        print("🌐 [API] Endpoint: \(apiURL)")
        
        guard let url = URL(string: apiURL) else {
            print("❌ [API] Invalid API URL")
            completion(nil)
            return
        }
        
        let bundleId = Bundle.main.bundleIdentifier ?? "com.unknown.app"
        print("📱 [API] Bundle ID: \(bundleId)")
        print("📱 [API] Push Token (first 40 chars): \(pushToken.prefix(40))...")
        
        let request = APIRequest(appId: bundleId, pushToken: pushToken)
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = 8
        
        do {
            let jsonData = try JSONEncoder().encode(request)
            urlRequest.httpBody = jsonData
            
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print("📤 [API] Request Body:")
                print(jsonString)
            }
        } catch {
            print("❌ [API] Encoding Error: \(error)")
            completion(nil)
            return
        }
        
        print("⏳ [API] Sending request...")
        
        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            if let error = error {
                print("❌ [API] Network Error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ [API] Invalid Response (not HTTP)")
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            print("📥 [API] Response Status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ [API] No Data Received")
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 [API] Response Body:")
                print(responseString)
            }
            
            guard httpResponse.statusCode == 200 else {
                print("❌ [API] Non-200 Status Code: \(httpResponse.statusCode)")
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            do {
                let apiResponse = try JSONDecoder().decode(APIResponse.self, from: data)
                let finalURL = apiResponse.webViewURL
                print("✅ [API] Successfully decoded response")
                print("🔗 [API] WebView URL: \(finalURL ?? "nil")")
                print("🌐 [API] ==================== END REQUEST ====================\n")
                DispatchQueue.main.async {
                    completion(finalURL)
                }
            } catch {
                print("❌ [API] Decoding Error: \(error)")
                print("🌐 [API] ==================== END REQUEST ====================\n")
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }.resume()
    }
}


import SwiftUI

struct StubScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "1a1a1a"), Color(hex: "2d2d2d")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "network.slash")
                    .font(.system(size: 80))
                    .foregroundStyle(.white.opacity(0.8))
                
                Text("Page Not Available")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                
                Text("The requested page is currently unavailable. Please try again later.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal, 40)
            }
        }
    }
}
