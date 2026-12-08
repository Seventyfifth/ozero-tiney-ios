import SwiftUI

// MARK: - 11. Cellar 4-Pin Brass Lock (Key + 2-4-1-3)

struct CellarLockPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var pins: [Int] = [1, 1, 1, 1]

    var body: some View {
        MysteryModalShell(title: "Замок Підвалу", subtitle: "Чотири латунні штифти", store: store) {
            if store.unlockedRooms.contains(.cellar) {
                solvedBadge("Двері в Підвал Алхіміка вже відчинено.")
            } else {
                Text("Оглянь глибину вирізів на Ключі від підвалу та вистав усі 4 штифти на потрібну висоту (1–4).")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 8) {
                            Text("Ш\(i + 1)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(Color(hex: 0xD4A855))

                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.45))
                                    .frame(width: 44, height: 110)
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: [Color(hex: 0xF5D08A), Color(hex: 0x9A6F2E)], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 34, height: CGFloat(pins[i]) * 24)
                                    .padding(.bottom, 4)
                            }
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1))

                            Text("\(pins[i])")
                                .font(.system(size: 16, weight: .black, design: .monospaced))
                                .foregroundColor(.white)

                            Button("Зсунути") {
                                pins[i] = (pins[i] % 4) + 1
                                HapticFeedback.shared.click()
                                AudioAtmosphere.shared.playClick()
                            }
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5D08A))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.08), in: Capsule())
                        }
                    }
                }

                VintageActionButton(
                    title: store.inventory.contains(.cellarKey) ? "Повернути Ключ від підвалу" : "Потрібен Ключ від підвалу",
                    icon: "key.fill"
                ) {
                    guard store.inventory.contains(.cellarKey) else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Спершу знайди Ключ від підвалу (шукай у вітрині 5 банок).")
                        return
                    }
                    if pins == [2, 4, 1, 3] {
                        store.consumeItem(.cellarKey)
                        store.markSolved("cellar_lock")
                        store.unlockRoom(.cellar, message: "Засув піддався! Важкі двері ведуть униз, у Підвал Алхіміка.")
                        store.activePuzzle = nil
                    } else {
                        HapticFeedback.shared.error()
                        AudioAtmosphere.shared.playLocked()
                        store.narrate("Ключ застряг. Перевір цифри на Ключі від підвалу в описі інвентаря.")
                    }
                }
            }
        }
    }
}

// MARK: - 12. Hydraulic Water Jugs (8L / 5L / 3L -> Target 4L in 5L jug)

struct WaterJugsPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var selectedJug: Int? = nil

    private let capacities = [8, 5, 3]

    var body: some View {
        MysteryModalShell(title: "Гідравлічний резервуар", subtitle: "Задача переливання • Мета: 4 л у колбі B", store: store) {
            if store.isSolved("water_jugs") {
                solvedBadge("Рівно 4 літри відміряно! Ти забрав Ртуть, Чорну свічку та Воду Чорного озера.")
            } else {
                Text("Торкнись колби, з якої переливаєш, а потім — у яку наливаєш. Відміряй рівно 4 літри у середній (5 л) колбі.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                HStack(alignment: .bottom, spacing: 14) {
                    ForEach(0..<3, id: \.self) { i in
                        let cap = capacities[i]
                        let cur = store.jugs[i]
                        let maxH: CGFloat = CGFloat(cap) * 18.0
                        let curH: CGFloat = CGFloat(cur) * 18.0
                        let isSelected = selectedJug == i
                        let label = i == 0 ? "A (8л)" : (i == 1 ? "B (5л)" : "C (3л)")

                        Button {
                            tapJug(i)
                        } label: {
                            VStack(spacing: 6) {
                                Text("\(cur) л")
                                    .font(.system(size: 16, weight: .black, design: .monospaced))
                                    .foregroundColor(i == 1 && cur == 4 ? Color(hex: 0x4ADE80) : .white)

                                ZStack(alignment: .bottom) {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white.opacity(0.06))
                                        .frame(width: 74, height: maxH)
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(hex: 0x38BDF8), Color(hex: 0x0C4A6E)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 68, height: max(0, curH - 4))
                                        .padding(.bottom, 3)
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isSelected ? Color(hex: 0xF5B951) : Color.white.opacity(0.28), lineWidth: isSelected ? 2.5 : 1.2)
                                )

                                Text(label)
                                    .font(.system(size: 11.5, weight: .bold, design: .serif))
                                    .foregroundColor(i == 1 ? Color(hex: 0xF5D08A) : Color.white.opacity(0.75))
                            }
                        }
                    }
                }
                .padding(.vertical, 8)

                Button("Скинути колби (8 / 0 / 0)") {
                    HapticFeedback.shared.tap()
                    selectedJug = nil
                    store.jugs = [8, 0, 0]
                    store.saveToDisk()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func tapJug(_ idx: Int) {
        HapticFeedback.shared.tap()
        if let from = selectedJug {
            if from != idx {
                let amount = min(store.jugs[from], capacities[idx] - store.jugs[idx])
                if amount > 0 {
                    store.jugs[from] -= amount
                    store.jugs[idx] += amount
                    AudioAtmosphere.shared.playWaterPour()
                    store.saveToDisk()
                    if store.jugs[1] == 4 {
                        store.markSolved("water_jugs")
                        store.collectItem(.mercury, message: "Тиск вирівнявся! Відкрилась ніша: Колба ртуті, Чорна свічка та Вода Чорного озера.")
                        store.collectItem(.blackCandle, message: "Отримано Ртуть, Чорну свічку та Воду Озера!")
                        store.collectItem(.lakeWater, message: "Отримано Ртуть, Чорну свічку та Воду Озера!")
                        store.activePuzzle = nil
                    }
                } else {
                    AudioAtmosphere.shared.playLocked()
                }
            }
            selectedJug = nil
        } else if store.jugs[idx] > 0 {
            selectedJug = idx
            AudioAtmosphere.shared.playClick()
        }
    }
}

