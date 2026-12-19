import SwiftUI
import UIKit
import Photos
import AVFoundation

private let crimson = Color(red: 0.95, green: 0.15, blue: 0.24)
private let panel = Color(red: 0.10, green: 0.11, blue: 0.14)

struct ContentView: View {
    @State private var tab = 0
    @State private var battery = UIDevice.current.batteryLevel
    @State private var batteryState = UIDevice.current.batteryState
    @State private var brightness = UIScreen.main.brightness
    @State private var flashlight = false
    @State private var accent = 0
    @State private var wallpaper = 0
    @State private var pattern = 0
    @State private var intensity = 0.65
    @State private var savedMessage = ""
    @State private var soundEnabled = true
    @State private var hapticStrength = 1
    @State private var showTips = false
    @AppStorage("displayName") private var displayName = "My iPhone"
    @AppStorage("animations") private var animations = true
    @AppStorage("compactCards") private var compactCards = false
    private let backgrounds: [[UIColor]] = [
        [.black, .systemRed], [.systemIndigo, .systemPurple], [.systemTeal, .systemBlue],
        [.systemOrange, .systemPink], [.darkGray, .systemMint], [.systemBlue, .black], [.systemPurple, .black]
    ]
    private let colors: [Color] = [crimson, .cyan, .purple, .orange, .green]
    private var activeAccent: Color { colors[accent] }

