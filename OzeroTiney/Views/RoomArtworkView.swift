import SwiftUI

struct RoomArtworkView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                ZStack {
                    roomBackdrop(t: t, size: geo.size)
                    roomInteractiveLayer(t: t, size: geo.size)
                }
                .clipped()
            }
        }
    }

    // MARK: - Animated Atmospheric Room Backdrop

    private func roomBackdrop(t: Double, size: CGSize) -> some View {
        Canvas { ctx, sz in
            let w = sz.width
            let h = sz.height

            switch store.currentRoom {
            case .study:
                drawVintageRoomBase(ctx: &ctx, w: w, h: h, wallTop: Color(hex: 0x18242C), wallBot: Color(hex: 0x10181F), wood: Color(hex: 0x261B14))
                drawRainyWindowArt(ctx: &ctx, w: w, h: h, t: t, wiped: store.windowWiped)
                drawWoodenDeskArt(ctx: &ctx, w: w, h: h, t: t)

            case .parlor:
                drawVintageRoomBase(ctx: &ctx, w: w, h: h, wallTop: Color(hex: 0x221A1C), wallBot: Color(hex: 0x140E12), wood: Color(hex: 0x2A1C16))
                drawFireplaceArt(ctx: &ctx, w: w, h: h, t: t, fireLit: store.fireLit)
                drawGrandfatherClockArt(ctx: &ctx, w: w, h: h, t: t, solved: store.isSolved("grandfather_clock"))
                drawPortraitFrameArt(ctx: &ctx, w: w, h: h)

            case .mirrorRoom:
                drawVintageRoomBase(ctx: &ctx, w: w, h: h, wallTop: Color(hex: 0x16202A), wallBot: Color(hex: 0x0D141C), wood: Color(hex: 0x201918))
                drawMirrorArt(ctx: &ctx, w: w, h: h, t: t, open: store.isSolved("mirror_ritual"), lit: store.mirrorCandleLit)
                drawClavichordArt(ctx: &ctx, w: w, h: h)

            case .hall:
                drawVintageRoomBase(ctx: &ctx, w: w, h: h, wallTop: Color(hex: 0x1B2226), wallBot: Color(hex: 0x101518), wood: Color(hex: 0x231B15))
                drawLakeGateArt(ctx: &ctx, w: w, h: h, cubesPlaced: store.gateCubesPlaced.count, open: store.unlockedRooms.contains(.lakePier))
                drawTowerHatchArt(ctx: &ctx, w: w, h: h, open: store.unlockedRooms.contains(.tower))

            case .cellar:
                drawStoneCellarBase(ctx: &ctx, w: w, h: h, t: t)
                drawAlchemyBackdrop(ctx: &ctx, w: w, h: h, t: t)

            case .tower:
                drawObservatoryDome(ctx: &ctx, w: w, h: h, t: t)

            case .mirrorRealm:
                drawMirrorRealmBase(ctx: &ctx, w: w, h: h, t: t)

            case .lakePier:
                drawLakePierBackdrop(ctx: &ctx, w: w, h: h, t: t)
            }

            // Atmospheric drifting dust motes & vintage vignette
            drawDustAndVignette(ctx: &ctx, w: w, h: h, t: t, eerie: store.currentRoom == .mirrorRealm)
        }
    }

    // MARK: - Interactive Hotspots per Room

    @ViewBuilder
    private func roomInteractiveLayer(t: Double, size: CGSize) -> some View {
        let w = size.width
        let h = size.height

        switch store.currentRoom {
        case .study:
            hotspotButton(id: "study_window", title: store.windowWiped ? "Вікно • Маяк" : "Запотіле вікно", icon: "rectangle.split.2x2", solved: store.windowWiped, x: w * 0.30, y: h * 0.28)
            hotspotButton(id: "study_radio", title: "Радіо «Хвиля»", icon: "radio.fill", solved: store.isSolved("radio_964") && store.isSolved("radio_1028"), x: w * 0.74, y: h * 0.31)
            hotspotButton(id: "study_caesar", title: "Шифратор Цезаря", icon: "circle.circle", solved: store.isSolved("caesar_wheel"), x: w * 0.73, y: h * 0.56)
            hotspotButton(id: "study_cloth", title: store.collectedEver.contains(.cloth) ? "Стіл і Лист" : "Ганчірка на столі", icon: "doc.text.fill", solved: store.collectedEver.contains(.cloth), x: w * 0.28, y: h * 0.56)
            hotspotButton(id: "study_drawer_top", title: "Верхня шухляда", icon: "archivebox.fill", solved: store.isSolved("desk_top"), x: w * 0.48, y: h * 0.72)

        case .parlor:
            hotspotButton(id: "parlor_portrait", title: "Портрет Воронських", icon: "person.3.fill", solved: store.isSolved("portrait_box"), x: w * 0.29, y: h * 0.25)
            hotspotButton(id: "parlor_clock", title: "Дідівський годинник", icon: "clock.fill", solved: store.isSolved("grandfather_clock"), x: w * 0.75, y: h * 0.42)
            hotspotButton(id: "parlor_box", title: "Скринька (3 цифри)", icon: "lock.fill", solved: store.isSolved("portrait_box"), x: w * 0.28, y: h * 0.49)
            hotspotButton(id: "parlor_fireplace", title: store.fireLit ? "Палаючий камін" : "Камін і попіл", icon: "flame.fill", solved: store.fireLit && store.ashCleared, x: w * 0.35, y: h * 0.72)

        case .mirrorRoom:
            hotspotButton(id: "mirror_glass", title: store.isSolved("mirror_ritual") ? "Увійти в Задзеркалля" : "Тріснуте дзеркало", icon: "rectangle.portrait.fill", solved: store.isSolved("mirror_ritual"), x: w * 0.32, y: h * 0.30)
            hotspotButton(id: "mirror_jars", title: "Вітрина 5 банок", icon: "square.grid.3x1.below.line.grid.1x2", solved: store.isSolved("jars_shelf"), x: w * 0.75, y: h * 0.28)
            hotspotButton(id: "mirror_clavichord", title: "Клавесин", icon: "pianokeys", solved: store.isSolved("clavichord"), x: w * 0.34, y: h * 0.67)
            hotspotButton(id: "mirror_cellar_door", title: store.unlockedRooms.contains(.cellar) ? "Спуститися в Підвал" : "Двері Підвалу", icon: "door.left.hand.closed", solved: store.unlockedRooms.contains(.cellar), x: w * 0.77, y: h * 0.64)

        case .hall:
            hotspotButton(id: "hall_tower_hatch", title: store.unlockedRooms.contains(.tower) ? "Піднятися у Вежу" : "Люк на Вежу", icon: "arrow.up.to.line.compact", solved: store.unlockedRooms.contains(.tower), x: w * 0.50, y: h * 0.16)
            hotspotButton(id: "hall_painting", title: "Картина Озера", icon: "circle.circle", solved: store.isSolved("concentric_painting"), x: w * 0.25, y: h * 0.42)
            hotspotButton(id: "hall_power", title: "Електрощиток", icon: "bolt.shield.fill", solved: store.isSolved("power_board"), x: w * 0.77, y: h * 0.42)
            hotspotButton(id: "hall_gate", title: store.unlockedRooms.contains(.lakePier) ? "Вийти до Озера" : "Шлюз (4 Куби)", icon: "cube.transparent.fill", solved: store.unlockedRooms.contains(.lakePier), x: w * 0.50, y: h * 0.68)

        case .cellar:
            hotspotButton(id: "cellar_jugs", title: "Колби 8 / 5 / 3 л", icon: "drop.fill", solved: store.isSolved("water_jugs"), x: w * 0.27, y: h * 0.28)
            hotspotButton(id: "cellar_scales", title: "Ваги Істини", icon: "scalemass.fill", solved: store.isSolved("truth_scales"), x: w * 0.74, y: h * 0.28)
            hotspotButton(id: "cellar_alchemy", title: "Алхімічний стіл", icon: "flask.fill", solved: store.isSolved("alchemy_all"), x: w * 0.30, y: h * 0.58)
            hotspotButton(id: "cellar_safe", title: "Рунічний сейф", icon: "square.grid.4x3.fill", solved: store.isSolved("runic_safe"), x: w * 0.75, y: h * 0.58)
            hotspotButton(id: "cellar_exit", title: "Нагору (Дзеркала)", icon: "arrow.up.circle.fill", solved: true, x: w * 0.50, y: h * 0.82)

        case .tower:
            hotspotButton(id: "tower_telescope", title: "Латунний телескоп", icon: "scope", solved: store.isSolved("telescope_blue") && store.isSolved("telescope_red"), x: w * 0.32, y: h * 0.32)
            hotspotButton(id: "tower_astrolabe", title: "Небесна Астролябія", icon: "sun.max.fill", solved: store.isSolved("astrolabe"), x: w * 0.73, y: h * 0.40)
            hotspotButton(id: "tower_raven", title: "Механічний Ворон", icon: "bird.fill", solved: store.isSolved("mechanical_raven"), x: w * 0.34, y: h * 0.64)
            hotspotButton(id: "tower_exit", title: "Спуститися в Хол", icon: "arrow.down.circle.fill", solved: true, x: w * 0.54, y: h * 0.83)

        case .mirrorRealm:
            hotspotButton(id: "realm_shadow", title: "Тінь Августа", icon: "eye.fill", solved: store.isSolved("shadow_trial"), x: w * 0.50, y: h * 0.30)
            hotspotButton(id: "realm_knight", title: "Шаховий вівтар", icon: "checkerboard.rectangle", solved: store.isSolved("knight_tour"), x: w * 0.50, y: h * 0.60)
            hotspotButton(id: "realm_exit", title: "Назад крізь дзеркало", icon: "arrow.uturn.backward.circle.fill", solved: true, x: w * 0.50, y: h * 0.83)

        case .lakePier:
            hotspotButton(id: "pier_monolith", title: "Моноліт Пам'яті", icon: "hexagon.fill", solved: store.endingReached != nil, x: w * 0.50, y: h * 0.48)
            hotspotButton(id: "pier_back", title: "Повернутися в Хол", icon: "arrow.uturn.left.circle.fill", solved: true, x: w * 0.50, y: h * 0.82)
        }
    }

    private func hotspotButton(id: String, title: String, icon: String, solved: Bool, x: CGFloat, y: CGFloat) -> some View {
        Button {
            store.tapHotspot(id)
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(solved ? Color(hex: 0x162922, opacity: 0.86) : Color(hex: 0x1B1714, opacity: 0.88))
                        .frame(width: 50, height: 50)
                    Circle()
                        .stroke(
                            solved ? Color(hex: 0x4ADE80, opacity: 0.65) : Color(hex: 0xE6B966, opacity: 0.78),
                            lineWidth: solved ? 1.4 : 1.8
                        )
                        .frame(width: 50, height: 50)
                        .shadow(color: solved ? Color(hex: 0x4ADE80, opacity: 0.35) : Color(hex: 0xF5B951, opacity: 0.42), radius: 9)

                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(solved ? Color(hex: 0x86EFAC) : Color(hex: 0xF5D08A))
                }

                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .foregroundColor(Color(hex: 0xF3E6CE))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(Color(hex: 0x0C1015, opacity: 0.84), in: Capsule())
                    .overlay(Capsule().stroke(Color(hex: 0xD8B474, opacity: 0.34), lineWidth: 0.8))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .position(x: x, y: y)
    }

    // MARK: - Canvas Painting Helpers

    private func drawVintageRoomBase(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, wallTop: Color, wallBot: Color, wood: Color) {
        let wallRect = CGRect(x: 0, y: 0, width: w, height: h * 0.74)
        ctx.fill(Path(wallRect), with: .linearGradient(Gradient(colors: [wallTop, wallBot]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.74)))

        // Subtle vintage vertical wallpaper stripes
        var x: CGFloat = 18
        while x < w {
            ctx.fill(Path(CGRect(x: x, y: 0, width: 2, height: h * 0.74)), with: .color(.white.opacity(0.025)))
            x += 28
        }

        // Wainscoting chair rail & wooden floor
        ctx.fill(Path(CGRect(x: 0, y: h * 0.72, width: w, height: 8)), with: .color(Color(hex: 0x423023)))
        let floorRect = CGRect(x: 0, y: h * 0.74, width: w, height: h * 0.26)
        ctx.fill(Path(floorRect), with: .linearGradient(Gradient(colors: [wood, Color(hex: 0x0D0907)]), startPoint: CGPoint(x: 0, y: h * 0.74), endPoint: CGPoint(x: 0, y: h)))
    }

    private func drawRainyWindowArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, wiped: Bool) {
        let rect = CGRect(x: w * 0.10, y: h * 0.11, width: w * 0.40, height: h * 0.32)
        // Night sky through window
        ctx.fill(Path(rect), with: .linearGradient(Gradient(colors: [Color(hex: 0x091624), Color(hex: 0x162C3C)]), startPoint: CGPoint(x: rect.midX, y: rect.minY), endPoint: CGPoint(x: rect.midX, y: rect.maxY)))

        // Lighthouse pulse cycle (3 - 1 - 4 - 2)
        let cycle = t.truncatingRemainder(dividingBy: 12.0)
        let isLit = lighthouseIsOn(cycle: cycle)
        let beaconPt = CGPoint(x: rect.minX + rect.width * 0.72, y: rect.minY + rect.height * 0.64)
        if isLit && wiped {
            let glow = CGRect(x: beaconPt.x - 28, y: beaconPt.y - 28, width: 56, height: 56)
            ctx.fill(Path(ellipseIn: glow), with: .color(Color(hex: 0xFCD34D, opacity: 0.42)))
            ctx.fill(Path(ellipseIn: CGRect(x: beaconPt.x - 6, y: beaconPt.y - 6, width: 12, height: 12)), with: .color(Color(hex: 0xFFFBEB)))
        }

        // Rain streaks
        for i in 0..<18 {
            let rx = rect.minX + CGFloat((i * 37) % Int(max(10, rect.width)))
            let ry = rect.minY + CGFloat((t * 140 + Double(i * 29)).truncatingRemainder(dividingBy: Double(max(10, rect.height))))
            var drop = Path()
            drop.move(to: CGPoint(x: rx, y: ry))
            drop.addLine(to: CGPoint(x: rx - 4, y: ry + 14))
            ctx.stroke(drop, with: .color(Color(hex: 0x93C5FD, opacity: 0.22)), lineWidth: 1)
        }

        // Fog overlay if not wiped
        if !wiped {
            ctx.fill(Path(rect), with: .color(Color(hex: 0x94A3B8, opacity: 0.48)))
        }

        // Window wooden frame & crossbars
        ctx.stroke(Path(rect), with: .color(Color(hex: 0x3A291F)), lineWidth: 6)
        var cross = Path()
        cross.move(to: CGPoint(x: rect.midX, y: rect.minY))
        cross.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        cross.move(to: CGPoint(x: rect.minX, y: rect.midY))
        cross.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        ctx.stroke(cross, with: .color(Color(hex: 0x3A291F)), lineWidth: 4)
    }

    private func drawWoodenDeskArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let desk = CGRect(x: w * 0.08, y: h * 0.56, width: w * 0.84, height: h * 0.28)
        ctx.fill(Path(roundedRect: desk, cornerRadius: 6), with: .color(Color(hex: 0x2F1F16)))
        ctx.stroke(Path(roundedRect: desk, cornerRadius: 6), with: .color(Color(hex: 0x543B2B)), lineWidth: 2)

        // Warm oil lamp flicker
        let flick = 0.85 + 0.15 * sin(t * 7.3)
        let lampGlow = CGRect(x: w * 0.14, y: h * 0.36, width: 130, height: 130)
        ctx.fill(Path(ellipseIn: lampGlow), with: .color(Color(hex: 0xF59E0B, opacity: 0.14 * flick)))
    }

    private func drawFireplaceArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, fireLit: Bool) {
        let mantel = CGRect(x: w * 0.10, y: h * 0.50, width: w * 0.50, height: h * 0.32)
        ctx.fill(Path(roundedRect: mantel, cornerRadius: 6), with: .color(Color(hex: 0x262124)))
        ctx.stroke(Path(roundedRect: mantel, cornerRadius: 6), with: .color(Color(hex: 0x4E4246)), lineWidth: 2.5)

        let hearth = CGRect(x: w * 0.17, y: h * 0.59, width: w * 0.36, height: h * 0.22)
        ctx.fill(Path(roundedRect: hearth, cornerRadius: 10), with: .color(Color(hex: 0x0A0809)))

        if fireLit {
            let sway = CGFloat(sin(t * 9.0) * 6.0)
            let glow = CGRect(x: hearth.midX - 75, y: hearth.midY - 65, width: 150, height: 130)
            ctx.fill(Path(ellipseIn: glow), with: .color(Color(hex: 0xF97316, opacity: 0.26)))
            var flame = Path()
            flame.move(to: CGPoint(x: hearth.midX - 24, y: hearth.maxY - 12))
            flame.addQuadCurve(to: CGPoint(x: hearth.midX + sway, y: hearth.minY + 18), control: CGPoint(x: hearth.midX - 26, y: hearth.midY))
            flame.addQuadCurve(to: CGPoint(x: hearth.midX + 24, y: hearth.maxY - 12), control: CGPoint(x: hearth.midX + 26, y: hearth.midY))
            flame.closeSubpath()
            ctx.fill(flame, with: .linearGradient(Gradient(colors: [Color(hex: 0xFEF08A), Color(hex: 0xEA580C)]), startPoint: CGPoint(x: hearth.midX, y: hearth.maxY), endPoint: CGPoint(x: hearth.midX, y: hearth.minY)))
        }
    }

    private func drawGrandfatherClockArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, solved: Bool) {
        let body = CGRect(x: w * 0.65, y: h * 0.14, width: w * 0.22, height: h * 0.66)
        ctx.fill(Path(roundedRect: body, cornerRadius: 10), with: .color(Color(hex: 0x2A1B14)))
        ctx.stroke(Path(roundedRect: body, cornerRadius: 10), with: .color(Color(hex: 0x6B4C35)), lineWidth: 2.5)

        let dial = CGRect(x: body.midX - 26, y: body.minY + 24, width: 52, height: 52)
        ctx.fill(Path(ellipseIn: dial), with: .color(Color(hex: 0xEFE4CC)))
        ctx.stroke(Path(ellipseIn: dial), with: .color(Color(hex: 0xB88948)), lineWidth: 3)

        // Pendulum
        let swing = solved ? CGFloat(sin(t * 2.8) * 0.24) : 0.0
        let pivot = CGPoint(x: body.midX, y: body.minY + 95)
        let bob = CGPoint(x: pivot.x + sin(swing) * 75, y: pivot.y + cos(swing) * 75)
        var rod = Path()
        rod.move(to: pivot)
        rod.addLine(to: bob)
        ctx.stroke(rod, with: .color(Color(hex: 0xD4A855)), lineWidth: 2.5)
        ctx.fill(Path(ellipseIn: CGRect(x: bob.x - 10, y: bob.y - 10, width: 20, height: 20)), with: .color(Color(hex: 0xEAB308)))
    }

    private func drawPortraitFrameArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let frame = CGRect(x: w * 0.12, y: h * 0.12, width: w * 0.34, height: h * 0.26)
        ctx.fill(Path(frame), with: .color(Color(hex: 0x171419)))
        ctx.stroke(Path(frame), with: .color(Color(hex: 0xA67C42)), lineWidth: 5)
    }

    private func drawMirrorArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, open: Bool, lit: Bool) {
        let frame = CGRect(x: w * 0.14, y: h * 0.12, width: w * 0.36, height: h * 0.38)
        let col1 = open ? Color(hex: 0x1D4ED8) : (lit ? Color(hex: 0x1E3A5F) : Color(hex: 0x1F2D3A))
        let col2 = open ? Color(hex: 0x0F172A) : Color(hex: 0x0E161E)
        ctx.fill(Path(roundedRect: frame, cornerRadius: 50), with: .linearGradient(Gradient(colors: [col1, col2]), startPoint: CGPoint(x: frame.midX, y: frame.minY), endPoint: CGPoint(x: frame.midX, y: frame.maxY)))
        ctx.stroke(Path(roundedRect: frame, cornerRadius: 50), with: .color(Color(hex: 0x9C7A4C)), lineWidth: 5)

        if open {
            let pulse = 0.25 + 0.15 * sin(t * 3.0)
            ctx.fill(Path(ellipseIn: frame.insetBy(dx: -10, dy: -10)), with: .color(Color(hex: 0x38BDF8, opacity: pulse)))
        }
    }

    private func drawClavichordArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let body = CGRect(x: w * 0.10, y: h * 0.58, width: w * 0.48, height: h * 0.22)
        ctx.fill(Path(roundedRect: body, cornerRadius: 6), with: .color(Color(hex: 0x261A14)))
        ctx.stroke(Path(roundedRect: body, cornerRadius: 6), with: .color(Color(hex: 0x573E2E)), lineWidth: 2)
        // Keys strip
        let keys = CGRect(x: body.minX + 12, y: body.minY + 14, width: body.width - 24, height: 18)
        ctx.fill(Path(keys), with: .color(Color(hex: 0xE7DEC8)))
    }

    private func drawLakeGateArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, cubesPlaced: Int, open: Bool) {
        let gate = CGRect(x: w * 0.30, y: h * 0.46, width: w * 0.40, height: h * 0.36)
        ctx.fill(Path(roundedRect: gate, cornerRadius: 20), with: .color(open ? Color(hex: 0x0C2233) : Color(hex: 0x1A1F24)))
        ctx.stroke(Path(roundedRect: gate, cornerRadius: 20), with: .color(Color(hex: 0x64748B)), lineWidth: 4)
        for i in 0..<4 {
            let cx = gate.minX + 24 + CGFloat(i) * ((gate.width - 48) / 3)
            let lit = i < cubesPlaced
            ctx.fill(Path(CGRect(x: cx - 7, y: gate.minY + 34, width: 14, height: 14)), with: .color(lit ? Color(hex: 0xF5B951) : Color(hex: 0x0B0E12)))
        }
    }

    private func drawTowerHatchArt(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, open: Bool) {
        let hatch = CGRect(x: w * 0.34, y: h * 0.08, width: w * 0.32, height: 22)
        ctx.fill(Path(roundedRect: hatch, cornerRadius: 4), with: .color(open ? Color(hex: 0x0B1522) : Color(hex: 0x342419)))
        ctx.stroke(Path(roundedRect: hatch, cornerRadius: 4), with: .color(Color(hex: 0x8A6743)), lineWidth: 2)
    }

    private func drawStoneCellarBase(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x10181A), Color(hex: 0x090D0F)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        let pulse = 0.14 + 0.05 * sin(t * 2.5)
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.38, width: 190, height: 190)), with: .color(Color(hex: 0x10B981, opacity: pulse)))
    }

    private func drawAlchemyBackdrop(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        let bench = CGRect(x: w * 0.06, y: h * 0.56, width: w * 0.88, height: h * 0.18)
        ctx.fill(Path(roundedRect: bench, cornerRadius: 8), with: .color(Color(hex: 0x1C1716)))
        ctx.stroke(Path(roundedRect: bench, cornerRadius: 8), with: .color(Color(hex: 0x3D3532)), lineWidth: 2)
    }

    private func drawObservatoryDome(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x070E1C), Color(hex: 0x14223B), Color(hex: 0x0C111A)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        // Twinkling dome slit stars
        for i in 0..<28 {
            let sx = CGFloat((i * 73) % Int(max(10, w)))
            let sy = CGFloat((i * 41) % Int(max(10, h * 0.52)))
            let alpha = 0.25 + 0.55 * abs(sin(t * 1.4 + Double(i)))
            ctx.fill(Path(ellipseIn: CGRect(x: sx, y: sy, width: 2.5, height: 2.5)), with: .color(.white.opacity(alpha)))
        }
        // Brass dome arch
        var arch = Path()
        arch.addArc(center: CGPoint(x: w * 0.5, y: h * 0.62), radius: w * 0.56, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        ctx.stroke(arch, with: .color(Color(hex: 0x8F6D3E, opacity: 0.45)), lineWidth: 5)
    }

    private func drawMirrorRealmBase(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x0A1026), Color(hex: 0x1E0B24), Color(hex: 0x07060F)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        let aura = 0.16 + 0.08 * sin(t * 2.2)
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.5 - 120, y: h * 0.16, width: 240, height: 240)), with: .color(Color(hex: 0x818CF8, opacity: aura)))
    }

    private func drawLakePierBackdrop(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double) {
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h * 0.52)), with: .linearGradient(Gradient(colors: [Color(hex: 0x07101C), Color(hex: 0x182C3C)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.52)))
        ctx.fill(Path(CGRect(x: 0, y: h * 0.52, width: w, height: h * 0.48)), with: .linearGradient(Gradient(colors: [Color(hex: 0x0D1D2A), Color(hex: 0x04070C)]), startPoint: CGPoint(x: 0, y: h * 0.52), endPoint: CGPoint(x: 0, y: h)))

        // Pale moon & water ripples
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.68, y: h * 0.11, width: 58, height: 58)), with: .color(Color(hex: 0xF5ECD6, opacity: 0.90)))
        for i in 0..<8 {
            let ry = h * 0.56 + CGFloat(i) * 26
            let sway = CGFloat(sin(t * 1.8 + Double(i)) * 10)
            ctx.fill(Path(CGRect(x: w * 0.68 + sway, y: ry, width: max(18, 56 - CGFloat(i) * 5), height: 3)), with: .color(Color(hex: 0xF5ECD6, opacity: 0.28 - Double(i) * 0.025)))
        }

        // Wooden pier planks in perspective
        var pier = Path()
        pier.move(to: CGPoint(x: w * 0.36, y: h * 0.58))
        pier.addLine(to: CGPoint(x: w * 0.64, y: h * 0.58))
        pier.addLine(to: CGPoint(x: w * 0.88, y: h))
        pier.addLine(to: CGPoint(x: w * 0.12, y: h))
        pier.closeSubpath()
        ctx.fill(pier, with: .color(Color(hex: 0x1F1814)))
    }

    private func drawDustAndVignette(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, eerie: Bool) {
        let moteColor = eerie ? Color(hex: 0xA5B4FC) : Color(hex: 0xFDE68A)
        for i in 0..<14 {
            let mx = (CGFloat(i * 67) + CGFloat(sin(t * 0.5 + Double(i)) * 22)).truncatingRemainder(dividingBy: max(10, w))
            let my = (CGFloat(i * 53) + CGFloat(t * 8.0)).truncatingRemainder(dividingBy: max(10, h))
            let a = 0.12 + 0.16 * abs(sin(t + Double(i)))
            ctx.fill(Path(ellipseIn: CGRect(x: abs(mx), y: my, width: 3, height: 3)), with: .color(moteColor.opacity(a)))
        }

        let vig = Gradient(colors: [.clear, Color.black.opacity(0.55)])
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .radialGradient(vig, center: CGPoint(x: w * 0.5, y: h * 0.48), startRadius: min(w, h) * 0.28, endRadius: max(w, h) * 0.72))
    }

    // Shared deterministic lighthouse flash rhythm: 3 - 1 - 4 - 2 over 12s cycle
    private func lighthouseIsOn(cycle: Double) -> Bool {
        let pulses: [(Double, Double)] = [
            // 3 flashes
            (0.4, 0.75), (1.0, 1.35), (1.6, 1.95),
            // 1 flash
            (3.4, 3.75),
            // 4 flashes
            (5.2, 5.55), (5.8, 6.15), (6.4, 6.75), (7.0, 7.35),
            // 2 flashes
            (9.0, 9.35), (9.6, 9.95)
        ]
        for (start, end) in pulses {
            if cycle >= start && cycle <= end { return true }
        }
        return false
    }
}