// MARK: - 13. Scales of Truth (6 Mystery Prime Weights: 2, 3, 5, 7, 11, 13g -> Balance 18g with 3!)

struct TruthScalesPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var altarMode: Bool = false
    @State private var leftPan: Set<Int> = []
    @State private var rightPan: Set<Int> = []
    @State private var includeRefOnRight: Bool = true

    private let names = ["α", "β", "γ", "δ", "ε", "ζ"]
    private let weights = [2, 3, 5, 7, 11, 13] // Hidden prime weights

    private var leftMass: Int {
        leftPan.reduce(0) { $0 + weights[$1] }
    }

    private var rightMass: Int {
        if altarMode { return 18 }
        return rightPan.reduce(0) { $0 + weights[$1] } + (includeRefOnRight ? 5 : 0)
    }

    private var tiltAngle: Double {
        if leftMass > rightMass { return -11 }
        if rightMass > leftMass { return 11 }
        return 0
    }

    private var rightPanLabel: String {
        if altarMode { return "Золоте Перо" }
        var parts: [String] = []
        if includeRefOnRight { parts.append("Еталон 5г") }
        for idx in rightPan.sorted() {
            parts.append(names[idx])
        }
        return parts.joined(separator: " + ")
    }

    var body: some View {
        MysteryModalShell(title: "Ваги Істини", subtitle: "Шість безіменних гир (2, 3, 5, 7, 11, 13 г)", store: store) {
            if store.isSolved("truth_scales") {
                solvedBadge("Золоте Перо врівноважено! Ти забрав Куб Тіні, Синю лінзу та Сльозу бурштину.")
            } else {
                Picker("Режим", selection: $altarMode) {
                    Text("Дослід (зважування)").tag(false)
                    Text("Вівтар Пера (18 г)").tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: altarMode) { _ in
                    leftPan = []
                    rightPan = []
                }

                // Visual Tilting Balance Beam
                VStack(spacing: 8) {
                    ZStack {
                        Rectangle()
                            .fill(Color(hex: 0xC89B54))
                            .frame(width: 220, height: 5)
                            .rotationEffect(.degrees(tiltAngle))
                            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: tiltAngle)
                        Circle()
                            .fill(Color(hex: 0xF5D08A))
                            .frame(width: 14, height: 14)
                    }
                    .frame(height: 54)

                    HStack(spacing: 12) {
                        panCard(
                            title: "Ліва чаша",
                            items: leftPan.sorted().map { names[$0] }.joined(separator: " + "),
                            emptyText: "Порожня"
                        )
                        panCard(
                            title: altarMode ? "Права: Перо (18 г)" : "Права чаша",
                            items: rightPanLabel,
                            emptyText: "Порожня"
                        )
                    }

                    Text(balanceStatusText)
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .foregroundColor(leftMass == rightMass && leftMass > 0 ? Color(hex: 0x4ADE80) : Color(hex: 0xF5D08A))
                }
                .padding(12)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))

                if !altarMode {
                    Toggle("Покласти Еталон 5 г на праву чашу", isOn: $includeRefOnRight)
                        .font(.system(size: 12.5, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xE5D8C0))
                        .tint(Color(hex: 0xC89B54))
                } else {
                    Text("Обери РІВНО 3 таємничі гирі на ліву чашу, щоб врівноважити Золоте Перо (18 г).")
                        .font(.system(size: 12, design: .serif))
                        .foregroundColor(Color(hex: 0xD7CCB8))
                        .multilineTextAlignment(.center)
                }

                // 6 Mystery Weights selector
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(0..<6, id: \.self) { i in
                        let inL = leftPan.contains(i)
                        let inR = rightPan.contains(i)
                        Button {
                            cycleWeight(i)
                        } label: {
                            VStack(spacing: 2) {
                                Text(names[i])
                                    .font(.system(size: 20, weight: .black, design: .serif))
                                    .foregroundColor(.white)
                                Text(inL ? "Ліворуч" : (inR ? "Праворуч" : "Стіл"))
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(inL ? Color(hex: 0x38BDF8) : (inR ? Color(hex: 0xF5B951) : Color.white.opacity(0.5)))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                inL ? Color(hex: 0x0EA5E9, opacity: 0.22) : (inR ? Color(hex: 0xF59E0B, opacity: 0.22) : Color.white.opacity(0.06)),
                                in: RoundedRectangle(cornerRadius: 11)
                            )
                            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.white.opacity(0.18), lineWidth: 1))
                        }
                    }
                }

                if altarMode {
                    VintageActionButton(title: "Зафіксувати Вівтар (3 гирі = 18 г)", icon: "scalemass.fill") {
                        if leftPan.count == 3 && leftMass == 18 {
                            store.markSolved("truth_scales")
                            store.collectItem(.cubeShadow, message: "Ваги завмерли в ідеальній рівновазі! Скриня відкрилась: Куб Тіні (2/4), Синя лінза та Сльоза бурштину!")
                            store.collectItem(.lensBlue, message: "Отримано Куб Тіні, Синю місячну лінзу та Сльозу бурштину!")
                            store.collectItem(.amber, message: "Отримано Куб Тіні, Синю місячну лінзу та Сльозу бурштину!")
                            store.activePuzzle = nil
                        } else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Потрібно РІВНО 3 гирі сумарною вагою 18 г. Скористайся режимом «Дослід» з еталоном 5 г!")
                        }
                    }
                }
            }
        }
    }

    private var balanceStatusText: String {
        if leftMass == 0 && rightMass == 0 { return "Поклади гирі на чаші" }
        if leftMass > rightMass { return "Ліва чаша важча ↙" }
        if rightMass > leftMass { return "Права чаша важча ↘" }
        return "ІДЕАЛЬНА РІВНОВАГА ⚖"
    }

    private func panCard(title: String, items: String, emptyText: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10.5, weight: .bold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            Text(items.isEmpty ? emptyText : items)
                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 10))
    }

    private func cycleWeight(_ i: Int) {
        HapticFeedback.shared.click()
        AudioAtmosphere.shared.playClick()
        if altarMode {
            if leftPan.contains(i) { leftPan.remove(i) } else { leftPan.insert(i) }
        } else {
            if leftPan.contains(i) {
                leftPan.remove(i)
                rightPan.insert(i)
            } else if rightPan.contains(i) {
                rightPan.remove(i)
            } else {
                leftPan.insert(i)
            }
        }
    }
}

