import SwiftUI

struct RootView: View {
    var forcedScheme: ColorScheme? = nil
    var fakeTrafficLights = false
    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        let scheme = forcedScheme ?? systemScheme
        let pal = scheme == .dark ? Palette.dark : Palette.light
        InboxScreen(fakeTrafficLights: fakeTrafficLights)
            .environment(\.pal, pal)
            .environment(\.colorScheme, scheme)
            .frame(width: 1440, height: 900)
    }
}

struct InboxScreen: View {
    var fakeTrafficLights: Bool
    @Environment(\.pal) private var pal

    var body: some View {
        HStack(spacing: 0) {
            Rail()
                .frame(width: 64)
            Panel()
                .padding(.top, 10).padding(.trailing, 10).padding(.bottom, 10)
        }
        .frame(width: 1440, height: 900)
        .background(pal.win)
        .overlay(alignment: .topLeading) {
            if fakeTrafficLights {
                HStack(spacing: 7) {
                    Circle().fill(Color(hex: 0xFF5F57)).frame(width: 12, height: 12)
                    Circle().fill(Color(hex: 0xFEBC2E)).frame(width: 12, height: 12)
                    Circle().fill(Color(hex: 0x28C840)).frame(width: 12, height: 12)
                }
                .padding(.leading, 7).padding(.top, 16)
            }
        }
    }
}

// MARK: - Barra de ícones

struct Rail: View {
    @Environment(\.pal) private var pal

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 48)
            // logo
            Image(nsImage: Assets.nsImage(pal.isDark ? "quill-escuro.png" : "quill-claro.png", "logos") ?? NSImage())
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fill)
                .frame(width: 38 * 1.24, height: 38 * 1.24)
                .frame(width: 38, height: 38)
                .background(pal.logoTile)
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .outerRing(RoundedRectangle(cornerRadius: 11), pal.line)
            Color.clear.frame(height: 22)
            VStack(spacing: 6) {
                navItem("square-pen")
                navItem("inbox", active: true)
                navItem("star")
                navItem("send")
                navItem("file-text")
                navItem("archive")
                navItem("trash-2")
                Rectangle().fill(pal.line).frame(width: 22, height: 1).padding(.vertical, 8)
                navItem("calendar-days")
            }
            Spacer(minLength: 0)
            navItem("settings")
                .padding(.bottom, 18)
        }
    }

    @ViewBuilder
    func navItem(_ icon: String, active: Bool = false) -> some View {
        ZStack {
            if active {
                RoundedRectangle(cornerRadius: 11)
                    .fill(pal.surface)
                    .shadow(color: .black.opacity(pal.isDark ? 0.3 : 0.05), radius: 1, y: 1)
                    .outerRing(RoundedRectangle(cornerRadius: 11), pal.line)
            }
            Icon(name: icon, size: 19, color: active ? pal.ink : pal.ink3)
        }
        .frame(width: 40, height: 40)
        .overlay(alignment: .topTrailing) {
            if active {
                Circle().fill(pal.blue)
                    .frame(width: 8, height: 8)
                    .overlay(Circle().inset(by: -1).stroke(pal.surface, lineWidth: 2))
                    .offset(x: -7, y: 7)
            }
        }
    }
}

// MARK: - Painel

struct Panel: View {
    @Environment(\.pal) private var pal

    var body: some View {
        VStack(spacing: 0) {
            Header()
            ToolsRow()
            HStack(alignment: .top, spacing: 20) {
                VStack(spacing: 14) {
                    AccountsCard()
                    ListCard()
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .top)
                RightColumn()
                    .frame(width: 320)
            }
            .padding(.horizontal, 26)
            .frame(height: 878 - 64 - 72, alignment: .top)
        }
        .padding(1)
        .background(pal.panel)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(pal.line, lineWidth: 1))
    }
}

struct Header: View {
    @Environment(\.pal) private var pal

