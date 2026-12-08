import SwiftUI

struct MainGameView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var store = MysteryGameStore.shared

    var body: some View {
        ZStack {
            if store.showTitleScreen {
                TitleScreenView(store: store)
                    .transition(.opacity)
            } else if store.showEndingScreen {
                EndingScreenView(store: store)
                    .transition(.opacity)
            } else {
                gameplayScaffold
            }
        }
        .statusBar(hidden: true)
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) { phase in
            if phase != .active {
                store.saveToDisk()
            }
        }
    }

    // MARK: - Active Gameplay Scaffold

    private var gameplayScaffold: some View {
        ZStack {
            Color(hex: 0x0A0D12).ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                ZStack {
                    RoomArtworkView(store: store)

                    // Left / Right compass room turn arrows for 4 main manor walls
                    HStack {
                        if let left = store.currentRoom.leftRoom {
                            turnArrowButton(systemName: "chevron.left") {
                                store.moveToRoom(left)
                            }
                        }
                        Spacer()
                        if let right = store.currentRoom.rightRoom {
                            turnArrowButton(systemName: "chevron.right") {
                                store.moveToRoom(right)
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                narrativeBar
                inventoryDock
            }

            // Close-up Puzzle Modal Router
            if let puzzle = store.activePuzzle {
                puzzleModalView(for: puzzle)
                    .transition(.opacity)
            }

            // Detective Notebook & Hints
            if store.showNotebook {
                NotebookModalView(store: store)
                    .transition(.opacity)
            }

            // Manor Map
            if store.showMapSheet {
                ManorMapSheetView(store: store)
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Top Antique Brass HUD Bar

    private var topBar: some View {
        HStack(spacing: 8) {
            Button {
                HapticFeedback.shared.tap()
                store.showMapSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "map.fill")
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: 0xF5B951))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(store.currentRoom.title)
                            .font(.system(size: 13.5, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5EBD6))
                            .lineLimit(1)
                        Text(store.currentRoom.compassLabel)
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color(hex: 0xC89B54))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(hex: 0x161920), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xC89B54, opacity: 0.38), lineWidth: 1))
            }

            Spacer()

            // Detective Notebook + Hints button
            Button {
                HapticFeedback.shared.tap()
                AudioAtmosphere.shared.playPaper()
                store.showNotebook = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    HStack(spacing: 5) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 14))
                        Text("Щоденник")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                    }
                    .foregroundColor(Color(hex: 0xF5D08A))
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .background(Color(hex: 0x201A14), in: RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color(hex: 0xC89B54, opacity: 0.55), lineWidth: 1))

                    if store.unreadNotesCount > 0 {
                        Circle()
                            .fill(Color(hex: 0xEF4444))
                            .frame(width: 9, height: 9)
                            .offset(x: 2, y: -2)
                    }
                }
            }

            // Sound toggle
            Button {
                store.soundEnabled.toggle()
                HapticFeedback.shared.tap()
            } label: {
                Image(systemName: store.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: 0xE2C799))
                    .frame(width: 36, height: 36)
                    .background(Color(hex: 0x161920), in: RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color(hex: 0xC89B54, opacity: 0.35), lineWidth: 1))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(hex: 0x0B0E13))
    }

    private func turnArrowButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: 0xF5D08A))
                .frame(width: 38, height: 54)
                .background(Color(hex: 0x0B0E13, opacity: 0.72), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1))
        }
    }

    // MARK: - Narrative Subtitle Strip

    private var narrativeBar: some View {
        HStack {
            Text(store.narrativeText)
                .font(.system(size: 12.5, weight: .medium, design: .serif))
                .foregroundColor(Color(hex: 0xEDE2CC))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Color(hex: 0x12151B))
        .overlay(Rectangle().fill(Color(hex: 0xC89B54, opacity: 0.25)).frame(height: 1), alignment: .top)
    }

    // MARK: - Bottom Inventory Dock

    private var inventoryDock: some View {
        VStack(spacing: 4) {
            if store.inventory.isEmpty {
                HStack {
                    Text("Інвентар порожній — досліджуй предмети в кімнаті")
                        .font(.system(size: 11.5, design: .serif))
                        .foregroundColor(Color.white.opacity(0.4))
                }
                .frame(height: 66)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.inventory) { item in
                            let selected = store.selectedItem == item
                            Button {
                                store.tapInventoryItem(item)
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: item.symbol)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(item.accentColor)
                                    Text(item.name)
                                        .font(.system(size: 9.5, weight: .bold, design: .serif))
                                        .foregroundColor(Color(hex: 0xF3E6CE))
                                        .lineLimit(1)
                                        .frame(width: 62)
                                }
                                .frame(width: 68, height: 60)
                                .background(
                                    selected ? Color(hex: 0xC89B54, opacity: 0.28) : Color(hex: 0x161920),
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selected ? Color(hex: 0xF5B951) : Color(hex: 0xC89B54, opacity: 0.30), lineWidth: selected ? 1.8 : 1)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .frame(height: 72)
            }
        }
        .background(Color(hex: 0x0A0C10))
        .overlay(Rectangle().fill(Color(hex: 0xC89B54, opacity: 0.22)).frame(height: 1), alignment: .top)
    }

    // MARK: - Close-Up Puzzle Modal Router

    @ViewBuilder
    private func puzzleModalView(for id: PuzzleModalID) -> some View {
        switch id {
        case .portrait:           PortraitPuzzleView(store: store)
        case .portraitBox:        PortraitBoxPuzzleView(store: store)
        case .fireplace:          FireplacePuzzleView(store: store)
        case .grandfatherClock:   GrandfatherClockPuzzleView(store: store)
        case .windowLighthouse:   WindowLighthousePuzzleView(store: store)
        case .deskTopDrawer:      DeskTopDrawerPuzzleView(store: store)
        case .radioTuner:         RadioTunerPuzzleView(store: store)
        case .caesarWheel:        CaesarWheelPuzzleView(store: store)
        case .jarsShelf:          JarsShelfPuzzleView(store: store)
        case .clavichord:         ClavichordPuzzleView(store: store)
        case .mirrorRitual:       MirrorRitualPuzzleView(store: store)
        case .cellarLock:         CellarLockPuzzleView(store: store)
        case .powerBoard:         PowerBoardPuzzleView(store: store)
        case .concentricPainting: ConcentricPaintingPuzzleView(store: store)
        case .lakeGate:           LakeGatePuzzleView(store: store)
        case .waterJugs:          WaterJugsPuzzleView(store: store)
        case .truthScales:        TruthScalesPuzzleView(store: store)
        case .alchemyLab:         AlchemyLabPuzzleView(store: store)
        case .runicSafe:          RunicSafePuzzleView(store: store)
        case .telescope:          TelescopePuzzleView(store: store)
        case .astrolabe:          AstrolabePuzzleView(store: store)
        case .mechanicalRaven:    MechanicalRavenPuzzleView(store: store)
        case .knightTour:         KnightTourPuzzleView(store: store)
        case .shadowTrial:        ShadowTrialPuzzleView(store: store)
        case .finalMonolith:      FinalMonolithPuzzleView(store: store)
        }
    }
}

