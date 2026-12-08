import SwiftUI

// MARK: - Shared Vintage Brass Modal Frame

struct MysteryModalShell<Content: View>: View {
    let title: String
    let subtitle: String
    @ObservedObject var store: MysteryGameStore
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.76)
                .ignoresSafeArea()
                .onTapGesture {
                    store.activePuzzle = nil
                }

            VStack(spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(subtitle.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1.6)
                            .foregroundColor(Color(hex: 0xD4A855))
                        Text(title)
                            .font(.system(size: 20, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5EBD6))
                    }
                    Spacer()
                    Button {
                        HapticFeedback.shared.tap()
                        store.activePuzzle = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: 0xE2C799))
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08), in: Circle())
                            .overlay(Circle().stroke(Color(hex: 0xD4A855, opacity: 0.35), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 12)

                Divider().background(Color(hex: 0xD4A855, opacity: 0.24))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        content
                    }
                    .padding(18)
                }
            }
            .frame(maxWidth: 380)
            .frame(maxHeight: 620)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0x171A20), Color(hex: 0x0E1015)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1.4)
            )
            .shadow(color: .black.opacity(0.72), radius: 30, x: 0, y: 14)
            .padding(.horizontal, 16)
        }
    }
}

struct VintageActionButton: View {
    let title: String
    var icon: String? = nil
    var accent: Color = Color(hex: 0xC89B54)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .serif))
            }
            .foregroundColor(Color(hex: 0xFAF3E3))
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(accent.opacity(0.24), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(accent.opacity(0.70), lineWidth: 1.2))
        }
    }
}

// MARK: - 1. Family Portrait Inspection

struct PortraitPuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "Сімейний портрет Воронських", subtitle: "Вітальня • Огляд", store: store) {
            VStack(spacing: 12) {
                // Detailed oil-painted Victorian family portrait with 3 ravens in painted window
                ZStack {
                    Canvas { ctx, size in
                        let w = size.width
                        let h = size.height

                        // Deep brooding chiaroscuro oil canvas backdrop
                        ctx.fill(
                            Path(CGRect(x: 0, y: 0, width: w, height: h)),
                            with: .linearGradient(
                                Gradient(colors: [Color(hex: 0x232024), Color(hex: 0x15141A), Color(hex: 0x0C0B0F)]),
                                startPoint: CGPoint(x: w * 0.35, y: 0),
                                endPoint: CGPoint(x: w * 0.5, y: h)
                            )
                        )

                        // Subtle crimson velvet drape on upper-left
                        var drape = Path()
                        drape.move(to: CGPoint(x: 0, y: 0))
                        drape.addLine(to: CGPoint(x: w * 0.36, y: 0))
                        drape.addQuadCurve(to: CGPoint(x: w * 0.08, y: h * 0.72), control: CGPoint(x: w * 0.22, y: h * 0.36))
                        drape.addLine(to: CGPoint(x: 0, y: h * 0.72))
                        drape.closeSubpath()
                        ctx.fill(drape, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x4A1A22, opacity: 0.75), Color(hex: 0x1E0A0E, opacity: 0.4)]),
                            startPoint: .zero,
                            endPoint: CGPoint(x: w * 0.3, y: h * 0.7)
                        ))

                        // Painted arched window on upper-right with stormy twilight & 3 flying black ravens
                        let winRect = CGRect(x: w * 0.67, y: h * 0.10, width: w * 0.25, height: h * 0.38)
                        var winPath = Path()
                        winPath.addRoundedRect(in: winRect, cornerSize: CGSize(width: 14, height: 14))
                        ctx.fill(winPath, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x7A9BB0), Color(hex: 0x3D586B), Color(hex: 0x1E303F)]),
                            startPoint: CGPoint(x: winRect.midX, y: winRect.minY),
                            endPoint: CGPoint(x: winRect.midX, y: winRect.maxY)
                        ))
                        // Distant lake line inside painted window
                        ctx.fill(
                            Path(CGRect(x: winRect.minX, y: winRect.maxY - 14, width: winRect.width, height: 14)),
                            with: .color(Color(hex: 0x12202B))
                        )
                        // 3 distinct black ravens flying outside the painted window
                        let birdCenters: [(CGFloat, CGFloat, CGFloat)] = [
                            (winRect.minX + winRect.width * 0.26, winRect.minY + winRect.height * 0.34, 8.5),
                            (winRect.minX + winRect.width * 0.54, winRect.minY + winRect.height * 0.23, 7.5),
                            (winRect.minX + winRect.width * 0.75, winRect.minY + winRect.height * 0.46, 9.0)
                        ]
                        for (bx, by, bs) in birdCenters {
                            var bird = Path()
                            bird.move(to: CGPoint(x: bx - bs, y: by + 2))
                            bird.addQuadCurve(to: CGPoint(x: bx, y: by), control: CGPoint(x: bx - bs * 0.45, y: by - bs * 0.62))
                            bird.addQuadCurve(to: CGPoint(x: bx + bs, y: by + 1.5), control: CGPoint(x: bx + bs * 0.45, y: by - bs * 0.62))
                            bird.addQuadCurve(to: CGPoint(x: bx, y: by + 2.8), control: CGPoint(x: bx + bs * 0.35, y: by - 1))
                            bird.addQuadCurve(to: CGPoint(x: bx - bs, y: by + 2), control: CGPoint(x: bx - bs * 0.35, y: by - 1))
                            ctx.fill(bird, with: .color(Color(hex: 0x090C10)))
                        }
                        // Window mullions & wood frame
                        ctx.stroke(winPath, with: .color(Color(hex: 0x4A3524)), lineWidth: 2.5)
                        var mullion = Path()
                        mullion.move(to: CGPoint(x: winRect.midX, y: winRect.minY))
                        mullion.addLine(to: CGPoint(x: winRect.midX, y: winRect.maxY))
                        mullion.move(to: CGPoint(x: winRect.minX, y: winRect.midY))
                        mullion.addLine(to: CGPoint(x: winRect.maxX, y: winRect.midY))
                        ctx.stroke(mullion, with: .color(Color(hex: 0x4A3524, opacity: 0.75)), lineWidth: 1.4)

                        // --- FIGURE 1: AUGUST VORON (Left, tall stern clockmaker with monocle & beard) ---
                        let ax = w * 0.23
                        let ay = h * 0.56
                        // Dark coat shoulders
                        var aCoat = Path()
                        aCoat.move(to: CGPoint(x: ax - 36, y: h * 0.96))
                        aCoat.addQuadCurve(to: CGPoint(x: ax - 24, y: ay + 6), control: CGPoint(x: ax - 34, y: ay + 24))
                        aCoat.addLine(to: CGPoint(x: ax + 24, y: ay + 6))
                        aCoat.addQuadCurve(to: CGPoint(x: ax + 36, y: h * 0.96), control: CGPoint(x: ax + 34, y: ay + 24))
                        aCoat.closeSubpath()
                        ctx.fill(aCoat, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x262933), Color(hex: 0x111319)]),
                            startPoint: CGPoint(x: ax, y: ay),
                            endPoint: CGPoint(x: ax, y: h)
                        ))
                        // Crisp white Victorian cravat
                        var cravat = Path()
                        cravat.move(to: CGPoint(x: ax - 8, y: ay + 6))
                        cravat.addLine(to: CGPoint(x: ax + 8, y: ay + 6))
                        cravat.addLine(to: CGPoint(x: ax, y: ay + 28))
                        cravat.closeSubpath()
                        ctx.fill(cravat, with: .color(Color(hex: 0xDFD5C2)))
                        // Head
                        ctx.fill(Path(ellipseIn: CGRect(x: ax - 16, y: ay - 38, width: 32, height: 42)), with: .color(Color(hex: 0xD7C1A6)))
                        // Silver-streaked swept hair
                        var aHair = Path()
                        aHair.addArc(center: CGPoint(x: ax, y: ay - 22), radius: 17, startAngle: .degrees(185), endAngle: .degrees(355), clockwise: false)
                        aHair.closeSubpath()
                        ctx.fill(aHair, with: .color(Color(hex: 0x5B5A5F)))
                        // Stern beard
                        var beard = Path()
                        beard.move(to: CGPoint(x: ax - 12, y: ay - 8))
                        beard.addQuadCurve(to: CGPoint(x: ax, y: ay + 8), control: CGPoint(x: ax - 10, y: ay + 5))
                        beard.addQuadCurve(to: CGPoint(x: ax + 12, y: ay - 8), control: CGPoint(x: ax + 10, y: ay + 5))
                        beard.closeSubpath()
                        ctx.fill(beard, with: .color(Color(hex: 0x3D3A3C)))
                        // Eyes & brass monocle
                        ctx.fill(Path(ellipseIn: CGRect(x: ax - 8, y: ay - 21, width: 4, height: 3)), with: .color(Color(hex: 0x161414)))
                        ctx.fill(Path(ellipseIn: CGRect(x: ax + 4, y: ay - 21, width: 4, height: 3)), with: .color(Color(hex: 0x161414)))
                        ctx.stroke(Path(ellipseIn: CGRect(x: ax + 1, y: ay - 25, width: 10, height: 10)), with: .color(Color(hex: 0xE2B963)), lineWidth: 1.3)
                        var chain = Path()
                        chain.move(to: CGPoint(x: ax + 11, y: ay - 20))
                        chain.addQuadCurve(to: CGPoint(x: ax + 16, y: ay + 18), control: CGPoint(x: ax + 20, y: ay - 2))
                        ctx.stroke(chain, with: .color(Color(hex: 0xC89B54, opacity: 0.7)), lineWidth: 0.9)

                        // --- FIGURE 2: OLENA VORON (Center, Victorian burgundy dress & brooch) ---
                        let ox = w * 0.50
                        let oy = h * 0.60
                        var oDress = Path()
                        oDress.move(to: CGPoint(x: ox - 34, y: h * 0.96))
                        oDress.addQuadCurve(to: CGPoint(x: ox - 20, y: oy + 6), control: CGPoint(x: ox - 28, y: oy + 24))
                        oDress.addLine(to: CGPoint(x: ox + 20, y: oy + 6))
                        oDress.addQuadCurve(to: CGPoint(x: ox + 34, y: h * 0.96), control: CGPoint(x: ox + 28, y: oy + 24))
                        oDress.closeSubpath()
                        ctx.fill(oDress, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x5B232D), Color(hex: 0x2A0F15)]),
                            startPoint: CGPoint(x: ox, y: oy),
                            endPoint: CGPoint(x: ox, y: h)
                        ))
                        // Lace collar & pearl brooch
                        ctx.fill(Path(ellipseIn: CGRect(x: ox - 10, y: oy + 4, width: 20, height: 11)), with: .color(Color(hex: 0xEADFCB)))
                        ctx.fill(Path(ellipseIn: CGRect(x: ox - 3.5, y: oy + 9, width: 7, height: 7)), with: .color(Color(hex: 0xF5D08A)))
                        // Hair bun & head
                        ctx.fill(Path(ellipseIn: CGRect(x: ox - 11, y: oy - 48, width: 22, height: 14)), with: .color(Color(hex: 0x261B18)))
                        ctx.fill(Path(ellipseIn: CGRect(x: ox - 15, y: oy - 36, width: 30, height: 39)), with: .color(Color(hex: 0xDECBB5)))
                        var oHair = Path()
                        oHair.addArc(center: CGPoint(x: ox, y: oy - 21), radius: 16, startAngle: .degrees(175), endAngle: .degrees(365), clockwise: false)
                        oHair.closeSubpath()
                        ctx.fill(oHair, with: .color(Color(hex: 0x261B18)))
                        ctx.fill(Path(ellipseIn: CGRect(x: ox - 7, y: oy - 19, width: 3.5, height: 3)), with: .color(Color(hex: 0x1A1616)))
                        ctx.fill(Path(ellipseIn: CGRect(x: ox + 3.5, y: oy - 19, width: 3.5, height: 3)), with: .color(Color(hex: 0x1A1616)))

                        // --- FIGURE 3: MARKO VORON (Right, young son in student jacket & bowtie) ---
                        let mx = w * 0.77
                        let my = h * 0.67
                        var mCoat = Path()
                        mCoat.move(to: CGPoint(x: mx - 28, y: h * 0.96))
                        mCoat.addQuadCurve(to: CGPoint(x: mx - 18, y: my + 5), control: CGPoint(x: mx - 24, y: my + 18))
                        mCoat.addLine(to: CGPoint(x: mx + 18, y: my + 5))
                        mCoat.addQuadCurve(to: CGPoint(x: mx + 28, y: h * 0.96), control: CGPoint(x: mx + 24, y: my + 18))
                        mCoat.closeSubpath()
                        ctx.fill(mCoat, with: .color(Color(hex: 0x212B36)))
                        // White collar & dark bowtie
                        ctx.fill(Path(CGRect(x: mx - 7, y: my + 4, width: 14, height: 10)), with: .color(Color(hex: 0xE5DCC8)))
                        ctx.fill(Path(CGRect(x: mx - 6, y: my + 8, width: 12, height: 4)), with: .color(Color(hex: 0x14171D)))
                        // Head & dark tousled hair
                        ctx.fill(Path(ellipseIn: CGRect(x: mx - 13, y: my - 31, width: 26, height: 34)), with: .color(Color(hex: 0xDFCBB2)))
                        var mHair = Path()
                        mHair.addArc(center: CGPoint(x: mx, y: my - 18), radius: 14.5, startAngle: .degrees(175), endAngle: .degrees(365), clockwise: false)
                        mHair.closeSubpath()
                        ctx.fill(mHair, with: .color(Color(hex: 0x1E1A18)))
                        ctx.fill(Path(ellipseIn: CGRect(x: mx - 6, y: my - 16, width: 3.2, height: 2.8)), with: .color(Color(hex: 0x141416)))
                        ctx.fill(Path(ellipseIn: CGRect(x: mx + 3, y: my - 16, width: 3.2, height: 2.8)), with: .color(Color(hex: 0x141416)))

                        // Subtle aged oil-painting patina vignette
                        ctx.fill(
                            Path(CGRect(x: 0, y: 0, width: w, height: h)),
                            with: .radialGradient(
                                Gradient(colors: [.clear, Color.black.opacity(0.42)]),
                                center: CGPoint(x: w * 0.5, y: h * 0.48),
                                startRadius: w * 0.25,
                                endRadius: w * 0.65
                            )
                        )
                    }
                    .frame(height: 196)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color(hex: 0xE2BA68), Color(hex: 0x8A6327), Color(hex: 0xD4A855)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 4.5
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(Color(hex: 0x3D2912), lineWidth: 1.2)
                            .padding(4)
                    )
                }

                // Nameplates bar directly below portrait
                HStack(spacing: 8) {
                    portraitPlaque(name: "Август", dates: "1868–1927")
                    portraitPlaque(name: "Олена", dates: "1874–1919")
                    portraitPlaque(name: "Марко", dates: "1901–1924")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("На бронзовій табличці внизу рами викарбувано:")
                        .font(.system(size: 12, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xD4A855))
                    Text("• Август Ворон (1868 – зник у 1927)\n• Олена Ворон (1874 – 1919)\n• Марко Ворон (1901 – 1924)\nЗа намальованим вікном над озером кружляють три чорні птахи.")
                        .font(.system(size: 13, weight: .medium, design: .serif))
                        .foregroundColor(Color(hex: 0xEDE2CC))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func portraitPlaque(name: String, dates: String) -> some View {
        VStack(spacing: 2) {
            Text(name)
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundColor(Color(hex: 0xF5EBD6))
            Text(dates)
                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: 0xD4A855))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color(hex: 0x1D1914), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0xB88A44, opacity: 0.45), lineWidth: 1))
    }
}