    var body: some View {
        HStack(spacing: 10) {
            Text("Caixa de entrada").font(.inter(20)).tracking(-0.2).foregroundStyle(pal.ink2)
            Circle().fill(pal.ink3.opacity(0.6)).frame(width: 4, height: 4).padding(.horizontal, 4)
            Text("1.284 e-mails").font(.inter(20)).tracking(-0.2).foregroundStyle(pal.ink)
            Spacer(minLength: 0)
            SearchPill()
            GlassCircle(icon: "refresh-cw")
            GlassCircle(icon: "bell")
            InitialsAvatar(initials: "GV", bg: pal.peachBg, fg: pal.peachFg, size: 34, font: 12)
                .overlay(Circle().inset(by: -2.5).stroke(pal.line, lineWidth: 1))
                .padding(.leading, 6)
        }
        .padding(.leading, 26).padding(.trailing, 22)
        .frame(height: 63)
        .overlay(alignment: .bottom) { Rectangle().fill(pal.line).frame(height: 1).offset(y: 1) }
        .padding(.bottom, 1)
    }
}

struct SearchPill: View {
    @Environment(\.pal) private var pal
    var body: some View {
        HStack(spacing: 9) {
            Icon(name: "search", size: 16, color: pal.ink3)
            Text("Buscar em todas as contas").font(.inter(13.5)).foregroundStyle(pal.ink3)
            Spacer(minLength: 0)
            Text("⌘ K")
                .font(.inter(11))
                .foregroundStyle(pal.ink3)
                .padding(.horizontal, 6)
                .frame(height: 19)
                .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(pal.line, lineWidth: 1))
        }
        .padding(.leading, 14).padding(.trailing, 10)
        .frame(width: 340, height: 36)
        .background(Capsule().fill(pal.surface))
        .outerRing(Capsule(), pal.line)
    }
}

// MARK: - Ferramentas (Escrever + abas)

struct ToolsRow: View {
    @Environment(\.pal) private var pal

    var body: some View {
        HStack(spacing: 6) {
            PillButton(kind: .solid, size: .large, icon: "square-pen", iconSize: 17, title: "Escrever")
            Rectangle().fill(pal.line).frame(width: 1, height: 24).padding(.horizontal, 8)
            tab("inbox", "Entrada", "48", active: true)
            tab("star", "Importantes", "6")
            tab("send", "Enviados", nil)
            tab("file-text", "Rascunhos", "2")
            tab("archive", "Arquivo", nil)
            tab("octagon-alert", "Spam", "3")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 16)
    }

    func tab(_ icon: String, _ title: String, _ count: String?, active: Bool = false) -> some View {
        HStack(spacing: 8) {
            Icon(name: icon, size: 17, color: active ? pal.ink : pal.ink2)
            Text(title).font(.inter(14, active ? 500 : 400)).foregroundStyle(active ? pal.ink : pal.ink2)
            if let count {
                Text(count).font(.inter(12, 500)).foregroundStyle(pal.ink3)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 36)
        .background(Capsule().fill(active ? pal.surface2 : .clear))
    }
}

// MARK: - Contas

struct AccountsCard: View {
    @Environment(\.pal) private var pal

    var body: some View {
        HStack(spacing: 4) {
            chip(nil, "Todas", "5 contas", "48", nil, active: true)
            chip("google-gmail", "Pessoal", "Gmail", "21", .pessoal)
            chip("google-gmail", "Moradah", "Gmail", "9", .moradah)
            chip("inchurch", "inchurch", "Workspace", "12", .inchurch)
            chip("microsoft-icon", "Outlook", "Microsoft", "4", .outlook)
            chip("icloud", "iCloud", "iCloud", "2", .icloud)
        }
        .padding(8)
        .card(pal)
    }