// MARK: - Atmospheric Title Screen

struct TitleScreenView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x07101A), Color(hex: 0x13222E), Color(hex: 0x060A0F)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text("1927 • МІСТИЧНИЙ КВЕСТ")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .tracking(2.0)
                        .foregroundColor(Color(hex: 0xD4A855))
                    Spacer()
                    Button {
                        store.soundEnabled.toggle()
                        HapticFeedback.shared.tap()
                    } label: {
                        Image(systemName: store.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: 0xE2C799))
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)

                Spacer()

                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: 0xF5B951, opacity: 0.14))
                            .frame(width: 112, height: 112)
                        Image(systemName: "cube.transparent.fill")
                            .font(.system(size: 54, weight: .light))
                            .foregroundColor(Color(hex: 0xF5D08A))
                            .shadow(color: Color(hex: 0xF5B951, opacity: 0.45), radius: 14)
                    }

                    VStack(spacing: 4) {
                        Text("ОЗЕРО ТІНЕЙ")
                            .font(.system(size: 38, weight: .black, design: .serif))
                            .tracking(3.0)
                            .foregroundColor(Color(hex: 0xF7EFE0))
                        Text("СПАДЩИНА ГОДИННИКАРЯ")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .tracking(2.8)
                            .foregroundColor(Color(hex: 0xC89B54))
                    }

                    Text("8 кімнат • 22 взаємопов'язані головоломки • 2 фінали.\nЗбери чотири Чорні Куби Спогадів і розкрий таємницю 1927 року.")
                        .font(.system(size: 13.5, design: .serif))
                        .foregroundColor(Color(hex: 0xC8C0B0))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 28)
                }

                Spacer()

                VStack(spacing: 12) {
                    if store.hasSavedProgress {
                        Button {
                            store.continueGame()
                        } label: {
                            VStack(spacing: 2) {
                                Text("ПРОДОВЖИТИ ГРУ")
                                    .font(.system(size: 16, weight: .black, design: .serif))
                                    .tracking(1.4)
                                Text("\(store.currentRoom.title) • Прогрес \(Int(store.progressFraction * 100))% • \(store.formattedPlayTime())")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(Color(hex: 0x1A1510, opacity: 0.85))
                            }
                            .foregroundColor(Color(hex: 0x120E0A))
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                LinearGradient(colors: [Color(hex: 0xF5D08A), Color(hex: 0xC89B54)], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                        }
                    }

                    Button {
                        store.startFreshGame()
                    } label: {
                        Text(store.hasSavedProgress ? "ПОЧАТИ НОВУ ГРУ" : "УВІЙТИ В МАЄТОК")
                            .font(.system(size: 15.5, weight: .bold, design: .serif))
                            .tracking(1.5)
                            .foregroundColor(Color(hex: 0xF5EBD6))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: 0xC89B54, opacity: 0.55), lineWidth: 1.2))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 26)
            }
        }
    }
}