// MARK: - 2. Parlor 3-Dial Box (Code: 7 - 5 - 3)

struct PortraitBoxPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var d1 = 0
    @State private var d2 = 0
    @State private var d3 = 0

    var body: some View {
        MysteryModalShell(title: "Скринька на карнизі", subtitle: "Замок із 3 барабанами", store: store) {
            if store.isSolved("portrait_box") {
                solvedBadge("Скринька відчинена. Ти вже забрав Кочергу та Латунну шестерню.")
            } else {
                Text("Знайди три цифри на сімейному портреті за підказками зі Щоденника I.")
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                HStack(spacing: 14) {
                    digitSpinner(value: $d1)
                    digitSpinner(value: $d2)
                    digitSpinner(value: $d3)
                }
                .padding(.vertical, 8)

                VintageActionButton(title: "Відкрити скриньку", icon: "lock.open.fill") {
                    if d1 == 7 && d2 == 5 && d3 == 3 {
                        store.markSolved("portrait_box")
                        store.collectItem(.poker, message: "Скринька клацнула! Всередині Залізна кочерга та Латунна шестерня (18 зубців).")
                        store.collectItem(.gearBrass, message: "Отримано Кочергу та Латунну шестерню (18 зубців)!")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Замок не піддається. Перевір дати й птахів на портреті.")
                    }
                }
            }
        }
    }
}

// MARK: - 3. Fireplace (Poker on Ash + Matches on Logs)

struct FireplacePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "Камін у Вітальні", subtitle: "Попіл і вогнище", store: store) {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate

                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height

                    // Soot-darkened firebrick hearth chamber
                    ctx.fill(
                        Path(CGRect(x: 0, y: 0, width: w, height: h)),
                        with: .linearGradient(
                            Gradient(colors: [
                                Color(hex: store.fireLit ? 0x2B1108 : 0x161416),
                                Color(hex: store.fireLit ? 0x451B0A : 0x221E20),
                                Color(hex: 0x110E0E)
                            ]),
                            startPoint: CGPoint(x: w * 0.5, y: 0),
                            endPoint: CGPoint(x: w * 0.5, y: h)
                        )
                    )

                    // Brick courses along back wall
                    let brickRows = 7
                    let rowH = (h * 0.78) / CGFloat(brickRows)
                    for r in 0..<brickRows {
                        let y = CGFloat(r) * rowH
                        let offset: CGFloat = (r % 2 == 0) ? 0 : 22
                        for c in -1..<8 {
                            let bx = CGFloat(c) * 48 + offset
                            let rect = CGRect(x: bx + 2, y: y + 2, width: 44, height: rowH - 3)
                            let tint = store.fireLit ? Color(hex: 0x4E2618, opacity: 0.45) : Color(hex: 0x2C2626, opacity: 0.52)
                            ctx.fill(Path(rect), with: .color(tint))
                        }
                    }