// MARK: - 14. Alchemy Lab (3 Recipes)

struct AlchemyLabPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var chosen: Set<ItemID> = []
    @State private var useFire: Bool = true

    private let allReagents: [ItemID] = [.lakeWater, .ash, .mercury, .amber]

    var body: some View {
        MysteryModalShell(title: "Алхімічний стіл", subtitle: "Три формули з Трактату (#8)", store: store) {
            Text("Обери 3 реагенти (зібрані у маєтку) та режим пальника, щоб перегнати еліксир.")
                .font(.system(size: 12.5, design: .serif))
                .foregroundColor(Color(hex: 0xD7CCB8))
                .multilineTextAlignment(.center)

            // 4 Reagents status grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                ForEach(allReagents) { item in
                    let owned = store.collectedEver.contains(item)
                    let selected = chosen.contains(item)
                    Button {
                        guard owned else {
                            HapticFeedback.shared.error()
                            store.narrate("У тебе ще немає реагенту «\(item.name)».")
                            return
                        }
                        HapticFeedback.shared.tap()
                        AudioAtmosphere.shared.playClick()
                        if selected { chosen.remove(item) } else if chosen.count < 3 { chosen.insert(item) }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: item.symbol)
                                .foregroundColor(owned ? item.accentColor : Color.white.opacity(0.25))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(item.name)
                                    .font(.system(size: 11.5, weight: .bold, design: .serif))
                                    .foregroundColor(owned ? .white : Color.white.opacity(0.35))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                Text(owned ? (selected ? "У колбі" : "Наявний") : "Не знайдено")
                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(selected ? Color(hex: 0x4ADE80) : Color.white.opacity(0.45))
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(10)
                        .background(selected ? Color(hex: 0x10B981, opacity: 0.22) : Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? Color(hex: 0x4ADE80) : Color.white.opacity(0.14), lineWidth: 1))
                    }
                }
            }

            // Burner Toggle
            HStack {
                Text("Режим пальника:")
                    .font(.system(size: 13, weight: .semibold, design: .serif))
                    .foregroundColor(Color(hex: 0xE5D8C0))
                Spacer()
                Button {
                    useFire.toggle()
                    HapticFeedback.shared.click()
                    if useFire { AudioAtmosphere.shared.playFire() } else { AudioAtmosphere.shared.playClick() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: useFire ? "flame.fill" : "snowflake")
                        Text(useFire ? "НА ВОГНІ" : "ХОЛОД")
                    }
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(useFire ? Color(hex: 0xFB923C) : Color(hex: 0x38BDF8))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background((useFire ? Color(hex: 0xF97316) : Color(hex: 0x0EA5E9)).opacity(0.18), in: Capsule())
                    .overlay(Capsule().stroke((useFire ? Color(hex: 0xFB923C) : Color(hex: 0x38BDF8)).opacity(0.55), lineWidth: 1))
                }
            }
            .padding(11)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))

            VintageActionButton(title: "Перегнати суміш (\(chosen.count)/3)", icon: "flask.fill", accent: Color(hex: 0x10B981)) {
                brewPotion()
            }

            // Crafted checklist
            VStack(alignment: .leading, spacing: 5) {
                potionCheck("1. Розчинник іржі", done: store.collectedEver.contains(.rustSolvent))
                potionCheck("2. Світлоносна тінктура", done: store.collectedEver.contains(.luminousTincture))
                potionCheck("3. Еліксир ясності", done: store.collectedEver.contains(.clarityElixir))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(11)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func potionCheck(_ title: String, done: Bool) -> some View {
        HStack(spacing: 7) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundColor(done ? Color(hex: 0x4ADE80) : Color.white.opacity(0.35))
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .serif))
                .foregroundColor(done ? Color(hex: 0x86EFAC) : Color.white.opacity(0.75))
        }
    }

    private func brewPotion() {
        guard chosen.count == 3 else {
            HapticFeedback.shared.error()
            store.narrate("Потрібно додати рівно 3 реагенти.")
            return
        }
        AudioAtmosphere.shared.playWaterPour()

        if chosen == [.lakeWater, .ash, .mercury] && useFire {
            if !store.collectedEver.contains(.rustSolvent) {
                store.collectItem(.rustSolvent, message: "Зварено Розчинник іржі! Він очистить механізм Дідівського годинника у Вітальні.")
            } else {
                store.narrate("Ти вже зварив Розчинник іржі.")
            }
        } else if chosen == [.lakeWater, .amber, .mercury] && !useFire {
            if !store.collectedEver.contains(.luminousTincture) {
                store.collectItem(.luminousTincture, message: "Зварено Світлоносну тінктуру! Поєднай її в інвентарі з Чорною свічкою.")
            } else {
                store.narrate("Ти вже зварив Світлоносну тінктуру.")
            }
        } else if chosen == [.lakeWater, .ash, .amber] && useFire {
            if !store.collectedEver.contains(.clarityElixir) {
                store.collectItem(.clarityElixir, message: "Зварено Еліксир ясності! Застосуй його на Рунічному сейфі в Підвалі.")
            } else {
                store.narrate("Ти вже зварив Еліксир ясності.")
            }
        } else {
            HapticFeedback.shared.error()
            AudioAtmosphere.shared.playLocked()
            store.narrate("Колба задиміла й почорніла — невірна формула або температура! Перевір Алхімічний трактат (#8).")
        }

        chosen.removeAll()
        if store.collectedEver.contains(.rustSolvent) &&
            store.collectedEver.contains(.luminousTincture) &&
            store.collectedEver.contains(.clarityElixir) {
            store.markSolved("alchemy_all")
        }
    }
}

