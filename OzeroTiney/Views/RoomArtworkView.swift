import SwiftUI

struct RoomArtworkView: View {
    @ObservedObject var store: MysteryGameStore

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let sz = geo.size
                ZStack {
                    switch store.currentRoom {
                    case .study:       StudyRoomScene(store: store, t: t, size: sz)
                    case .parlor:      ParlorRoomScene(store: store, t: t, size: sz)
                    case .mirrorRoom:  MirrorRoomScene(store: store, t: t, size: sz)
                    case .hall:        HallRoomScene(store: store, t: t, size: sz)
                    case .cellar:      CellarRoomScene(store: store, t: t, size: sz)
                    case .tower:       TowerRoomScene(store: store, t: t, size: sz)
                    case .mirrorRealm: MirrorRealmScene(store: store, t: t, size: sz)
                    case .lakePier:    LakePierScene(store: store, t: t, size: sz)
                    }
                }
                .clipped()
            }
        }
    }
}
