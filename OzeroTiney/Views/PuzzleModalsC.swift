import SwiftUI

// MARK: - 19. Mechanical Raven Automaton (3 Parts + Voice Sliders 2-5-3-1)

struct MechanicalRavenPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var sliders: [Int] = [1, 1, 1, 1]

    private let requiredParts: [ItemID] = [.clockSpring, .rubyEye, .windKey]

    var body: some View {
        MysteryModalShell(title: "Механічний Ворон", subtitle: "Автоматон у Вежі Обсерваторії", store: store) {
            if store.isSolved("mechanical_raven") {
                solvedBadge("Ворон проспівав пророцтво й віддав Куб Тиші (3/4).")
            } else {
                Text("Збери механізм птаха (3 деталі), а потім налаштуй 4 важелі тембру за Срібним камертоном.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                // 3 Part installation slots
                VStack(spacing: 8) {
                    ForEach(requiredParts) { part in
                        let placed = store.ravenPartsPlaced.contains(part)
                        let owned = store.inventory.contains(part)
                        HStack {
                            Image(systemName: part.symbol)
                                .foregroundColor(placed ? Color(hex: 0x4ADE80) : part.accentColor)
                            Text(part.name)
                                .font(.system(size: 13, weight: .bold, design: .serif))
                                .foregroundColor(.white)
                            Spacer()
                            if placed {
                                Text("Встановлено ✓")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: 0x4ADE80))
                            } else {
                                Button(owned ? "Вставити" : "Немає") {
                                    guard owned else {
                                        HapticFeedback.shared.error()
                                        store.narrate("Спочатку знайди «\(part.name)».")
                                        return
                                    }
                                    store.consumeItem(part)
                                    store.ravenPartsPlaced.insert(part)
                                    HapticFeedback.shared.confirm()
                                    AudioAtmosphere.shared.playClick()
                                    store.saveToDisk()
                                }
                                .font(.system(size: 11.5, weight: .bold, design: .serif))
                                .foregroundColor(owned ? .white : .white.opacity(0.4))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(owned ? Color(hex: 0xC89B54, opacity: 0.35) : Color.white.opacity(0.06), in: Capsule())
                            }
                        }
                        .padding(10)
                        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                    }
                }

                // 4 Voice resonance sliders (1..5)
                HStack(spacing: 10) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 6) {
                            Text("Т\(i + 1)")
                                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                .foregroundColor(Color(hex: 0xD4A855))
                            Button {
                                sliders[i] = (sliders[i] % 5) + 1
                                HapticFeedback.shared.tap()
                                AudioAtmosphere.shared.playClavichordNote(sliders[i] * 2)
                            } label: {
                                Text("\(sliders[i])")
                                    .font(.system(size: 22, weight: .black, design: .monospaced))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(Color(hex: 0x1D222B), in: RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: 0xC89B54, opacity: 0.5), lineWidth: 1))
                            }
                        }
                    }
                }

                VintageActionButton(title: "Завести Механічного Ворона", icon: "bird.fill") {
                    guard store.ravenPartsPlaced.count == 3 else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Птах ще не зібраний — встанови всі 3 деталі.")
                        return
                    }
                    if sliders == [2, 5, 3, 1] {
                        AudioAtmosphere.shared.playRavenCaw()
                        store.markSolved("mechanical_raven")
                        store.collectItem(.cubeSilence, message: "Ворон розправив крила й промовив: «Тиша береже спогад!» — ти отримав Куб Тиші (3/4)!")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Ворон лише рипить — налаштуй тембр за гравіюванням на Срібному камертоні.")
                    }
                }
            }
        }
    }
}

// MARK: - 20. Grandfather Clock (Rust Solvent + 3 Gears + Time 03:45)

