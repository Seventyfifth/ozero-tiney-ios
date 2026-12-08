import UIKit

@MainActor
final class HapticFeedback {
    static let shared = HapticFeedback()

    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private let select = UISelectionFeedbackGenerator()
    private let notify = UINotificationFeedbackGenerator()

    private init() {
        light.prepare()
        medium.prepare()
        heavy.prepare()
        select.prepare()
        notify.prepare()
    }

    func tap() {
        select.selectionChanged()
        select.prepare()
    }

    func click() {
        light.impactOccurred(intensity: 0.72)
        light.prepare()
    }

    func confirm() {
        medium.impactOccurred(intensity: 0.82)
        medium.prepare()
    }

    func heavyMechanical() {
        heavy.impactOccurred(intensity: 0.92)
        heavy.prepare()
    }

    func discovery() {
        notify.notificationOccurred(.success)
        notify.prepare()
    }

    func error() {
        notify.notificationOccurred(.error)
        notify.prepare()
    }
}
