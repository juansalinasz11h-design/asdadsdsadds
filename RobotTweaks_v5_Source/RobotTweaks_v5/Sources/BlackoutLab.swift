import SwiftUI
import UIKit
import CryptoKit
import CoreImage.CIFilterBuiltins

struct BlackoutLab: View {
    @State private var search = ""
    let tools = ["JSON Formatter", "Base64 Encode", "Base64 Decode", "SHA256 Hash", "UUID Generator", "Password Generator", "QR Studio", "Text Statistics", "Hex Viewer", "Device Report", "Countdown", "Notes", "Reaction Test", "Theme Preview", "Terminal Simulator"]
    var body: some View {
        List {
            Section { VStack(alignment: .leading) { Text("BLACKOUT / 5.0").font(.largeTitle.bold()).foregroundStyle(.red); Text("LOCAL TOOLKIT").font(.caption.monospaced()) } }
            Section("Modules") { ForEach(tools.filter { search.isEmpty || $0.localizedCaseInsensitiveContains(search) }, id: \.self) { tool in NavigationLink(tool) { LabTool(tool: tool) } } }
        }.searchable(text: $search).navigationTitle("Blackout Lab")
    }
}
struct LabTool: View {
    let tool: String
    @State private var input = ""
    @State private var output = ""
    @State private var qr: UIImage?
    @AppStorage("blackoutNotes") private var notes = ""
    @State private var seconds = 60
    @State private var running = false
    @State private var ready: Date?
    @State private var waiting = false
    @State private var theme = Color.red
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        Form {
            if tool == "Notes" { TextEditor(text: $notes).frame(minHeight: 200); Text("Stored locally; not encrypted.").font(.caption) }
            else if tool == "Countdown" { Stepper("Seconds: \(seconds)", value: $seconds, in: 0...3600); Text("\(seconds)").font(.largeTitle.monospacedDigit()); Button(running ? "Pause" : "Start") { running.toggle() } }
            else if tool == "Theme Preview" { ColorPicker("Accent", selection: $theme); RoundedRectangle(cornerRadius: 20).fill(theme.gradient).frame(height: 200) }
            else if tool == "Reaction Test" { Button(waiting ? "Wait…" : ready == nil ? "Start" : "Tap now") { if waiting { waiting = false; output = "Too early" } else if let start = ready { output = "\(Int(Date().timeIntervalSince(start)*1000)) ms"; ready = nil } else { waiting = true; output = ""; DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2...4)) { if waiting { waiting = false; ready = Date() } } } } }
            else { TextEditor(text: $input).frame(minHeight: 120); Button("Run") { run() }; if let qr = qr { Image(uiImage: qr).interpolation(.none).resizable().scaledToFit().frame(maxHeight: 240) } }
            if !output.isEmpty { Section("Result") { Text(output).font(.body.monospaced()).textSelection(.enabled); Button("Copy") { UIPasteboard.general.string = output } } }
        }.navigationTitle(tool).onReceive(timer) { _ in if running && seconds > 0 { seconds -= 1 }; if seconds == 0 { running = false } }
    }
    func run() {
        switch tool {
        case "JSON Formatter": do { let obj = try JSONSerialization.jsonObject(with: Data(input.utf8), options: .fragmentsAllowed); let data = try JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed]); output = String(decoding: data, as: UTF8.self) } catch { output = error.localizedDescription }
        case "Base64 Encode": output = Data(input.utf8).base64EncodedString()
        case "Base64 Decode": output = Data(base64Encoded: input).flatMap { String(data: $0, encoding: .utf8) } ?? "Invalid Base64 or UTF-8"
        case "SHA256 Hash": output = SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
        case "UUID Generator": output = UUID().uuidString
        case "Password Generator": let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%&*"); var rng = SystemRandomNumberGenerator(); output = String((0..<24).compactMap { _ in chars.randomElement(using: &rng) })
        case "QR Studio": let filter = CIFilter.qrCodeGenerator(); filter.message = Data(input.utf8); if let image = filter.outputImage, let cg = CIContext().createCGImage(image, from: image.extent) { qr = UIImage(cgImage: cg); output = "QR generated" } else { output = "Unable to generate QR" }
        case "Text Statistics": output = "Characters: \(input.count)\nWords: \(input.split(whereSeparator: { $0.isWhitespace }).count)\nUTF-8 bytes: \(input.utf8.count)"
        case "Hex Viewer": output = input.utf8.map { String(format: "%02X", $0) }.joined(separator: " ")
        case "Device Report": output = "iOS \(UIDevice.current.systemVersion)\nModel: \(UIDevice.current.model)\nProcessors: \(ProcessInfo.processInfo.processorCount)\nUptime: \(Int(ProcessInfo.processInfo.systemUptime)) seconds"
        case "Terminal Simulator": switch input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() { case "help": output = "Simulated commands: help, date, status, clear"; case "date": output = Date().formatted(); case "status": output = "Local simulator online"; case "clear": output = ""; default: output = "Unknown simulated command" }
        default: break
        }
    }
}