                    // Cast-iron arched fireback shadow
                    let backRect = CGRect(x: w * 0.24, y: h * 0.14, width: w * 0.52, height: h * 0.64)
                    var arch = Path()
                    arch.addRoundedRect(in: backRect, cornerSize: CGSize(width: 48, height: 48))
                    ctx.fill(arch, with: .color(Color.black.opacity(0.45)))
                    ctx.stroke(arch, with: .color(Color(hex: 0x52453B, opacity: 0.45)), lineWidth: 1.8)

                    // Stone hearth floor
                    var floor = Path()
                    floor.move(to: CGPoint(x: 0, y: h * 0.76))
                    floor.addLine(to: CGPoint(x: w, y: h * 0.76))
                    floor.addLine(to: CGPoint(x: w, y: h))
                    floor.addLine(to: CGPoint(x: 0, y: h))
                    floor.closeSubpath()
                    ctx.fill(floor, with: .color(Color(hex: 0x282321)))

                    // Cast-iron grate legs
                    ctx.fill(Path(CGRect(x: w * 0.26, y: h * 0.66, width: w * 0.48, height: 6)), with: .color(Color(hex: 0x1A1819)))
                    ctx.fill(Path(CGRect(x: w * 0.28, y: h * 0.66, width: 6, height: 18)), with: .color(Color(hex: 0x1A1819)))
                    ctx.fill(Path(CGRect(x: w * 0.68, y: h * 0.66, width: 6, height: 18)), with: .color(Color(hex: 0x1A1819)))

                    // Stacked split oak logs
                    let log1 = CGRect(x: w * 0.28, y: h * 0.57, width: w * 0.42, height: 14)
                    ctx.fill(Path(roundedRect: log1, cornerRadius: 6), with: .color(Color(hex: 0x4A2E1B)))
                    let log2 = CGRect(x: w * 0.32, y: h * 0.50, width: w * 0.36, height: 12)
                    ctx.fill(Path(roundedRect: log2, cornerRadius: 5), with: .color(Color(hex: 0x5B3A23)))
                    let log3 = CGRect(x: w * 0.38, y: h * 0.45, width: w * 0.24, height: 10)
                    ctx.fill(Path(roundedRect: log3, cornerRadius: 4), with: .color(Color(hex: 0x3D2516)))

                    // Ash heap underneath grate
                    var ashPath = Path()
                    if !store.ashCleared {
                        ashPath.move(to: CGPoint(x: w * 0.16, y: h * 0.90))
                        ashPath.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.90), control: CGPoint(x: w * 0.50, y: h * 0.64))
                        ashPath.closeSubpath()
                        ctx.fill(ashPath, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x7A7E85), Color(hex: 0x45474D)]),
                            startPoint: CGPoint(x: w * 0.5, y: h * 0.68),
                            endPoint: CGPoint(x: w * 0.5, y: h * 0.92)
                        ))
                        // Subtle gleaming copper plate & charred sheet peeking out of the ash!
                        let glint = CGFloat(0.65 + 0.35 * sin(t * 3.5))
                        var plate = Path()
                        plate.move(to: CGPoint(x: w * 0.55, y: h * 0.80))
                        plate.addLine(to: CGPoint(x: w * 0.64, y: h * 0.77))
                        plate.addLine(to: CGPoint(x: w * 0.66, y: h * 0.84))
                        plate.addLine(to: CGPoint(x: w * 0.57, y: h * 0.86))
                        plate.closeSubpath()
                        ctx.fill(plate, with: .color(Color(hex: 0xD4A255, opacity: Double(glint))))
                        // Charred paper corner
                        var paper = Path()
                        paper.move(to: CGPoint(x: w * 0.34, y: h * 0.84))
                        paper.addLine(to: CGPoint(x: w * 0.43, y: h * 0.78))
                        paper.addLine(to: CGPoint(x: w * 0.45, y: h * 0.86))
                        paper.closeSubpath()
                        ctx.fill(paper, with: .color(Color(hex: 0xD9C8A6, opacity: 0.78)))
                    } else {
                        // Swept-flat sparse ash floor
                        ashPath.addEllipse(in: CGRect(x: w * 0.22, y: h * 0.80, width: w * 0.56, height: 18))
                        ctx.fill(ashPath, with: .color(Color(hex: 0x4E5157, opacity: 0.55)))
                    }

                    // Roaring animated hearth flames when lit
                    if store.fireLit {
                        let flick1 = CGFloat(sin(t * 9.5) * 6.0)
                        let flick2 = CGFloat(cos(t * 12.2) * 5.0)

                        // Warm radial glow
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.08, width: w * 0.72, height: h * 0.72)),
                            with: .radialGradient(
                                Gradient(colors: [Color(hex: 0xF97316, opacity: 0.48), Color(hex: 0xEA580C, opacity: 0.14), .clear]),
                                center: CGPoint(x: w * 0.5, y: h * 0.50),
                                startRadius: 6,
                                endRadius: w * 0.38
                            )
                        )

                        // Outer crimson-orange flame tongues
                        for (ox, scaleH, phase) in [(-24.0 as CGFloat, 0.72 as CGFloat, 0.0), (0.0 as CGFloat, 1.0 as CGFloat, 1.3), (24.0 as CGFloat, 0.78 as CGFloat, 2.6)] {
                            let sway = CGFloat(sin(t * 8.5 + phase) * 6.0)
                            let tipY = h * 0.58 - (h * 0.42 * scaleH) + flick1 * 0.4
                            var flame = Path()
                            flame.move(to: CGPoint(x: w * 0.5 + ox - 20 * scaleH, y: h * 0.60))
                            flame.addQuadCurve(
                                to: CGPoint(x: w * 0.5 + ox + sway, y: tipY),
                                control: CGPoint(x: w * 0.5 + ox - 24 * scaleH, y: h * 0.42)
                            )
                            flame.addQuadCurve(
                                to: CGPoint(x: w * 0.5 + ox + 20 * scaleH, y: h * 0.60),
                                control: CGPoint(x: w * 0.5 + ox + 24 * scaleH, y: h * 0.42)
                            )
                            flame.closeSubpath()
                            ctx.fill(flame, with: .linearGradient(
                                Gradient(colors: [Color(hex: 0xFDE047), Color(hex: 0xFB923C), Color(hex: 0xDC2626)]),
                                startPoint: CGPoint(x: w * 0.5 + ox, y: h * 0.58),
                                endPoint: CGPoint(x: w * 0.5 + ox, y: tipY)
                            ))
                        }

                        // Bright golden core
                        var core = Path()
                        core.move(to: CGPoint(x: w * 0.5 - 16, y: h * 0.60))
                        core.addQuadCurve(to: CGPoint(x: w * 0.5 + flick2 * 0.5, y: h * 0.32), control: CGPoint(x: w * 0.5 - 14, y: h * 0.44))
                        core.addQuadCurve(to: CGPoint(x: w * 0.5 + 16, y: h * 0.60), control: CGPoint(x: w * 0.5 + 14, y: h * 0.44))
                        core.closeSubpath()
                        ctx.fill(core, with: .color(Color(hex: 0xFEF9C3, opacity: 0.92)))

                        // Rising glowing embers
                        for i in 0..<8 {
                            let progress = (t * 0.65 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1.0)
                            let ex = w * 0.5 + CGFloat(sin(Double(i) * 2.1 + t * 3.0) * 44.0)
                            let ey = h * 0.58 - CGFloat(progress) * h * 0.50
                            let alpha = 1.0 - progress
                            ctx.fill(Path(ellipseIn: CGRect(x: ex, y: ey, width: 3.2, height: 3.2)), with: .color(Color(hex: 0xFDE047, opacity: alpha)))
                        }
                    }
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(hex: 0x6B4C35), lineWidth: 2.5)
                )
            }

            Text(statusText)
                .font(.system(size: 13, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xE5D7BC))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 6)

            if !store.ashCleared {
                VintageActionButton(title: store.inventory.contains(.poker) ? "Розворушити попіл Кочергою" : "Потрібна Залізна кочерга", icon: "line.diagonal") {
                    if store.inventory.contains(.poker) {
                        store.ashCleared = true
                        store.consumeItem(.poker)
                        store.collectItem(.sheetPart1, message: "У попелі знайдено обпалений шматок партитури та мідну табличку шифру!")
                        store.unlockNote("note_caesar")
                        store.markSolved("fireplace_ash")
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Попіл занадто глибокий і гострий — голими руками не розгребти.")
                    }
                }
            }

            if !store.fireLit {
                VintageActionButton(title: store.inventory.contains(.matches) ? "Запалити дрова Сірниками" : "Потрібні Сірники", icon: "flame.fill", accent: Color(hex: 0xF97316)) {
                    if store.inventory.contains(.matches) {
                        store.fireLit = true
                        AudioAtmosphere.shared.playFire()
                        store.collectItem(.radioKnob, message: "Полум'я спалахнуло! З димоходу випала Ручка радіо, а внизу залишився чистий Попіл.")
                        store.collectItem(.ash, message: "Отримано Ручку радіо та Камінний попіл!")
                        store.markSolved("fireplace_fire")
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Немає чим запалити дрова.")
                    }
                }
            }
        }
    }

    private var statusText: String {
        if store.ashCleared && store.fireLit {
            return "У каміні тепло палахкотить вогонь. Усе цінне ти вже дістав."
        } else if store.ashCleared {
            return "Попіл розчищено. Під дровами сухий хмиз — варто запалити вогонь."
        } else {
            return "Під товстим шаром холодного попелу поблискує мідна табличка й обгорілий папір."
        }
    }
}

