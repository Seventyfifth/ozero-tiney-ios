import Foundation
import SwiftUI

// MARK: - Color Helper

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

// MARK: - Rooms

enum RoomID: String, CaseIterable, Codable, Identifiable {
    case parlor        // 1. Вітальня годинникаря (Північ)
    case study         // 2. Кабінет письменника (Схід)
    case mirrorRoom    // 3. Кімната дзеркал і музики (Південь)
    case hall          // 4. Хол і двері Шлюзу (Захід)
    case cellar        // 5. Підвал алхіміка
    case tower         // 6. Вежа обсерваторії
    case mirrorRealm   // 7. Дзеркальний вимір
    case lakePier      // 8. Причал Чорного Озера (Фінал)

    var id: String { rawValue }

    var title: String {
        switch self {
        case .parlor:      return "Вітальня Годинникаря"
        case .study:       return "Кабінет Письменника"
        case .mirrorRoom:  return "Кімната Дзеркал"
        case .hall:        return "Хол Шлюзу"
        case .cellar:      return "Підвал Алхіміка"
        case .tower:       return "Вежа Обсерваторії"
        case .mirrorRealm: return "Дзеркальний Вимір"
        case .lakePier:    return "Причал Чорного Озера"
        }
    }

    var compassLabel: String {
        switch self {
        case .parlor:      return "ПІВНІЧ • ПОВЕРХ I"
        case .study:       return "СХІД • ПОВЕРХ I"
        case .mirrorRoom:  return "ПІВДЕНЬ • ПОВЕРХ I"
        case .hall:        return "ЗАХІД • ПОВЕРХ I"
        case .cellar:      return "ПІДЗЕМЕЛЛЯ • АКТ II"
        case .tower:       return "ОБСЕРВАТОРІЯ • АКТ II"
        case .mirrorRealm: return "ІНШИЙ БІК • АКТ III"
        case .lakePier:    return "БЕРЕГ ОЗЕРА • ФІНАЛ"
        }
    }

    var shortName: String {
        switch self {
        case .parlor:      return "Вітальня"
        case .study:       return "Кабінет"
        case .mirrorRoom:  return "Дзеркала"
        case .hall:        return "Хол"
        case .cellar:      return "Підвал"
        case .tower:       return "Вежа"
        case .mirrorRealm: return "Задзеркалля"
        case .lakePier:    return "Причал"
        }
    }

    var symbol: String {
        switch self {
        case .parlor:      return "clock.fill"
        case .study:       return "book.closed.fill"
        case .mirrorRoom:  return "music.note"
        case .hall:        return "door.left.hand.closed"
        case .cellar:      return "flask.fill"
        case .tower:       return "moon.stars.fill"
        case .mirrorRealm: return "rectangle.portrait.on.rectangle.portrait.angled.fill"
        case .lakePier:    return "water.waves"
        }
    }

    var leftRoom: RoomID? {
        switch self {
        case .parlor:     return .hall
        case .study:      return .parlor
        case .mirrorRoom: return .study
        case .hall:       return .mirrorRoom
        default:          return nil
        }
    }

    var rightRoom: RoomID? {
        switch self {
        case .parlor:     return .study
        case .study:      return .mirrorRoom
        case .mirrorRoom: return .hall
        case .hall:       return .parlor
        default:          return nil
        }
    }
}

// MARK: - Collectible Inventory Items

enum ItemID: String, CaseIterable, Codable, Identifiable, Hashable {
    case cloth
    case matches
    case poker
    case gearBrass
    case gearSmall
    case gearGold
    case ash
    case radioKnob
    case sheetPart1
    case clockSpring
    case cellarKey
    case lensRed
    case lensBlue
    case mercury
    case lakeWater
    case amber
    case blackCandle
    case luminousTincture
    case chargedCandle
    case rustSolvent
    case clarityElixir
    case rubyEye
    case windKey
    case tuningFork
    case mirrorMedallion
    case cubeDawn
    case cubeShadow
    case cubeSilence
    case cubeEternity

