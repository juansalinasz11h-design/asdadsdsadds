import SwiftUI

@main
struct RobotTweaksApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    let tabs = ["Dashboard", "Battery", "Wallpaper", "Themes", "System", "Network", "Tools", "Secret"]
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView().tabItem { Label("Dashboard", systemImage: "gauge") }.tag(0)
            BatteryLabView().tabItem { Label("Battery", systemImage: "battery.100") }.tag(1)
            WallpaperStudioView().tabItem { Label("Wallpaper", systemImage: "photo") }.tag(2)
            ThemeManagerView().tabItem { Label("Themes", systemImage: "paintpalette") }.tag(3)
            SystemMonitorView().tabItem { Label("System", systemImage: "cpu") }.tag(4)
            NetworkLabView().tabItem { Label("Network", systemImage: "network") }.tag(5)
            ToolsView().tabItem { Label("Tools", systemImage: "wrench") }.tag(6)
            SecretMenuView().tabItem { Label("Secret", systemImage: "lock.shield") }.tag(7)
        }
        .accentColor(.red)
    }
}
