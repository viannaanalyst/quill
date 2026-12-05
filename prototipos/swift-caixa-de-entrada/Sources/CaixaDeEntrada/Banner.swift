import SwiftUI

/// Banner ilustrado "Bom dia, Gabriel" (970×111).
struct Banner: View {
    @Environment(\.pal) private var pal

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: pal.isDark ? [Color(hex: 0x0F1317), Color(hex: 0x2A3F52)]
                                              : [Color(hex: 0xFDF5EC), Color(hex: 0xCCE0F0)],
                           startPoint: .leading, endPoint: .trailing)
            Canvas { ctx, size in draw(&ctx, size) }
            VStack(alignment: .leading, spacing: 4) {
                Text("Bom dia, Gabriel")
                    .font(.inter(24, 600))
                    .tracking(-0.48)
                    .foregroundStyle(pal.ink)
                Text("12 e-mails novos em 5 contas · 3 compromissos hoje")
                    .font(.inter(14))
                    .foregroundStyle(pal.isDark ? Color(hex: 0xA9B3BC) : Color(hex: 0x5C6168))
            }
            .padding(.top, 28).padding(.leading, 24)
        }
        .clipped()
    }

    private func draw(_ ctx: inout GraphicsContext, _ size: CGSize) {
        let dark = pal.isDark
        // sol / lua com brilho
        let sun = CGPoint(x: 887, y: 31)
        let glow = Gradient(stops: [
            .init(color: (dark ? Color.white.opacity(0.30) : Color(hex: 0xFFE9C7, alpha: 0.85)), location: 0),
            .init(color: (dark ? Color.white.opacity(0.12) : Color(hex: 0xFFEFD9, alpha: 0.35)), location: 0.55),
            .init(color: .clear, location: 1),
        ])
        ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 44, y: sun.y - 44, width: 88, height: 88)),
                 with: .radialGradient(glow, center: sun, startRadius: 0, endRadius: 44))
        ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 15, y: sun.y - 15, width: 30, height: 30)),
                 with: .color(dark ? Color(hex: 0xEDEDEF) : Color(hex: 0xFFEFD9)))

        if dark {
            let stars: [(CGFloat, CGFloat, CGFloat)] = [(544, 17.5, 1.1), (703, 14, 1.1), (624, 39.5, 1.0),
                                                        (772.5, 51, 1.0), (941, 21.5, 1.1), (676, 85, 0.9)]
            for (x, y, r) in stars {
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(Color(hex: 0xC9D6E2)))
            }
        }

        // nuvens
        let back: [(CGFloat, CGFloat, CGFloat)] = [(680, 115, 34), (742, 101, 36), (812, 107, 38), (882, 97, 36), (948, 101, 36), (1000, 110, 34)]
        let front: [(CGFloat, CGFloat, CGFloat)] = [(742, 125, 28), (796, 117, 28), (852, 125, 28), (922, 121, 28), (964, 125, 28), (1010, 125, 28)]
        for (x, y, r) in back {
            ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)),
                     with: .color(dark ? Color(hex: 0x2C4459) : Color(hex: 0xE3EEF7)))
        }
        for (x, y, r) in front {
            ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)),
                     with: .color(dark ? Color(hex: 0x3B5770) : Color(hex: 0xFFFFFF)))
        }

        // caminho pontilhado
        var p = Path()
        p.move(to: CGPoint(x: 466, y: 76))
        p.addCurve(to: CGPoint(x: 610, y: 70), control1: CGPoint(x: 520, y: 69), control2: CGPoint(x: 575, y: 74))
        p.addCurve(to: CGPoint(x: 728, y: 37), control1: CGPoint(x: 650, y: 66), control2: CGPoint(x: 680, y: 40))
        p.addCurve(to: CGPoint(x: 838, y: 45), control1: CGPoint(x: 770, y: 34), control2: CGPoint(x: 805, y: 37))
        ctx.stroke(p, with: .color(Color(hex: 0x8FAA87)),
                   style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.01, 8]))

        // envelopes
        envelope(&ctx, center: CGPoint(x: 455, y: 81), size: CGSize(width: 24, height: 16), angle: -9)
        envelope(&ctx, center: CGPoint(x: 584, y: 57), size: CGSize(width: 29, height: 20), angle: 5)
        envelope(&ctx, center: CGPoint(x: 728, y: 36), size: CGSize(width: 37, height: 25), angle: -4)
    }

    private func envelope(_ ctx: inout GraphicsContext, center: CGPoint, size: CGSize, angle: Double) {
        let dark = pal.isDark
        var c = ctx
        c.translateBy(x: center.x, y: center.y)
        c.rotate(by: .degrees(angle))
        let r = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
        let body = Path(roundedRect: r, cornerRadius: 2.5)
        var sh = c
        sh.addFilter(.shadow(color: .black.opacity(dark ? 0.35 : 0.10), radius: 1.5, y: 1))
        sh.fill(body, with: .color(dark ? Color(hex: 0xF1F1F2) : .white))
        let stroke = dark ? Color(hex: 0xAEB4BC) : Color(hex: 0xD3D8DF)
        c.stroke(body.offsetBy(dx: 0, dy: 0), with: .color(stroke), lineWidth: 1)
        var flap = Path()
        flap.move(to: CGPoint(x: r.minX + 1.5, y: r.minY + 1.5))
        flap.addLine(to: CGPoint(x: 0, y: r.minY + size.height * 0.55))
        flap.addLine(to: CGPoint(x: r.maxX - 1.5, y: r.minY + 1.5))
        c.stroke(flap, with: .color(stroke), style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
    }
}