    var id: String { rawValue }

    var name: String {
        switch self {
        case .cloth:            return "Лляна ганчірка"
        case .matches:          return "Сірники «Ворон»"
        case .poker:            return "Залізна кочерга"
        case .gearBrass:        return "Латунна шестерня (18)"
        case .gearSmall:        return "Мала шестерня (12)"
        case .gearGold:         return "Золота шестерня (24)"
        case .ash:              return "Камінний попіл"
        case .radioKnob:        return "Ручка радіо"
        case .sheetPart1:       return "Шматок партитури"
        case .clockSpring:      return "Сталева пружина"
        case .cellarKey:        return "Ключ від підвалу"
        case .lensRed:          return "Червона лінза"
        case .lensBlue:         return "Синя місячна лінза"
        case .mercury:          return "Колба ртуті"
        case .lakeWater:        return "Вода Чорного озера"
        case .amber:            return "Сльоза бурштину"
        case .blackCandle:      return "Чорна свічка"
        case .luminousTincture: return "Світлоносна тінктура"
        case .chargedCandle:    return "Просочена свічка"
        case .rustSolvent:      return "Розчинник іржі"
        case .clarityElixir:    return "Еліксир ясності"
        case .rubyEye:          return "Рубінове око"
        case .windKey:          return "Ключ заводу"
        case .tuningFork:       return "Срібний камертон"
        case .mirrorMedallion:  return "Дзеркальний медальйон"
        case .cubeDawn:         return "Куб Світанку"
        case .cubeShadow:       return "Куб Тіні"
        case .cubeSilence:      return "Куб Тиші"
        case .cubeEternity:     return "Куб Вічності"
        }
    }

    var description: String {
        switch self {
        case .cloth:            return "Трохи волога тканина. Добре підійде, щоб витерти запотіле скло."
        case .matches:          return "Сухі сірники в коробці з тисненням чорного птаха."
        case .poker:            return "Важка кочерга. Можна розворушити попіл у каміні."
        case .gearBrass:        return "Середня латунна шестерня з 18 зубцями — для хвилинної осі."
        case .gearSmall:        return "Мініатюрна шестерня з 12 зубцями — для секундної осі."
        case .gearGold:         return "Велика золота шестерня з 24 зубцями — для годинної осі."
        case .ash:              return "Дрібний сірий попіл із каміна. Алхімічний реагент."
        case .radioKnob:        return "Ебонітова ручка налаштування для старого радіоприймача."
        case .sheetPart1:       return "Обпалений клаптик нот: Ре – Фа – Соль – Ля..."
        case .clockSpring:      return "Пружна спіральна пружина тонкої роботи."
        case .cellarKey:        return "Важкий ключ із 4 вирізами різної глибини: 2 – 4 – 1 – 3."
        case .lensRed:          return "Кров'яно-червона скляна лінза для телескопа."
        case .lensBlue:         return "Холодна сапфірова лінза, що виявляє зоряне світло."
        case .mercury:          return "Важка рідка ртуть у запаяній пробірці."
        case .lakeWater:        return "Темна холодна вода, набрана з гідравлічного шлюзу."
        case .amber:            return "Теплий прозорий шматок старого бурштину."
        case .blackCandle:      return "Воскова чорна свічка. Потребує алхімічної просочки."
        case .luminousTincture: return "Сяюча блакитна рідина. Спробуй поєднати її з Чорною свічкою!"
        case .chargedCandle:    return "Чорна свічка, просочена Світлоносною тінктурою. Горітиме синім вогнем."
        case .rustSolvent:      return "Їдкий розчин, здатний миттєво зняти вікову іржу з механізмів."
        case .clarityElixir:    return "Прозорий алхімічний змивач, що проявляє приховані руни."
        case .rubyEye:          return "Огранований рубін завбільшки з пташине око."
        case .windKey:          return "Витончений заводний ключик для механічного автоматона."
        case .tuningFork:       return "Видає чисту ноту. На руків'ї викарбувано: «2 – 5 – 3 – 1»."
        case .mirrorMedallion:  return "Старовинний срібний амулет із тріснутим склом усередині."
        case .cubeDawn:         return "Перший Чорний Куб Спогадів. Пахне вранішнім туманом."
        case .cubeShadow:       return "Другий Чорний Куб Спогадів. Холодний, наче глибока вода."
        case .cubeSilence:      return "Третій Чорний Куб Спогадів. Поглинає всі звуки навколо."
        case .cubeEternity:     return "Четвертий Чорний Куб Спогадів. Всередині б'ється чуже серце."
        }
    }

