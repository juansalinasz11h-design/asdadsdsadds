import SwiftUI
import UIKit

struct ContentView: View {
    @AppStorage("server_url") private var server_url = "http://127.0.0.1:5000"
    @State private var connection_status = "Not connected"
    @State private var monitoring_enabled = false
    @State private var busy = false
    private let accent = Color(red: 0.91, green: 0.16, blue: 0.23)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Image(systemName: "shield.lefthalf.filled").foregroundStyle(accent)
                        Text("ROBOT CONTROL").font(.title2.bold())
                    }
                    Text("iPhone Client").foregroundStyle(.secondary)
                    panel("Device", icon: "iphone.gen3") {
                        info("Name", UIDevice.current.name)
                        info("Model", UIDevice.current.model)
                        info("iOS", UIDevice.current.systemVersion)
                        info("Battery", battery_description())
                    }
                    panel("Dashboard", icon: "network") {
                        TextField("Dashboard URL", text: $server_url)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .padding(12)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        Text(connection_status).font(.footnote).foregroundStyle(.secondary)
                        Button(busy ? "Checking..." : "Check Connection") {
                            Task { await check_connection() }
                        }
                        .buttonStyle(.borderedProminent).tint(accent).disabled(busy)
                        Text("Your Windows dashboard currently listens only on 127.0.0.1, so it cannot be reached from an iPhone until a secure network endpoint is configured.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    panel("Device Monitoring Consent", icon: "hand.raised") {
                        Toggle("Allow monitoring in this app", isOn: $monitoring_enabled)
                            .tint(accent)
                        Text(monitoring_enabled ? "Consent enabled. Device details are displayed locally; nothing is transmitted." : "Monitoring disabled. No device data is transmitted.")
                            .font(.caption).foregroundStyle(.secondary)
                        if monitoring_enabled {
                            Button("Revoke Consent") { monitoring_enabled = false }
                                .foregroundStyle(accent)
                        }
                    }
                    panel("Screen Sharing", icon: "rectangle.on.rectangle") {
                        Label("Not configured", systemImage: "video.slash")
                            .foregroundStyle(.secondary)
                        Text("Full-device screen sharing requires a ReplayKit Broadcast Upload Extension and a secure receiver on Windows. This starter does not capture or transmit the screen.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(20)
            }
            .background(Color(red: 0.055, green: 0.055, blue: 0.075))
            .preferredColorScheme(.dark)
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear { UIDevice.current.isBatteryMonitoringEnabled = true }
    }

    private func panel<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: icon).font(.headline).foregroundStyle(.white)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(accent.opacity(0.32)))
    }

    private func info(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).foregroundStyle(.secondary)
            Spacer()
            Text(value).lineLimit(1)
        }
        .font(.subheadline)
    }

    private func battery_description() -> String {
        let level = UIDevice.current.batteryLevel
        return level < 0 ? "Unavailable" : "\(Int(level * 100))%"
    }

    @MainActor
    private func check_connection() async {
        busy = true
        defer { busy = false }
        guard let url = URL(string: server_url), ["http", "https"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else {
            connection_status = "Invalid URL"
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.httpMethod = "GET"
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                connection_status = "Unexpected server response"
                return
            }
            connection_status = (200...399).contains(http.statusCode)
                ? "Server reachable (not authenticated)"
                : "Server returned HTTP \(http.statusCode)"
        } catch {
            connection_status = "Connection failed: \(error.localizedDescription)"
        }
    }
}