// MARK: - 15. Runic 4x4 Lights-Out Safe

struct RunicSafePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        MysteryModalShell(title: "Рунічний сейф 4×4", subtitle: "Матриця перемикання хрестом", store: store) {
            if store.isSolved("runic_safe") {
                solvedBadge("Сейф відкритий! Ти забрав Рубінове око та Ключ заводу для Механічного Ворона.")
            } else {
                if !store.safeSymbolRevealed {
                    Text("На дверцятах сейфа товстий шар чорної сажі — не видно, який символ потрібно скласти.")
                        .font(.system(size: 12.5, design: .serif))
                        .foregroundColor(Color(hex: 0xD7CCB8))
                        .multilineTextAlignment(.center)

                    VintageActionButton(
                        title: store.inventory.contains(.clarityElixir) ? "Змити сажу Еліксиром ясності" : "Потрібен Еліксир ясності",
                        icon: "eye.fill",
                        accent: Color(hex: 0x34D399)
                    ) {
                        if store.inventory.contains(.clarityElixir) {
                            store.consumeItem(.clarityElixir)
                            store.safeSymbolRevealed = true
                            HapticFeedback.shared.confirm()
                            AudioAtmosphere.shared.playWaterPour()
                            store.saveToDisk()
                            store.narrate("Сажа зійшла! Проявився цільовий символ «Око Ворони».")
                        } else {
                            HapticFeedback.shared.error()
                            AudioAtmosphere.shared.playLocked()
                            store.narrate("Звари Еліксир ясності на Алхімічному столі поруч.")
                        }
                    }
                } else {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Ціль: «Око Ворони»")
                                .font(.system(size: 13, weight: .bold, design: .serif))
                                .foregroundColor(Color(hex: 0xF5D08A))
                            Text("Натискання перемикає клітину і 4 сусідів хрестом.")
                                .font(.system(size: 11.5, design: .serif))
                                .foregroundColor(Color(hex: 0xC9BEA9))
                        }
                        Spacer()
                        // Mini target blueprint
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(10), spacing: 2), count: 4), spacing: 2) {
                            ForEach(0..<16, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(MysteryGameStore.runicSafeTarget[i] ? Color(hex: 0xF5B951) : Color.white.opacity(0.12))
                                    .frame(width: 10, height: 10)
                            }
                        }
                        .padding(6)
                        .background(Color.black.opacity(0.4), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(0..<16, id: \.self) { idx in
                        let lit = store.safeGrid[idx]
                        Button {
                            toggleCell(idx)
                        } label: {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(lit ? Color(hex: 0xF5B951, opacity: 0.85) : Color(hex: 0x1A1E26))
                                .frame(height: 54)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(lit ? Color(hex: 0xFEF08A) : Color.white.opacity(0.16), lineWidth: 1.4)
                                )
                                .shadow(color: lit ? Color(hex: 0xF5B951, opacity: 0.4) : .clear, radius: 6)
                        }
                    }
                }

                Button("Скинути матрицю") {
                    HapticFeedback.shared.tap()
                    store.safeGrid = MysteryGameStore.initialRunicSafeGrid()
                    store.saveToDisk()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func toggleCell(_ idx: Int) {
        HapticFeedback.shared.click()
        AudioAtmosphere.shared.playClick()
        MysteryGameStore.applySafeToggle(to: &store.safeGrid, index: idx)
        store.saveToDisk()

        if store.safeGrid == MysteryGameStore.runicSafeTarget {
            store.markSolved("runic_safe")
            store.collectItem(.rubyEye, message: "Рунічний сейф відчинено! Всередині Рубінове око та Ключ заводу!")
            store.collectItem(.windKey, message: "Отримано Рубінове око та Ключ заводу!")
            store.activePuzzle = nil
        }
    }
}