    func chip(_ logo: String?, _ name: String, _ sub: String, _ count: String, _ conta: Conta?, active: Bool = false) -> some View {
        HStack(spacing: 9) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(pal.logoTile)
                    .outerRing(RoundedRectangle(cornerRadius: 10), pal.line)
                if let logo {
                    Logo(name: logo, size: 17)
                } else {
                    Icon(name: "layers", size: 17, color: pal.isDark ? Color(hex: 0x56585D) : pal.ink2)
                }
            }
            .frame(width: 32, height: 32)
            .overlay(alignment: .bottomTrailing) {
                if let conta {
                    Circle().fill(conta.cor)
                        .padding(2)
                        .background(Circle().fill(pal.surface))
                        .frame(width: 11, height: 11)
                        .offset(x: 3, y: 3)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.inter(13.5, 600)).foregroundStyle(pal.ink)
                Text(sub).font(.inter(11.5)).foregroundStyle(pal.ink3)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(count)
                .font(.inter(12, 600))
                .foregroundStyle(active ? pal.panel : pal.ink2)
                .padding(.horizontal, 8)
                .frame(height: 16)
                .background(Capsule().fill(active ? pal.ink : pal.surface2))
        }
        .padding(.top, 7).padding(.bottom, 7).padding(.leading, 7).padding(.trailing, 9)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14).fill(active ? pal.surface2 : .clear))
    }
}

// MARK: - Lista

struct Mensagem: Identifiable {
    let id = UUID()
    enum Av { case initials(String, peach: Bool), logo(String) }
    let nome: String
    let avatar: Av
    var verificado = false
    let conta: Conta
    let data: String
    var naoLida = false
    var selecionada = false
    let assunto: String
    let previa: String
    var anexo: String? = nil
    var convite = false
}

let mensagens: [Mensagem] = [
    Mensagem(nome: "Mariana Costa", avatar: .initials("MC", peach: true), conta: .inchurch, data: "09:12", naoLida: true, selecionada: true,
             assunto: "Fechamento de outubro — números finais",
             previa: "Oi Gabriel, segue a planilha com os números de outubro já revisados. Ajustei as três igrejas que estavam com repasse duplicado e incluí a aba de comparação.",
             anexo: "fechamento-outubro.xlsx"),
    Mensagem(nome: "Nubank", avatar: .logo("nubank"), verificado: true, conta: .pessoal, data: "08:47", naoLida: true,
             assunto: "A fatura de novembro fechou",
             previa: "O valor da sua fatura é R$ 2.318,40, com vencimento no dia 24. Você pode pagar pelo app ou antecipar parcelas."),
    Mensagem(nome: "Google Agenda", avatar: .logo("google-calendar"), verificado: true, conta: .inchurch, data: "08:05", naoLida: true,
             assunto: "Convite: Planejamento Q1 — qui, 19 nov, 10:00",
             previa: "Rafael Lima convidou você para um evento · Sala Paulista e Google Meet", convite: true),
    Mensagem(nome: "Vercel", avatar: .logo("vercel-icon"), verificado: true, conta: .moradah, data: "Ontem",
             assunto: "Deploy pronto: moradah-web",
             previa: "Sua publicação em produção terminou em 41s. Domínio moradah.com.br, commit 8f2c1a “ajusta tela de leitura”."),
    Mensagem(nome: "Lucas Andrade", avatar: .initials("LA", peach: false), conta: .icloud, data: "Ontem",
             assunto: "Fotos do fim de semana em Campos",
             previa: "Separei as melhores e coloquei no álbum compartilhado. As do mirante ficaram muito boas!", anexo: "12 fotos"),
    Mensagem(nome: "Supabase", avatar: .logo("supabase-icon"), verificado: true, conta: .moradah, data: "15 nov",
             assunto: "Relatório de uso do projeto moradah-prod",
             previa: "Banco de dados em 38% do limite, 1,2 mil usuários ativos na semana e nenhum incidente."),
]

struct ListCard: View {
    @Environment(\.pal) private var pal