struct GrandfatherClockPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var hour: Int = 12
    @State private var minute: Int = 0

    private let gears: [(ItemID, String)] = [
        (.gearSmall, "Секундна вісь (12 зубців)"),
        (.gearBrass, "Хвилинна вісь (18 зубців)"),
        (.gearGold, "Годинна вісь (24 зубці)")
    ]

    var body: some View {
        MysteryModalShell(title: "Дідівський годинник", subtitle: "Механізм у Вітальні", store: store) {
            if store.isSolved("grandfather_clock") {
                solvedBadge("Маятник іде рівно! Ти забрав Дзеркальний медальйон і інструкцію Ритуалу.")
            } else {
                // Step 1: Rust Solvent
                if !store.clockRustCleaned {
                    Text("Шестерні всередині годинника намертво заклинили від вікової іржі.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(Color(hex: 0xD7CCB8))
                        .multilineTextAlignment(.center)

                    VintageActionButton(
                        title: store.inventory.contains(.rustSolvent) ? "Очистити Розчинником іржі" : "Потрібен Розчинник іржі (Алхімія)",
                        icon: "testtube.2",
                        accent: Color(hex: 0x34D399)
                    ) {
                        if store.inventory.contains(.rustSolvent) {
                            store.consumeItem(.rustSolvent)
                            store.clockRustCleaned = true
                            HapticFeedback.shared.confirm()
                            AudioAtmosphere.shared.playWaterPour()
                            store.saveToDisk()
                            store.narrate("Іржа розчинилася! Тепер можна вставити 3 шестерні та виставити стрілки.")
                        } else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Звари Розчинник іржі на Алхімічному столі в Підвалі.")
                        }
                    }
                } else {
                    // Step 2: 3 Gears
                    VStack(spacing: 7) {
                        ForEach(gears, id: \.0) { gear, axisName in
                            let placed = store.clockGearsPlaced.contains(gear)
                            let owned = store.inventory.contains(gear)
                            HStack {
                                Image(systemName: gear.symbol)
                                    .foregroundColor(placed ? Color(hex: 0x4ADE80) : gear.accentColor)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(gear.name)
                                        .font(.system(size: 12.5, weight: .bold, design: .serif))
                                        .foregroundColor(.white)
                                    Text(axisName)
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                Spacer()
                                if placed {
                                    Text("✓")
                                        .font(.system(size: 14, weight: .black))
                                        .foregroundColor(Color(hex: 0x4ADE80))
                                } else {
                                    Button(owned ? "Вставити" : "Немає") {
                                        guard owned else {
                                            HapticFeedback.shared.error()
                                            store.narrate("Ти ще не знайшов «\(gear.name)».")
                                            return
                                        }
                                        store.consumeItem(gear)
                                        store.clockGearsPlaced.insert(gear)
                                        HapticFeedback.shared.confirm()
                                        AudioAtmosphere.shared.playClick()
                                        store.saveToDisk()
                                    }
                                    .font(.system(size: 11, weight: .bold, design: .serif))
                                    .foregroundColor(owned ? .white : .white.opacity(0.4))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(owned ? Color(hex: 0xC89B54, opacity: 0.35) : Color.white.opacity(0.06), in: Capsule())
                                }
                            }
                            .padding(9)
                            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 11))
                        }
                    }

                    // Step 3: Interactive Analog Clock Face
                    ZStack {
                        Circle()
                            .fill(Color(hex: 0xEFE4CC))
                            .frame(width: 138, height: 138)
                            .overlay(Circle().stroke(Color(hex: 0xB88A44), lineWidth: 5))

                        // Hour hand
                        Rectangle()
                            .fill(Color(hex: 0x1A1614))
                            .frame(width: 5, height: 34)
                            .offset(y: -17)
                            .rotationEffect(.degrees(Double(hour % 12) * 30.0 + Double(minute) * 0.5))

                        // Minute hand
                        Rectangle()
                            .fill(Color(hex: 0x3A2E28))
                            .frame(width: 3, height: 50)
                            .offset(y: -25)
                            .rotationEffect(.degrees(Double(minute) * 6.0))

                        Circle()
                            .fill(Color(hex: 0xB88A44))
                            .frame(width: 10, height: 10)
                    }
                    .padding(.vertical, 4)

                    Text(String(format: "%02d:%02d", hour, minute))
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(Color(hex: 0xF5D08A))

                    HStack(spacing: 12) {
                        Button("+1 год") {
                            hour = (hour % 12) + 1
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())

                        Button("+5 хв") {
                            minute = (minute + 5) % 60
                            HapticFeedback.shared.tap()
                            AudioAtmosphere.shared.playClick()
                        }
                        .buttonStyle(MiniBrassButtonStyle())
                    }

                    VintageActionButton(title: "Запустити маятник", icon: "clock.fill") {
                        guard store.clockGearsPlaced.count == 3 else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Встав усі 3 шестерні (12, 18 і 24 зубці) у механізм.")
                            return
                        }
                        if hour == 3 && minute == 45 {
                            store.markSolved("grandfather_clock")
                            store.collectItem(.mirrorMedallion, message: "Годинник пробив тричі! Знизу відкрився тайник: Дзеркальний медальйон та запис про Ритуал Задзеркалля!")
                            store.unlockNote("note_mirror_ritual")
                            store.activePuzzle = nil
                        } else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Стрілки завмерли. Згадай час, що застиг на вежі острова крізь Червону лінзу.")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 21. Mirror Ritual (Charged Candle + Matches + Mirror Medallion)

struct MirrorRitualPuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "Тріснуте дзеркало", subtitle: "Ритуал переходу в Задзеркалля", store: store) {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate

                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let cx = w * 0.5

                    // Dark parlor wall behind mirror
                    ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(Color(hex: 0x101319)))

                    // Gothic pointed-arch mirror glass silhouette
                    let mRect = CGRect(x: cx - 72, y: 12, width: 144, height: h - 38)
                    var arch = Path()
                    arch.move(to: CGPoint(x: mRect.minX, y: mRect.maxY))
                    arch.addLine(to: CGPoint(x: mRect.minX, y: mRect.minY + 46))
                    arch.addQuadCurve(to: CGPoint(x: cx, y: mRect.minY), control: CGPoint(x: mRect.minX + 6, y: mRect.minY + 10))
                    arch.addQuadCurve(to: CGPoint(x: mRect.maxX, y: mRect.minY + 46), control: CGPoint(x: mRect.maxX - 6, y: mRect.minY + 10))
                    arch.addLine(to: CGPoint(x: mRect.maxX, y: mRect.maxY))
                    arch.closeSubpath()

                    // Tarnished silvered glass or shimmering azure portal surface
                    if store.mirrorCandleLit {
                        ctx.fill(arch, with: .radialGradient(
                            Gradient(colors: [Color(hex: 0x38BDF8, opacity: 0.55), Color(hex: 0x1E3A8A, opacity: 0.88), Color(hex: 0x070B19)]),
                            center: CGPoint(x: cx, y: mRect.midY),
                            startRadius: 6,
                            endRadius: 96
                        ))
                        // Expanding occult water ripples across mirror surface
                        for rIdx in 0..<3 {
                            let prog = (t * 0.45 + Double(rIdx) * 0.33).truncatingRemainder(dividingBy: 1.0)
                            let rad = CGFloat(14.0 + prog * 56.0)
                            ctx.stroke(
                                Path(ellipseIn: CGRect(x: cx - rad, y: mRect.midY - rad, width: rad * 2, height: rad * 2)),
                                with: .color(Color(hex: 0x7DD3FC, opacity: (1.0 - prog) * 0.55)),
                                lineWidth: 1.5
                            )
                        }
                    } else {
                        ctx.fill(arch, with: .linearGradient(
                            Gradient(colors: [Color(hex: 0x334155), Color(hex: 0x1E293B), Color(hex: 0x0F172A)]),
                            startPoint: CGPoint(x: mRect.minX, y: mRect.minY),
                            endPoint: CGPoint(x: mRect.maxX, y: mRect.maxY)
                        ))
                    }

                    // Ghostly shifting Black Raven silhouette emerging in the reflection
                    let breathe = CGFloat(sin(t * 1.8) * 3.0)
                    var raven = Path()
                    raven.move(to: CGPoint(x: cx - 34, y: mRect.maxY - 6))
                    raven.addQuadCurve(to: CGPoint(x: cx - 18, y: mRect.midY + 8 + breathe), control: CGPoint(x: cx - 32, y: mRect.midY + 34))
                    raven.addQuadCurve(to: CGPoint(x: cx, y: mRect.midY - 26 + breathe), control: CGPoint(x: cx - 12, y: mRect.midY - 18 + breathe))
                    raven.addLine(to: CGPoint(x: cx + 22, y: mRect.midY - 17 + breathe)) // sharp raven beak!
                    raven.addLine(to: CGPoint(x: cx + 10, y: mRect.midY - 10 + breathe))
                    raven.addQuadCurve(to: CGPoint(x: cx + 30, y: mRect.maxY - 6), control: CGPoint(x: cx + 26, y: mRect.midY + 24))
                    raven.closeSubpath()
                    ctx.fill(raven, with: .color(Color(hex: 0x05070C, opacity: store.mirrorCandleLit ? 0.85 : 0.45)))

                    // Glowing eye of the reflected Raven
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: cx + 2, y: mRect.midY - 20 + breathe, width: 4.5, height: 4.5)),
                        with: .color(store.mirrorCandleLit ? Color(hex: 0x7DD3FC) : Color(hex: 0xE2E8F0, opacity: 0.45))
                    )

                    // Jagged branching spiderweb cracks across the mirror glass
                    var crack = Path()
                    let origin = CGPoint(x: cx - 36, y: mRect.minY + 48)
                    crack.move(to: origin); crack.addLine(to: CGPoint(x: cx - 8, y: mRect.minY + 66)); crack.addLine(to: CGPoint(x: cx + 28, y: mRect.minY + 94))
                    crack.move(to: CGPoint(x: cx - 8, y: mRect.minY + 66)); crack.addLine(to: CGPoint(x: cx - 22, y: mRect.minY + 114))
                    crack.move(to: origin); crack.addLine(to: CGPoint(x: cx - 64, y: mRect.minY + 72))
                    ctx.stroke(crack, with: .color(Color.white.opacity(store.mirrorCandleLit ? 0.55 : 0.35)), lineWidth: 1.2)

                    // Ornate antique bronze gothic arch frame
                    ctx.stroke(arch, with: .linearGradient(
                        Gradient(colors: [Color(hex: 0xDFB664), Color(hex: 0x7A5723), Color(hex: 0xC89B54)]),
                        startPoint: CGPoint(x: mRect.minX, y: mRect.minY),
                        endPoint: CGPoint(x: mRect.maxX, y: mRect.maxY)
                    ), lineWidth: 5.5)

                    // Dark marble altar ledge at bottom
                    ctx.fill(Path(CGRect(x: cx - 108, y: h - 26, width: 216, height: 26)), with: .color(Color(hex: 0x222630)))
                    ctx.fill(Path(CGRect(x: cx - 112, y: h - 28, width: 224, height: 5)), with: .color(Color(hex: 0x475569)))

                    // Physical Black Ritual Candle on Brass Saucer when placed
                    if store.mirrorCandlePlaced {
                        let candleX = cx + 48
                        let ledgeY = h - 28
                        // Brass saucer
                        ctx.fill(Path(ellipseIn: CGRect(x: candleX - 18, y: ledgeY - 5, width: 36, height: 8)), with: .color(Color(hex: 0xC89B54)))
                        // Black wax body
                        ctx.fill(Path(roundedRect: CGRect(x: candleX - 8, y: ledgeY - 40, width: 16, height: 37), cornerRadius: 3), with: .color(Color(hex: 0x18181B)))
                        ctx.stroke(Path(roundedRect: CGRect(x: candleX - 8, y: ledgeY - 40, width: 16, height: 37), cornerRadius: 3), with: .color(Color(hex: 0x38BDF8, opacity: 0.45)), lineWidth: 1)
                        // Wick
                        ctx.fill(Path(CGRect(x: candleX - 1, y: ledgeY - 45, width: 2, height: 5)), with: .color(Color(hex: 0x94A3B8)))

                        // Flickering Cyan-Blue Occult Flame when lit!
                        if store.mirrorCandleLit {
                            let sway = CGFloat(sin(t * 10.5) * 3.0)
                            let tipY = ledgeY - 68 + CGFloat(cos(t * 13.0) * 2.0)
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: candleX - 32, y: ledgeY - 82, width: 64, height: 64)),
                                with: .radialGradient(
                                    Gradient(colors: [Color(hex: 0x38BDF8, opacity: 0.62), Color(hex: 0x0284C7, opacity: 0.14), .clear]),
                                    center: CGPoint(x: candleX, y: ledgeY - 54),
                                    startRadius: 3,
                                    endRadius: 32
                                )
                            )
                            var flame = Path()
                            flame.move(to: CGPoint(x: candleX - 6.5, y: ledgeY - 44))
                            flame.addQuadCurve(to: CGPoint(x: candleX + sway, y: tipY), control: CGPoint(x: candleX - 9, y: ledgeY - 58))
                            flame.addQuadCurve(to: CGPoint(x: candleX + 6.5, y: ledgeY - 44), control: CGPoint(x: candleX + 9, y: ledgeY - 58))
                            flame.closeSubpath()
                            ctx.fill(flame, with: .linearGradient(
                                Gradient(colors: [Color(hex: 0xE0F2FE), Color(hex: 0x38BDF8), Color(hex: 0x1D4ED8)]),
                                startPoint: CGPoint(x: candleX, y: ledgeY - 44),
                                endPoint: CGPoint(x: candleX, y: tipY)
                            ))
                        }
                    }
                }
                .frame(height: 205)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color(hex: 0xB88A44, opacity: 0.55), lineWidth: 1.5))
            }

            Text(ritualDescription)
                .font(.system(size: 13, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xE8DFCC))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            if !store.mirrorCandlePlaced {
                VintageActionButton(
                    title: store.inventory.contains(.chargedCandle) ? "Поставити Просочену свічку" : "Потрібна Просочена свічка",
                    icon: "sparkles",
                    accent: Color(hex: 0x38BDF8)
                ) {
                    if store.inventory.contains(.chargedCandle) {
                        store.consumeItem(.chargedCandle)
                        store.mirrorCandlePlaced = true
                        HapticFeedback.shared.confirm()
                        AudioAtmosphere.shared.playClick()
                        store.saveToDisk()
                        store.narrate("Просочена свічка стоїть перед дзеркалом. Запали її Сірниками!")
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Поєднай Чорну свічку зі Світлоносною тінктурою в інвентарі (натисни одну, потім іншу).")
                    }
                }
            } else if !store.mirrorCandleLit {
                VintageActionButton(
                    title: store.inventory.contains(.matches) ? "Запалити свічку Сірниками" : "Потрібні Сірники",
                    icon: "flame.fill",
                    accent: Color(hex: 0x38BDF8)
                ) {
                    if store.inventory.contains(.matches) {
                        store.mirrorCandleLit = true
                        HapticFeedback.shared.confirm()
                        AudioAtmosphere.shared.playFire()
                        store.saveToDisk()
                        store.narrate("Спалахнуло холодне синє полум'я! У дзеркалі проступив інший бік — піднеси Дзеркальний медальйон!")
                    } else {
                        HapticFeedback.shared.error()
                    }
                }
            } else {
                VintageActionButton(
                    title: store.inventory.contains(.mirrorMedallion) ? "Піднести Дзеркальний медальйон" : "Потрібен Дзеркальний медальйон",
                    icon: "seal.fill",
                    accent: Color(hex: 0x818CF8)
                ) {
                    if store.inventory.contains(.mirrorMedallion) {
                        store.consumeItem(.mirrorMedallion)
                        store.markSolved("mirror_ritual")
                        store.unlockRoom(.mirrorRealm, message: "Дзеркало розступилось, наче вода! Ти відкрив шлях у Дзеркальний Вимір!")
                        store.activePuzzle = nil
                        store.moveToRoom(.mirrorRealm)
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Знайди Дзеркальний медальйон — він схований у Дідівському годиннику у Вітальні.")
                    }
                }
            }
        }
    }

    private var ritualDescription: String {
        if !store.mirrorCandlePlaced {
            return "У тріснутому склі ледь помітно ворушиться тінь Чорного Птаха."
        } else if !store.mirrorCandleLit {
            return "Свічка на місці. Залишилось запалити синє полум'я."
        } else {
            return "Скло тремтить від холодного сяйва й чекає на Дзеркальний медальйон."
        }
    }
}

