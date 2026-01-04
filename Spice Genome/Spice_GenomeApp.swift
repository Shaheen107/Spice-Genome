import SwiftUI

@main
struct Zambezi_GrillApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if appState.isLoading {
                    CustomLoadingView()  // ✅ Custom Loading
                } else if let url = appState.webViewURL {
                    WebViewScreen(url: url)
                } else {
                    MainTabView()
                }
            }
            .onAppear {
                appState.setupApp()
            }
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        print("🚀 [AppDelegate] App launched")
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("✅ [AppDelegate] Successfully registered for remote notifications")
        PushNotificationManager.shared.handleDeviceToken(deviceToken)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ [AppDelegate] Failed to register for remote notifications")
        print("❌ [AppDelegate] Error: \(error.localizedDescription)")
        AppState.shared?.handlePushFailure()
    }
}

// ✅ CUSTOM LOADING VIEW
// ✅ CUSTOM LOADING VIEW
struct CustomLoadingView: View {
    @State private var rotationAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                colors: [
                    Color(hex: "0A0E12"),
                    Color(hex: "1A1F2E"),
                    Color(hex: "0f3460")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated circles background
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.03))
                    .frame(width: 300, height: 300)
                    .offset(x: -100, y: -150)
                
                Circle()
                    .fill(Color.blue.opacity(0.05))
                    .frame(width: 250, height: 250)
                    .offset(x: 120, y: 180)
            }
            
            VStack(spacing: 30) {
                // App Logo/Icon Area
                ZStack {
                    // Outer rotating ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(hex: "00d4ff"),
                                    Color(hex: "0099ff"),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(rotationAngle))
                    
                    // Inner pulsing circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "00d4ff").opacity(0.3),
                                    Color(hex: "0099ff").opacity(0.1)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 80, height: 80)
                        .scaleEffect(pulseScale)
                    
                    // App Icon/Logo
                    Image(systemName: "flame.fill")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: "ff6b6b"),
                                    Color(hex: "ff8e53")
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                
                // Custom Loading Dots
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color(hex: "00d4ff"))
                            .frame(width: 8, height: 8)
                            .scaleEffect(pulseScale)
                            .animation(
                                Animation.easeInOut(duration: 0.6)
                                    .repeatForever()
                                    .delay(Double(index) * 0.2),
                                value: pulseScale
                            )
                    }
                }
                .padding(.top, 5)
                
                // ✅ APP NAME BELOW LOADING
                VStack(spacing: 8) {
                    Text("Spice Genome")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color.white.opacity(0.9)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                    
                    Text("Preparing your experience...")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.top, 10)
            }
        }
        .onAppear {
            print("🎨 [Loading] Custom loading screen appeared")
            
            // Rotation animation
            withAnimation(
                Animation.linear(duration: 2)
                    .repeatForever(autoreverses: false)
            ) {
                rotationAngle = 360
            }
            
            // Pulse animation
            withAnimation(
                Animation.easeInOut(duration: 1)
                    .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.2
            }
        }
    }
}


class AppState: ObservableObject {
    static var shared: AppState?
    
    @Published var isLoading = true
    @Published var webViewURL: String?
    
    private var hasRequestedPermission = false
    
    init() {
        AppState.shared = self
        print("🎯 [AppState] Initialized")
    }
    
    func setupApp() {
        print("\n╔════════════════════════════════════════════════════════════╗")
        print("║          APP SETUP STARTED - Spice Genome                  ║")
        print("╚════════════════════════════════════════════════════════════╝")
        print("📱 [AppState] Checking for saved URL in UserDefaults...")
        
        // Check if URL already saved
        if let savedUrl = StorageManager.shared.savedUrl {
            print("✅ [AppState] Found saved URL in UserDefaults")
            print("🔗 [AppState] Saved URL: \(savedUrl)")
            print("🌐 [AppState] Opening WebView immediately (skip API call)")
            print("💡 [AppState] Strategy: Direct WebView load")
            
            self.webViewURL = savedUrl
            self.isLoading = false
            
            print("📱 [AppState] Still requesting push permission for future updates...")
            requestPushPermissionInBackground()
            
            print("╔════════════════════════════════════════════════════════════╗")
            print("║          APP SETUP COMPLETE - WebView Opened              ║")
            print("╚════════════════════════════════════════════════════════════╝\n")
            return
        }
        
        print("❌ [AppState] No saved URL found in UserDefaults")
        print("📱 [AppState] First launch or URL was cleared")
        print("💡 [AppState] Strategy: Request push token → API call → WebView/Game")
        print("📱 [AppState] Starting push notification flow...")
        requestPushPermission()
    }
    