// MARK: - 4. Fogged Window & Blinking Lighthouse (3 - 1 - 4 - 2)

struct WindowLighthousePuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var wipeStrokes: [CGPoint] = []
    @State private var wipedCells: Set<Int> = []
    @State private var noClothWarned: Bool = false

    private let gridCols = 6
    private let gridRows = 4
    private let requiredCells = 13 // ~55% cleared reveals the whole crisp panorama

    private var wipePercent: Int {
        min(100, Int((Double(wipedCells.count) / Double(requiredCells)) * 100.0))
    }

    var body: some View {
        MysteryModalShell(title: "Вікно на Чорне Озеро", subtitle: "Вигляд на далекий маяк", store: store) {
            TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                let cycle = now.truncatingRemainder(dividingBy: 12.0)
                let lit = isBeaconLit(cycle: cycle)
                let groupIdx = currentGroup(cycle: cycle)

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height

                    ZStack {
                        // LAYER 1: Painted nocturnal Black Lake & Lighthouse Panorama (always live behind the glass!)
                        Canvas { ctx, size in
                            let cw = size.width
                            let ch = size.height

                            // Stormy indigo night sky gradient
                            ctx.fill(
                                Path(CGRect(x: 0, y: 0, width: cw, height: ch * 0.62)),
                                with: .linearGradient(
                                    Gradient(colors: [Color(hex: 0x050C17), Color(hex: 0x0F2234), Color(hex: 0x1E384D)]),
                                    startPoint: CGPoint(x: cw * 0.5, y: 0),
                                    endPoint: CGPoint(x: cw * 0.5, y: ch * 0.62)
                                )
                            )

                            // Pale moon & cloudy halo (upper-left)
                            let moonCenter = CGPoint(x: cw * 0.24, y: ch * 0.22)
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: moonCenter.x - 42, y: moonCenter.y - 42, width: 84, height: 84)),
                                with: .radialGradient(
                                    Gradient(colors: [Color(hex: 0xCBD5E1, opacity: 0.34), .clear]),
                                    center: moonCenter,
                                    startRadius: 8,
                                    endRadius: 42
                                )
                            )
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: moonCenter.x - 13, y: moonCenter.y - 13, width: 26, height: 26)),
                                with: .color(Color(hex: 0xE2E8F0, opacity: 0.88))
                            )

                            // Drifting nocturnal clouds
                            let drift = CGFloat((now * 4.0).truncatingRemainder(dividingBy: Double(cw + 120))) - 60
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: drift - 40, y: ch * 0.14, width: 110, height: 22)),
                                with: .color(Color(hex: 0x1E2F40, opacity: 0.55))
                            )
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: cw - drift * 0.7 - 20, y: ch * 0.26, width: 130, height: 26)),
                                with: .color(Color(hex: 0x152536, opacity: 0.52))
                            )

                            // Distant mountain ridge
                            var ridge = Path()
                            ridge.move(to: CGPoint(x: 0, y: ch * 0.60))
                            ridge.addLine(to: CGPoint(x: cw * 0.18, y: ch * 0.50))
                            ridge.addLine(to: CGPoint(x: cw * 0.42, y: ch * 0.56))
                            ridge.addLine(to: CGPoint(x: cw * 0.68, y: ch * 0.47))
                            ridge.addLine(to: CGPoint(x: cw, y: ch * 0.54))
                            ridge.addLine(to: CGPoint(x: cw, y: ch * 0.62))
                            ridge.addLine(to: CGPoint(x: 0, y: ch * 0.62))
                            ridge.closeSubpath()
                            ctx.fill(ridge, with: .color(Color(hex: 0x0B1520)))

                            // Black Lake surface
                            ctx.fill(
                                Path(CGRect(x: 0, y: ch * 0.59, width: cw, height: ch * 0.41)),
                                with: .linearGradient(
                                    Gradient(colors: [Color(hex: 0x091623), Color(hex: 0x06101B), Color(hex: 0x03080E)]),
                                    startPoint: CGPoint(x: cw * 0.5, y: ch * 0.59),
                                    endPoint: CGPoint(x: cw * 0.5, y: ch)
                                )
                            )

                            // Shimmering silver moon reflections on water
                            for i in 0..<7 {
                                let wy = ch * 0.64 + CGFloat(i) * 11.0
                                let sway = CGFloat(sin(now * 2.2 + Double(i)) * 4.0)
                                let rw = max(12, 34 - CGFloat(i) * 3.0)
                                ctx.fill(
                                    Path(roundedRect: CGRect(x: moonCenter.x - rw * 0.5 + sway, y: wy, width: rw, height: 2.2), cornerRadius: 1.5),
                                    with: .color(Color(hex: 0xCBD5E1, opacity: 0.24 - Double(i) * 0.02))
                                )
                            }

                            // Dark Island & Pine Silhouettes (right-center)
                            let ix = cw * 0.66
                            let iy = ch * 0.60
                            var island = Path()
                            island.move(to: CGPoint(x: ix - 56, y: iy + 3))
                            island.addQuadCurve(to: CGPoint(x: ix + 56, y: iy + 3), control: CGPoint(x: ix, y: iy - 22))
                            island.closeSubpath()
                            ctx.fill(island, with: .color(Color(hex: 0x070E14)))

                            // Pine trees on island
                            for (dx, treeH) in [(-34.0 as CGFloat, 18.0 as CGFloat), (-22.0, 24.0), (22.0, 22.0), (34.0, 16.0)] {
                                var pine = Path()
                                pine.move(to: CGPoint(x: ix + dx, y: iy - 6 - treeH))
                                pine.addLine(to: CGPoint(x: ix + dx - 7, y: iy - 4))
                                pine.addLine(to: CGPoint(x: ix + dx + 7, y: iy - 4))
                                pine.closeSubpath()
                                ctx.fill(pine, with: .color(Color(hex: 0x050A0F)))
                            }

                            // Stone Lighthouse Tower on Island
                            let towerX = ix
                            let towerBaseY = iy - 6
                            let lanternY = towerBaseY - 46
                            var tower = Path()
                            tower.move(to: CGPoint(x: towerX - 9, y: towerBaseY))
                            tower.addLine(to: CGPoint(x: towerX - 6, y: lanternY + 6))
                            tower.addLine(to: CGPoint(x: towerX + 6, y: lanternY + 6))
                            tower.addLine(to: CGPoint(x: towerX + 9, y: towerBaseY))
                            tower.closeSubpath()
                            ctx.fill(tower, with: .color(Color(hex: 0x1E293B)))
                            ctx.fill(Path(CGRect(x: towerX - 7.5, y: lanternY + 4, width: 15, height: 3)), with: .color(Color(hex: 0x334155)))
                            // Cupola roof
                            var roof = Path()
                            roof.move(to: CGPoint(x: towerX - 7, y: lanternY - 5))
                            roof.addLine(to: CGPoint(x: towerX, y: lanternY - 12))
                            roof.addLine(to: CGPoint(x: towerX + 7, y: lanternY - 5))
                            roof.closeSubpath()
                            ctx.fill(roof, with: .color(Color(hex: 0x0F172A)))

                            // Volumetric Golden Lighthouse Beam when LIT (3-1-4-2 cadence!)
                            let lanternPos = CGPoint(x: towerX, y: lanternY)
                            if lit {
                                // Sweeping volumetric light cone across the lake
                                var beamLeft = Path()
                                beamLeft.move(to: lanternPos)
                                beamLeft.addLine(to: CGPoint(x: cw * 0.04, y: lanternY - 26))
                                beamLeft.addLine(to: CGPoint(x: cw * 0.04, y: lanternY + 34))
                                beamLeft.closeSubpath()
                                ctx.fill(beamLeft, with: .linearGradient(
                                    Gradient(colors: [Color(hex: 0xFEF08A, opacity: 0.55), Color(hex: 0xF59E0B, opacity: 0.06)]),
                                    startPoint: lanternPos,
                                    endPoint: CGPoint(x: cw * 0.08, y: lanternY)
                                ))

                                var beamRight = Path()
                                beamRight.move(to: lanternPos)
                                beamRight.addLine(to: CGPoint(x: cw, y: lanternY - 18))
                                beamRight.addLine(to: CGPoint(x: cw, y: lanternY + 22))
                                beamRight.closeSubpath()
                                ctx.fill(beamRight, with: .linearGradient(
                                    Gradient(colors: [Color(hex: 0xFEF08A, opacity: 0.45), Color(hex: 0xF59E0B, opacity: 0.04)]),
                                    startPoint: lanternPos,
                                    endPoint: CGPoint(x: cw, y: lanternY)
                                ))

                                // Halo burst & incandescent lantern core
                                ctx.fill(
                                    Path(ellipseIn: CGRect(x: towerX - 38, y: lanternY - 38, width: 76, height: 76)),
                                    with: .radialGradient(
                                        Gradient(colors: [Color(hex: 0xFEF9C3, opacity: 0.85), Color(hex: 0xF59E0B, opacity: 0.25), .clear]),
                                        center: lanternPos,
                                        startRadius: 3,
                                        endRadius: 38
                                    )
                                )
                                ctx.fill(Path(ellipseIn: CGRect(x: towerX - 6, y: lanternY - 6, width: 12, height: 12)), with: .color(Color(hex: 0xFFFBEB)))

                                // Golden reflection streak shimmering on lake water beneath lighthouse
                                for i in 0..<8 {
                                    let ry = iy + 6 + CGFloat(i) * 10.5
                                    let rw = max(10, 32 - CGFloat(i) * 2.5)
                                    let jitter = CGFloat(cos(now * 6.0 + Double(i)) * 3.0)
                                    ctx.fill(
                                        Path(roundedRect: CGRect(x: towerX - rw * 0.5 + jitter, y: ry, width: rw, height: 2.8), cornerRadius: 1.5),
                                        with: .color(Color(hex: 0xFDE047, opacity: 0.62 - Double(i) * 0.06))
                                    )
                                }
                            } else {
                                // Dim unlit glass lantern room
                                ctx.fill(Path(ellipseIn: CGRect(x: towerX - 4, y: lanternY - 4, width: 8, height: 8)), with: .color(Color(hex: 0x64748B, opacity: 0.45)))
                            }

                            // Falling rain streaks outside the glass
                            for i in 0..<24 {
                                let seed = Double(i) * 47.3
                                let rx = CGFloat((seed * 13.7).truncatingRemainder(dividingBy: Double(cw)))
                                let ry = CGFloat(((now * 145.0 + seed * 19.0).truncatingRemainder(dividingBy: Double(ch + 20)))) - 10
                                var drop = Path()
                                drop.move(to: CGPoint(x: rx, y: ry))
                                drop.addLine(to: CGPoint(x: rx - 3.5, y: ry + 12))
                                ctx.stroke(drop, with: .color(Color(hex: 0xBAE6FD, opacity: 0.22)), lineWidth: 1.0)
                            }
                        }

                        // LAYER 2: Interactive Wipeable Fog & Condensation Layer (dissolves as user rubs with finger!)
                        if !store.windowWiped {
                            Canvas { ctx, size in
                                let cw = size.width
                                let ch = size.height

                                // Frosted steam & soot condensation film
                                ctx.fill(
                                    Path(CGRect(x: 0, y: 0, width: cw, height: ch)),
                                    with: .linearGradient(
                                        Gradient(colors: [
                                            Color(hex: 0x94A3B8, opacity: 0.88),
                                            Color(hex: 0x64748B, opacity: 0.90),
                                            Color(hex: 0x475569, opacity: 0.92)
                                        ]),
                                        startPoint: CGPoint(x: 0, y: 0),
                                        endPoint: CGPoint(x: cw, y: ch)
                                    )
                                )

                                // Misty mottling & vertical condensation water drips
                                for i in 0..<10 {
                                    let dx = cw * (0.08 + CGFloat(i) * 0.095)
                                    let dy = ch * (0.15 + CGFloat((i * 7) % 5) * 0.12)
                                    var drip = Path()
                                    drip.move(to: CGPoint(x: dx, y: dy))
                                    drip.addLine(to: CGPoint(x: dx, y: dy + 42))
                                    ctx.stroke(drip, with: .color(Color.white.opacity(0.18)), lineWidth: 2.0)
                                }

                                // Erase clear transparent paths wherever the player rubbed with the linen cloth!
                                ctx.blendMode = .destinationOut
                                for pt in wipeStrokes {
                                    let brushR: CGFloat = 28
                                    ctx.fill(
                                        Path(ellipseIn: CGRect(x: pt.x - brushR, y: pt.y - brushR, width: brushR * 2, height: brushR * 2)),
                                        with: .radialGradient(
                                            Gradient(colors: [.white, .white.opacity(0.85), .clear]),
                                            center: pt,
                                            startRadius: 8,
                                            endRadius: brushR
                                        )
                                    )
                                }
                            }
                            .compositingGroup()
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        handleGlassWipe(at: value.location, in: CGSize(width: w, height: h))
                                    }
                            )
                        }

                        // LAYER 3: Dark Oak Window Muntins & Brass Latch Frame (always foreground!)
                        Canvas { ctx, size in
                            let cw = size.width
                            let ch = size.height
                            // Vertical & horizontal wooden cross-bars
                            ctx.fill(Path(CGRect(x: cw * 0.5 - 3.5, y: 0, width: 7, height: ch)), with: .color(Color(hex: 0x3B281B)))
                            ctx.fill(Path(CGRect(x: 0, y: ch * 0.5 - 3.5, width: cw, height: 7)), with: .color(Color(hex: 0x3B281B)))
                            // Subtle beveled highlight on wood bars
                            ctx.fill(Path(CGRect(x: cw * 0.5 - 1, y: 0, width: 1.5, height: ch)), with: .color(Color(hex: 0x5E412C, opacity: 0.6)))
                            // Brass window latch at center
                            ctx.fill(Path(roundedRect: CGRect(x: cw * 0.5 - 5, y: ch * 0.5 - 12, width: 10, height: 24), cornerRadius: 3), with: .color(Color(hex: 0xC89B54)))
                        }
                        .allowsHitTesting(false)

                        // Subtle bottom status bar overlaid on sill
                        VStack {
                            Spacer()
                            if store.windowWiped {
                                Text(groupIdx == 0 ? "Пауза між циклами…" : "Серія спалахів #\(groupIdx) — рахуй уважно!")
                                    .font(.system(size: 11.5, weight: .bold, design: .serif))
                                    .foregroundColor(Color(hex: 0xFEF3C7))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(Color.black.opacity(0.62), in: Capsule())
                                    .padding(.bottom, 8)
                            } else {
                                Text(store.inventory.contains(.cloth)
                                     ? (wipePercent > 0 ? "Витерто скло: \(wipePercent)% — продовжуй!" : "Проведи пальцем по склу, щоб стерти пару ганчіркою")
                                     : "Скло вкрите густою парою й сажею")
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 5)
                                    .background(Color.black.opacity(0.65), in: Capsule())
                                    .padding(.bottom, 8)
                            }
                        }
                        .allowsHitTesting(false)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color(hex: 0x4E3625), lineWidth: 5)
                    )
                }
                .frame(height: 235)
            }

            if !store.windowWiped {
                VintageActionButton(
                    title: store.inventory.contains(.cloth) ? "Витерти скло повністю ганчіркою" : "Потрібна Лляна ганчірка (на столі)",
                    icon: "sparkles"
                ) {
                    if store.inventory.contains(.cloth) {
                        completeWindowWipe()
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Потрібна ганчірка — оглянь письмовий стіл у цьому ж кабінеті.")
                    }
                }
            } else {
                Text("Крізь чисте скло видно далекий маяк на острові. Він повторює 4 серії спалахів по колу — це код для верхньої шухляди столу.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xC9BEA9))
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func handleGlassWipe(at point: CGPoint, in size: CGSize) {
        guard !store.windowWiped else { return }
        guard store.inventory.contains(.cloth) else {
            if !noClothWarned {
                noClothWarned = true
                HapticFeedback.shared.error()
                AudioAtmosphere.shared.playLocked()
                store.narrate("Голими руками пару не стерти — знайди Лляну ганчірку на письмовому столі!")
            }
            return
        }

        // Throttle duplicate closely spaced points for smooth 60fps performance
        if let last = wipeStrokes.last {
            let dx = point.x - last.x
            let dy = point.y - last.y
            if dx * dx + dy * dy < 36 { return }
        }
        wipeStrokes.append(point)
        if wipeStrokes.count > 160 {
            wipeStrokes.removeFirst(20)
        }

        let col = max(0, min(gridCols - 1, Int((point.x / max(1, size.width)) * CGFloat(gridCols))))
        let row = max(0, min(gridRows - 1, Int((point.y / max(1, size.height)) * CGFloat(gridRows))))
        let cell = row * gridCols + col
        if !wipedCells.contains(cell) {
            wipedCells.insert(cell)
            HapticFeedback.shared.tap()
            if wipedCells.count % 3 == 1 {
                AudioAtmosphere.shared.playPaper()
            }
            if wipedCells.count >= requiredCells {
                completeWindowWipe()
            }
        }
    }

    private func completeWindowWipe() {
        guard !store.windowWiped else { return }
        store.windowWiped = true
        store.consumeItem(.cloth)
        store.unlockNote("note_radio_freq")
        store.markSolved("window_wiped")
        store.narrate("Скло чисте! За Чорним Озером крізь дощ блимає маяк. Порахуй кількість спалахів у кожній із 4 серій.")
    }

    private func isBeaconLit(cycle: Double) -> Bool {
        let pulses: [(Double, Double)] = [
            (0.4, 0.72), (1.0, 1.32), (1.6, 1.92),                  // 3
            (3.5, 3.82),                                            // 1
            (5.4, 5.72), (6.0, 6.32), (6.6, 6.92), (7.2, 7.52),     // 4
            (9.1, 9.42), (9.7, 10.02)                               // 2
        ]
        for (a, b) in pulses where cycle >= a && cycle <= b { return true }
        return false
    }

    private func currentGroup(cycle: Double) -> Int {
        if cycle >= 0.2 && cycle <= 2.3 { return 1 }
        if cycle >= 3.2 && cycle <= 4.3 { return 2 }
        if cycle >= 5.1 && cycle <= 7.9 { return 3 }
        if cycle >= 8.8 && cycle <= 10.4 { return 4 }
        return 0
    }
}

// MARK: - 5. Desk Top Drawer (Code: 3 - 1 - 4 - 2)

struct DeskTopDrawerPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var d1 = 0
    @State private var d2 = 0
    @State private var d3 = 0
    @State private var d4 = 0

    var body: some View {
        MysteryModalShell(title: "Верхня шухляда столу", subtitle: "Чотиризначний замок", store: store) {
            if store.isSolved("desk_top") {
                solvedBadge("Шухляда порожня. Ти забрав Сірники «Ворон» і Щоденник I.")
            } else {
                Text("Ритм маяка за озером відкриває цей замок.")
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))

                HStack(spacing: 10) {
                    digitSpinner(value: $d1)
                    digitSpinner(value: $d2)
                    digitSpinner(value: $d3)
                    digitSpinner(value: $d4)
                }
                .padding(.vertical, 6)

                VintageActionButton(title: "Перевірити код", icon: "lock.open.fill") {
                    if d1 == 3 && d2 == 1 && d3 == 4 && d4 == 2 {
                        store.markSolved("desk_top")
                        store.collectItem(.matches, message: "Шухляда відчинилась! Ти знайшов Сірники «Ворон» та першу сторінку Щоденника Августа.")
                        store.unlockNote("note_diary1")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Код невірний. Порахуй серії спалахів маяка за вікном.")
                    }
                }
            }
        }
    }
}