    var body: some View {
        VStack(spacing: 0) {
            listHeader
            Banner()
                .frame(height: 111)
                .overlay(alignment: .bottom) { Rectangle().fill(pal.line2).frame(height: 1).offset(y: 1) }
                .padding(.bottom, 1)
            ForEach(mensagens) { m in
                MessageRow(m: m)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .clipShape(RoundedRectangle(cornerRadius: 19))
        .padding(1)
        .card(pal)
        // a lista passa da borda do painel e é cortada, como se rolasse
    }

    var listHeader: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 5)
                .strokeBorder(pal.ink3.opacity(0.6), lineWidth: 1.5)
                .frame(width: 18, height: 18)
            Text("Entrada · todas as contas").font(.inter(14.5)).foregroundStyle(pal.ink2)
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                Text("Todas").font(.inter(12.5, 500)).foregroundStyle(pal.ink)
                    .padding(.horizontal, 12).frame(height: 23)
                    .background(Capsule().fill(pal.surface).shadow(color: .black.opacity(pal.isDark ? 0.35 : 0.08), radius: 1, y: 1))
                Text("Não lidas").font(.inter(12.5, 500)).foregroundStyle(pal.ink3)
                    .padding(.horizontal, 12).frame(height: 23)
            }
            .padding(3)
            .background(Capsule().fill(pal.surface2))
            Icon(name: "list-filter", size: 18, color: pal.ink2)
                .frame(width: 36, height: 36)
        }
        .padding(.leading, 22).padding(.trailing, 14)
        .frame(height: 60)
        .overlay(alignment: .bottom) { Rectangle().fill(pal.line2).frame(height: 1).offset(y: 1) }
        .padding(.bottom, 1)
    }
}

struct MessageRow: View {
    let m: Mensagem
    @Environment(\.pal) private var pal

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            avatar
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 7) {
                    Text(m.nome)
                        .font(.inter(15.5, m.naoLida ? 600 : 500))
                        .foregroundStyle(m.naoLida ? pal.ink : pal.ink2)
                    if m.verificado { VerifiedBadge().padding(.leading, -2) }
                    AccountTag(conta: m.conta).padding(.leading, 2)
                    Spacer(minLength: 0)
                    Text(m.data)
                        .font(.inter(13, m.naoLida ? 600 : 400))
                        .foregroundStyle(m.naoLida ? pal.ink : pal.ink3)
                }
                .frame(height: 22)
                Text(m.assunto)
                    .font(.inter(14, m.naoLida ? 500 : 400))
                    .foregroundStyle(m.naoLida ? pal.ink : pal.ink2)
                    .lineLimit(1)
                    .padding(.top, 1)
                Text(m.previa)
                    .font(.inter(13.5))
                    .foregroundStyle(pal.ink3)
                    .lineSpacing(13.5 * 1.45 - 13.5 * 1.2109)
                    .lineLimit(2)
                    .padding(.vertical, (13.5 * 1.45 - 13.5 * 1.2109) / 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 1)
                if let anexo = m.anexo {
                    HStack(spacing: 6) {
                        Icon(name: "paperclip", size: 13, color: pal.ink2)
                        Text(anexo).font(.inter(12)).foregroundStyle(pal.ink2)
                    }
                    .padding(.leading, 8).padding(.trailing, 10)
                    .frame(height: 23)
                    .overlay(Capsule().strokeBorder(pal.line, lineWidth: 1))
                    .padding(.top, 9)
                }
                if m.convite {
                    HStack(spacing: 8) {
                        PillButton(kind: .solid, size: .small, icon: "check", iconSize: 14, title: "Aceitar")
                        PillButton(kind: .glass, size: .small, title: "Talvez")
                        PillButton(kind: .glass, size: .small, title: "Recusar")
                    }
                    .padding(.top, 10)
                }
            }
        }
        .padding(.top, 16).padding(.bottom, 17.5).padding(.leading, 24).padding(.trailing, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(m.selecionada ? pal.selected : .clear)
        .overlay(alignment: .topLeading) {
            if m.naoLida {
                Circle().fill(pal.blue).frame(width: 7, height: 7).offset(x: 9, y: 33)
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(pal.line2).frame(height: 1).offset(y: 1) }
        .padding(.bottom, 1)
    }

    @ViewBuilder var avatar: some View {
        switch m.avatar {
        case .initials(let s, let peach):
            InitialsAvatar(initials: s, bg: peach ? pal.peachBg : pal.blueAvBg, fg: peach ? pal.peachFg : pal.blueAvFg)
        case .logo(let l):
            LogoAvatar(logo: l)
        }
    }
}

// MARK: - Coluna da direita

struct RightColumn: View {
    @Environment(\.pal) private var pal

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            TodayCard()
            InviteCard()
            HStack(spacing: 7) {
                Icon(name: "circle-check", size: 15, color: pal.sage)
                Text("Tudo sincronizado · há 1 min").font(.inter(12.5)).foregroundStyle(pal.ink3)
            }
            .padding(.leading, 6)
            .padding(.top, 4)
        }
    }
}