// MARK: - 16. Brass Observatory Telescope (Blue 240°/35° & Red 120°/15°)

struct TelescopePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    private var isBlueFocus: Bool {
        store.telescopeLens == "blue" && store.telescopeAzimuth == 240 && store.telescopeAltitude == 35
    }

    private var isRedFocus: Bool {
        store.telescopeLens == "red" && store.telescopeAzimuth == 120 && store.telescopeAltitude == 15
    }

    var body: some View {
        MysteryModalShell(title: "Латунний телескоп", subtitle: "Вежа Обсерваторії", store: store) {
            // Circular eyepiece view
            ZStack {
                Circle()
                    .fill(eyepieceColor)
                    .frame(width: 196, height: 196)
                    .overlay(Circle().stroke(Color(hex: 0xB88A44), lineWidth: 5))

                if isBlueFocus {
                    VStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 30))
                            .foregroundColor(Color(hex: 0x93C5FD))
                        Text("СУЗІР'Я ПТАХА")
                            .font(.system(size: 11, weight: .black, design: .serif))
                            .foregroundColor(.white)
                        Text("Сонце: XII (0)\nМісяць: IV (4)\nВорон: VIII (8)")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: 0xBAE6FD))
                            .multilineTextAlignment(.center)
                    }
                } else if isRedFocus {
                    VStack(spacing: 6) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color(hex: 0xFCA5A5))
                        Text("ВЕЖА ОСТРОВА")
                            .font(.system(size: 11, weight: .black, design: .serif))
                            .foregroundColor(.white)
                        Text("Час: 03:45\nМелодія: Ре–Фа–Соль\nЛя–Соль–Фа–До (+2)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: 0xFECACA))
                            .multilineTextAlignment(.center)
                    }
                } else {
                    VStack(spacing: 5) {
                        Image(systemName: "moon.stars")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.35))
                        Text(store.telescopeLens == "none" ? "Встав кольорову лінзу" : "Лише туман і темне небо…")
                            .font(.system(size: 11.5, design: .serif))
                            .foregroundColor(.white.opacity(0.65))
                            .multilineTextAlignment(.center)
                            .frame(width: 140)
                    }
                }
            }

            // Lens selector
            HStack(spacing: 8) {
                lensButton("Без лінзи", tag: "none", available: true, color: Color.gray)
                lensButton("Синя лінза", tag: "blue", available: store.collectedEver.contains(.lensBlue), color: Color(hex: 0x38BDF8))
                lensButton("Червона", tag: "red", available: store.collectedEver.contains(.lensRed), color: Color(hex: 0xEF4444))
            }

            // Azimuth & Altitude controls
            VStack(spacing: 10) {
                coordRow(label: "Азимут", value: store.telescopeAzimuth, unit: "°", minus: {
                    store.telescopeAzimuth = (store.telescopeAzimuth - 5 + 360) % 360
                    checkDiscovery()
                }, plus: {
                    store.telescopeAzimuth = (store.telescopeAzimuth + 5) % 360
                    checkDiscovery()
                })

                coordRow(label: "Висота", value: store.telescopeAltitude, unit: "°", minus: {
                    store.telescopeAltitude = max(0, store.telescopeAltitude - 5)
                    checkDiscovery()
                }, plus: {
                    store.telescopeAltitude = min(90, store.telescopeAltitude + 5)
                    checkDiscovery()
                })
            }

            HStack {
                Text("Синя (240°/35°): \(store.isSolved("telescope_blue") ? "✓" : "✗")")
                Spacer()
                Text("Червона (120°/15°): \(store.isSolved("telescope_red") ? "✓" : "✗")")
            }
            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
            .foregroundColor(Color(hex: 0xD4A855))
        }
    }

    private var eyepieceColor: Color {
        switch store.telescopeLens {
        case "blue": return Color(hex: 0x0B1E38)
        case "red":  return Color(hex: 0x300D14)
        default:     return Color(hex: 0x0A0E14)
        }
    }

    private func lensButton(_ title: String, tag: String, available: Bool, color: Color) -> some View {
        let active = store.telescopeLens == tag
        return Button {
            guard available else {
                HapticFeedback.shared.error()
                store.narrate("Ти ще не знайшов цю лінзу.")
                return
            }
            HapticFeedback.shared.click()
            AudioAtmosphere.shared.playClick()
            store.telescopeLens = tag
            checkDiscovery()
        } label: {
            Text(title)
                .font(.system(size: 11.5, weight: .bold, design: .serif))
                .foregroundColor(available ? .white : Color.white.opacity(0.35))
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(active ? color.opacity(0.35) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(active ? color : Color.white.opacity(0.15), lineWidth: active ? 1.5 : 1))
        }
    }

    private func coordRow(label: String, value: Int, unit: String, minus: @escaping () -> Void, plus: @escaping () -> Void) -> some View {
        HStack {
            Text("\(label):")
                .font(.system(size: 13, weight: .bold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            Spacer()
            Button("−5") { HapticFeedback.shared.tap(); AudioAtmosphere.shared.playClick(); minus() }
                .buttonStyle(MiniBrassButtonStyle())
            Text("\(value)\(unit)")
                .font(.system(size: 17, weight: .black, design: .monospaced))
                .foregroundColor(.white)
                .frame(width: 62)
            Button("+5") { HapticFeedback.shared.tap(); AudioAtmosphere.shared.playClick(); plus() }
                .buttonStyle(MiniBrassButtonStyle())
        }
    }

    private func checkDiscovery() {
        store.saveToDisk()
        if isBlueFocus && !store.isSolved("telescope_blue") {
            store.markSolved("telescope_blue")
            store.unlockNote("note_telescope_blue")
            store.narrate("У Синій лінзі проступило Сузір'я Птаха: Сонце XII (0), Місяць IV (4), Ворон VIII (8)! Записано в Щоденник.")
        }
        if isRedFocus && !store.isSolved("telescope_red") {
            store.markSolved("telescope_red")
            store.unlockNote("note_telescope_red")
            store.narrate("У Червоній лінзі видно годинник острова (03:45) та повну мелодію для клавесина! Записано в Щоденник.")
        }
    }
}

// MARK: - 17. Celestial Astrolabe (Coupled 3-Dial mod 12 -> Target [0, 4, 8])

struct AstrolabePuzzleView: View {
    @ObservedObject var store: MysteryGameStore

    private let romans = ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"]

    var body: some View {
        MysteryModalShell(title: "Небесна Астролябія", subtitle: "Зчеплені диски Сонця, Місяця й Ворона", store: store) {
            if store.isSolved("astrolabe") {
                solvedBadge("Відсік Астролябії відкритий! Ти забрав Золоту шестерню (24) та креслення Ворона.")
            } else {
                Text("Вистав три диски за сузір'ям із Синьої лінзи телескопа (Запис #9). Кожен важіль крутить два диски одночасно.")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                HStack(spacing: 10) {
                    dialBox(name: "Сонце", value: romans[store.astrolabeDials[0]], targetHit: store.astrolabeDials[0] == 0, icon: "sun.max.fill", color: Color(hex: 0xF5B951))
                    dialBox(name: "Місяць", value: romans[store.astrolabeDials[1]], targetHit: store.astrolabeDials[1] == 4, icon: "moon.fill", color: Color(hex: 0x93C5FD))
                    dialBox(name: "Ворон", value: romans[store.astrolabeDials[2]], targetHit: store.astrolabeDials[2] == 8, icon: "bird.fill", color: Color(hex: 0xC084FC))
                }

                VStack(spacing: 8) {
                    leverRow("Важіль A", effect: "Сонце +2, Місяць +1") { pullLever(0) }
                    leverRow("Важіль B", effect: "Місяць +2, Ворон +1") { pullLever(1) }
                    leverRow("Важіль C", effect: "Ворон +2, Сонце +1") { pullLever(2) }
                }

                Button("Скинути диски") {
                    HapticFeedback.shared.tap()
                    store.astrolabeDials = [2, 9, 10]
                    store.saveToDisk()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func dialBox(name: String, value: String, targetHit: Bool, icon: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .serif))
                .foregroundColor(targetHit ? Color(hex: 0x4ADE80) : .white)
            Text(name)
                .font(.system(size: 11, weight: .bold, design: .serif))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(targetHit ? Color(hex: 0x4ADE80) : color.opacity(0.4), lineWidth: 1.4))
    }

    private func leverRow(_ title: String, effect: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                Spacer()
                Text(effect)
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color(hex: 0xF5D08A))
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1))
        }
    }

    private func pullLever(_ idx: Int) {
        HapticFeedback.shared.click()
        AudioAtmosphere.shared.playClick()
        switch idx {
        case 0:
            store.astrolabeDials[0] = (store.astrolabeDials[0] + 2) % 12
            store.astrolabeDials[1] = (store.astrolabeDials[1] + 1) % 12
        case 1:
            store.astrolabeDials[1] = (store.astrolabeDials[1] + 2) % 12
            store.astrolabeDials[2] = (store.astrolabeDials[2] + 1) % 12
        default:
            store.astrolabeDials[2] = (store.astrolabeDials[2] + 2) % 12
            store.astrolabeDials[0] = (store.astrolabeDials[0] + 1) % 12
        }
        store.saveToDisk()

        if store.astrolabeDials == [0, 4, 8] {
            store.markSolved("astrolabe")
            store.collectItem(.gearGold, message: "Астролябія зійшлася в зеніті! Всередині Золота шестерня (24 зубці) та креслення Ворона.")
            store.unlockNote("note_raven")
            store.activePuzzle = nil
        }
    }
}