// MARK: - 6. Radio Receiver «Хвиля-1927» (96.4 & 102.8 MHz)

struct RadioTunerPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var freqTenths: Double = 910 // 91.0 MHz

    private var freqDisplay: String {
        String(format: "%.1f МГц", freqTenths / 10.0)
    }

    private var signalStrength: Double {
        let d1 = abs(freqTenths - 964.0)
        let d2 = abs(freqTenths - 1028.0)
        let best = min(d1, d2)
        return max(0.08, 1.0 - best / 18.0)
    }

    var body: some View {
        MysteryModalShell(title: "Радіо «Хвиля-1927»", subtitle: "Приймач коротких хвиль", store: store) {
            if !store.radioKnobPlaced {
                VStack(spacing: 12) {
                    Image(systemName: "radio")
                        .font(.system(size: 46))
                        .foregroundColor(Color(hex: 0xB89460))
                    Text("Штифт налаштування частоти зламаний — не вистачає ручки.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(Color(hex: 0xD7CCB8))
                        .multilineTextAlignment(.center)

                    VintageActionButton(title: store.inventory.contains(.radioKnob) ? "Вставити Ручку радіо" : "Потрібна Ручка радіо", icon: "dial.medium.fill") {
                        if store.inventory.contains(.radioKnob) {
                            store.radioKnobPlaced = true
                            store.consumeItem(.radioKnob)
                            HapticFeedback.shared.confirm()
                            AudioAtmosphere.shared.playClick()
                            store.narrate("Ручка стала на місце! Тепер можна налаштовувати частоти із Запису #2.")
                        } else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Шукай ручку радіо — можливо, вона застрягла в димарі каміна.")
                        }
                    }
                }
            } else {
                VStack(spacing: 14) {
                    // Retro illuminated scale
                    VStack(spacing: 8) {
                        Text(freqDisplay)
                            .font(.system(size: 32, weight: .black, design: .monospaced))
                            .foregroundColor(signalStrength > 0.92 ? Color(hex: 0x4ADE80) : Color(hex: 0xF5B951))

                        HStack(spacing: 4) {
                            ForEach(0..<12, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Double(i) / 12.0 < signalStrength ? Color(hex: 0xF5B951) : Color.white.opacity(0.12))
                                    .frame(height: 10)
                            }
                        }
                        .padding(.horizontal, 12)
                    }
                    .padding(14)
                    .background(Color(hex: 0x0B1210), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0xB88948, opacity: 0.55), lineWidth: 1.4))

                    Slider(value: $freqTenths, in: 880...1080, step: 2)
                        .accentColor(Color(hex: 0xF5B951))

                    HStack(spacing: 10) {
                        Button("−0.2") {
                            freqTenths = max(880, freqTenths - 2)
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())

                        Button("+0.2") {
                            freqTenths = min(1080, freqTenths + 2)
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())
                    }

                    VintageActionButton(title: "Прослухати ефір", icon: "waveform") {
                        let rounded = Int(freqTenths.rounded())
                        if rounded == 964 {
                            playMorseSequence()
                            store.unlockNote("note_radio_964")
                            store.markSolved("radio_964")
                            store.narrate("96.4 МГц! Перехоплення записано в Щоденник: координати телескопа 240°/35° (Синя) та 120°/15° (Червона).")
                        } else if rounded == 1028 {
                            playMorseSequence()
                            store.unlockNote("note_radio_1028")
                            store.markSolved("radio_1028")
                            store.narrate("102.8 МГц! Голос крізь перешкоди: «Ключ Цезаря — СІМ! Розшифруй табличку з каміна!»")
                        } else {
                            AudioAtmosphere.shared.playPaper()
                            store.narrate("Лише білий шум і тріск дощу… Перевір потрібні частоти в Записі #2 Щоденника.")
                        }
                    }

                    HStack {
                        channelPill("96.4 МГц", done: store.isSolved("radio_964"))
                        channelPill("102.8 МГц", done: store.isSolved("radio_1028"))
                    }
                }
            }
        }
    }

    private func channelPill(_ label: String, done: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle.dashed")
            Text(label)
        }
        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
        .foregroundColor(done ? Color(hex: 0x4ADE80) : Color.white.opacity(0.5))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.05), in: Capsule())
    }

    private func playMorseSequence() {
        AudioAtmosphere.shared.playMorseDash()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            Task { @MainActor in AudioAtmosphere.shared.playMorseDot() }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
            Task { @MainActor in AudioAtmosphere.shared.playMorseDash() }
        }
    }
}

