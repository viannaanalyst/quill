import SwiftUI

// MARK: - Botões em pílula

enum PillKind { case solid, glass }
enum PillSize {
    case large, regular, small
    var height: CGFloat { switch self { case .large: 40; case .regular: 36; case .small: 30 } }
    var font: CGFloat { switch self { case .large: 14; case .regular: 13.5; case .small: 12.5 } }
    var leading: CGFloat { switch self { case .large: 16; case .regular: 13; case .small: 11 } }
    var trailing: CGFloat { switch self { case .large: 20; case .regular: 16; case .small: 13 } }
    var plain: CGFloat { switch self { case .large: 20; case .regular: 16; case .small: 13 } }
    var gap: CGFloat { switch self { case .large: 8; case .regular: 7; case .small: 6 } }
}

/// Faixa de 1px de brilho no topo interno (inset 0 1px 0).
struct TopHighlight<S: Shape>: View {
    let shape: S
    let color: Color
    var body: some View {
        shape.fill(color)
            .mask(
                ZStack {
                    shape.fill(Color.black)
                    shape.fill(Color.black).offset(y: 1).blendMode(.destinationOut)
                }
                .compositingGroup()
            )
            .allowsHitTesting(false)
    }
}

struct PillBackground: View {
    let kind: PillKind
    @Environment(\.pal) private var pal

    var body: some View {
        switch kind {
        case .solid:
            ZStack {
                Capsule().fill(LinearGradient(
                    colors: pal.isDark ? [Color(hex: 0xFFFFFF), Color(hex: 0xD1D2D5)] : [Color(hex: 0x404145), Color(hex: 0x17181A)],
                    startPoint: .top, endPoint: .bottom))
                TopHighlight(shape: Capsule(), color: pal.isDark ? .white.opacity(0.95) : .white.opacity(0.24))
            }
            .overlay(Capsule().inset(by: -0.5).stroke(pal.isDark ? Color.white.opacity(0.55) : Color(hex: 0x0D0D0F), lineWidth: 1))
            .background(
                // brilho difuso 0 8px 20px -8px
                Capsule().fill(pal.isDark ? Color.white.opacity(0.16) : Color(hex: 0x1B1C1E, alpha: 0.40))
                    .padding(.horizontal, 6).padding(.vertical, 6)
                    .offset(y: 7).blur(radius: 7)
            )
            .shadow(color: .black.opacity(pal.isDark ? 0.30 : 0.18), radius: 1, y: 1)
        case .glass:
            ZStack {
                Capsule().fill(pal.isDark ? Color.white.opacity(0.05) : Color(hex: 0x1B1C1E, alpha: 0.045))
                TopHighlight(shape: Capsule(), color: pal.isDark ? .white.opacity(0.10) : .white.opacity(0.7))
                Capsule().strokeBorder(pal.isDark ? Color.white.opacity(0.09) : Color(hex: 0x1B1C1E, alpha: 0.10), lineWidth: 1)
            }
            .shadow(color: .black.opacity(pal.isDark ? 0.25 : 0.07), radius: 1, y: 1)
        }
    }
}

struct PillButton: View {
    let kind: PillKind
    var size: PillSize = .regular
    var icon: String? = nil
    var iconSize: CGFloat? = nil
    let title: String
    var fullWidth = false
    @Environment(\.pal) private var pal

    var textColor: Color {
        if kind == .solid { return pal.isDark ? Color(hex: 0x141517) : Color(hex: 0xFCFCFC) }
        return pal.ink
    }

    var body: some View {
        HStack(spacing: size.gap) {
            if let icon {
                Icon(name: icon, size: iconSize ?? (size == .large ? 17 : (size == .regular ? 15 : 14)), color: textColor)
            }
            Text(title).font(.inter(size.font, 500)).foregroundStyle(textColor)
        }
        .padding(.leading, icon == nil ? size.plain : size.leading)
        .padding(.trailing, icon == nil ? size.plain : size.trailing)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .frame(height: size.height)
        .background(PillBackground(kind: kind))
        .fixedSize(horizontal: !fullWidth, vertical: false)
    }
}

struct GlassCircle: View {
    let icon: String
    var iconSize: CGFloat = 17
    var diameter: CGFloat = 36
    @Environment(\.pal) private var pal
    var body: some View {
        Icon(name: icon, size: iconSize, color: pal.ink)
            .frame(width: diameter, height: diameter)
            .background(PillBackground(kind: .glass))
    }
}

// MARK: - Cartões, anéis

extension View {
    /// Cartão: superfície, borda de 1px interna, cantos 20, sombra leve.
    func card(_ pal: Palette, radius: CGFloat = 20) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(pal.surface)
                    .shadow(color: pal.cardShadow, radius: 1, y: 1)
            )
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(pal.line, lineWidth: 1))
    }

    /// Anel de 1px por fora (box-shadow 0 0 0 1px).
    func outerRing<S: InsettableShape>(_ shape: S, _ color: Color, width: CGFloat = 1) -> some View {
        overlay(shape.inset(by: -width / 2).stroke(color, lineWidth: width))
    }
}

// MARK: - Avatares e etiquetas

struct InitialsAvatar: View {
    let initials: String
    let bg: Color
    let fg: Color
    var size: CGFloat = 40
    var font: CGFloat = 14
    var body: some View {
        Text(initials)
            .font(.inter(font, 600))
            .foregroundStyle(fg)
            .frame(width: size, height: size)
            .background(Circle().fill(bg))
    }
}

struct LogoAvatar: View {
    let logo: String
    var logoSize: CGFloat = 20
    @Environment(\.pal) private var pal
    var body: some View {
        Logo(name: logo, size: logoSize)
            .frame(width: 40, height: 40)
            .background(Circle().fill(Color.white))
            .overlay(Circle().strokeBorder(pal.line, lineWidth: 1))
    }
}

struct AccountTag: View {
    let conta: Conta
    @Environment(\.pal) private var pal
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(conta.cor).frame(width: 6, height: 6)
            Text(conta.rawValue).font(.inter(11.5, 500)).foregroundStyle(pal.ink3)
        }
        .padding(.leading, 7).padding(.trailing, 8)
        .frame(height: 18)
        .background(Capsule().fill(pal.surface2))
    }
}

struct VerifiedBadge: View {
    @Environment(\.pal) private var pal
    var body: some View { Icon(name: "verified-rounded", size: 17, color: pal.blue) }
}
