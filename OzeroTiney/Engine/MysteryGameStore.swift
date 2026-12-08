import Foundation
import SwiftUI
import Combine

@MainActor
final class MysteryGameStore: ObservableObject {
    static let shared = MysteryGameStore()

    private let saveKey = "ozero_tiney_save_v1"

    // Navigation & UI
    @Published var showTitleScreen: Bool = true
    @Published var currentRoom: RoomID = .study
    @Published var unlockedRooms: Set<RoomID> = [.parlor, .study, .mirrorRoom, .hall]
    @Published var activePuzzle: PuzzleModalID? = nil
    @Published var showNotebook: Bool = false
    @Published var showMapSheet: Bool = false
    @Published var showEndingScreen: Bool = false

    // Inventory & Selection
    @Published var inventory: [ItemID] = []
    @Published var collectedEver: Set<ItemID> = []
    @Published var selectedItem: ItemID? = nil

    // Story & Feedback
    @Published var solvedPuzzles: Set<String> = []
    @Published var unlockedNotes: [String] = ["note_intro"]
    @Published var narrativeText: String = "Ти прокидаєшся у тихому кабінеті над Чорним Озером. Надворі йде дощ."
    @Published var unreadNotesCount: Int = 1

    // Room & Mechanism Flags
    @Published var windowWiped: Bool = false
    @Published var ashCleared: Bool = false
    @Published var fireLit: Bool = false
    @Published var radioKnobPlaced: Bool = false
    @Published var clockRustCleaned: Bool = false
    @Published var clockGearsPlaced: Set<ItemID> = []
    @Published var mirrorCandlePlaced: Bool = false
    @Published var mirrorCandleLit: Bool = false
    @Published var safeSymbolRevealed: Bool = false
    @Published var ravenPartsPlaced: Set<ItemID> = []
    @Published var gateCubesPlaced: Set<ItemID> = []

    // Stateful Interactive Puzzles
    // Jars order indices: 0=Око, 1=Метелик, 2=Пружина, 3=Мушля, 4=Ключ (Target: [0, 1, 2, 3, 4])
    @Published var jarOrder: [Int] = [3, 0, 4, 2, 1]
    // Power Board: start [F, T, F, T, F, T]; flipping switches 0, 2, 4 -> all true!
    @Published var powerSwitches: [Bool] = [false, true, false, true, false, true]
    // Concentric Painting Rings: start [3, 3, 1, 4]; target [0, 0, 0, 0]
    @Published var paintingRings: [Int] = [3, 3, 1, 4]
    // Water Jugs (8, 5, 3): start [8, 0, 0]; target jugs[1] == 4
    @Published var jugs: [Int] = [8, 0, 0]
    // Runic Safe 4x4 Lights-Out (computed backward from target Eye pattern by toggling 0, 5, 10, 15)
    @Published var safeGrid: [Bool] = MysteryGameStore.initialRunicSafeGrid()
    // Astrolabe Dials mod 12: start [2, 9, 10]; target [0, 4, 8]
    @Published var astrolabeDials: [Int] = [2, 9, 10]
    // Telescope
    @Published var telescopeLens: String = "none" // "none", "blue", "red"
    @Published var telescopeAzimuth: Int = 180
    @Published var telescopeAltitude: Int = 45

    // Stats & Settings
    @Published var playTimeSeconds: Double = 0
    @Published var hintsUsed: Int = 0
    @Published var endingReached: EndingType? = nil
    @Published var soundEnabled: Bool = true {
        didSet {
            AudioAtmosphere.shared.setEnabled(soundEnabled)
        }
    }

    var hasSavedProgress: Bool {
        UserDefaults.standard.data(forKey: saveKey) != nil && (solvedPuzzles.count > 0 || collectedEver.count > 0 || playTimeSeconds > 8)
    }

    var totalPuzzlesCount: Int { 22 }

    var progressFraction: Double {
        min(1.0, Double(solvedPuzzles.count) / Double(totalPuzzlesCount))
    }

    // Target pattern for 4x4 Runic Safe ("Око Ворони" diamond)
    static let runicSafeTarget: [Bool] = [
        false, true,  true,  false,
        true,  false, false, true,
        true,  false, false, true,
        false, true,  true,  false
    ]