// MARK: - 7. Ukrainian Caesar Cipher Wheel (Щ-О-Ф-Ґ, shift 7 -> Т-І-Н-Ь)

struct CaesarWheelPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var shift: Int = 0
    @State private var letters: [Int] = [0, 0, 0, 0]

    private let alphabet: [String] = [
        "А","Б","В","Г","Ґ","Д","Е","Є","Ж","З","И",
        "І","Ї","Й","К","Л","М","Н","О","П","Р","С",
        "Т","У","Ф","Х","Ц","Ч","Ш","Щ","Ь","Ю","Я"
    ]
    private let cipherIndices: [Int] = [29, 18, 24, 4] // Щ, О, Ф, Ґ

    private func decodedPreview(for cipherIdx: Int) -> String {
        let idx = (cipherIdx - shift + alphabet.count * 4) % alphabet.count
        return alphabet[idx]
    }

    var body: some View {
        MysteryModalShell(title: "Шифратор Цезаря-Ворона", subtitle: "Замок середньої шухляди", store: store) {
            if store.isSolved("caesar_wheel") {
                solvedBadge("Середня шухляда відкрита! Ти знайшов Малу шестерню (12) та схему електрощита.")
            } else {
                Text("Прокрути диск шифратора на потрібний зсув, щоб розшифрувати табличку з каміна (Щ – О – Ф – Ґ), і введи слово внизу.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                // Interactive Shift Dial
                VStack(spacing: 10) {
                    HStack {
                        Button("−") {
                            shift = (shift - 1 + 33) % 33
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())

                        Spacer()
                        Text("Зсув диска: +\(shift)")
                            .font(.system(size: 16, weight: .black, design: .monospaced))
                            .foregroundColor(Color(hex: 0xF5B951))
                        Spacer()

                        Button("+") {
                            shift = (shift + 1) % 33
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())
                    }

                    HStack(spacing: 10) {
                        ForEach(0..<4, id: \.self) { i in
                            let cIdx = cipherIndices[i]
                            VStack(spacing: 4) {
                                Text(alphabet[cIdx])
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color.white.opacity(0.55))
                                Image(systemName: "arrow.down")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(hex: 0xD4A855))
                                Text(decodedPreview(for: cIdx))
                                    .font(.system(size: 20, weight: .black, design: .serif))
                                    .foregroundColor(Color(hex: 0xF5D08A))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .padding(12)
                .background(Color(hex: 0x11151B), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0xC89B54, opacity: 0.35), lineWidth: 1))

                // 4-letter tumbler lock input
                Text("Набери розшифроване слово:")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .foregroundColor(Color(hex: 0xD4A855))

                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 4) {
                            Button {
                                letters[i] = (letters[i] + 1) % alphabet.count
                                HapticFeedback.shared.tap()
                                AudioAtmosphere.shared.playClick()
                            } label: {
                                Image(systemName: "chevron.up").font(.system(size: 12, weight: .bold))
                                    .frame(width: 56, height: 26)
                                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                            }
                            Text(alphabet[letters[i]])
                                .font(.system(size: 24, weight: .black, design: .serif))
                                .foregroundColor(.white)
                                .frame(width: 56, height: 42)
                                .background(Color(hex: 0x1D222B), in: RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: 0xC89B54, opacity: 0.5), lineWidth: 1))
                            Button {
                                letters[i] = (letters[i] - 1 + alphabet.count) % alphabet.count
                                HapticFeedback.shared.tap()
                                AudioAtmosphere.shared.playClick()
                            } label: {
                                Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold))
                                    .frame(width: 56, height: 26)
                                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .foregroundColor(Color(hex: 0xE2C799))
                    }
                }

                VintageActionButton(title: "Відімкнути шухляду", icon: "key.fill") {
                    let word = letters.map { alphabet[$0] }.joined()
                    if word == "ТІНЬ" {
                        store.markSolved("caesar_wheel")
                        store.collectItem(.gearSmall, message: "«ТІНЬ» — вірно! У середній шухляді Мала шестерня (12 зубців) та схема електрощита.")
                        store.unlockNote("note_power")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("«\(word)» — не підходить. Дізнайся ключ зсуву з радіо 102.8 МГц.")
                    }
                }
            }
        }
    }
}