// MARK: - 22. Mirror Knight's Tour (4x4 Board, 11 Intact Runes)

struct KnightTourPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var path: [Int] = [0] // Start at (0,0)

    // 5 blocked void tiles: (0,1)=1, (0,3)=3, (1,3)=7, (2,0)=8, (3,2)=14
    private let blocked: Set<Int> = [1, 3, 7, 8, 14]
    private let totalRunes = 11

    private func isLegalKnightMove(from a: Int, to b: Int) -> Bool {
        let dr = abs((a / 4) - (b / 4))
        let dc = abs((a % 4) - (b % 4))
        return (dr == 2 && dc == 1) || (dr == 1 && dc == 2)
    }

    var body: some View {
        MysteryModalShell(title: "Дзеркальний шаховий вівтар", subtitle: "Хід коня • Запали всі 11 рун без повторів", store: store) {
            if store.isSolved("knight_tour") {
                solvedBadge("Всі 11 рун палають! Тінь Августа готова говорити з тобою.")
            } else {
                Text("Рухайся шаховим конем (літерою «Г») по цілих клітинах, не наступаючи двічі. Запалено: \(path.count)/\(totalRunes).")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                let current = path.last ?? 0

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(0..<16, id: \.self) { idx in
                        if blocked.contains(idx) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.black.opacity(0.55))
                                .frame(height: 58)
                                .overlay(
                                    Image(systemName: "xmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color.white.opacity(0.14))
                                )
                        } else {
                            let visitedOrder = path.firstIndex(of: idx)
                            let isCurrent = idx == current
                            let canMove = visitedOrder == nil && isLegalKnightMove(from: current, to: idx)

                            Button {
                                guard canMove else { return }
                                HapticFeedback.shared.click()
                                AudioAtmosphere.shared.playClick()
                                path.append(idx)
                                if path.count == totalRunes {
                                    store.markSolved("knight_tour")
                                    store.narrate("Дзеркальний вівтар спалахнув! Тінь Августа кличе тебе на останнє випробування.")
                                    store.activePuzzle = nil
                                }
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(
                                            isCurrent ? Color(hex: 0x818CF8, opacity: 0.45)
                                            : (visitedOrder != nil ? Color(hex: 0x4ADE80, opacity: 0.25)
                                               : (canMove ? Color(hex: 0xF5B951, opacity: 0.20) : Color(hex: 0x1A1E28)))
                                        )
                                        .frame(height: 58)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(
                                                    isCurrent ? Color(hex: 0xA5B4FC)
                                                    : (canMove ? Color(hex: 0xF5B951) : Color.white.opacity(0.15)),
                                                    lineWidth: (isCurrent || canMove) ? 2 : 1
                                                )
                                        )

                                    if isCurrent {
                                        Image(systemName: "bird.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(.white)
                                    } else if let order = visitedOrder {
                                        Text("\(order + 1)")
                                            .font(.system(size: 16, weight: .black, design: .monospaced))
                                            .foregroundColor(Color(hex: 0x86EFAC))
                                    } else if canMove {
                                        Circle()
                                            .fill(Color(hex: 0xF5B951))
                                            .frame(width: 9, height: 9)
                                    }
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button("Крок назад") {
                        if path.count > 1 {
                            HapticFeedback.shared.tap()
                            path.removeLast()
                        }
                    }
                    .buttonStyle(MiniBrassButtonStyle())

                    Button("Спочатку") {
                        HapticFeedback.shared.tap()
                        path = [0]
                    }
                    .buttonStyle(MiniBrassButtonStyle())
                }
            }
        }
    }
}