    var body: some View {
        ZStack {
            Color(red: 0.045, green: 0.05, blue: 0.07).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("ROBOT // TWEAKS").font(.system(size: 22, weight: .black, design: .rounded))
                        Text("CUSTOMIZATION STUDIO  •  iOS").font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(.gray)
                    }
                    Spacer()
                    Image(systemName: "bolt.shield.fill").font(.title2).foregroundStyle(activeAccent)
                }.padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 12)
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        switch tab {
                        case 0: dashboard
                        case 1: wallpapers
                        case 2: tools
                        case 3: themes
                        default: settings
                        }
                    }.padding(18).padding(.bottom, 22)
                }
                HStack(spacing: 0) {
                    tabButton("square.grid.2x2.fill", "Home", 0)
                    tabButton("photo.fill", "Walls", 1)
                    tabButton("wrench.adjustable.fill", "Tools", 2)
                    tabButton("paintpalette.fill", "Themes", 3)
                    tabButton("gearshape.fill", "Settings", 4)
                }.padding(.vertical, 10).background(panel)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { UIDevice.current.isBatteryMonitoringEnabled = true; refreshBattery() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in refreshBattery() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in refreshBattery() }
        .onDisappear { setTorch(false) }
    }

    private func tabButton(_ icon: String, _ label: String, _ index: Int) -> some View {
        Button { tab = index; tap() } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18))
                Text(label).font(.system(size: 10, weight: .semibold))
            }.foregroundStyle(tab == index ? activeAccent : .gray).frame(maxWidth: .infinity)
        }
    }

    private func section(_ name: String) -> some View {
        Text(name.uppercased()).font(.system(size: 12, weight: .heavy, design: .monospaced)).foregroundStyle(activeAccent)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding(compactCards ? 12 : 17).frame(maxWidth: .infinity, alignment: .leading)
            .background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func metric(_ title: String, _ value: String, _ icon: String) -> some View {
        card {
            Image(systemName: icon).foregroundStyle(activeAccent)
            Text(value).font(.system(size: 23, weight: .bold, design: .rounded))
            Text(title).font(.caption).foregroundStyle(.gray)
        }
    }

    private var dashboard: some View {
        VStack(alignment: .leading, spacing: 16) {
            card {
                HStack { Label("SYSTEM ONLINE", systemImage: "circle.fill").font(.caption).foregroundStyle(.green); Spacer(); Text("v2.0").foregroundStyle(.gray) }
                Text("Make it yours.").font(.system(size: 32, weight: .black, design: .rounded))
                Text("Wallpapers, utilities, battery insights and personal themes in one place.").font(.subheadline).foregroundStyle(.gray)
                Button { tab = 1 } label: { Label("OPEN WALLPAPER LAB", systemImage: "arrow.up.right").frame(maxWidth: .infinity).padding(12).background(activeAccent, in: RoundedRectangle(cornerRadius: 10)) }.tint(.white)
            }
            section("Live device overview")
            HStack { metric("Battery", battery < 0 ? "—" : "\(Int(battery * 100))%", "battery.100percent"); metric("Brightness", "\(Int(brightness * 100))%", "sun.max.fill") }
            HStack { metric("iOS", UIDevice.current.systemVersion, "iphone"); metric("Device", UIDevice.current.model, "cpu") }
            card {
                HStack { Label("Battery state", systemImage: "bolt.fill"); Spacer(); Text(batteryLabel).foregroundStyle(.gray) }
                ProgressView(value: max(0, Double(battery))).tint(activeAccent)
                Text("Low Power Mode: \(ProcessInfo.processInfo.isLowPowerModeEnabled ? "On" : "Off")").font(.caption).foregroundStyle(.gray)
            }
            section("Quick actions")
            HStack {
                Button { tab = 2 } label: { Label("Utilities", systemImage: "slider.horizontal.3").frame(maxWidth: .infinity) }.buttonStyle(RobotButtonStyle(color: activeAccent))
                Button { tab = 3 } label: { Label("Themes", systemImage: "paintbrush").frame(maxWidth: .infinity) }.buttonStyle(RobotButtonStyle(color: activeAccent))
            }
        }
    }

    private var wallpapers: some View {
        VStack(alignment: .leading, spacing: 16) {
            section("Wallpaper laboratory")
            Text("Design a wallpaper").font(.title2.bold())
            Text("Save to Photos, then set it from the iPhone wallpaper settings.").font(.subheadline).foregroundStyle(.gray)
            ZStack {
                wallpaperGradient
                if pattern == 1 { Image(systemName: "circle.hexagongrid.fill").resizable().scaledToFit().frame(width: 210).opacity(0.20) }
                if pattern == 2 { Image(systemName: "waveform.path").resizable().scaledToFit().frame(width: 220).opacity(0.25) }
                VStack(spacing: 8) {
                    Image(systemName: "bolt.fill").font(.system(size: 40)).foregroundStyle(.white.opacity(0.75))
                    Text("ROBOT").font(.system(size: 38, weight: .black, design: .rounded))
                    Text("MAKE YOUR OWN RULES").font(.system(size: 10, weight: .bold, design: .monospaced))
                }.shadow(radius: 20)
            }.frame(height: 330).frame(maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 24))
            section("Color collections")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                ForEach(0..<backgrounds.count, id: \.self) { index in
                    Button { wallpaper = index; tap() } label: {
                        RoundedRectangle(cornerRadius: 12).fill(LinearGradient(colors: backgrounds[index].map(Color.init), startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 76).overlay(RoundedRectangle(cornerRadius: 12).stroke(wallpaper == index ? .white : .clear, lineWidth: 3))
                    }
                }
            }
            card {
                Text("Overlay style").font(.headline)
                Picker("Pattern", selection: $pattern) { Text("Logo").tag(0); Text("Grid").tag(1); Text("Wave").tag(2) }.pickerStyle(.segmented)
                Text("Gradient strength").font(.caption).foregroundStyle(.gray)
                Slider(value: $intensity, in: 0.2...1).tint(activeAccent)
            }
            Button(action: saveWallpaper) { Label("SAVE WALLPAPER TO PHOTOS", systemImage: "square.and.arrow.down.fill").frame(maxWidth: .infinity) }.buttonStyle(RobotButtonStyle(color: activeAccent))
            if !savedMessage.isEmpty { Text(savedMessage).font(.caption).foregroundStyle(.gray) }
        }
    }

    private var wallpaperGradient: LinearGradient {
        LinearGradient(colors: [Color(backgrounds[wallpaper][0]), Color(backgrounds[wallpaper][1]).opacity(intensity), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var tools: some View {
        VStack(alignment: .leading, spacing: 16) {
            section("Device utilities")
            card {
                Label("Display brightness", systemImage: "sun.max.fill").font(.headline)
                Slider(value: $brightness, in: 0.05...1, onEditingChanged: { _ in UIScreen.main.brightness = brightness }).tint(activeAccent)
                Text("\(Int(brightness * 100))% brightness").font(.caption).foregroundStyle(.gray)
            }
            card {
                HStack {
                    Label("Flashlight", systemImage: "flashlight.on.fill")
                    Spacer()
                    Toggle("Flashlight", isOn: Binding(get: { flashlight }, set: { setTorch($0) })).labelsHidden().tint(activeAccent)
                }
                Text("Available on supported iPhones with a camera torch.").font(.caption).foregroundStyle(.gray)
            }
            card {
                Label("Haptic tester", systemImage: "waveform").font(.headline)
                Picker("Haptic", selection: $hapticStrength) { Text("Light").tag(0); Text("Medium").tag(1); Text("Heavy").tag(2) }.pickerStyle(.segmented)
                Button("TEST VIBRATION") { tap() }.buttonStyle(RobotButtonStyle(color: activeAccent))
            }
            card {
                Label("System information", systemImage: "info.circle.fill").font(.headline)
                infoRow("Device", UIDevice.current.name)
                infoRow("Model", UIDevice.current.model)
                infoRow("System", UIDevice.current.systemName + " " + UIDevice.current.systemVersion)
                infoRow("Battery", batteryLabel)
                infoRow("Low Power Mode", ProcessInfo.processInfo.isLowPowerModeEnabled ? "On" : "Off")
                infoRow("Thermal state", thermalLabel)
                infoRow("App storage", appStorage)
                Button("REFRESH STATUS") { refreshBattery() }.buttonStyle(RobotButtonStyle(color: activeAccent))
            }
            card {
                Label("System shortcuts", systemImage: "arrow.up.right.square.fill").font(.headline)
                Text("Open Settings to change system-controlled options like Low Power Mode, Lock Screen, Focus and charging.").font(.caption).foregroundStyle(.gray)
                Button("OPEN SETTINGS") { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }.buttonStyle(RobotButtonStyle(color: activeAccent))
            }
        }
    }

    private var themes: some View {
        VStack(alignment: .leading, spacing: 16) {
            section("Appearance studio")
            card {
                Text("Choose your accent").font(.headline)
                HStack(spacing: 14) {
                    ForEach(0..<colors.count, id: \.self) { index in
                        Button { accent = index; tap() } label: {
                            Circle().fill(colors[index]).frame(width: 42, height: 42).overlay(Circle().stroke(accent == index ? .white : .clear, lineWidth: 3))
                        }
                    }
                }
                Text("Changes the accent throughout ROBOT TWEAKS.").font(.caption).foregroundStyle(.gray)
            }
            card {
                Toggle("Interface animations", isOn: $animations).tint(activeAccent)
                Toggle("Compact dashboard cards", isOn: $compactCards).tint(activeAccent)
            }
            section("Theme preview")
            card {
                HStack { Image(systemName: "paintpalette.fill").foregroundStyle(activeAccent); Text("YOUR CUSTOM THEME").bold(); Spacer(); Image(systemName: "checkmark.seal.fill").foregroundStyle(activeAccent) }
                RoundedRectangle(cornerRadius: 9).fill(activeAccent.gradient).frame(height: 12)
                Text("System-wide icon themes require separate user-created shortcuts; this palette changes only this app.").font(.caption).foregroundStyle(.gray)
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 16) {
            section("Preferences")
            card {
                TextField("Device nickname", text: $displayName).textInputAutocapitalization(.words)
                Toggle("Interface sounds", isOn: $soundEnabled).tint(activeAccent)
                Toggle("Show customization tips", isOn: $showTips).tint(activeAccent)
                if showTips { Text("Tip: Use the Wallpaper Lab to export a wallpaper, then apply it through Photos or Settings.").font(.caption).foregroundStyle(.gray) }
            }
            card {
                Label("About ROBOT TWEAKS", systemImage: "shield.lefthalf.filled").font(.headline)
                infoRow("Edition", "Customization Studio 2.0")
                infoRow("Platform", "iOS 16+")
                infoRow("Device", displayName)
                Text("This app uses public iOS APIs. It does not jailbreak iOS or alter protected system settings.").font(.caption).foregroundStyle(.gray)
            }
        }
    }

    private func infoRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top) { Text(key).foregroundStyle(.gray); Spacer(minLength: 8); Text(value).multilineTextAlignment(.trailing) }.font(.subheadline)
    }
    private var batteryLabel: String {
        switch batteryState { case .charging: return "Charging"; case .full: return "Full"; case .unplugged: return "Unplugged"; default: return "Unknown" }
    }
    private var thermalLabel: String {
        switch ProcessInfo.processInfo.thermalState { case .nominal: return "Nominal"; case .fair: return "Fair"; case .serious: return "Serious"; case .critical: return "Critical"; @unknown default: return "Unknown" }
    }
    private var appStorage: String {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard let size = try? url.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity else { return "Unavailable" }
        return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file) + " available"
    }
    private func refreshBattery() { battery = UIDevice.current.batteryLevel; batteryState = UIDevice.current.batteryState }
    private func tap() {
        let style: UIImpactFeedbackGenerator.FeedbackStyle = hapticStrength == 0 ? .light : (hapticStrength == 1 ? .medium : .heavy)
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    private func setTorch(_ enabled: Bool) {
        guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else { flashlight = false; return }
        do {
            try device.lockForConfiguration()
            if enabled { try device.setTorchModeOn(level: 1) } else { device.torchMode = .off }
            device.unlockForConfiguration()
            flashlight = enabled
        } catch { flashlight = false }
    }
    private func saveWallpaper() {
        let size = CGSize(width: 1170, height: 2532)
        let first = backgrounds[wallpaper][0]
        let second = backgrounds[wallpaper][1]
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let cg = context.cgContext
            let space = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: space, colors: [first.cgColor, second.withAlphaComponent(CGFloat(intensity)).cgColor, UIColor.black.cgColor] as CFArray, locations: [0, 0.55, 1])!
            cg.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 0), end: CGPoint(x: size.width, y: size.height), options: [])
            let title = "ROBOT"
            let subtitle = "MAKE YOUR OWN RULES"
            let center = NSMutableParagraphStyle(); center.alignment = .center
            title.draw(in: CGRect(x: 0, y: 1050, width: size.width, height: 170), withAttributes: [.font: UIFont.systemFont(ofSize: 148, weight: .black), .foregroundColor: UIColor.white, .paragraphStyle: center])
            subtitle.draw(in: CGRect(x: 0, y: 1230, width: size.width, height: 80), withAttributes: [.font: UIFont.monospacedSystemFont(ofSize: 32, weight: .bold), .foregroundColor: UIColor.white, .paragraphStyle: center])
        }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { savedMessage = "Photos permission is required to save wallpapers." }; return
            }
            PHPhotoLibrary.shared().performChanges({ PHAssetChangeRequest.creationRequestForAsset(from: image) }) { success, error in
                DispatchQueue.main.async { savedMessage = success ? "Wallpaper saved to Photos." : (error?.localizedDescription ?? "Could not save wallpaper.") }
            }
        }
    }
}

private struct RobotButtonStyle: ButtonStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 13, weight: .heavy, design: .rounded)).foregroundStyle(.white)
            .padding(14).frame(maxWidth: .infinity).background(color.opacity(configuration.isPressed ? 0.6 : 1), in: RoundedRectangle(cornerRadius: 12))
    }
}