// MARK: - 8. Einstein 5-Jar Shelf (Target: [0=Око, 1=Метелик, 2=Пружина, 3=Мушля, 4=Ключ])

struct JarsShelfPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var pickedSlot: Int? = nil

    private let jarNames = ["Око", "Метелик", "Пружина", "Мушля", "Ключ"]
    private let jarColors: [Color] = [
        Color(hex: 0xEF4444), Color(hex: 0xA855F7), Color(hex: 0xF59E0B), Color(hex: 0x38BDF8), Color(hex: 0xE2C799)
    ]

    var body: some View {
        MysteryModalShell(title: "Вітрина 5 експонатів", subtitle: "Логічна загадка сусідства", store: store) {
            if store.isSolved("jars_shelf") {
                solvedBadge("Вітрина відчинена! Ти забрав Сталеву пружину та Ключ від підвалу.")
            } else {
                Text("Торкнись двох скляних банок, щоб поміняти їх місцями. Розстав усі 5 за правилами із Запису #3 Щоденника.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                VStack(spacing: 0) {
                    HStack(spacing: 6) {
                        ForEach(0..<5, id: \.self) { slot in
                            let jarID = store.jarOrder[slot]
                            let isSelected = pickedSlot == slot
                            Button {
                                handleSlotTap(slot)
                            } label: {
                                VStack(spacing: 4) {
                                    Text("\(slot + 1)")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(isSelected ? Color(hex: 0xFEF08A) : Color(hex: 0xD4A855))

                                    // Painted Glass Apothecary Jar Canvas
                                    Canvas { ctx, size in
                                        let w = size.width
                                        let h = size.height
                                        let accent = jarColors[jarID]

                                        // Cork stopper
                                        ctx.fill(
                                            Path(roundedRect: CGRect(x: w * 0.30, y: 2, width: w * 0.40, height: 10), cornerRadius: 2.5),
                                            with: .color(Color(hex: 0x9C7248))
                                        )
                                        // Flared glass rim
                                        ctx.fill(
                                            Path(roundedRect: CGRect(x: w * 0.22, y: 10, width: w * 0.56, height: 5), cornerRadius: 2),
                                            with: .color(Color(hex: 0xCBD5E1, opacity: 0.45))
                                        )
                                        // Glass jar body
                                        let jarBody = CGRect(x: w * 0.12, y: 16, width: w * 0.76, height: h - 18)
                                        let bodyPath = Path(roundedRect: jarBody, cornerRadius: 9)
                                        ctx.fill(bodyPath, with: .color(Color(hex: 0x0F172A, opacity: 0.72)))

                                        // Preserving liquid level
                                        let liqRect = CGRect(x: jarBody.minX + 2.5, y: jarBody.minY + 11, width: jarBody.width - 5, height: jarBody.height - 13.5)
                                        ctx.fill(
                                            Path(roundedRect: liqRect, cornerRadius: 7),
                                            with: .linearGradient(
                                                Gradient(colors: [accent.opacity(0.32), accent.opacity(0.58)]),
                                                startPoint: CGPoint(x: liqRect.midX, y: liqRect.minY),
                                                endPoint: CGPoint(x: liqRect.midX, y: liqRect.maxY)
                                            )
                                        )

                                        // Custom Specimen Floating Inside Jar
                                        let cx = jarBody.midX
                                        let cy = jarBody.midY + 4
                                        switch jarID {
                                        case 0: // Око (Floating Eye)
                                            ctx.fill(Path(ellipseIn: CGRect(x: cx - 10, y: cy - 10, width: 20, height: 20)), with: .color(Color(hex: 0xF8FAFC)))
                                            ctx.fill(Path(ellipseIn: CGRect(x: cx - 5.5, y: cy - 5.5, width: 11, height: 11)), with: .color(Color(hex: 0xDC2626)))
                                            ctx.fill(Path(ellipseIn: CGRect(x: cx - 2.5, y: cy - 2.5, width: 5, height: 5)), with: .color(.black))
                                        case 1: // Метелик (Violet Moth)
                                            var wing = Path()
                                            wing.addEllipse(in: CGRect(x: cx - 12, y: cy - 9, width: 12, height: 10))
                                            wing.addEllipse(in: CGRect(x: cx, y: cy - 9, width: 12, height: 10))
                                            wing.addEllipse(in: CGRect(x: cx - 9, y: cy - 1, width: 9, height: 9))
                                            wing.addEllipse(in: CGRect(x: cx, y: cy - 1, width: 9, height: 9))
                                            ctx.fill(wing, with: .color(Color(hex: 0xD8B4FE)))
                                            ctx.fill(Path(roundedRect: CGRect(x: cx - 1.5, y: cy - 8, width: 3, height: 15), cornerRadius: 1.5), with: .color(Color(hex: 0x2E1065)))
                                        case 2: // Пружина (Coiled Golden Spring)
                                            var coil = Path()
                                            for k in 0..<4 {
                                                let sy = cy - 9 + CGFloat(k) * 5.2
                                                coil.addEllipse(in: CGRect(x: cx - 8, y: sy, width: 16, height: 4.5))
                                            }
                                            ctx.stroke(coil, with: .color(Color(hex: 0xFCD34D)), lineWidth: 1.8)
                                        case 3: // Мушля (Cyan Shell)
                                            var shell = Path()
                                            shell.addArc(center: CGPoint(x: cx, y: cy + 2), radius: 9.5, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                                            shell.addLine(to: CGPoint(x: cx, y: cy + 9))
                                            shell.closeSubpath()
                                            ctx.fill(shell, with: .color(Color(hex: 0x7DD3FC)))
                                            ctx.stroke(shell, with: .color(Color(hex: 0x0369A1)), lineWidth: 1.0)
                                        default: // Ключ (Brass Skeleton Key)
                                            ctx.stroke(Path(ellipseIn: CGRect(x: cx - 5, y: cy - 11, width: 10, height: 10)), with: .color(Color(hex: 0xF5D08A)), lineWidth: 2.2)
                                            ctx.fill(Path(CGRect(x: cx - 1.3, y: cy - 1, width: 2.6, height: 13)), with: .color(Color(hex: 0xF5D08A)))
                                            ctx.fill(Path(CGRect(x: cx + 1, y: cy + 7, width: 5, height: 2.2)), with: .color(Color(hex: 0xF5D08A)))
                                            ctx.fill(Path(CGRect(x: cx + 1, y: cy + 10, width: 4, height: 2.2)), with: .color(Color(hex: 0xF5D08A)))
                                        }

                                        // Glass outline & left specular highlight
                                        ctx.stroke(bodyPath, with: .color(Color.white.opacity(0.45)), lineWidth: 1.2)
                                        ctx.fill(
                                            Path(roundedRect: CGRect(x: jarBody.minX + 4, y: jarBody.minY + 6, width: 3, height: jarBody.height - 14), cornerRadius: 1.5),
                                            with: .color(Color.white.opacity(0.28))
                                        )
                                    }
                                    .frame(height: 68)

                                    Text(jarNames[jarID])
                                        .font(.system(size: 10, weight: .bold, design: .serif))
                                        .foregroundColor(Color(hex: 0xF5EBD6))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                                .padding(.vertical, 6)
                                .padding(.horizontal, 2)
                                .frame(maxWidth: .infinity)
                                .background(
                                    isSelected ? Color(hex: 0xD4A855, opacity: 0.25) : Color.white.opacity(0.03),
                                    in: RoundedRectangle(cornerRadius: 11)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(isSelected ? Color(hex: 0xF5B951) : Color.white.opacity(0.12), lineWidth: isSelected ? 2 : 1)
                                )
                                .offset(y: isSelected ? -6 : 0)
                                .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isSelected)
                            }
                        }
                    }

                    // Dark oak display shelf plank underneath jars
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [Color(hex: 0x5C3B24), Color(hex: 0x2F1D12)], startPoint: .top, endPoint: .bottom))
                        .frame(height: 10)
                        .padding(.top, 2)
                }

                VintageActionButton(title: "Перевірити порядок", icon: "checkmark.seal.fill") {
                    if store.jarOrder == [0, 1, 2, 3, 4] {
                        store.markSolved("jars_shelf")
                        store.collectItem(.clockSpring, message: "Скло вітрини клацнуло! Ти дістав Сталеву пружину та Ключ від підвалу (зубці: 2–4–1–3).")
                        store.collectItem(.cellarKey, message: "Отримано Сталеву пружину та Ключ від підвалу!")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Механізм не спрацював. Перечитай уважно всі 4 умови в Записі #3.")
                    }
                }
            }
        }
    }

    private func handleSlotTap(_ slot: Int) {
        HapticFeedback.shared.tap()
        AudioAtmosphere.shared.playClick()
        if let first = pickedSlot {
            if first != slot {
                store.jarOrder.swapAt(first, slot)
                store.saveToDisk()
            }
            pickedSlot = nil
        } else {
            pickedSlot = slot
        }
    }
}