    static func initialRunicSafeGrid() -> [Bool] {
        var g = runicSafeTarget
        for idx in [0, 5, 10, 15] {
            applySafeToggle(to: &g, index: idx)
        }
        return g
    }

    static func applySafeToggle(to grid: inout [Bool], index: Int) {
        let r = index / 4
        let c = index % 4
        let offsets = [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)]
        for (dr, dc) in offsets {
            let nr = r + dr
            let nc = c + dc
            if nr >= 0 && nr < 4 && nc >= 0 && nc < 4 {
                grid[nr * 4 + nc].toggle()
            }
        }
    }

    private var timerCancellable: AnyCancellable?

    private init() {
        loadFromDisk()
        startPlayTimer()
    }

    private func startPlayTimer() {
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.showTitleScreen, !self.showEndingScreen else { return }
                self.playTimeSeconds += 1
            }
    }

    // MARK: - New Game / Continue

    func continueGame() {
        HapticFeedback.shared.tap()
        AudioAtmosphere.shared.startAmbience()
        AudioAtmosphere.shared.playClick()
        showTitleScreen = false
    }

    func startFreshGame() {
        HapticFeedback.shared.confirm()
        AudioAtmosphere.shared.startAmbience()
        AudioAtmosphere.shared.playDiscovery()

        currentRoom = .study
        unlockedRooms = [.parlor, .study, .mirrorRoom, .hall]
        activePuzzle = nil
        showNotebook = false
        showMapSheet = false
        showEndingScreen = false

        inventory = []
        collectedEver = []
        selectedItem = nil
        solvedPuzzles = []
        unlockedNotes = ["note_intro"]
        unreadNotesCount = 1
        narrativeText = "1927 рік. Ти прокидаєшся у маєтку Августа Ворона над Чорним Озером. Оглянь стіл і вікно."

        windowWiped = false
        ashCleared = false
        fireLit = false
        radioKnobPlaced = false
        clockRustCleaned = false
        clockGearsPlaced = []
        mirrorCandlePlaced = false
        mirrorCandleLit = false
        safeSymbolRevealed = false
        ravenPartsPlaced = []
        gateCubesPlaced = []

        jarOrder = [3, 0, 4, 2, 1]
        powerSwitches = [false, true, false, true, false, true]
        paintingRings = [3, 3, 1, 4]
        jugs = [8, 0, 0]
        safeGrid = Self.initialRunicSafeGrid()
        astrolabeDials = [2, 9, 10]
        telescopeLens = "none"
        telescopeAzimuth = 180
        telescopeAltitude = 45

        playTimeSeconds = 0
        hintsUsed = 0
        endingReached = nil
        showTitleScreen = false
        saveToDisk()
    }

    // MARK: - Persistence (Instant Autosave on Every Interaction!)

    func saveToDisk() {
        let payload = MysterySavePayload(
            currentRoom: currentRoom,
            unlockedRooms: unlockedRooms,
            inventory: inventory,
            collectedEver: collectedEver,
            solvedPuzzles: solvedPuzzles,
            unlockedNotes: unlockedNotes,
            windowWiped: windowWiped,
            ashCleared: ashCleared,
            fireLit: fireLit,
            radioKnobPlaced: radioKnobPlaced,
            clockRustCleaned: clockRustCleaned,
            clockGearsPlaced: clockGearsPlaced,
            mirrorCandlePlaced: mirrorCandlePlaced,
            mirrorCandleLit: mirrorCandleLit,
            safeSymbolRevealed: safeSymbolRevealed,
            ravenPartsPlaced: ravenPartsPlaced,
            gateCubesPlaced: gateCubesPlaced,
            jarOrder: jarOrder,
            powerSwitches: powerSwitches,
            paintingRings: paintingRings,
            jugs: jugs,
            safeGrid: safeGrid,
            astrolabeDials: astrolabeDials,
            telescopeLens: telescopeLens,
            telescopeAzimuth: telescopeAzimuth,
            telescopeAltitude: telescopeAltitude,
            playTimeSeconds: playTimeSeconds,
            hintsUsed: hintsUsed,
            endingReached: endingReached
        )
        if let data = try? JSONEncoder().encode(payload) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }

    private func loadFromDisk() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let p = try? JSONDecoder().decode(MysterySavePayload.self, from: data) else {
            return
        }
        currentRoom = p.currentRoom
        unlockedRooms = p.unlockedRooms
        inventory = p.inventory
        collectedEver = p.collectedEver
        solvedPuzzles = p.solvedPuzzles
        unlockedNotes = p.unlockedNotes
        windowWiped = p.windowWiped
        ashCleared = p.ashCleared
        fireLit = p.fireLit
        radioKnobPlaced = p.radioKnobPlaced
        clockRustCleaned = p.clockRustCleaned
        clockGearsPlaced = p.clockGearsPlaced
        mirrorCandlePlaced = p.mirrorCandlePlaced
        mirrorCandleLit = p.mirrorCandleLit
        safeSymbolRevealed = p.safeSymbolRevealed
        ravenPartsPlaced = p.ravenPartsPlaced
        gateCubesPlaced = p.gateCubesPlaced
        jarOrder = p.jarOrder.count == 5 ? p.jarOrder : [3, 0, 4, 2, 1]
        powerSwitches = p.powerSwitches.count == 6 ? p.powerSwitches : [false, true, false, true, false, true]
        paintingRings = p.paintingRings.count == 4 ? p.paintingRings : [3, 3, 1, 4]
        jugs = p.jugs.count == 3 ? p.jugs : [8, 0, 0]
        safeGrid = p.safeGrid.count == 16 ? p.safeGrid : Self.initialRunicSafeGrid()
        astrolabeDials = p.astrolabeDials.count == 3 ? p.astrolabeDials : [2, 9, 10]
        telescopeLens = p.telescopeLens
        telescopeAzimuth = p.telescopeAzimuth
        telescopeAltitude = p.telescopeAltitude
        playTimeSeconds = p.playTimeSeconds
        hintsUsed = p.hintsUsed
        endingReached = p.endingReached
        unreadNotesCount = 0
    }

    // MARK: - Core Actions & Inventory Helpers

    func narrate(_ text: String) {
        narrativeText = text
    }

    func moveToRoom(_ room: RoomID) {
        guard unlockedRooms.contains(room) else {
            HapticFeedback.shared.error()
            AudioAtmosphere.shared.playLocked()
            narrate("Шлях до «\(room.title)» ще зачинений.")
            return
        }
        HapticFeedback.shared.tap()
        AudioAtmosphere.shared.playWoodCreak()
        currentRoom = room
        selectedItem = nil
        narrate("Ти переходиш у: \(room.title).")
        saveToDisk()
    }

    func unlockRoom(_ room: RoomID, message: String) {
        unlockedRooms.insert(room)
        HapticFeedback.shared.discovery()
        AudioAtmosphere.shared.playDiscovery()
        narrate(message)
        saveToDisk()
    }

    func collectItem(_ item: ItemID, message: String) {
        guard !collectedEver.contains(item) else { return }
        collectedEver.insert(item)
        inventory.append(item)
        HapticFeedback.shared.confirm()
        AudioAtmosphere.shared.playPickup()
        narrate(message)
        saveToDisk()
    }

    func consumeItem(_ item: ItemID) {
        inventory.removeAll { $0 == item }
        if selectedItem == item { selectedItem = nil }
        saveToDisk()
    }

    func unlockNote(_ noteID: String) {
        guard !unlockedNotes.contains(noteID) else { return }
        unlockedNotes.append(noteID)
        unreadNotesCount += 1
        AudioAtmosphere.shared.playPaper()
        saveToDisk()
    }

    func markSolved(_ puzzleKey: String) {
        if !solvedPuzzles.contains(puzzleKey) {
            solvedPuzzles.insert(puzzleKey)
            HapticFeedback.shared.discovery()
            AudioAtmosphere.shared.playDiscovery()
        }
        saveToDisk()
    }

    func isSolved(_ key: String) -> Bool {
        solvedPuzzles.contains(key)
    }

    /// Tapping an item in the inventory bar: selects it, OR combines compatible items!
    func tapInventoryItem(_ item: ItemID) {
        HapticFeedback.shared.tap()
        if let current = selectedItem, current != item {
            // Check item-to-item combination!
            let pair: Set<ItemID> = [current, item]
            if pair == [.blackCandle, .luminousTincture] {
                consumeItem(.blackCandle)
                consumeItem(.luminousTincture)
                collectItem(.chargedCandle, message: "Ти просочив Чорну свічку Світлоносною тінктурою! Тепер вона готова до ритуалу перед Дзеркалом.")
                markSolved("combine_candle")
                return
            }
        }

        if selectedItem == item {
            selectedItem = nil
            narrate("Предмет сховано.")
        } else {
            selectedItem = item
            narrate("\(item.name): \(item.description)")
        }
    }

    // MARK: - Direct Scene Hotspot Interactions

    func tapHotspot(_ id: String) {
        HapticFeedback.shared.tap()

        switch id {
        // STUDY (Кабінет)
        case "study_cloth":
            if !collectedEver.contains(.cloth) {
                collectItem(.cloth, message: "Ти взяв лляну ганчірку зі столу. Скло вікна запітніло — спробуй його витерти.")
                unlockNote("note_radio_freq")
            } else {
                unlockNote("note_radio_freq")
                narrate("На столі лежить лист Августа та нотатка про радіочастоти (перевір Щоденник).")
            }
        case "study_window":
            if !windowWiped && selectedItem == .cloth {
                narrate("Проведи пальцем по запотілому склу, щоб стерти пару ганчіркою!")
            }
            activePuzzle = .windowLighthouse
        case "study_drawer_top":
            activePuzzle = .deskTopDrawer
        case "study_radio":
            activePuzzle = .radioTuner
        case "study_caesar":
            activePuzzle = .caesarWheel

        // PARLOR (Вітальня)
        case "parlor_portrait":
            activePuzzle = .portrait
        case "parlor_box":
            activePuzzle = .portraitBox
        case "parlor_fireplace":
            activePuzzle = .fireplace
        case "parlor_clock":
            activePuzzle = .grandfatherClock

        // MIRROR ROOM (Кімната Дзеркал)
        case "mirror_jars":
            activePuzzle = .jarsShelf
        case "mirror_clavichord":
            activePuzzle = .clavichord
        case "mirror_glass":
            if isSolved("mirror_ritual") {
                moveToRoom(.mirrorRealm)
            } else {
                activePuzzle = .mirrorRitual
            }
        case "mirror_cellar_door":
            if unlockedRooms.contains(.cellar) {
                moveToRoom(.cellar)
            } else {
                activePuzzle = .cellarLock
            }

        // HALL (Хол)
        case "hall_power":
            activePuzzle = .powerBoard
        case "hall_painting":
            activePuzzle = .concentricPainting
        case "hall_tower_hatch":
            if unlockedRooms.contains(.tower) {
                moveToRoom(.tower)
            } else {
                AudioAtmosphere.shared.playLocked()
                narrate("Люк до Вежі Обсерваторії занадто високо. Потрібно подати живлення на противагу через електрощиток у Холі.")
            }
        case "hall_gate":
            if unlockedRooms.contains(.lakePier) {
                moveToRoom(.lakePier)
            } else {
                activePuzzle = .lakeGate
            }

        // CELLAR (Підвал)
        case "cellar_jugs":
            activePuzzle = .waterJugs
        case "cellar_scales":
            activePuzzle = .truthScales
        case "cellar_alchemy":
            unlockNote("note_alchemy")
            activePuzzle = .alchemyLab
        case "cellar_safe":
            activePuzzle = .runicSafe
        case "cellar_exit":
            moveToRoom(.mirrorRoom)

        // TOWER (Вежа)
        case "tower_telescope":
            activePuzzle = .telescope
        case "tower_astrolabe":
            activePuzzle = .astrolabe
        case "tower_raven":
            activePuzzle = .mechanicalRaven
        case "tower_exit":
            moveToRoom(.hall)

        // MIRROR REALM (Дзеркальний Вимір)
        case "realm_knight":
            activePuzzle = .knightTour
        case "realm_shadow":
            if isSolved("knight_tour") {
                activePuzzle = .shadowTrial
            } else {
                AudioAtmosphere.shared.playLocked()
                narrate("Тінь мовчить. Спершу запали дзеркальний вівтар — пройди шаховий етюд коня на підлозі.")
            }
        case "realm_exit":
            moveToRoom(.mirrorRoom)

        // LAKE PIER (Причал)
        case "pier_monolith":
            activePuzzle = .finalMonolith
        case "pier_back":
            moveToRoom(.hall)

        default:
            break
        }
    }

    // MARK: - Dynamic Context-Aware 3-Tier Hint Engine

    func currentNextHint() -> HintStep {
        if !collectedEver.contains(.cloth) {
            return HintStep(
                title: "Перший крок у Кабінеті",
                tier1: "Оглянь письмовий стіл у Кабінеті письменника.",
                tier2: "Торкнись тканини біля лампи, щоб підібрати Лляну ганчірку й прочитати нотатку.",
                tier3: "Візьми Лляну ганчірку зі столу, обери її в нижній панелі та торкнись запотілого вікна."
            )
        }
        if !isSolved("desk_top") {
            return HintStep(
                title: "Вікно, Маяк і Верхня шухляда",
                tier1: "Витри вікно в Кабінеті й уважно порахуй серії спалахів маяка за озером.",
                tier2: "Маяк блимає чотирма серіями з паузами між ними. Це 4-значний код для верхньої шухляди столу.",
                tier3: "Введи код 3 – 1 – 4 – 2 на замку верхньої шухляди столу в Кабінеті."
            )
        }
        if !isSolved("portrait_box") {
            return HintStep(
                title: "Портрет і Скринька у Вітальні",
                tier1: "Перейди у Вітальню (стрілка ліворуч) і вивчи сімейний портрет Воронських разом із Записом #3 у Щоденнику.",
                tier2: "Остання цифра року зникнення Августа (1927→7), різниця смертей Олени й Марка (1924−1919=5), кількість птахів за вікном (3).",
                tier3: "Вистав на скриньці у Вітальні код 7 – 5 – 3."
            )
        }
        if !fireLit {
            return HintStep(
                title: "Камін у Вітальні",
                tier1: "Використай знайдену Кочергу на попелі в каміні, а потім запали дрова.",
                tier2: "Обери Кочергу в інвентарі → торкнись каміна. Потім обери Сірники → запали дрова.",
                tier3: "Розворуши попіл Кочергою (отримаєш партитуру й табличку шифру), потім запали дрова Сірниками (випаде Ручка радіо і Попіл)."
            )
        }
        if !isSolved("jars_shelf") {
            return HintStep(
                title: "5 Банок у Кімнаті Дзеркал",
                tier1: "Перечитай 4 правила розміщення банок у Записі #3 Щоденника.",
                tier2: "Ключ стоїть на 5-му місці. Око безпосередньо ліворуч від Метелика, а Пружина — між Метеликом і Мушлею.",
                tier3: "Розстав банки зліва направо так: Око — Метелик — Пружина — Мушля — Ключ."
            )
        }
        if !isSolved("radio_1028") || !isSolved("radio_964") {
            return HintStep(
                title: "Радіоприймач «Хвиля-1927»",
                tier1: "Встав Ручку радіо в приймач у Кабінеті й налаштуй дві частоти із Запису #2.",
                tier2: "Покрути повзунок на 96.4 МГц і на 102.8 МГц, щоб записати обидва перехоплення у Щоденник.",
                tier3: "Частота 96.4 дає координати телескопа (240° / 35°), а 102.8 — ключ шифру Цезаря (СІМ)."
            )
        }
        if !isSolved("caesar_wheel") {
            return HintStep(
                title: "Шифратор Цезаря в Кабінеті",
                tier1: "На обпаленій табличці з каміна 4 літери: Щ – О – Ф – Ґ. Зсув відомий із радіо 102.8.",
                tier2: "Вистав на диску шифратора зсув 7 і знайди, які літери перетворюються на Щ, О, Ф, Ґ.",
                tier3: "Розшифроване слово — Т І Н Ь. Введи його на замку шифратора."
            )
        }
        if !isSolved("power_board") {
            return HintStep(
                title: "Електрощиток у Холі",
                tier1: "Перейди в Хол і увімкни всі 6 індикаторів живлення, щоб опустити люк до Вежі.",
                tier2: "Кожен тумблер перемикає 3 лампи. Спробуй натиснути три непарні тумблери (якщо рахувати з 1).",
                tier3: "З початкового стану натисни тумблери №1, №3 та №5 — загоряться всі 6 ламп."
            )
        }
        if !isSolved("concentric_painting") {
            return HintStep(
                title: "Картина «Чотири Пори Озера» в Холі",
                tier1: "Вирівняй усі 4 кільця картини так, щоб мітки зійшлися вгорі (на 12 годин).",
                tier2: "Кнопки обертають пари зчеплених кілець. Звертай увагу, на скільки поділок зсувається кожне кільце.",
                tier3: "З початкового положення натисни: Кільце I (3 рази), Кільце II (2 рази), Кільце III (3 рази), Кільце IV (1 раз)."
            )
        }
        if !unlockedRooms.contains(.cellar) {
            return HintStep(
                title: "Двері в Підвал (Кімната Дзеркал)",
                tier1: "Оглянь опис Латунного ключа з вітрини банок — на його зубцях вказано висоту штифтів.",
                tier2: "Вистав 4 штифти замка за глибиною вирізів ключа.",
                tier3: "Встав Ключ від підвалу й вистав штифти: 2 – 4 – 1 – 3."
            )
        }
        if !isSolved("water_jugs") {
            return HintStep(
                title: "Гідравлічні колби (Підвал)",
                tier1: "Потрібно відміряти рівно 4 літри чорної води в середній 5-літровій колбі.",
                tier2: "Спочатку наповни 5л із 8л, перелий 3л у малу колбу, вилий малу назад у 8л і перелий залишок 2л у малу.",
                tier3: "Кроки: 8→5 (3,5,0), 5→3 (3,2,3), 3→8 (6,2,0), 5→3 (6,0,2), 8→5 (1,5,2), 5→3 (1,4,3)!"
            )
        }
        if !isSolved("truth_scales") {
            return HintStep(
                title: "Ваги Істини (Підвал)",
                tier1: "Шість гир важать 2, 3, 5, 7, 11 і 13 г. Використовуй еталонну гирю 5 г, щоб вирахувати кожну.",
                tier2: "На вівтарній чаші потрібно врівноважити Золоте Перо (18 г) рівно трьома таємничими гирями.",
                tier3: "Поклади на ліву чашу три гирі: α (2 г) + β (3 г) + ζ (13 г) = 18 г (або α + γ + ε) і натисни «Перевірити Вівтар»."
            )
        }
        if !isSolved("alchemy_all") {
            return HintStep(
                title: "Алхімічний стіл (Підвал)",
                tier1: "Прочитай Алхімічний трактат у Щоденнику (Запис #8) — там описані всі 3 формули.",
                tier2: "Звари по черзі: Розчинник іржі (Вогонь), Світлоносну тінктуру (Холод) і Еліксир ясності (Вогонь).",
                tier3: "1) Вода+Попіл+Ртуть (Вогонь); 2) Вода+Бурштин+Ртуть (Холод); 3) Вода+Попіл+Бурштин (Вогонь). Потім в інвентарі поєднай Тінктуру з Чорною свічкою!"
            )
        }
        if !isSolved("runic_safe") {
            return HintStep(
                title: "Рунічний сейф 4×4 (Підвал)",
                tier1: "Спочатку нанеси Еліксир ясності на сейф, щоб побачити цільовий візерунок «Око Ворони».",
                tier2: "Натискання на клітину перемикає її саму та 4 сусідів хрестом. Потрібно знайти 4 діагональні клітини.",
                tier3: "Скинь сітку й натисни 4 клітини головної діагоналі: (1,1), (2,2), (3,3) та (4,4)."
            )
        }
        if !isSolved("telescope_blue") || !isSolved("telescope_red") {
            return HintStep(
                title: "Телескоп у Вежі Обсерваторії",
                tier1: "Піднімися у Вежу (через Хол) і застосуй по черзі Синю та Червону лінзи.",
                tier2: "Координати для Синьої лінзи — з радіо 96.4 МГц. Для Червоної — острів на 120° / 15°.",
                tier3: "Синя лінза: Азимут 240°, Висота 35°. Червона лінза: Азимут 120°, Висота 15°."
            )
        }
        if !isSolved("astrolabe") {
            return HintStep(
                title: "Небесна Астролябія у Вежі",
                tier1: "Вистав диски Сонця, Місяця та Ворона за сузір'ям із Синьої лінзи (Запис #9): XII (0), IV (4), VIII (8).",
                tier2: "Кожен важіль обертає два диски одночасно. Порахуй, скільки натискань потрібно для кожного важеля.",
                tier3: "З початкового положення (2, 9, 10) натисни: Важіль A (3 рази), Важіль B (2 рази), Важіль C (4 рази)."
            )
        }
        if !isSolved("clavichord") {
            return HintStep(
                title: "Клавесин у Кімнаті Дзеркал",
                tier1: "Прочитай Запис #10 — там повна мелодія та правило транспозиції на +2 півтони (1 тон вище).",
                tier2: "Кожну ноту (Ре–Фа–Соль–Ля–Соль–Фа–До) зсунь на 2 клавіші праворуч (разом із чорними!).",
                tier3: "Зіграй послідовність: Мі – Соль – Ля – Сі – Ля – Соль – Ре."
            )
        }
        if !isSolved("mechanical_raven") {
            return HintStep(
                title: "Механічний Ворон у Вежі",
                tier1: "Встав Пружину, Рубінове око та Ключ заводу, а потім налаштуй 4 повзунки голосу.",
                tier2: "Подивись на гравіювання на Срібному камертоні в інвентарі.",
                tier3: "Встав усі 3 деталі й вистав повзунки тембру на: 2 – 5 – 3 – 1."
            )
        }
        if !isSolved("grandfather_clock") {
            return HintStep(
                title: "Дідівський Годинник у Вітальні",
                tier1: "Очисть іржу Розчинником, розстав 3 шестерні за зубцями та вистав час острова (Запис #10).",
                tier2: "Секундна = 12 (Мала), Хвилинна = 18 (Латунна), Годинна = 24 (Золота). Час із Червоної лінзи — 03:45.",
                tier3: "Застосуй Розчинник, встав усі 3 шестерні й вистав стрілки на 03:45."
            )
        }
        if !isSolved("mirror_ritual") {
            return HintStep(
                title: "Ритуал у Кімнаті Дзеркал",
                tier1: "Поєднай Чорну свічку зі Світлоносною тінктурою прямо в інвентарі (натисни одну, потім іншу).",
                tier2: "Постав Просочену свічку перед Дзеркалом, запали Сірниками й приклади Дзеркальний медальйон.",
                tier3: "У вікні Дзеркала: 1) Постав Просочену свічку, 2) Запали Сірниками, 3) Торкнись Дзеркальним медальйоном."
            )
        }
        if !isSolved("knight_tour") {
            return HintStep(
                title: "Шаховий етюд коня (Задзеркалля)",
                tier1: "Потрібно пройти ходом коня (буквою «Г») через усі 11 цілих рун без повторів.",
                tier2: "Починай із (1,1) → (2,3) → (4,4) → (3,2) → (1,3) → (2,1)...",
                tier3: "Повний шлях (рядок,стовпець 1..4): (1,1)→(2,3)→(4,4)→(3,2)→(1,3)→(2,1)→(4,2)→(3,4)→(2,2)→(4,1)→(3,3)."
            )
        }
        if !isSolved("shadow_trial") {
            return HintStep(
                title: "Випробування Тіні Августа",
                tier1: "Тінь перевіряє, чи уважно ти читав дати на портреті, шифр каміна та час острова.",
                tier2: "Смерть Олени — на сімейному портреті; слово шифру — із диска Цезаря; час — із Червоної лінзи.",
                tier3: "Відповіді: 1) 1919  2) ТІНЬ  3) 03:45."
            )
        }
        if !unlockedRooms.contains(.lakePier) {
            return HintStep(
                title: "Залізні Двері Шлюзу (Хол)",
                tier1: "Ти зібрав усі 4 Чорні Куби Спогадів! Повернися в Хол.",
                tier2: "Відкрий Залізні Двері Шлюзу й встав кожен Куб у відповідне гніздо.",
                tier3: "Встав Куб Світанку, Куб Тіні, Куб Тиші та Куб Вічності — Шлюз відчиниться до Причалу!"
            )
        }
        return HintStep(
            title: "Кам'яний Моноліт на Причалі",
            tier1: "Поєднай на Моноліті чотири істини, які ти розкрив у маєтку.",
            tier2: "Згадай: ритм Маяка, розшифроване слово, час годинника та положення сузір'я.",
            tier3: "Встанови на кільцях Моноліту: 3-1-4-2 • ТІНЬ • 03:45 • XII-IV-VIII, а потім обери свою кінцівку."
        )
    }

    func formattedPlayTime() -> String {
        let total = Int(playTimeSeconds)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d год %02d хв %02d с", h, m, s)
        }
        return String(format: "%02d хв %02d с", m, s)
    }
}
