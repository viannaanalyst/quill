import SwiftUI
import AppKit

// Uso:
//   swift run CaixaDeEntrada                       → abre a janela (segue o tema do sistema)
//   swift run CaixaDeEntrada --theme light         → abre a janela forçando o tema
//   swift run CaixaDeEntrada --snapshot out.png --theme light|dark   → PNG 2880×1800

@main
struct Main {
    static func main() {
        Fonts.register()
        let args = CommandLine.arguments
        func value(_ flag: String) -> String? {
            guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
            return args[i + 1]
        }
        let theme = value("--theme")
        if let out = value("--snapshot") {
            MainActor.assumeIsolated {
                snapshot(to: out, dark: theme == "dark")
            }
            return
        }
        AppConfig.forced = theme == "dark" ? .dark : (theme == "light" ? .light : nil)
        QuillApp.main()
    }

    @MainActor
    static func snapshot(to path: String, dark: Bool) {
        if !Fonts.interOK { FileHandle.standardError.write("aviso: Inter não carregou, usando fonte do sistema\n".data(using: .utf8)!) }
        let view = RootView(forcedScheme: dark ? .dark : .light, fakeTrafficLights: true)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        renderer.proposedSize = ProposedViewSize(width: 1440, height: 900)
        guard let cg = renderer.cgImage else {
            FileHandle.standardError.write("falha ao renderizar\n".data(using: .utf8)!)
            exit(1)
        }
        let rep = NSBitmapImageRep(cgImage: cg)
        rep.size = NSSize(width: 1440, height: 900)
        let data = rep.representation(using: .png, properties: [:])!
        try! data.write(to: URL(fileURLWithPath: path))
        print("ok \(path) \(cg.width)×\(cg.height)")
    }
}

enum AppConfig {
    nonisolated(unsafe) static var forced: ColorScheme? = nil
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        if let forced = AppConfig.forced {
            NSApp.appearance = NSAppearance(named: forced == .dark ? .darkAqua : .aqua)
        }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct QuillApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup("Quill") {
            RootView(forcedScheme: AppConfig.forced)
                .background(TrafficLightPlacer())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}

/// Posiciona os botões reais do macOS como no design (centros em x 13/32/51, y 22).
struct TrafficLightPlacer: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let v = NSView()
        DispatchQueue.main.async { place(v.window) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { place(v.window) }
        return v
    }
    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { place(nsView.window) }
    }
    private func place(_ window: NSWindow?) {
        guard let window else { return }
        window.isMovableByWindowBackground = true
        let types: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
        for (i, t) in types.enumerated() {
            guard let b = window.standardWindowButton(t), let sup = b.superview else { continue }
            let centerX = 13 + CGFloat(i) * 19
            let centerYFromTop: CGFloat = 22
            let f = b.frame
            let yFromBottom = sup.bounds.height - centerYFromTop - f.height / 2
            b.setFrameOrigin(NSPoint(x: centerX - f.width / 2, y: yFromBottom))
        }
    }
}
