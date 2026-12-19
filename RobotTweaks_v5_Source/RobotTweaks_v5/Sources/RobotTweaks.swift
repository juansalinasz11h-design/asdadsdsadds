import SwiftUI
import UIKit
import Photos
import AVFoundation

@main struct RobotTweaksApp: App {
    var body: some Scene { WindowGroup { MainView().preferredColorScheme(.dark) } }
}
struct MainView: View {
    @AppStorage("accent") var accent = 0
    let colors: [Color] = [.red,.cyan,.purple,.green,.orange,.pink]
    var body: some View {
        TabView {
            NavigationStack { Dashboard() }.tabItem { Label("System", systemImage: "cpu") }
            NavigationStack { Wallpaper() }.tabItem { Label("Studio", systemImage: "paintbrush") }
            NavigationStack { BlackoutLab() }.tabItem { Label("Lab", systemImage: "square.grid.2x2") }
            NavigationStack { Utilities() }.tabItem { Label("Tools", systemImage: "slider.horizontal.3") }
            NavigationStack { List { Section("Interface") { Picker("Accent", selection: $accent) { ForEach(0..<colors.count,id: \.self) { i in Text(["Crimson","Cyan","Violet","Green","Amber","Pink"][i]).tag(i) } } }; Section("About") { Text("ROBOT TWEAKS 5.0 BLACKOUT"); Text("Public iOS APIs only. Wallpapers are saved to Photos and applied manually.") } }.navigationTitle("Settings") }.tabItem { Label("Settings",systemImage:"gearshape") }
        }.tint(colors[max(0,min(accent,colors.count-1))])
    }
}
struct Dashboard: View {
    @State var battery: Float = -1
    @State var charging = "Unknown"
    @State var low = false
    @State var thermal = "Unknown"
    @State var free = "Unknown"
    let timer = Timer.publish(every: 2,on: .main,in: .common).autoconnect()
    func refresh() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        battery = UIDevice.current.batteryLevel
        switch UIDevice.current.batteryState { case .charging: charging = "Charging"; case .full: charging = "Full"; case .unplugged: charging = "Unplugged"; default: charging = "Unknown" }
        low = ProcessInfo.processInfo.isLowPowerModeEnabled
        switch ProcessInfo.processInfo.thermalState { case .nominal: thermal = "Normal"; case .fair: thermal = "Warm"; case .serious: thermal = "High"; case .critical: thermal = "Critical"; @unknown default: thermal = "Unknown" }
        if let a = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()), let n = a[.systemFreeSize] as? NSNumber { free = ByteCountFormatter.string(fromByteCount:n.int64Value,countStyle:.file) }
    }
    var body: some View {
        List {
            Section { VStack(alignment:.leading,spacing:12) { Text("SYSTEM ONLINE").font(.caption.monospaced()); Text(battery < 0 ? "Unavailable" : "\(Int(battery*100))%").font(.system(size:56,weight:.heavy,design:.rounded)); ProgressView(value:Double(max(0,battery))); Text(charging) }.padding(.vertical,12) }
            Section("Power") { LabeledContent("Low Power Mode",value:low ? "On":"Off"); LabeledContent("Thermal state",value:thermal) }
            Section("Hardware") { LabeledContent("OS",value:UIDevice.current.systemVersion); LabeledContent("Device",value:UIDevice.current.model); LabeledContent("Memory",value:ByteCountFormatter.string(fromByteCount:Int64(ProcessInfo.processInfo.physicalMemory),countStyle:.memory)); LabeledContent("Free storage",value:free); LabeledContent("Processors",value:"\(ProcessInfo.processInfo.processorCount)") }
            Section("Battery tips") { Text("Use Auto-Brightness and review battery usage in Settings. Battery health and charging limits are not exposed to this app.") }
        }.navigationTitle("ROBOT / SYSTEM").onAppear(perform:refresh).onReceive(timer) { _ in refresh() }
    }
}
struct WallpaperArt: View {
    var hue: Double; var second: Double; var intensity: Double; var pattern: Int
    var body: some View {
        GeometryReader { g in
            ZStack {
                LinearGradient(colors:[Color(hue:hue,saturation:0.85,brightness:0.8),Color(hue:second,saturation:0.9,brightness:0.25),.black],startPoint:.topLeading,endPoint:.bottomTrailing)
                Canvas { ctx,size in
                    for i in 0..<28 {
                        let x = Double(i)*size.width/14-size.width/2
                        var p = Path()
                        if pattern == 1 { p.move(to:CGPoint(x:x,y:0)); p.addLine(to:CGPoint(x:x+size.width,y:size.height)) }
                        else if pattern == 2 { let r = Double(i)*size.width/16; p.addEllipse(in:CGRect(x:size.width/2-r/2,y:size.height/2-r/2,width:r,height:r)) }
                        else if pattern == 3 { let y = Double(i)*size.height/28; p.move(to:CGPoint(x:0,y:y)); p.addQuadCurve(to:CGPoint(x:size.width,y:y),control:CGPoint(x:size.width/2,y:y-100)) }
                        if pattern != 0 { ctx.stroke(p,with:.color(.white.opacity(intensity*0.35)),lineWidth:1.5) }
                    }
                }
            }
        }
    }
}
struct Wallpaper: View {
    @AppStorage("hue") var hue = 0.0
    @AppStorage("second") var second = 0.7
    @AppStorage("intensity") var intensity = 0.5
    @AppStorage("pattern") var pattern = 1
    @State var message = ""
    var art: WallpaperArt { WallpaperArt(hue:hue,second:second,intensity:intensity,pattern:pattern) }
    var body: some View {
        ScrollView { VStack(spacing:16) {
            art.aspectRatio(9/19.5,contentMode:.fit).frame(height:350).clipShape(RoundedRectangle(cornerRadius:24))
            Button("Randomize design") { hue = .random(in:0...1); second = .random(in:0...1); pattern = .random(in:0...3) }.buttonStyle(.bordered)
            Text("Primary hue"); Slider(value:$hue,in:0...1)
            Text("Secondary hue"); Slider(value:$second,in:0...1)
            Text("Pattern intensity"); Slider(value:$intensity,in:0...1)
            Picker("Pattern",selection:$pattern) { Text("Clean").tag(0); Text("Grid").tag(1); Text("Orbit").tag(2); Text("Wave").tag(3) }.pickerStyle(.segmented)
            Button("Save full-resolution wallpaper") { save() }.buttonStyle(.borderedProminent)
            Text(message).font(.caption)
        }.padding() }.navigationTitle("Wallpaper Studio")
    }
    @MainActor func save() {
        let renderer = ImageRenderer(content:art.frame(width:430,height:932)); renderer.scale = 3
        guard let img = renderer.uiImage else { message = "Rendering failed"; return }
        PHPhotoLibrary.requestAuthorization(for:.addOnly) { status in
            guard status == .authorized || status == .limited else { DispatchQueue.main.async { message = "Photos permission denied" }; return }
            PHPhotoLibrary.shared().performChanges({ PHAssetChangeRequest.creationRequestForAsset(from:img) }) { ok,error in DispatchQueue.main.async { message = ok ? "Saved. Apply from Photos or Settings." : (error?.localizedDescription ?? "Save failed") } }
        }
    }
}
struct Utilities: View {
    @State var brightness = Double(UIScreen.main.brightness)
    @State var torch = false
    @State var status = ""
    @State var seconds = 0
    @State var running = false
    let timer = Timer.publish(every:1,on:.main,in:.common).autoconnect()
    func setTorch(_ on:Bool) {
        guard let device = AVCaptureDevice.default(for:.video),device.hasTorch else { status = "Flashlight unavailable"; return }
        do { try device.lockForConfiguration(); defer { device.unlockForConfiguration() }; device.torchMode = on ? .on : .off; torch = on; status = "" } catch { status = error.localizedDescription }
    }
    var body: some View {
        List {
            Section("Display") { Slider(value:$brightness,in:0.05...1).onChange(of:brightness) { UIScreen.main.brightness = CGFloat($0) }; Text("Brightness \(Int(brightness*100))%") }
            Section("Hardware tools") { Button(torch ? "Turn flashlight off":"Turn flashlight on") { setTorch(!torch) }; Button("Light haptic") { UIImpactFeedbackGenerator(style:.light).impactOccurred() }; Button("Heavy haptic") { UIImpactFeedbackGenerator(style:.heavy).impactOccurred() }; Button("Success haptic") { UINotificationFeedbackGenerator().notificationOccurred(.success) }; Text(status) }
            Section("Stopwatch") { Text(String(format:"%02d:%02d",seconds/60,seconds%60)).font(.largeTitle.monospacedDigit()); Button(running ? "Pause":"Start") { running.toggle() }; Button("Reset") { running = false; seconds = 0 } }
            Section("Screen test") { ForEach([Color.red,.green,.blue,.white,.black],id:\.self) { c in NavigationLink { c.ignoresSafeArea(edges:.bottom) } label: { RoundedRectangle(cornerRadius:6).fill(c).frame(height:30) } } }
        }.navigationTitle("Utilities").onReceive(timer) { _ in if running { seconds += 1 } }.onDisappear { if torch { setTorch(false) } }
    }
}