    var symbol: String {
        switch self {
        case .cloth:            return "square.on.square.dashed"
        case .matches:          return "flame.fill"
        case .poker:            return "line.diagonal"
        case .gearBrass:        return "gearshape.fill"
        case .gearSmall:        return "gearshape"
        case .gearGold:         return "gearshape.2.fill"
        case .ash:              return "smoke.fill"
        case .radioKnob:        return "dial.medium.fill"
        case .sheetPart1:       return "music.note.list"
        case .clockSpring:      return "hurricane"
        case .cellarKey:        return "key.fill"
        case .lensRed:          return "circle.inset.filled"
        case .lensBlue:         return "circle.circle.fill"
        case .mercury:          return "drop.fill"
        case .lakeWater:        return "drop.halffull"
        case .amber:            return "diamond.fill"
        case .blackCandle:      return "flame.circle.fill"
        case .luminousTincture: return "flask.fill"
        case .chargedCandle:    return "sparkles"
        case .rustSolvent:      return "testtube.2"
        case .clarityElixir:    return "eye.fill"
        case .rubyEye:          return "circle.hexagongrid.fill"
        case .windKey:          return "key.horizontal.fill"
        case .tuningFork:       return "tuningfork"
        case .mirrorMedallion:  return "seal.fill"
        case .cubeDawn:         return "cube.fill"
        case .cubeShadow:       return "cube.fill"
        case .cubeSilence:      return "cube.fill"
        case .cubeEternity:     return "cube.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .cubeDawn:         return Color(hex: 0xF5B951)
        case .cubeShadow:       return Color(hex: 0x7E9EFF)
        case .cubeSilence:      return Color(hex: 0xC084FC)
        case .cubeEternity:     return Color(hex: 0xF43F5E)
        case .lensRed, .rubyEye: return Color(hex: 0xEF4444)
        case .lensBlue, .luminousTincture, .chargedCandle: return Color(hex: 0x38BDF8)
        case .gearGold, .amber, .matches: return Color(hex: 0xF59E0B)
        case .rustSolvent, .clarityElixir: return Color(hex: 0x34D399)
        default:                return Color(hex: 0xE2C799)
        }
    }
}

// MARK: - Active Close-Up Puzzle Modal

enum PuzzleModalID: String, Identifiable {
    case portrait
    case portraitBox
    case fireplace
    case grandfatherClock
    case windowLighthouse
    case deskTopDrawer
    case radioTuner
    case caesarWheel
    case jarsShelf
    case clavichord
    case mirrorRitual
    case cellarLock
    case powerBoard
    case concentricPainting
    case lakeGate
    case waterJugs
    case truthScales
    case alchemyLab
    case runicSafe
    case telescope
    case astrolabe
    case mechanicalRaven
    case knightTour
    case shadowTrial
    case finalMonolith

    var id: String { rawValue }
}

// MARK: - Diary / Lore Notes

struct DiaryNote: Identifiable, Equatable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let body: String
}