// MARK: - 18. 12-Key Clavichord (Transposed Melody: Мі-Соль-Ля-Сі-Ля-Соль-Ре = [4,7,9,11,9,7,2])

struct ClavichordPuzzleView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var played: [Int] = []

    private let noteNames = ["До","До#","Ре","Ре#","Мі","Фа","Фа#","Соль","Соль#","Ля","Ля#","Сі"]
    private let targetMelody = [4, 7, 9, 11, 9, 7, 2]

    var body: some View {
        MysteryModalShell(title: "Старовинний клавесин", subtitle: "Зіграй транспоновану мелодію (7 нот)", store: store) {
            if store.isSolved("clavichord") {
                solvedBadge("Резонатор клавесина відкритий! Ти вже забрав Срібний камертон.")
            } else {
                Text("Запис #10 містить повну партитуру й правило зсуву (+2 півтони вгору). Натискай клавіші — звук справжній!")
                    .font(.system(size: 12.5, design: .serif))
                    .foregroundColor(Color(hex: 0xD7CCB8))
                    .multilineTextAlignment(.center)

                // Recently played strip
                HStack(spacing: 5) {
                    if played.isEmpty {
                        Text("Торкайся клавіш нижче…")
                            .font(.system(size: 12, design: .serif))
                            .foregroundColor(.white.opacity(0.45))
                    } else {
                        ForEach(0..<played.count, id: \.self) { idx in
                            Text(noteNames[played[idx]])
                                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                .foregroundColor(Color(hex: 0xF5D08A))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.white.opacity(0.08), in: Capsule())
                        }
                    }
                }
                .frame(height: 30)

                // 12 chromatic keys cleanly arranged in 2 rows of 6 for crisp iPhone touch targets
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 8) {
                    ForEach(0..<12, id: \.self) { i in
                        let isSharp = noteNames[i].contains("#")
                        Button {
                            pressKey(i)
                        } label: {
                            VStack(spacing: 3) {
                                Text("\(i + 1)")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundColor(isSharp ? Color(hex: 0xD4A855) : Color.black.opacity(0.45))
                                Text(noteNames[i])
                                    .font(.system(size: 13.5, weight: .black, design: .serif))
                                    .foregroundColor(isSharp ? .white : Color(hex: 0x1A1614))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                isSharp ? Color(hex: 0x1B1D24) : Color(hex: 0xEFE4CC),
                                in: RoundedRectangle(cornerRadius: 10)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(hex: 0xC89B54, opacity: 0.65), lineWidth: 1.2)
                            )
                        }
                    }
                }

                Button("Очистити послідовність") {
                    HapticFeedback.shared.tap()
                    played.removeAll()
                }
                .font(.system(size: 12.5, weight: .semibold, design: .serif))
                .foregroundColor(Color(hex: 0xD4A855))
            }
        }
    }

    private func pressKey(_ idx: Int) {
        HapticFeedback.shared.tap()
        AudioAtmosphere.shared.playClavichordNote(idx)
        played.append(idx)
        if played.count > 7 {
            played.removeFirst()
        }
        if played == targetMelody {
            store.markSolved("clavichord")
            store.collectItem(.tuningFork, message: "Акорд відлунив по всьому дому! Кришка клавесина піднялась — всередині Срібний камертон (2–5–3–1).")
            store.activePuzzle = nil
        }
    }
}