// MARK: - 9. Hall Coupled Power Switchboard

struct PowerBoardPuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    private let wiring: [[Int]] = [
        [0, 1, 3],
        [0, 1, 2],
        [1, 2, 5],
        [0, 3, 4],
        [3, 4, 5],
        [2, 4, 5]
    ]

    var body: some View {
        MysteryModalShell(title: "Електрощиток Холу", subtitle: "Перехресна схема живлення", store: store) {
            if store.isSolved("power_board") {
                solvedBadge("Живлення подано! Люк до Вежі Обсерваторії опущено.")
            } else {
                Text("Увімкни всі 6 індикаторів одночасно. Кожен тумблер перемикає свою групу ламп.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                // 6 indicator lamps
                HStack(spacing: 10) {
                    ForEach(0..<6, id: \.self) { i in
                        let on = store.powerSwitches[i]
                        VStack(spacing: 4) {
                            Circle()
                                .fill(on ? Color(hex: 0x4ADE80) : Color(hex: 0x1F242B))
                                .frame(width: 24, height: 24)
                                .shadow(color: on ? Color(hex: 0x4ADE80, opacity: 0.7) : .clear, radius: 7)
                                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                            Text("L\(i + 1)")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 6)

                // 6 toggle buttons
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(0..<6, id: \.self) { sw in
                        Button {
                            toggleSwitch(sw)
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "bolt.fill")
                                    .foregroundColor(Color(hex: 0xF5B951))
                                Text("Тумблер \(sw + 1)")
                                    .font(.system(size: 12, weight: .bold, design: .serif))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1))
                        }
                    }
                }

                Button("Скинути щиток") {
                    HapticFeedback.shared.tap()
                    store.powerSwitches = [false, true, false, true, false, true]
                    store.saveToDisk()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func toggleSwitch(_ idx: Int) {
        HapticFeedback.shared.click()
        AudioAtmosphere.shared.playClick()
        for lamp in wiring[idx] {
            store.powerSwitches[lamp].toggle()
        }
        store.saveToDisk()

        if store.powerSwitches.allSatisfy({ $0 }) {
            store.markSolved("power_board")
            store.unlockRoom(.tower, message: "Електромотор загудів! Зверху опустилася драбина до Вежі Обсерваторії!")
            store.activePuzzle = nil
        }
    }
}

// MARK: - 10. Coupled Concentric Painting («Чотири Пори Озера»)

struct ConcentricPaintingPuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "«Чотири Пори Озера»", subtitle: "Зчеплені кільця картини", store: store) {
            if store.isSolved("concentric_painting") {
                solvedBadge("Тайник за картиною відкритий! Ти вже забрав Червону лінзу та Куб Світанку.")
            } else {
                Text("Вирівняй усі 4 золоті мітки рівно ВГОРУ (на 12 годин). Поворот кільця зміщує сусіднє!")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                // Concentric visual rings
                ZStack {
                    // Target 12 o'clock marker
                    VStack {
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 12))
                            .foregroundColor(Color(hex: 0x4ADE80))
                        Spacer()
                    }
                    .frame(height: 204)

                    ForEach(0..<4, id: \.self) { idx in
                        let r: CGFloat = 176 - CGFloat(idx) * 34
                        let pos = store.paintingRings[idx]
                        let aligned = (pos == 0)
                        ZStack {
                            Circle()
                                .stroke(aligned ? Color(hex: 0x4ADE80, opacity: 0.75) : Color(hex: 0xC89B54, opacity: 0.48), lineWidth: 10)
                                .frame(width: r, height: r)
                            Circle()
                                .fill(aligned ? Color(hex: 0x4ADE80) : Color(hex: 0xF5B951))
                                .frame(width: 11, height: 11)
                                .offset(y: -r * 0.5)
                                .rotationEffect(.degrees(Double(pos) * 45.0))
                        }
                    }
                }
                .frame(height: 210)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                    ringButton("Кільце I", desc: "+1 (I), +1 (II)") { rotate(0) }
                    ringButton("Кільце II", desc: "+1 (II), +2 (III)") { rotate(1) }
                    ringButton("Кільце III", desc: "+1 (III), +1 (IV)") { rotate(2) }
                    ringButton("Кільце IV", desc: "+1 (IV), +2 (I)") { rotate(3) }
                }

                Button("Скинути кільця") {
                    HapticFeedback.shared.tap()
                    store.paintingRings = [3, 3, 1, 4]
                    store.saveToDisk()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func ringButton(_ title: String, desc: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                Text(desc)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(hex: 0xD4A855))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xC89B54, opacity: 0.4), lineWidth: 1))
        }
    }

    private func rotate(_ btn: Int) {
        HapticFeedback.shared.click()
        AudioAtmosphere.shared.playClick()
        switch btn {
        case 0:
            store.paintingRings[0] = (store.paintingRings[0] + 1) % 8
            store.paintingRings[1] = (store.paintingRings[1] + 1) % 8
        case 1:
            store.paintingRings[1] = (store.paintingRings[1] + 1) % 8
            store.paintingRings[2] = (store.paintingRings[2] + 2) % 8
        case 2:
            store.paintingRings[2] = (store.paintingRings[2] + 1) % 8
            store.paintingRings[3] = (store.paintingRings[3] + 1) % 8
        default:
            store.paintingRings[3] = (store.paintingRings[3] + 1) % 8
            store.paintingRings[0] = (store.paintingRings[0] + 2) % 8
        }
        store.saveToDisk()

        if store.paintingRings == [0, 0, 0, 0] {
            store.markSolved("concentric_painting")
            store.collectItem(.lensRed, message: "Картина відсунулась! Всередині Червона лінза та перший Чорний Куб — Куб Світанку!")
            store.collectItem(.cubeDawn, message: "Отримано Червону лінзу та Куб Світанку (1/4)!")
            store.activePuzzle = nil
        }
    }
}

// MARK: - Shared Reusable Controls

@MainActor
func digitSpinner(value: Binding<Int>) -> some View {
    VStack(spacing: 6) {
        Button {
            value.wrappedValue = (value.wrappedValue + 1) % 10
            HapticFeedback.shared.tap()
            AudioAtmosphere.shared.playClick()
        } label: {
            Image(systemName: "chevron.up")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(hex: 0xD4A855))
                .frame(width: 54, height: 28)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        }

        Text("\(value.wrappedValue)")
            .font(.system(size: 28, weight: .black, design: .monospaced))
            .foregroundColor(.white)
            .frame(width: 54, height: 48)
            .background(Color(hex: 0x1A1E26), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: 0xC89B54, opacity: 0.55), lineWidth: 1.2))

        Button {
            value.wrappedValue = (value.wrappedValue + 9) % 10
            HapticFeedback.shared.tap()
            AudioAtmosphere.shared.playClick()
        } label: {
            Image(systemName: "chevron.down")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color(hex: 0xD4A855))
                .frame(width: 54, height: 28)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        }
    }
}

@MainActor
func solvedBadge(_ text: String) -> some View {
    VStack(spacing: 10) {
        Image(systemName: "checkmark.seal.fill")
            .font(.system(size: 38))
            .foregroundColor(Color(hex: 0x4ADE80))
        Text(text)
            .font(.system(size: 13.5, weight: .semibold, design: .serif))
            .foregroundColor(Color(hex: 0xE6DFD0))
            .multilineTextAlignment(.center)
    }
    .padding(16)
    .frame(maxWidth: .infinity)
    .background(Color(hex: 0x12261C, opacity: 0.7), in: RoundedRectangle(cornerRadius: 14))
    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0x4ADE80, opacity: 0.4), lineWidth: 1))
}

struct MiniBrassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold, design: .monospaced))
            .foregroundColor(Color(hex: 0xF5D08A))
            .frame(width: 64, height: 36)
            .background(Color.white.opacity(configuration.isPressed ? 0.18 : 0.08), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1))
    }
}