enum StoryCatalog {
    static let allNotes: [DiaryNote] = [
        DiaryNote(
            id: "note_intro",
            number: 1,
            title: "Лист на столі",
            subtitle: "Август Ворон • Жовтень 1927",
            body: "«Пам'ять — це не лінія, а коло. Коли час зупинився над Чорним Озером, я розбив свої спогади на чотири Чорні Куби: Світанок, Тінь, Тишу та Вічність. Збери їх усі, щоб відчинити Шлюз. Оглядай кожну річ — усе в цьому домі пов'язане.»"
        ),
        DiaryNote(
            id: "note_radio_freq",
            number: 2,
            title: "Нотатка біля вікна",
            subtitle: "Радіочастоти обсерваторії",
            body: "«Маяк за озером відбиває ритм першого замка (рахуй спалахи у чотирьох серіях).\nСтарий приймач „Хвиля-1927“ приймає два примарні канали: 96.4 МГц (координати неба) та 102.8 МГц (ключ до шифратора). Без ручки налаштування його не зрушити.»"
        ),
        DiaryNote(
            id: "note_diary1",
            number: 3,
            title: "Щоденник I: Родовід і Вітрина",
            subtitle: "З верхньої шухляди столу",
            body: "«Код скриньки у Вітальні (3 цифри) схований на нашому портреті:\n• Перша — остання цифра року мого зникнення.\n• Друга — скільки років минуло між смертю Олени та смертю Марка.\n• Третя — скільки чорних птахів летить за вікном на картині.\n\nПравила 5 банок у Кімнаті Дзеркал (зліва направо 1→5):\n1. Пружина стоїть рівно між Метеликом і Мушлею.\n2. Око стоїть безпосередньо ліворуч від Метелика.\n3. Ключ стоїть на краю полиці, але не на першому місці.\n4. Жодна банка з металом (Пружина, Ключ) не стоїть на 1-му чи 2-му місці.»"
        ),
        DiaryNote(
            id: "note_caesar",
            number: 4,
            title: "Обпалена табличка з каміна",
            subtitle: "Шифр Цезаря-Ворона",
            body: "«На мідній пластині з попелу викарбувано 4 зашифровані літери: Щ – О – Ф – Ґ.\nЗастосуй ключ зсуву з радіоканалу 102.8 на диску шифратора в Кабінеті (зсунь кожну літеру НАЗАД по українській абетці), щоб відкрити середню шухляду.»"
        ),
        DiaryNote(
            id: "note_radio_964",
            number: 5,
            title: "Радіоперехоплення 96.4 МГц",
            subtitle: "Морзе та шепіт крізь перешкоди",
            body: "«…прийом… шукай зоряну браму у Вежі Обсерваторії… Азимут 240°, висота 35° крізь Синю Місячну лінзу. А щоб побачити прихований час на вежі острова — наведи телескоп на Азимут 120°, висота 15° крізь Червону лінзу…»"
        ),
        DiaryNote(
            id: "note_radio_1028",
            number: 6,
            title: "Радіоперехоплення 102.8 МГц",
            subtitle: "Голос годинникаря",
            body: "«Сім ударів дзвона зміщують істину вперед. Щоб повернути справжнє слово з таблички каміна (Щ–О–Ф–Ґ), поверни диск шифратора на СІМ поділок!»"
        ),
        DiaryNote(
            id: "note_power",
            number: 7,
            title: "Схема щитка в Холі",
            subtitle: "Із середньої шухляди",
            body: "«Шість ламп живлення зчеплені перехресно. Кожен тумблер перемикає свою групу ламп. Коли спалахнуть усі 6 індикаторів — увімкнеться світло в Підвалі й опуститься противага люка до Вежі Обсерваторії.»"
        ),
        DiaryNote(
            id: "note_alchemy",
            number: 8,
            title: "Алхімічний трактат Підвалу",
            subtitle: "Три формули Августа",
            body: "«Кожне зілля потребує рівно 3 реагенти та правильного режиму пальника:\n1. Розчинник іржі (для старого годинника): Вода Озера + Попіл + Ртуть — НА ВОГНІ.\n2. Світлоносна тінктура (для просочки Чорної свічки): Вода Озера + Бурштин + Ртуть — БЕЗ ВОГНЮ (холод).\n3. Еліксир ясності (щоб проявити символ на сейфі): Вода Озера + Попіл + Бурштин — НА ВОГНІ.\n\nНотатка про терези: шість гир мають прості ваги (2, 3, 5, 7, 11, 13 г). Еталон важить рівно 5 г. Зваж їх і врівноваж Золоте Перо (18 г) рівно ТРЬОМА гирями.»"
        ),
        DiaryNote(
            id: "note_telescope_blue",
            number: 9,
            title: "Сузір'я крізь Синю лінзу",
            subtitle: "Спостереження у Вежі (240° / 35°)",
            body: "«У нічному небі проступили три знаки для Астролябії:\n• Сонце — у зеніті: XII (0)\n• Місяць — на сході: IV (4)\n• Ворон — на заході: VIII (8)»"
        ),
        DiaryNote(
            id: "note_telescope_red",
            number: 10,
            title: "Видіння крізь Червону лінзу",
            subtitle: "Спостереження острова (120° / 15°)",
            body: "«На далекому острові годинник вежі назавжди застиг на 03:45.\nА на стіні вежі кров'яним світлом проступила друга половина партитури:\nПовна записана мелодія: Ре – Фа – Соль – Ля – Соль – Фа – До.\nПравило майстра: на клавесині зіграй кожну ноту рівно на 2 півтони (1 тон) ВИЩЕ!»"
        ),
        DiaryNote(
            id: "note_raven",
            number: 11,
            title: "Креслення Механічного Ворона",
            subtitle: "З потайного відсіку Астролябії",
            body: "«Щоб оживити птаха у Вежі, встав Сталеву пружину, Рубінове око та Ключ заводу.\nНалаштуй чотири важелі голосу за числом на Срібному камертоні (який схований усередині клавесина).»"
        ),
        DiaryNote(
            id: "note_mirror_ritual",
            number: 12,
            title: "Ритуал Задзеркалля",
            subtitle: "Таємний запис із Дідівського годинника",
            body: "«Поєднай Чорну свічку зі Світлоносною тінктурою в інвентарі. Постав просочену свічку перед тріснутим дзеркалом у Кімнаті Дзеркал, запали сірниками й піднеси Дзеркальний медальйон — і скло розступиться.»"
        )
    ]