struct TodayCard: View {
    @Environment(\.pal) private var pal
    let dias = ["seg", "ter", "qua", "qui", "sex", "sáb", "dom"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hoje").font(.inter(20, 600)).foregroundStyle(pal.ink)
                    Text("Terça-feira, 17 de novembro").font(.inter(13)).foregroundStyle(pal.ink3)
                }
                Spacer(minLength: 0)
                GlassCircle(icon: "plus", iconSize: 17)
            }
            // semana
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 6) {
                        Text(dias[i]).font(.inter(11)).foregroundStyle(pal.ink3)
                        Text("\(16 + i)")
                            .font(.inter(13.5, 500))
                            .foregroundStyle(i == 1 ? pal.panel : pal.ink2)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(i == 1 ? pal.ink : .clear))
                            .overlay(alignment: .bottom) {
                                Circle().fill(i == 0 || i == 3 ? pal.blue : .clear).frame(width: 4, height: 4)
                                    .offset(y: 3)
                            }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 15).padding(.bottom, 4)
            // eventos
            VStack(spacing: 2) {
                evento("09:30", "Daily do time", .inchurch, "video", "Meet · 30 min", agora: true)
                evento("12:30", "Almoço com o Lucas", .icloud, "map-pin", "Mercado de Pinheiros")
                evento("15:00", "Gravar Reels do Moradah", .moradah, "clock", "Estúdio · 1h30")
            }
            .padding(.top, 9)
            PillButton(kind: .glass, size: .regular, icon: "calendar-days", iconSize: 15, title: "Abrir calendário", fullWidth: true)
                .padding(.top, 12)
        }
        .padding(19)
        .card(pal)
    }

    func evento(_ hora: String, _ titulo: String, _ conta: Conta, _ icon: String, _ meta: String, agora: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(hora).font(.inter(12.5)).monospacedDigit().foregroundStyle(pal.ink3)
                .frame(width: 40, alignment: .leading)
                .padding(.top, 2)
            RoundedRectangle(cornerRadius: 2).fill(conta.cor).frame(width: 3, height: 33)
            VStack(alignment: .leading, spacing: 1.5) {
                Text(titulo).font(.inter(14, 600)).foregroundStyle(pal.ink)
                HStack(spacing: 5) {
                    Icon(name: icon, size: 13, color: pal.ink3)
                    Text(meta).font(.inter(12)).foregroundStyle(pal.ink3)
                }
            }
            Spacer(minLength: 0)
            if agora {
                Text("em 10 min").font(.inter(11, 600)).foregroundStyle(pal.blue)
                    .padding(.horizontal, 8).frame(height: 18)
                    .background(Capsule().fill(pal.bluesoft))
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(agora ? pal.surface2 : .clear))
    }
}

struct InviteCard: View {
    @Environment(\.pal) private var pal

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 7) {
                Icon(name: "calendar-days", size: 14, color: pal.ink3)
                Text("CONVITE PENDENTE").font(.inter(11.5, 600)).tracking(11.5 * 0.05).foregroundStyle(pal.ink3)
            }
            Text("Planejamento Q1").font(.inter(16, 600)).foregroundStyle(pal.ink).padding(.top, 9)
            Text("Qui, 19 nov · 10:00 – 11:30 · Sala Paulista").font(.inter(13)).foregroundStyle(pal.ink2).padding(.top, 5)
            Text("De Rafael Lima · agenda inchurch").font(.inter(13)).foregroundStyle(pal.ink3).padding(.top, 2.5)
            HStack(spacing: 8) {
                PillButton(kind: .solid, size: .regular, icon: "check", iconSize: 15, title: "Aceitar")
                PillButton(kind: .glass, size: .regular, title: "Talvez")
                PillButton(kind: .glass, size: .regular, title: "Recusar")
            }
            .padding(.top, 14)
        }
        .padding(.vertical, 17).padding(.horizontal, 19)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(pal)
    }
}