// MARK: - 23. Shadow of August Deduction Trial -> Cube of Eternity (4/4)

struct ShadowTrialPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var step = 0

    private let questions: [(prompt: String, options: [String], answer: String)] = [
        (
            "«Перше питання. У якому році тиша забрала мою дружину Олену?»",
            ["1914", "1919", "1924", "1927"],
            "1919"
        ),
        (
            "«Друге питання. Яке слово горіло на мідній табличці під зсувом семи ударів дзвона?»",
            ["ВОДА", "СВІТ", "ТІНЬ", "ПТАХ"],
            "ТІНЬ"
        ),
        (
            "«Останнє питання. На якій годині застиг час на вежі далекого острова крізь кров'яне скло?»",
            ["02:15", "03:45", "06:30", "11:45"],
            "03:45"
        )
    ]

    var body: some View {
        MysteryModalShell(title: "Тінь Августа Ворона", subtitle: "Випробування пам'яті (\(min(step + 1, 3))/3)", store: store) {
            if store.isSolved("shadow_trial") {
                solvedBadge("Тінь визнала тебе! Ти вже отримав останній Куб — Куб Вічності (4/4).")
            } else {
                let q = questions[step]
                VStack(spacing: 12) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 38))
                        .foregroundColor(Color(hex: 0xA5B4FC))

                    Text(q.prompt)
                        .font(.system(size: 14.5, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xF5EBD6))
                        .multilineTextAlignment(.center)
                        .padding(12)
                        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(q.options, id: \.self) { opt in
                            Button {
                                answer(opt, correct: q.answer)
                            } label: {
                                Text(opt)
                                    .font(.system(size: 16, weight: .black, design: .serif))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color(hex: 0x1D2234), in: RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0x818CF8, opacity: 0.55), lineWidth: 1.2))
                            }
                        }
                    }
                }
            }
        }
    }

    private func answer(_ picked: String, correct: String) {
        if picked == correct {
            HapticFeedback.shared.confirm()
            AudioAtmosphere.shared.playPickup()
            if step + 1 < questions.count {
                step += 1
            } else {
                store.markSolved("shadow_trial")
                store.collectItem(.cubeEternity, message: "«Ти справді згадав усе…» Тінь розчинилася, залишивши останній Чорний Куб — Куб Вічності (4/4)!")
                store.activePuzzle = nil
            }
        } else {
            HapticFeedback.shared.error()
            AudioAtmosphere.shared.playLocked()
            step = 0
            store.narrate("«Хибно… пам'ять підводить тебе.» Перевір Щоденник і портрет Воронських.")
        }
    }
}