// MARK: - Story Ending Screen

struct EndingScreenView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        let isAwakening = store.endingReached != .guardian

        ZStack {
            LinearGradient(
                colors: isAwakening
                    ? [Color(hex: 0x1D2838), Color(hex: 0x3D2C20), Color(hex: 0x0B0E14)]
                    : [Color(hex: 0x090C1C), Color(hex: 0x1F1033), Color(hex: 0x06070C)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    Image(systemName: isAwakening ? "sunrise.fill" : "moon.stars.fill")
                        .font(.system(size: 54))
                        .foregroundColor(isAwakening ? Color(hex: 0xF5B951) : Color(hex: 0xA5B4FC))
                        .padding(.top, 42)

                    Text(isAwakening ? "КІНЦІВКА I • ПРОБУДЖЕННЯ" : "КІНЦІВКА II • ВІЧНИЙ ВАРТОВИЙ")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(2.4)
                        .foregroundColor(Color(hex: 0xD4A855))

                    Text(isAwakening ? "Світанок над Озером" : "Хранитель Тиші")
                        .font(.system(size: 32, weight: .black, design: .serif))
                        .foregroundColor(.white)

                    Text(isAwakening
                         ? "Ти розбиваєш Чорний Куб об камінь Моноліту. Дідівський годинник у маєтку вперше за сто років переступає позначку 03:45. Туман над Чорним Озером розсіюється, сонце торкається води — і тінь Августа востаннє схиляє голову, відпускаючи тебе до життя."
                         : "Ти ступаєш у човен перевізника й приймаєш мантію годинникаря. Чотири Куби знову займають свої місця, а на горищі Обсерваторії спалахує бурштиновий ліхтар. Ти залишаєшся берегти спогади Чорного Озера для наступного гостя, який прокинеться у тихому кабінеті…")
                        .font(.system(size: 15, design: .serif))
                        .foregroundColor(Color(hex: 0xEFE4CC))
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 24)

                    VStack(spacing: 8) {
                        statRow("Час проходження", value: store.formattedPlayTime())
                        statRow("Розв'язано головоломок", value: "\(store.solvedPuzzles.count) / \(store.totalPuzzlesCount)")
                        statRow("Знайдено записів Щоденника", value: "\(store.unlockedNotes.count) / \(StoryCatalog.allNotes.count)")
                        statRow("Використано підказок", value: "\(store.hintsUsed)")
                    }
                    .padding(16)
                    .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: 0xC89B54, opacity: 0.4), lineWidth: 1))
                    .padding(.horizontal, 24)

                    VStack(spacing: 10) {
                        VintageActionButton(title: "Побачити іншу кінцівку", icon: "arrow.uturn.backward") {
                            store.showEndingScreen = false
                            store.activePuzzle = .finalMonolith
                        }

                        VintageActionButton(title: "Головне меню", icon: "house.fill", accent: Color(hex: 0x64748B)) {
                            store.showEndingScreen = false
                            store.showTitleScreen = true
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, design: .serif))
                .foregroundColor(Color(hex: 0xC8C0B0))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: 0xF5D08A))
        }
    }
}
