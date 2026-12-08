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
                // Atmospheric painted scene card with 3 ravens outside window
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [Color(hex: 0x1B1F29), Color(hex: 0x111216)], startPoint: .top, endPoint: .bottom))
                        .frame(height: 150)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(hex: 0xB88A44), lineWidth: 3))

                    HStack(spacing: 16) {
                        portraitFigure(name: "Август", dates: "1868–1927", icon: "person.fill")
                        portraitFigure(name: "Олена", dates: "1874–1919", icon: "person.fill")
                        portraitFigure(name: "Марко", dates: "1901–1924", icon: "person.fill")
                    }
                    .padding(.top, 26)

                    // Painted window at top-right with 3 black birds!
                    VStack(spacing: 3) {
                        HStack(spacing: 4) {
                            Image(systemName: "bird.fill").font(.system(size: 11))
                            Image(systemName: "bird.fill").font(.system(size: 10)).offset(y: -4)
                            Image(systemName: "bird.fill").font(.system(size: 11))
                        }
                        .foregroundColor(Color(hex: 0x0C0F14))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(hex: 0xA8C5D6, opacity: 0.72), in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(hex: 0x4A3A28), lineWidth: 1.5))
                    .offset(x: 112, y: -44)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("На бронзовій табличці внизу рами викарбувано:")
                        .font(.system(size: 12, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xD4A855))
                    Text("• Август Ворон (1868 – зник у 1927)\n• Олена Ворон (1874 – 1919)\n• Марко Ворон (1901 – 1924)\nЗа намальованим вікном летять три чорні птахи.")
                        .font(.system(size: 13, weight: .medium, design: .serif))
                        .foregroundColor(Color(hex: 0xEDE2CC))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func portraitFigure(name: String, dates: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(Color(hex: 0xC8B79E))
            Text(name)
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundColor(Color(hex: 0xF2E5CA))
            Text(dates)
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: 0xD4A855))
        }
        .frame(width: 78)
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
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(store.fireLit
                          ? LinearGradient(colors: [Color(hex: 0x3B1508), Color(hex: 0x160907)], startPoint: .bottom, endPoint: .top)
                          : LinearGradient(colors: [Color(hex: 0x1E1C1E), Color(hex: 0x0E0D0F)], startPoint: .bottom, endPoint: .top))
                    .frame(height: 150)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: 0x6B4C35), lineWidth: 2))

                VStack(spacing: 8) {
                    Image(systemName: store.fireLit ? "flame.fill" : "smoke.fill")
                        .font(.system(size: 46))
                        .foregroundColor(store.fireLit ? Color(hex: 0xFB923C) : Color(hex: 0x9CA3AF))
                    Text(statusText)
                        .font(.system(size: 13, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xF3E6CE))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }
            }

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
            return "Під товстим шаром холодного попелу щось поблискує металом."
        }
    }
}

// MARK: - 4. Fogged Window & Blinking Lighthouse (3 - 1 - 4 - 2)

struct WindowLighthousePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "Вікно на Чорне Озеро", subtitle: "Сигнал далекого маяка", store: store) {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
                let cycle = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 12.0)
                let lit = isBeaconLit(cycle: cycle)
                let groupIdx = currentGroup(cycle: cycle)

                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient(colors: [Color(hex: 0x071320), Color(hex: 0x132838), Color(hex: 0x070E16)], startPoint: .top, endPoint: .bottom))
                        .frame(height: 200)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: 0x5B4636), lineWidth: 3))

                    if store.windowWiped {
                        VStack(spacing: 12) {
                            ZStack {
                                if lit {
                                    Circle()
                                        .fill(Color(hex: 0xFCD34D, opacity: 0.35))
                                        .frame(width: 96, height: 96)
                                    Circle()
                                        .fill(Color(hex: 0xFEF9C3))
                                        .frame(width: 24, height: 24)
                                } else {
                                    Circle()
                                        .fill(Color.white.opacity(0.12))
                                        .frame(width: 14, height: 14)
                                }
                            }
                            .frame(height: 96)

                            Text(groupIdx == 0 ? "Пауза між циклами…" : "Серія спалахів #\(groupIdx) — рахуй уважно!")
                                .font(.system(size: 12.5, weight: .bold, design: .serif))
                                .foregroundColor(Color(hex: 0xE5D7BC))
                        }
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: 0x94A3B8, opacity: 0.52))
                                .frame(height: 200)
                            VStack(spacing: 8) {
                                Image(systemName: "cloud.fog.fill")
                                    .font(.system(size: 38))
                                    .foregroundColor(.white.opacity(0.8))
                                Text("Скло вкрите густою парою й сажею.")
                                    .font(.system(size: 13, weight: .semibold, design: .serif))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
            }

            if !store.windowWiped {
                VintageActionButton(title: store.inventory.contains(.cloth) ? "Витерти скло Лляною ганчіркою" : "Потрібна Лляна ганчірка (зі столу)", icon: "sparkles") {
                    if store.inventory.contains(.cloth) {
                        store.windowWiped = true
                        store.consumeItem(.cloth)
                        store.unlockNote("note_radio_freq")
                        store.markSolved("window_wiped")
                        store.narrate("Скло чисте! У тумані за озером блимає маяк. Порахуй кількість спалахів у кожній із 4 серій.")
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Потрібна ганчірка — оглянь стіл у цьому ж кабінеті.")
                    }
                }
            } else {
                Text("Маяк повторює 4 серії спалахів по колу. Запам'ятай числа для верхньої шухляди столу.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xC9BEA9))
                    .multilineTextAlignment(.center)
            }
        }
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
    private let jarIcons = ["eye.fill", "ladybug.fill", "hurricane", "fossil.shell.fill", "key.fill"]
    private let jarColors: [Color] = [
        Color(hex: 0xEF4444), Color(hex: 0xA855F7), Color(hex: 0xF59E0B), Color(hex: 0x38BDF8), Color(hex: 0xE2C799)
    ]

    var body: some View {
        MysteryModalShell(title: "Вітрина 5 експонатів", subtitle: "Логічна загадка сусідства", store: store) {
            if store.isSolved("jars_shelf") {
                solvedBadge("Вітрина відчинена! Ти забрав Сталеву пружину та Ключ від підвалу.")
            } else {
                Text("Торкнись двох банок, щоб поміняти їх місцями. Розстав усі 5 за правилами із Запису #3 Щоденника.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                HStack(spacing: 6) {
                    ForEach(0..<5, id: \.self) { slot in
                        let jarID = store.jarOrder[slot]
                        let isSelected = pickedSlot == slot
                        Button {
                            handleSlotTap(slot)
                        } label: {
                            VStack(spacing: 6) {
                                Text("\(slot + 1)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: 0xD4A855))
                                Image(systemName: jarIcons[jarID])
                                    .font(.system(size: 22))
                                    .foregroundColor(jarColors[jarID])
                                Text(jarNames[jarID])
                                    .font(.system(size: 10, weight: .bold, design: .serif))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 92)
                            .background(
                                isSelected ? Color(hex: 0xD4A855, opacity: 0.25) : Color.white.opacity(0.06),
                                in: RoundedRectangle(cornerRadius: 12)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isSelected ? Color(hex: 0xF5B951) : Color.white.opacity(0.18), lineWidth: isSelected ? 2 : 1)
                            )
                        }
                    }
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