// MARK: - 24. Iron Lake Gate (4 Black Cubes of Memory)

struct LakeGatePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    private let cubes: [(ItemID, String)] = [
        (.cubeDawn, "Гніздо I • Світанок"),
        (.cubeShadow, "Гніздо II • Тінь"),
        (.cubeSilence, "Гніздо III • Тиша"),
        (.cubeEternity, "Гніздо IV • Вічність")
    ]

    var body: some View {
        MysteryModalShell(title: "Залізні Двері Шлюзу", subtitle: "Вівтар чотирьох Чорних Кубів", store: store) {
            Text("Встав усі 4 Чорні Куби Спогадів, щоб відчинити Шлюз і вийти на Причал Чорного Озера.")
                .font(.system(size: 12.5, design: .serif))
                .foregroundColor(Color(hex: 0xD7CCB8))
                .multilineTextAlignment(.center)

            VStack(spacing: 9) {
                ForEach(cubes, id: \.0) { cube, socketName in
                    let placed = store.gateCubesPlaced.contains(cube)
                    let owned = store.inventory.contains(cube)
                    HStack {
                        Image(systemName: "cube.fill")
                            .font(.system(size: 20))
                            .foregroundColor(placed ? cube.accentColor : Color.white.opacity(0.28))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(socketName)
                                .font(.system(size: 13.5, weight: .bold, design: .serif))
                                .foregroundColor(.white)
                            Text(placed ? "Активовано" : (owned ? "Готовий у інвентарі" : "Ще не знайдено"))
                                .font(.system(size: 10.5, design: .monospaced))
                                .foregroundColor(placed ? Color(hex: 0x4ADE80) : Color.white.opacity(0.5))
                        }
                        Spacer()
                        if !placed {
                            Button(owned ? "Вставити" : "—") {
                                guard owned else {
                                    HapticFeedback.shared.error()
                                    store.narrate("Потрібно знайти «\(cube.name)».")
                                    return
                                }
                                store.consumeItem(cube)
                                store.gateCubesPlaced.insert(cube)
                                HapticFeedback.shared.heavyMechanical()
                                AudioAtmosphere.shared.playPickup()
                                store.saveToDisk()

                                if store.gateCubesPlaced.count == 4 {
                                    store.markSolved("lake_gate")
                                    store.unlockRoom(.lakePier, message: "Чотири Куби злилися в один акорд! Залізні Двері Шлюзу відчинилися до Причалу Чорного Озера!")
                                    store.activePuzzle = nil
                                    store.moveToRoom(.lakePier)
                                }
                            }
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .foregroundColor(owned ? .white : .white.opacity(0.35))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(owned ? cube.accentColor.opacity(0.35) : Color.white.opacity(0.06), in: Capsule())
                        }
                    }
                    .padding(11)
                    .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 13))
                    .overlay(RoundedRectangle(cornerRadius: 13).stroke(placed ? cube.accentColor.opacity(0.6) : Color.white.opacity(0.14), lineWidth: 1))
                }
            }
        }
    }
}