    private func requestPushPermission() {
        guard !hasRequestedPermission else {
            print("⚠️ [AppState] Permission already requested, skipping")
            return
        }
        hasRequestedPermission = true
        
        print("📱 [AppState] Setting up push token callback...")
        PushNotificationManager.shared.onTokenReceived = { [weak self] token in
            print("\n✅ [AppState] Push token callback triggered")
            print("📱 [AppState] Token (first 40 chars): \(token.prefix(40))...")
            print("🌐 [AppState] Initiating API request with token...")
            self?.fetchURLFromAPI(token: token)
        }
        
        print("📱 [AppState] Requesting push notification permission from user...")
        PushNotificationManager.shared.requestPermission()
        
        // Safety timeout
        print("⏰ [AppState] Setting 10 second timeout for safety fallback")
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            guard let self = self else { return }
            if self.isLoading {
                print("\n⏰ [AppState] TIMEOUT REACHED (10 seconds)")
                print("⚠️ [AppState] No response received (token/API)")
                print("🎮 [AppState] FALLBACK: Loading game content")
                print("💡 [AppState] User can still use the app")
                print("╔════════════════════════════════════════════════════════════╗")
                print("║          APP SETUP COMPLETE - Game Opened                 ║")
                print("╚════════════════════════════════════════════════════════════╝\n")
                self.isLoading = false
            }
        }
    }
    
    private func requestPushPermissionInBackground() {
        print("📱 [AppState] Requesting push permission in background (silent)...")
        PushNotificationManager.shared.requestPermission()
    }
    
    func handlePushFailure() {
        print("\n⚠️ [AppState] PUSH REGISTRATION FAILED")
        print("❌ [AppState] Device could not register for push notifications")
        print("💡 [AppState] This can happen due to:")
        print("    - Simulator (no APNs support)")
        print("    - Network issues")
        print("    - Apple server issues")
        print("🔄 [AppState] Attempting to continue without push token...")
        
        if StorageManager.shared.savedUrl == nil {
            let dummyToken = "dummy-token-\(UUID().uuidString)"
            print("🎲 [AppState] Generated dummy token: \(dummyToken.prefix(40))...")
            print("📡 [AppState] Trying API call with dummy token...")
            fetchURLFromAPI(token: dummyToken)
        } else {
            print("✅ [AppState] Saved URL exists, using that instead")
        }
    }
    
    private func fetchURLFromAPI(token: String) {
        print("\n🌐 [AppState] Starting API request flow...")
        print("📱 [AppState] Token (first 40 chars): \(token.prefix(40))...")
        
        APIService.shared.fetchWebViewURL(pushToken: token) { [weak self] url in
            guard let self = self else { return }
            
            print("\n📥 [AppState] API callback received")
            
            if let url = url, !url.isEmpty {
                print("✅ [AppState] SUCCESS: API returned valid URL")
                print("🔗 [AppState] URL: \(url)")
                print("💾 [AppState] Saving URL to UserDefaults...")
                
                self.webViewURL = url
                StorageManager.shared.savedUrl = url
                
                print("✅ [AppState] URL saved successfully")
                print("🌐 [AppState] Opening WebView with URL...")
                print("╔════════════════════════════════════════════════════════════╗")
                print("║          APP SETUP COMPLETE - WebView Opened              ║")
                print("╚════════════════════════════════════════════════════════════╝\n")
            } else {
                print("❌ [AppState] FAILURE: API returned no URL or empty URL")
                print("📊 [AppState] Response details:")
                print("    - URL is nil: \(url == nil)")
                print("    - URL is empty: \(url?.isEmpty ?? false)")
                print("🎮 [AppState] FALLBACK: Showing game content")
                print("💡 [AppState] User will see the native game experience")
                print("╔════════════════════════════════════════════════════════════╗")
                print("║          APP SETUP COMPLETE - Game Opened                 ║")
                print("╚════════════════════════════════════════════════════════════╝\n")
            }
            
            self.isLoading = false
        }
    }
}