    static func note(for id: String) -> DiaryNote? {
        allNotes.first(where: { $0.id == id })
    }
}

// MARK: - Progressive 3-Tier Hint System

struct HintStep {
    let title: String
    let tier1: String
    let tier2: String
    let tier3: String
}

enum EndingType: String, Codable {
    case awakening // Пробудження
    case guardian  // Вічний Вартовий Озера
}

// MARK: - Codable Save Snapshot

struct MysterySavePayload: Codable {
    var currentRoom: RoomID
    var unlockedRooms: Set<RoomID>
    var inventory: [ItemID]
    var collectedEver: Set<ItemID>
    var solvedPuzzles: Set<String>
    var unlockedNotes: [String]

    // Detailed mechanical states
    var windowWiped: Bool
    var ashCleared: Bool
    var fireLit: Bool
    var radioKnobPlaced: Bool
    var clockRustCleaned: Bool
    var clockGearsPlaced: Set<ItemID>
    var mirrorCandlePlaced: Bool
    var mirrorCandleLit: Bool
    var safeSymbolRevealed: Bool
    var ravenPartsPlaced: Set<ItemID>
    var gateCubesPlaced: Set<ItemID>

    // Persistent interactive puzzle board states
    var jarOrder: [Int]              // 0..4 indices into [Eye, Butterfly, Spring, Shell, Key]
    var powerSwitches: [Bool]        // 6 lamps
    var paintingRings: [Int]         // 4 rings 0..7
    var jugs: [Int]                  // [8, 0, 0]
    var safeGrid: [Bool]             // 16 lights
    var astrolabeDials: [Int]        // 3 dials 0..11
    var telescopeLens: String        // "none", "blue", "red"
    var telescopeAzimuth: Int
    var telescopeAltitude: Int

    var playTimeSeconds: Double
    var hintsUsed: Int
    var endingReached: EndingType?
}
