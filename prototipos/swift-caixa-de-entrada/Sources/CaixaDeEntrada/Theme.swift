import SwiftUI
import AppKit
import CoreText

// MARK: - Cores

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

struct Palette {
    let isDark: Bool
    let win, panel, surface, surface2, line, line2: Color
    let ink, ink2, ink3, blue, bluesoft, sage, selected, logoTile: Color
    let peachBg, peachFg, blueAvBg, blueAvFg: Color
    var cardShadow: Color { isDark ? .black.opacity(0.30) : .black.opacity(0.04) }

    static let light = Palette(
        isDark: false,
        win: Color(hex: 0xF1F1F2), panel: Color(hex: 0xFCFCFC), surface: Color(hex: 0xFFFFFF),
        surface2: Color(hex: 0xF2F2F3), line: Color(hex: 0xE7E7E9), line2: Color(hex: 0xEEEEF0),
        ink: Color(hex: 0x1B1C1E), ink2: Color(hex: 0x56585D), ink3: Color(hex: 0x8F9196),
        blue: Color(hex: 0x4F86B5), bluesoft: Color(hex: 0xEAF1F8), sage: Color(hex: 0x6F9068),
        selected: Color(hex: 0xF5F8FB), logoTile: Color(hex: 0xFFFFFF),
        peachBg: Color(hex: 0xF6DEC6), peachFg: Color(hex: 0x6B4A2E),
        blueAvBg: Color(hex: 0xDDE9F3), blueAvFg: Color(hex: 0x2F5676))

    static let dark = Palette(
        isDark: true,
        win: Color(hex: 0x0B0B0D), panel: Color(hex: 0x131416), surface: Color(hex: 0x1A1B1E),
        surface2: Color(hex: 0x232428), line: Color(hex: 0x2A2B2F), line2: Color(hex: 0x222327),
        ink: Color(hex: 0xF1F1F2), ink2: Color(hex: 0xB3B5BA), ink3: Color(hex: 0x7A7C82),
        blue: Color(hex: 0x7FB0D8), bluesoft: Color(hex: 0x1B2733), sage: Color(hex: 0x9BB893),
        selected: Color(hex: 0x181C21), logoTile: Color(hex: 0xF1F1F2),
        peachBg: Color(hex: 0x3A2C20), peachFg: Color(hex: 0xE7C6A6),
        blueAvBg: Color(hex: 0x1F2E3B), blueAvFg: Color(hex: 0x9CC3E3))
}

private struct PaletteKey: EnvironmentKey { static let defaultValue = Palette.light }
extension EnvironmentValues {
    var pal: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

enum Conta: String {
    case pessoal = "Pessoal", moradah = "Moradah", inchurch = "inchurch", outlook = "Outlook", icloud = "iCloud"
    var cor: Color {
        switch self {
        case .pessoal: Color(hex: 0x5A8CB7)
        case .moradah: Color(hex: 0x7C9A74)
        case .inchurch: Color(hex: 0xC8925A)
        case .outlook: Color(hex: 0x7A8CA8)
        case .icloud: Color(hex: 0xA592B8)
        }
    }
}

// MARK: - Fonte Inter

/// Inter variável (eixos wght e opsz). O tamanho óptico segue o tamanho do texto,
/// como o `font-optical-sizing: auto` do navegador.
enum Fonts {
    nonisolated(unsafe) static var interOK = false
    nonisolated(unsafe) static var base: CTFontDescriptor?
    nonisolated(unsafe) static var cache: [String: CTFont] = [:]

    static func register() {
        guard let url = Bundle.module.url(forResource: "InterVariable", withExtension: "ttf", subdirectory: "Resources/fonts") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        if let descs = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor], let d = descs.first {
            base = d
            interOK = true
        }
    }

    static func ct(_ size: CGFloat, _ weight: Int) -> CTFont? {
        guard let base else { return nil }
        let key = "\(size)-\(weight)"
        if let f = cache[key] { return f }
        let opsz = min(max(size, 14), 32)
        let vars: [UInt32: CGFloat] = [0x6F70_737A: opsz, 0x7767_6874: CGFloat(weight)]
        let d = CTFontDescriptorCreateCopyWithAttributes(base, [kCTFontVariationAttribute: vars] as CFDictionary)
        let f = CTFontCreateWithFontDescriptor(d, size, nil)
        cache[key] = f
        return f
    }
}

extension Font {
    /// Inter com o peso CSS (400/500/600).
    static func inter(_ size: CGFloat, _ weight: Int = 400) -> Font {
        guard Fonts.interOK, let f = Fonts.ct(size, weight) else {
            let w: Font.Weight = weight >= 600 ? .semibold : (weight >= 500 ? .medium : .regular)
            return .system(size: size, weight: w)
        }
        return Font(f)
    }
}

// MARK: - SVG (Lucide e logos) rasterizados em alta resolução

@MainActor
enum Assets {
    private static var cache: [String: CGImage] = [:]
    private static var images: [String: NSImage] = [:]

    static func nsImage(_ name: String, _ folder: String) -> NSImage? {
        let key = folder + "/" + name
        if let i = images[key] { return i }
        let ext = name.hasSuffix(".png") ? "" : "svg"
        let base = name.hasSuffix(".png") ? String(name.dropLast(4)) : name
        guard let url = Bundle.module.url(forResource: base, withExtension: ext.isEmpty ? "png" : ext, subdirectory: "Resources/\(folder)"),
              let img = NSImage(contentsOf: url) else { return nil }
        images[key] = img
        return img
    }

    /// Rasteriza o SVG em `size` pontos (encaixado, mantendo a proporção) a 4x.
    static func raster(_ name: String, folder: String, size: CGSize) -> CGImage? {
        let key = "\(folder)/\(name)@\(size.width)x\(size.height)"
        if let c = cache[key] { return c }
        guard let img = nsImage(name, folder) else { return nil }
        let scale: CGFloat = 4
        let pw = Int((size.width * scale).rounded()), ph = Int((size.height * scale).rounded())
        guard let cgctx = CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        cgctx.scaleBy(x: scale, y: scale)
        cgctx.interpolationQuality = .high
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: cgctx, flipped: false)
        let s = img.size
        let k = min(size.width / s.width, size.height / s.height)
        let w = s.width * k, h = s.height * k
        img.draw(in: NSRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h))
        NSGraphicsContext.restoreGraphicsState()
        let cg = cgctx.makeImage()
        cache[key] = cg
        return cg
    }
}

/// Ícone Lucide (traço 1,75) tingido.
struct Icon: View {
    let name: String
    var size: CGFloat = 17
    var color: Color? = nil
    @Environment(\.pal) private var pal

    var body: some View {
        Group {
            if let cg = Assets.raster(name, folder: "icons", size: CGSize(width: size, height: size)) {
                Image(decorative: cg, scale: 4).renderingMode(.template)
            } else {
                Image(systemName: "questionmark.square").resizable()
            }
        }
        .frame(width: size, height: size)
        .foregroundStyle(color ?? pal.ink2)
    }
}

/// Logo colorido (SVG de marca).
struct Logo: View {
    let name: String
    var size: CGFloat
    var tint: Color? = nil

    var body: some View {
        Group {
            if let cg = Assets.raster(name, folder: "logos", size: CGSize(width: size, height: size)) {
                if let tint {
                    Image(decorative: cg, scale: 4).renderingMode(.template).foregroundStyle(tint)
                } else {
                    Image(decorative: cg, scale: 4)
                }
            } else {
                Image(systemName: "app").resizable()
            }
        }
        .frame(width: size, height: size)
    }
}