// MARK: - 25. Final Stone Monolith on the Pier + Dual Story Endings

struct FinalMonolithPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var ring1 = 0 // 3-1-4-2
    @State private var ring2 = 0 // ТІНЬ
    @State private var ring3 = 0 // 03:45
    @State private var ring4 = 0 // XII-IV-VIII
    @State private var unlockedChoice = false

    private let opts1 = ["1-4-3-2", "3-1-4-2", "4-2-1-3", "2-3-1-4"]
    private let opts2 = ["ВОДА", "ПТАХ", "ТІНЬ", "ЧАС"]
    private let opts3 = ["12:00", "01:30", "03:45", "09:15"]
    private let opts4 = ["XII-IV-VIII", "III-VI-IX", "I-V-XI", "II-VII-X"]

    var body: some View {
        MysteryModalShell(title: "Моноліт Пам'яті", subtitle: "Причал Чорного Озера • Фінал", store: store) {
            if !unlockedChoice {
                Text("З'єднай на Моноліті чотири істини, здобуті в маєтку, щоб завершити Коло Пам'яті.")
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                VStack(spacing: 10) {
                    monolithRow(label: "Ритм Маяка", options: opts1, selection: $ring1)
                    monolithRow(label: "Слово Каміна", options: opts2, selection: $ring2)
                    monolithRow(label: "Час Острова", options: opts3, selection: $ring3)
                    monolithRow(label: "Сузір'я Птаха", options: opts4, selection: $ring4)
                }

                VintageActionButton(title: "Завершити Коло Пам'яті", icon: "hexagon.fill", accent: Color(hex: 0xF5B951)) {
                    if ring1 == 1 && ring2 == 2 && ring3 == 2 && ring4 == 0 {
                        HapticFeedback.shared.discovery()
                        AudioAtmosphere.shared.playDiscovery()
                        store.markSolved("final_monolith")
                        unlockedChoice = true
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Моноліт не резонує. Перевір усі чотири істини у Щоденнику.")
                    }
                }
            } else {
                VStack(spacing: 14) {
                    Image(systemName: "water.waves")
                        .font(.system(size: 38))
                        .foregroundColor(Color(hex: 0x93C5FD))

                    Text("Спогади повернулися повністю.\nТи і є Марко Ворон, чию свідомість батько сховав у часовій петлі над Чорним Озером, щоб урятувати від небуття 1924 року.\n\nЧовен перевізника вже біля причалу. Який шлях ти обереш?")
                        .font(.system(size: 13.5, design: .serif))
                        .foregroundColor(Color(hex: 0xF3E6CE))
                        .multilineTextAlignment(.center)

                    VintageActionButton(title: "Кінцівка I: Розбити петлю і прокинутись", icon: "sunrise.fill", accent: Color(hex: 0xF5B951)) {
                        store.endingReached = .awakening
                        store.saveToDisk()
                        store.activePuzzle = nil
                        store.showEndingScreen = true
                    }

                    VintageActionButton(title: "Кінцівка II: Стати новим Вартовим Озера", icon: "moon.stars.fill", accent: Color(hex: 0x818CF8)) {
                        store.endingReached = .guardian
                        store.saveToDisk()
                        store.activePuzzle = nil
                        store.showEndingScreen = true
                    }
                }
            }
        }
    }

    private func monolithRow(label: String, options: [String], selection: Binding<Int>) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12.5, weight: .bold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            Spacer()
            Button {
                selection.wrappedValue = (selection.wrappedValue + 1) % options.count
                HapticFeedback.shared.click()
                AudioAtmosphere.shared.playClick()
            } label: {
                Text(options[selection.wrappedValue])
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(width: 128, height: 38)
                    .background(Color(hex: 0x1D222C), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: 0xC89B54, opacity: 0.5), lineWidth: 1))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
    }
}
