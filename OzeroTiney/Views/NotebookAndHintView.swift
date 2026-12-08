import SwiftUI

// MARK: - Leather-Bound Detective Notebook & 3-Tier Hint System

struct NotebookModalView: View {
    @ObservedObject var store: MysteryGameStore
    @State private var selectedTab: Int = 0 // 0 = Notes, 1 = Hints
    @State private var revealedTier: Int = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
                .onTapGesture {
                    store.showNotebook = false
                }

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ЩОДЕННИК СПОСТЕРЕЖЕНЬ")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1.6)
                            .foregroundColor(Color(hex: 0xD4A855))
                        Text("Записи та підказки")
                            .font(.system(size: 20, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5EBD6))
                    }
                    Spacer()
                    Button {
                        HapticFeedback.shared.tap()
                        store.showNotebook = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: 0xE2C799))
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 10)

                Picker("Розділ", selection: $selectedTab) {
                    Text("Записи (\(store.unlockedNotes.count))").tag(0)
                    Text("Підказки").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 18)
                .padding(.bottom, 12)

                Divider().background(Color(hex: 0xD4A855, opacity: 0.24))

                ScrollView(showsIndicators: false) {
                    if selectedTab == 0 {
                        notesListView
                    } else {
                        hintsView
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .frame(maxWidth: 385)
            .frame(maxHeight: 640)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0x1A1714), Color(hex: 0x100E0C)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color(hex: 0xC89B54, opacity: 0.5), lineWidth: 1.4))
            .padding(.horizontal, 16)
        }
        .onAppear {
            store.unreadNotesCount = 0
            revealedTier = 0
        }
    }

    private var notesListView: some View {
        VStack(spacing: 12) {
            let notes = store.unlockedNotes.compactMap { StoryCatalog.note(for: $0) }.reversed()
            ForEach(Array(notes)) { note in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("#\(note.number) • \(note.title)")
                            .font(.system(size: 14.5, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5D08A))
                        Spacer()
                    }
                    Text(note.subtitle)
                        .font(.system(size: 11, weight: .semibold, design: .serif))
                        .foregroundColor(Color(hex: 0xA89A82))
                    Text(note.body)
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(Color(hex: 0xEFE4CC))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: 0x241F1A, opacity: 0.9), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0xC89B54, opacity: 0.30), lineWidth: 1))
            }
        }
    }

    private var hintsView: some View {
        let hint = store.currentNextHint()
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("ПОТОЧНИЙ ОРІЄНТИР")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundColor(Color(hex: 0xD4A855))
                Text(hint.title)
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                Text("Підказки відкриваються поступово — від легкого натяку до точного рішення, щоб не зіпсувати інтерес.")
                    .font(.system(size: 12, design: .serif))
                    .foregroundColor(Color.white.opacity(0.65))
            }

            hintTierCard(level: 1, label: "Рівень 1 • Легкий натяк", text: hint.tier1, accent: Color(hex: 0x38BDF8))
            hintTierCard(level: 2, label: "Рівень 2 • Чіткий напрямок", text: hint.tier2, accent: Color(hex: 0xF5B951))
            hintTierCard(level: 3, label: "Рівень 3 • Точне рішення", text: hint.tier3, accent: Color(hex: 0xF43F5E))

            Text("Використано підказок за гру: \(store.hintsUsed)")
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.5))
                .padding(.top, 4)
        }
    }

    private func hintTierCard(level: Int, label: String, text: String, accent: Color) -> some View {
        let unlocked = revealedTier >= level
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 12.5, weight: .bold, design: .serif))
                    .foregroundColor(accent)
                Spacer()
                if !unlocked {
                    Button("Показати") {
                        HapticFeedback.shared.tap()
                        AudioAtmosphere.shared.playPaper()
                        revealedTier = max(revealedTier, level)
                        store.hintsUsed += 1
                        store.saveToDisk()
                    }
                    .font(.system(size: 11.5, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(accent.opacity(0.30), in: Capsule())
                }
            }
            if unlocked {
                Text(text)
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(Color(hex: 0xF3E6CE))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(unlocked ? accent.opacity(0.5) : Color.white.opacity(0.12), lineWidth: 1))
    }
}

// MARK: - Manor Quick-Travel Map

struct ManorMapSheetView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
                .onTapGesture {
                    store.showMapSheet = false
                }

            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ПЛАН ОБСЕРВАТОРІЇ")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1.6)
                            .foregroundColor(Color(hex: 0xD4A855))
                        Text("Мапа маєтку (8 локацій)")
                            .font(.system(size: 19, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xF5EBD6))
                    }
                    Spacer()
                    Button {
                        HapticFeedback.shared.tap()
                        store.showMapSheet = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: 0xE2C799))
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(RoomID.allCases) { room in
                        let open = store.unlockedRooms.contains(room)
                        let current = store.currentRoom == room
                        Button {
                            guard open else {
                                HapticFeedback.shared.error()
                                AudioAtmosphere.shared.playLocked()
                                return
                            }
                            store.moveToRoom(room)
                            store.showMapSheet = false
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Image(systemName: open ? room.symbol : "lock.fill")
                                        .foregroundColor(current ? Color(hex: 0xF5B951) : (open ? Color(hex: 0xE2C799) : Color.white.opacity(0.32)))
                                    Spacer()
                                    if current {
                                        Text("ТУТ")
                                            .font(.system(size: 9, weight: .black, design: .monospaced))
                                            .foregroundColor(Color(hex: 0xF5B951))
                                    }
                                }
                                Text(room.shortName)
                                    .font(.system(size: 14, weight: .bold, design: .serif))
                                    .foregroundColor(open ? .white : Color.white.opacity(0.38))
                                Text(room.compassLabel)
                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(Color.white.opacity(0.5))
                                    .lineLimit(1)
                            }
                            .padding(11)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(current ? Color(hex: 0xC89B54, opacity: 0.22) : Color.white.opacity(open ? 0.06 : 0.025), in: RoundedRectangle(cornerRadius: 13))
                            .overlay(RoundedRectangle(cornerRadius: 13).stroke(current ? Color(hex: 0xF5B951) : Color.white.opacity(open ? 0.16 : 0.08), lineWidth: current ? 1.5 : 1))
                        }
                    }
                }

                HStack {
                    Text("Прогрес: \(store.solvedPuzzles.count)/\(store.totalPuzzlesCount)")
                    Spacer()
                    Text("Час: \(store.formattedPlayTime())")
                }
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: 0xD4A855))

                Button("Вийти в головне меню") {
                    store.saveToDisk()
                    store.showMapSheet = false
                    store.showTitleScreen = true
                }
                .font(.system(size: 13, weight: .semibold, design: .serif))
                .foregroundColor(Color.white.opacity(0.65))
            }
            .padding(18)
            .frame(maxWidth: 380)
            .background(
                LinearGradient(colors: [Color(hex: 0x171A20), Color(hex: 0x0E1015)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color(hex: 0xC89B54, opacity: 0.45), lineWidth: 1.4))
            .padding(.horizontal, 16)
        }
    }
}
