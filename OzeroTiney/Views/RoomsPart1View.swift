import SwiftUI

// MARK: - Invisible Object Hitbox Helper (Zero floating icons or spoiling labels!)

struct SceneHitbox: View {
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Color.clear
                .frame(width: max(44, width), height: max(44, height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .position(x: x, y: y)
    }
}

// MARK: - Shared Architectural Drawing Helpers

enum RoomPainter {
    static func drawDamaskWall(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, topCol: Color, botCol: Color, woodCol: Color) {
        let floorY = h * 0.76
        // Base wall gradient
        ctx.fill(
            Path(CGRect(x: 0, y: 0, width: w, height: floorY)),
            with: .linearGradient(Gradient(colors: [topCol, botCol]), startPoint: .zero, endPoint: CGPoint(x: 0, y: floorY))
        )

        // Subtle wallpaper stripes & vintage diamond motifs
        var x: CGFloat = 14
        while x < w {
            ctx.fill(Path(CGRect(x: x, y: 0, width: 1.5, height: floorY)), with: .color(.white.opacity(0.028)))
            ctx.fill(Path(CGRect(x: x + 14, y: 0, width: 1, height: floorY)), with: .color(.black.opacity(0.14)))
            var y: CGFloat = 28
            while y < floorY - 40 {
                var d = Path()
                d.move(to: CGPoint(x: x + 7, y: y - 5))
                d.addLine(to: CGPoint(x: x + 11, y: y))
                d.addLine(to: CGPoint(x: x + 7, y: y + 5))
                d.addLine(to: CGPoint(x: x + 3, y: y))
                d.closeSubpath()
                ctx.fill(d, with: .color(.white.opacity(0.022)))
                y += 42
            }
            x += 28
        }

        // Ceiling molding
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: 14)), with: .color(Color(hex: 0x1A130F)))
        ctx.fill(Path(CGRect(x: 0, y: 14, width: w, height: 3)), with: .color(Color(hex: 0x4E3929, opacity: 0.6)))

        // Lower timber wainscoting panels
        let railY = h * 0.56
        ctx.fill(Path(CGRect(x: 0, y: railY, width: w, height: floorY - railY)), with: .color(woodCol.opacity(0.72)))
        ctx.fill(Path(CGRect(x: 0, y: railY, width: w, height: 6)), with: .color(Color(hex: 0x4A3525)))
        ctx.fill(Path(CGRect(x: 0, y: railY + 6, width: w, height: 2)), with: .color(.black.opacity(0.45)))

        let panelCount = 5
        let pw = w / CGFloat(panelCount)
        for i in 0..<panelCount {
            let pr = CGRect(x: CGFloat(i) * pw + 8, y: railY + 14, width: pw - 16, height: floorY - railY - 24)
            ctx.stroke(Path(pr), with: .color(Color(hex: 0x5B4230, opacity: 0.35)), lineWidth: 1.5)
            ctx.stroke(Path(pr.insetBy(dx: 3, dy: 3)), with: .color(.black.opacity(0.35)), lineWidth: 1)
        }

        // Baseboard
        ctx.fill(Path(CGRect(x: 0, y: floorY - 8, width: w, height: 8)), with: .color(Color(hex: 0x1D140E)))

        // Perspective floorboards
        ctx.fill(
            Path(CGRect(x: 0, y: floorY, width: w, height: h - floorY)),
            with: .linearGradient(Gradient(colors: [woodCol, Color(hex: 0x0A0706)]), startPoint: CGPoint(x: 0, y: floorY), endPoint: CGPoint(x: 0, y: h))
        )
        for i in -3...8 {
            let topX = w * 0.5 + CGFloat(i - 2) * (w * 0.14)
            let botX = w * 0.5 + CGFloat(i - 2) * (w * 0.28)
            var plank = Path()
            plank.move(to: CGPoint(x: topX, y: floorY))
            plank.addLine(to: CGPoint(x: botX, y: h))
            ctx.stroke(plank, with: .color(.black.opacity(0.42)), lineWidth: 1.5)
        }
    }

    static func drawDustAndVignette(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, t: Double, tint: Color = Color(hex: 0xFDE68A)) {
        for i in 0..<14 {
            let fx = (CGFloat(i * 71) + CGFloat(sin(t * 0.45 + Double(i)) * 20)).truncatingRemainder(dividingBy: max(10, w))
            let fy = (CGFloat(i * 59) + CGFloat(t * 6.5)).truncatingRemainder(dividingBy: max(10, h))
            let a = 0.08 + 0.14 * abs(sin(t * 0.9 + Double(i)))
            ctx.fill(Path(ellipseIn: CGRect(x: abs(fx), y: fy, width: 2.5, height: 2.5)), with: .color(tint.opacity(a)))
        }

        let vig = Gradient(colors: [.clear, Color.black.opacity(0.58)])
        ctx.fill(
            Path(CGRect(x: 0, y: 0, width: w, height: h)),
            with: .radialGradient(vig, center: CGPoint(x: w * 0.5, y: h * 0.46), startRadius: min(w, h) * 0.30, endRadius: max(w, h) * 0.72)
        )
    }

    static func lighthouseIsOn(cycle: Double) -> Bool {
        let pulses: [(Double, Double)] = [
            (0.4, 0.72), (1.0, 1.32), (1.6, 1.92),
            (3.5, 3.82),
            (5.4, 5.72), (6.0, 6.32), (6.6, 6.92), (7.2, 7.52),
            (9.1, 9.42), (9.7, 10.02)
        ]
        for (a, b) in pulses where cycle >= a && cycle <= b { return true }
        return false
    }
}

// MARK: - ROOM 1: STUDY (Кабінет Письменника)

struct StudyRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                RoomPainter.drawDamaskWall(
                    ctx: &ctx, w: sz.width, h: sz.height,
                    topCol: Color(hex: 0x17252E), botCol: Color(hex: 0x0E171E), woodCol: Color(hex: 0x261B14)
                )

                // 1. Tall Gothic Window (Upper Left)
                let winR = CGRect(x: w * 0.09, y: h * 0.08, width: w * 0.43, height: h * 0.36)
                drawStudyWindow(ctx: &ctx, r: winR, t: t, wiped: store.windowWiped)

                // 2. Wall Shelf + Vintage 1927 Radio «Хвиля» (Upper Right)
                let radioR = CGRect(x: w * 0.60, y: h * 0.21, width: w * 0.32, height: h * 0.19)
                drawShelfAndRadio(ctx: &ctx, r: radioR, hasKnob: store.radioKnobPlaced, t: t)

                // 3. Heavy Carved Mahogany Writing Desk (Lower Center)
                let deskR = CGRect(x: w * 0.06, y: h * 0.56, width: w * 0.88, height: h * 0.34)
                drawWritingDesk(ctx: &ctx, r: deskR, topOpen: store.isSolved("desk_top"), midOpen: store.isSolved("caesar_wheel"))

                // 4. Warm Oil Lamp (Desk Left-Edge)
                drawOilLamp(ctx: &ctx, base: CGPoint(x: w * 0.16, y: h * 0.57), t: t)

                // 5. Folded Linen Cloth & Sealed Letter on Desk (Desk Left-Center)
                drawDeskLetterAndCloth(ctx: &ctx, center: CGPoint(x: w * 0.34, y: h * 0.55), hasCloth: !store.collectedEver.contains(.cloth))

                // 6. Brass Caesar Cipher Wheel on Desk (Desk Right)
                drawCaesarDevice(ctx: &ctx, center: CGPoint(x: w * 0.74, y: h * 0.54), solved: store.isSolved("caesar_wheel"))

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t)
            }

            // Invisible direct-object touch regions (1:1 aligned to artwork!)
            SceneHitbox(x: w * 0.305, y: h * 0.26, width: w * 0.43, height: h * 0.36) { store.tapHotspot("study_window") }
            SceneHitbox(x: w * 0.76, y: h * 0.30, width: w * 0.34, height: h * 0.22) { store.tapHotspot("study_radio") }
            SceneHitbox(x: w * 0.32, y: h * 0.54, width: w * 0.28, height: h * 0.11) { store.tapHotspot("study_cloth") }
            SceneHitbox(x: w * 0.74, y: h * 0.53, width: w * 0.24, height: h * 0.13) { store.tapHotspot("study_caesar") }
            SceneHitbox(x: w * 0.50, y: h * 0.72, width: w * 0.56, height: h * 0.22) { store.tapHotspot("study_drawer_top") }
        }
    }

    private func drawStudyWindow(ctx: inout GraphicsContext, r: CGRect, t: Double, wiped: Bool) {
        // Outer recessed stone/wood trim
        ctx.fill(Path(r.insetBy(dx: -8, dy: -8)), with: .color(Color(hex: 0x261B14)))
        ctx.fill(Path(r), with: .linearGradient(Gradient(colors: [Color(hex: 0x07121E), Color(hex: 0x162A3A), Color(hex: 0x0A151E)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))

        // Pale moon & distant pine island with lighthouse silhouette
        ctx.fill(Path(ellipseIn: CGRect(x: r.minX + r.width * 0.18, y: r.minY + r.height * 0.12, width: 28, height: 28)), with: .color(Color(hex: 0xF3E9D2, opacity: wiped ? 0.88 : 0.25)))
        let waterY = r.minY + r.height * 0.68
        ctx.fill(Path(CGRect(x: r.minX, y: waterY, width: r.width, height: r.maxY - waterY)), with: .color(Color(hex: 0x060E16)))

        // Rocky island + Lighthouse tower
        var isl = Path()
        isl.move(to: CGPoint(x: r.minX + r.width * 0.45, y: waterY))
        isl.addQuadCurve(to: CGPoint(x: r.maxX - 4, y: waterY), control: CGPoint(x: r.minX + r.width * 0.74, y: waterY - 22))
        isl.closeSubpath()
        ctx.fill(isl, with: .color(Color(hex: 0x0B131B)))

        let lhX = r.minX + r.width * 0.75
        let lhTopY = waterY - 40
        var tower = Path()
        tower.move(to: CGPoint(x: lhX - 6, y: waterY - 6))
        tower.addLine(to: CGPoint(x: lhX - 4, y: lhTopY))
        tower.addLine(to: CGPoint(x: lhX + 4, y: lhTopY))
        tower.addLine(to: CGPoint(x: lhX + 6, y: waterY - 6))
        tower.closeSubpath()
        ctx.fill(tower, with: .color(Color(hex: 0x1B2632)))

        // Blinking lighthouse lantern
        let cycle = t.truncatingRemainder(dividingBy: 12.0)
        if RoomPainter.lighthouseIsOn(cycle: cycle) && wiped {
            let beamCenter = CGPoint(x: lhX, y: lhTopY - 2)
            ctx.fill(Path(ellipseIn: CGRect(x: beamCenter.x - 24, y: beamCenter.y - 24, width: 48, height: 48)), with: .color(Color(hex: 0xFCD34D, opacity: 0.45)))
            ctx.fill(Path(ellipseIn: CGRect(x: beamCenter.x - 5, y: beamCenter.y - 5, width: 10, height: 10)), with: .color(Color(hex: 0xFFFBEB)))
        }

        // Falling rain streaks
        for i in 0..<22 {
            let rx = r.minX + CGFloat((i * 29) % Int(max(10, r.width)))
            let ry = r.minY + CGFloat((t * 165 + Double(i * 31)).truncatingRemainder(dividingBy: Double(max(10, r.height - 14))))
            var drop = Path()
            drop.move(to: CGPoint(x: rx, y: ry))
            drop.addLine(to: CGPoint(x: rx - 4, y: ry + 13))
            ctx.stroke(drop, with: .color(Color(hex: 0x93C5FD, opacity: 0.25)), lineWidth: 1)
        }

        // Heavy fog condensation if not yet wiped!
        if !wiped {
            ctx.fill(Path(r), with: .linearGradient(Gradient(colors: [Color(hex: 0xCBD5E1, opacity: 0.46), Color(hex: 0x94A3B8, opacity: 0.62)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))
            // Condensation droplets
            for i in 0..<12 {
                let dx = r.minX + 12 + CGFloat((i * 43) % Int(max(10, r.width - 24)))
                let dy = r.minY + 14 + CGFloat((i * 53) % Int(max(10, r.height - 28)))
                ctx.fill(Path(ellipseIn: CGRect(x: dx, y: dy, width: 4, height: 6)), with: .color(.white.opacity(0.22)))
            }
        }

        // Dark oak window mullions & sill
        ctx.stroke(Path(r), with: .color(Color(hex: 0x3D2A1E)), lineWidth: 6)
        var bars = Path()
        bars.move(to: CGPoint(x: r.midX, y: r.minY)); bars.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        bars.move(to: CGPoint(x: r.minX, y: r.midY)); bars.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        ctx.stroke(bars, with: .color(Color(hex: 0x3D2A1E)), lineWidth: 4.5)
        ctx.fill(Path(CGRect(x: r.minX - 12, y: r.maxY + 2, width: r.width + 24, height: 10)), with: .color(Color(hex: 0x4E3726)))
    }

    private func drawShelfAndRadio(ctx: inout GraphicsContext, r: CGRect, hasKnob: Bool, t: Double) {
        // Wall shelf under radio
        ctx.fill(Path(CGRect(x: r.minX - 10, y: r.maxY, width: r.width + 20, height: 9)), with: .color(Color(hex: 0x453021)))
        ctx.fill(Path(CGRect(x: r.minX, y: r.maxY + 9, width: 8, height: 18)), with: .color(Color(hex: 0x2B1D14)))
        ctx.fill(Path(CGRect(x: r.maxX - 8, y: r.maxY + 9, width: 8, height: 18)), with: .color(Color(hex: 0x2B1D14)))

        // Cathedral wooden radio body
        ctx.fill(Path(roundedRect: r, cornerRadius: 16), with: .linearGradient(Gradient(colors: [Color(hex: 0x5B3B24), Color(hex: 0x342014)]), startPoint: CGPoint(x: r.minX, y: r.minY), endPoint: CGPoint(x: r.maxX, y: r.maxY)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 16), with: .color(Color(hex: 0x8F653E)), lineWidth: 2)

        // Brass speaker cloth grille (top half)
        let grille = CGRect(x: r.minX + 12, y: r.minY + 12, width: r.width - 24, height: r.height * 0.42)
        ctx.fill(Path(roundedRect: grille, cornerRadius: 8), with: .color(Color(hex: 0x231A12)))
        var gx = grille.minX + 6
        while gx < grille.maxX - 4 {
            ctx.fill(Path(CGRect(x: gx, y: grille.minY + 3, width: 2, height: grille.height - 6)), with: .color(Color(hex: 0x9C7543, opacity: 0.45)))
            gx += 7
        }

        // Illuminated warm dial scale
        let dial = CGRect(x: r.minX + 14, y: grille.maxY + 8, width: r.width - 28, height: 18)
        let glow = hasKnob ? (0.85 + 0.15 * sin(t * 4.0)) : 0.25
        ctx.fill(Path(roundedRect: dial, cornerRadius: 4), with: .color(Color(hex: 0xF5B951, opacity: glow)))
        ctx.fill(Path(CGRect(x: dial.midX + 6, y: dial.minY + 2, width: 2, height: dial.height - 4)), with: .color(Color(hex: 0x991B1B)))

        // Two rotary knobs (right one missing metal pin until radioKnob placed!)
        let k1 = CGPoint(x: r.minX + r.width * 0.28, y: r.maxY - 14)
        let k2 = CGPoint(x: r.minX + r.width * 0.72, y: r.maxY - 14)
        ctx.fill(Path(ellipseIn: CGRect(x: k1.x - 8, y: k1.y - 8, width: 16, height: 16)), with: .color(Color(hex: 0x1A1512)))
        ctx.stroke(Path(ellipseIn: CGRect(x: k1.x - 8, y: k1.y - 8, width: 16, height: 16)), with: .color(Color(hex: 0xD4A855)), lineWidth: 1.5)

        if hasKnob {
            ctx.fill(Path(ellipseIn: CGRect(x: k2.x - 8, y: k2.y - 8, width: 16, height: 16)), with: .color(Color(hex: 0x1A1512)))
            ctx.stroke(Path(ellipseIn: CGRect(x: k2.x - 8, y: k2.y - 8, width: 16, height: 16)), with: .color(Color(hex: 0x4ADE80)), lineWidth: 1.5)
        } else {
            ctx.fill(Path(ellipseIn: CGRect(x: k2.x - 3, y: k2.y - 3, width: 6, height: 6)), with: .color(Color(hex: 0x94A3B8)))
        }
    }

    private func drawWritingDesk(ctx: inout GraphicsContext, r: CGRect, topOpen: Bool, midOpen: Bool) {
        // Floor shadow
        ctx.fill(Path(ellipseIn: CGRect(x: r.minX - 10, y: r.maxY - 14, width: r.width + 20, height: 28)), with: .color(.black.opacity(0.6)))

        // Desk top slab
        let topSlab = CGRect(x: r.minX - 6, y: r.minY, width: r.width + 12, height: 16)
        ctx.fill(Path(roundedRect: topSlab, cornerRadius: 4), with: .linearGradient(Gradient(colors: [Color(hex: 0x5B3D28), Color(hex: 0x3A2517)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: topSlab.maxY)))

        // Main desk body
        let body = CGRect(x: r.minX + 4, y: topSlab.maxY, width: r.width - 8, height: r.height - 16)
        ctx.fill(Path(body), with: .linearGradient(Gradient(colors: [Color(hex: 0x352216), Color(hex: 0x1F130C)]), startPoint: CGPoint(x: body.midX, y: body.minY), endPoint: CGPoint(x: body.midX, y: body.maxY)))
        ctx.stroke(Path(body), with: .color(Color(hex: 0x5E412D)), lineWidth: 2)

        // Central knee-well recess
        let well = CGRect(x: body.midX - body.width * 0.16, y: body.minY + 58, width: body.width * 0.32, height: body.height - 58)
        ctx.fill(Path(well), with: .color(Color(hex: 0x0E0907)))

        // Top central drawer (locked 3-1-4-2)
        let dTop = CGRect(x: body.minX + 26, y: body.minY + 12, width: body.width - 52, height: 38)
        ctx.fill(Path(roundedRect: dTop, cornerRadius: 3), with: .color(topOpen ? Color(hex: 0x170F0A) : Color(hex: 0x432B1D)))
        ctx.stroke(Path(roundedRect: dTop, cornerRadius: 3), with: .color(Color(hex: 0x7A573B)), lineWidth: 1.5)
        // Brass lock plate & handle
        ctx.fill(Path(roundedRect: CGRect(x: dTop.midX - 18, y: dTop.midY - 4, width: 36, height: 8), cornerRadius: 3), with: .color(Color(hex: 0xD4A855)))

        // Side pedestal drawers
        for side in [0, 1] {
            let sx = side == 0 ? body.minX + 12 : well.maxX + 10
            let sw = well.minX - body.minX - 22
            for row in 0..<2 {
                let dr = CGRect(x: sx, y: body.minY + 60 + CGFloat(row) * 44, width: sw, height: 36)
                ctx.fill(Path(roundedRect: dr, cornerRadius: 3), with: .color(Color(hex: 0x3D271A)))
                ctx.stroke(Path(roundedRect: dr, cornerRadius: 3), with: .color(Color(hex: 0x6A4B33)), lineWidth: 1.2)
                ctx.fill(Path(ellipseIn: CGRect(x: dr.midX - 5, y: dr.midY - 5, width: 10, height: 10)), with: .color(midOpen && side == 1 && row == 0 ? Color(hex: 0x4ADE80) : Color(hex: 0xC89B54)))
            }
        }
    }

    private func drawOilLamp(ctx: inout GraphicsContext, base: CGPoint, t: Double) {
        let flick = 0.88 + 0.12 * sin(t * 7.8)
        // Warm volumetric glow pool
        ctx.fill(Path(ellipseIn: CGRect(x: base.x - 85, y: base.y - 125, width: 170, height: 170)), with: .radialGradient(Gradient(colors: [Color(hex: 0xF59E0B, opacity: 0.34 * flick), .clear]), center: CGPoint(x: base.x, y: base.y - 40), startRadius: 6, endRadius: 85))
        // Brass base
        ctx.fill(Path(ellipseIn: CGRect(x: base.x - 16, y: base.y - 10, width: 32, height: 14)), with: .color(Color(hex: 0xC89B54)))
        ctx.fill(Path(CGRect(x: base.x - 9, y: base.y - 24, width: 18, height: 16)), with: .color(Color(hex: 0xA67C37)))
        // Glass chimney
        ctx.fill(Path(roundedRect: CGRect(x: base.x - 11, y: base.y - 60, width: 22, height: 38), cornerRadius: 9), with: .color(Color(hex: 0xFEF3C7, opacity: 0.32)))
        ctx.stroke(Path(roundedRect: CGRect(x: base.x - 11, y: base.y - 60, width: 22, height: 38), cornerRadius: 9), with: .color(Color(hex: 0xFDE68A, opacity: 0.6)), lineWidth: 1.2)
        // Flame tongue
        ctx.fill(Path(ellipseIn: CGRect(x: base.x - 4.5, y: base.y - 42, width: 9, height: 15)), with: .color(Color(hex: 0xFEF08A)))
    }

    private func drawDeskLetterAndCloth(ctx: inout GraphicsContext, center: CGPoint, hasCloth: Bool) {
        // Parchment letter with red wax seal
        let letter = CGRect(x: center.x - 28, y: center.y - 12, width: 42, height: 26)
        ctx.fill(Path(roundedRect: letter, cornerRadius: 2), with: .color(Color(hex: 0xE7D7B7)))
        ctx.stroke(Path(roundedRect: letter, cornerRadius: 2), with: .color(Color(hex: 0x9E8762)), lineWidth: 1)
        ctx.fill(Path(ellipseIn: CGRect(x: letter.midX - 5, y: letter.midY - 5, width: 10, height: 10)), with: .color(Color(hex: 0x991B1B)))

        // Folded cream linen rag (disappears from desk when picked up!)
        if hasCloth {
            var rag = Path()
            rag.move(to: CGPoint(x: center.x + 18, y: center.y - 16))
            rag.addLine(to: CGPoint(x: center.x + 62, y: center.y - 10))
            rag.addLine(to: CGPoint(x: center.x + 56, y: center.y + 14))
            rag.addLine(to: CGPoint(x: center.x + 12, y: center.y + 10))
            rag.closeSubpath()
            ctx.fill(rag, with: .linearGradient(Gradient(colors: [Color(hex: 0xE2E8F0), Color(hex: 0x94A3B8)]), startPoint: CGPoint(x: center.x + 20, y: center.y - 14), endPoint: CGPoint(x: center.x + 58, y: center.y + 14)))
            ctx.stroke(rag, with: .color(Color(hex: 0xF8FAFC, opacity: 0.65)), lineWidth: 1.2)
        }
    }

    private func drawCaesarDevice(ctx: inout GraphicsContext, center: CGPoint, solved: Bool) {
        // Ornate brass concentric cipher wheel resting on desk
        let outer = CGRect(x: center.x - 28, y: center.y - 22, width: 56, height: 44)
        ctx.fill(Path(ellipseIn: outer), with: .linearGradient(Gradient(colors: [Color(hex: 0xD4A855), Color(hex: 0x7A5623)]), startPoint: CGPoint(x: outer.minX, y: outer.minY), endPoint: CGPoint(x: outer.maxX, y: outer.maxY)))
        ctx.stroke(Path(ellipseIn: outer), with: .color(Color(hex: 0xF5D08A)), lineWidth: 1.8)

        let inner = outer.insetBy(dx: 10, dy: 8)
        ctx.fill(Path(ellipseIn: inner), with: .color(Color(hex: 0x261C12)))
        ctx.stroke(Path(ellipseIn: inner), with: .color(solved ? Color(hex: 0x4ADE80) : Color(hex: 0xF5B951)), lineWidth: 1.6)
        ctx.fill(Path(ellipseIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8)), with: .color(Color(hex: 0xF5D08A)))
    }
}

// MARK: - ROOM 2: PARLOR (Вітальня Годинникаря)

struct ParlorRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                RoomPainter.drawDamaskWall(
                    ctx: &ctx, w: sz.width, h: sz.height,
                    topCol: Color(hex: 0x28181D), botCol: Color(hex: 0x160D11), woodCol: Color(hex: 0x2B1C14)
                )

                // 1. Gilded Family Portrait above Fireplace
                let portR = CGRect(x: w * 0.12, y: h * 0.08, width: w * 0.44, height: h * 0.28)
                drawFamilyPortraitOnWall(ctx: &ctx, r: portR)

                // 2. Carved Stone Fireplace & Hearth
                let fpR = CGRect(x: w * 0.07, y: h * 0.44, width: w * 0.54, height: h * 0.36)
                drawParlorFireplace(ctx: &ctx, r: fpR, t: t, fireLit: store.fireLit, ashCleared: store.ashCleared)

                // 3. Brass 3-Dial Lockbox sitting on Fireplace Mantel
                let boxR = CGRect(x: w * 0.24, y: h * 0.385, width: w * 0.22, height: h * 0.068)
                drawMantelBox(ctx: &ctx, r: boxR, solved: store.isSolved("portrait_box"))

                // 4. Tall Grandfather Clock on the Right
                let clkR = CGRect(x: w * 0.66, y: h * 0.11, width: w * 0.27, height: h * 0.70)
                drawGrandfatherClock(ctx: &ctx, r: clkR, t: t, solved: store.isSolved("grandfather_clock"))

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t)
            }

            SceneHitbox(x: w * 0.34, y: h * 0.22, width: w * 0.44, height: h * 0.28) { store.tapHotspot("parlor_portrait") }
            SceneHitbox(x: w * 0.35, y: h * 0.42, width: w * 0.26, height: h * 0.09) { store.tapHotspot("parlor_box") }
            SceneHitbox(x: w * 0.34, y: h * 0.64, width: w * 0.50, height: h * 0.30) { store.tapHotspot("parlor_fireplace") }
            SceneHitbox(x: w * 0.795, y: h * 0.46, width: w * 0.27, height: h * 0.70) { store.tapHotspot("parlor_clock") }
        }
    }

    private func drawFamilyPortraitOnWall(ctx: inout GraphicsContext, r: CGRect) {
        ctx.fill(Path(r.insetBy(dx: -7, dy: -7)), with: .linearGradient(Gradient(colors: [Color(hex: 0xC89B54), Color(hex: 0x6F4E20)]), startPoint: CGPoint(x: r.minX, y: r.minY), endPoint: CGPoint(x: r.maxX, y: r.maxY)))
        ctx.fill(Path(r), with: .linearGradient(Gradient(colors: [Color(hex: 0x1E222D), Color(hex: 0x101218)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))

        // Painted pale window in top-right with 3 birds
        let pw = CGRect(x: r.maxX - 42, y: r.minY + 10, width: 32, height: 38)
        ctx.fill(Path(pw), with: .color(Color(hex: 0x9FB7C8, opacity: 0.65)))
        for b in 0..<3 {
            let bx = pw.minX + 7 + CGFloat(b) * 8
            let by = pw.minY + 14 + (b == 1 ? -4 : 3)
            ctx.fill(Path(ellipseIn: CGRect(x: bx, y: by, width: 5, height: 3)), with: .color(.black))
        }

        // 3 Victorian silhouette figures (August, Olena, Marko)
        let xs: [CGFloat] = [r.minX + r.width * 0.24, r.minX + r.width * 0.50, r.minX + r.width * 0.74]
        let hs: [CGFloat] = [54, 48, 38]
        for i in 0..<3 {
            let fx = xs[i]
            let fy = r.maxY - 6
            let fh = hs[i]
            ctx.fill(Path(ellipseIn: CGRect(x: fx - 9, y: fy - fh - 14, width: 18, height: 20)), with: .color(Color(hex: 0xD8C3A5)))
            var shoulders = Path()
            shoulders.move(to: CGPoint(x: fx - 18, y: fy))
            shoulders.addQuadCurve(to: CGPoint(x: fx + 18, y: fy), control: CGPoint(x: fx, y: fy - fh * 1.15))
            shoulders.closeSubpath()
            ctx.fill(shoulders, with: .color(i == 1 ? Color(hex: 0x4A2230) : Color(hex: 0x1C1E24)))
        }
        // Brass nameplate
        ctx.fill(Path(CGRect(x: r.midX - 28, y: r.maxY + 1, width: 56, height: 6)), with: .color(Color(hex: 0xE2C17A)))
    }

    private func drawMantelBox(ctx: inout GraphicsContext, r: CGRect, solved: Bool) {
        ctx.fill(Path(roundedRect: r, cornerRadius: 4), with: .linearGradient(Gradient(colors: [Color(hex: 0x6B4423), Color(hex: 0x3D2411)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 4), with: .color(Color(hex: 0xD4A855)), lineWidth: 1.6)
        // 3 tiny brass dials
        for i in 0..<3 {
            let dx = r.minX + r.width * (0.28 + CGFloat(i) * 0.22)
            ctx.fill(Path(CGRect(x: dx - 5, y: r.midY - 5, width: 10, height: 10)), with: .color(solved ? Color(hex: 0x4ADE80) : Color(hex: 0xF5D08A)))
        }
    }

    private func drawParlorFireplace(ctx: inout GraphicsContext, r: CGRect, t: Double, fireLit: Bool, ashCleared: Bool) {
        // Mantel shelf
        ctx.fill(Path(roundedRect: CGRect(x: r.minX - 8, y: r.minY, width: r.width + 16, height: 14), cornerRadius: 3), with: .color(Color(hex: 0x4B3424)))
        // Stone surround
        ctx.fill(Path(CGRect(x: r.minX, y: r.minY + 14, width: r.width, height: r.height - 14)), with: .linearGradient(Gradient(colors: [Color(hex: 0x3A3538), Color(hex: 0x201D20)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))

        // Firebox opening
        let box = CGRect(x: r.minX + r.width * 0.16, y: r.minY + 42, width: r.width * 0.68, height: r.height - 46)
        ctx.fill(Path(roundedRect: box, cornerRadius: 12), with: .color(Color(hex: 0x0B0809)))

        // Stacked wooden logs + ash heap
        ctx.fill(Path(ellipseIn: CGRect(x: box.minX + 10, y: box.maxY - 26, width: box.width - 20, height: 22)), with: .color(ashCleared ? Color(hex: 0x3F3F46) : Color(hex: 0x71717A)))
        ctx.fill(Path(roundedRect: CGRect(x: box.minX + 18, y: box.maxY - 24, width: box.width - 36, height: 10), cornerRadius: 4), with: .color(Color(hex: 0x432818)))

        if fireLit {
            let sway = CGFloat(sin(t * 9.5) * 7.0)
            let flick = 0.85 + 0.15 * sin(t * 13.0)
            ctx.fill(Path(ellipseIn: CGRect(x: box.midX - 110, y: box.midY - 90, width: 220, height: 190)), with: .radialGradient(Gradient(colors: [Color(hex: 0xF97316, opacity: 0.38 * flick), .clear]), center: CGPoint(x: box.midX, y: box.midY + 10), startRadius: 8, endRadius: 110))
            var flame = Path()
            flame.move(to: CGPoint(x: box.midX - 28, y: box.maxY - 14))
            flame.addQuadCurve(to: CGPoint(x: box.midX + sway, y: box.minY + 18), control: CGPoint(x: box.midX - 32, y: box.midY))
            flame.addQuadCurve(to: CGPoint(x: box.midX + 28, y: box.maxY - 14), control: CGPoint(x: box.midX + 32, y: box.midY))
            flame.closeSubpath()
            ctx.fill(flame, with: .linearGradient(Gradient(colors: [Color(hex: 0xFEF08A), Color(hex: 0xF97316), Color(hex: 0xDC2626)]), startPoint: CGPoint(x: box.midX, y: box.maxY - 12), endPoint: CGPoint(x: box.midX, y: box.minY + 16)))
        }
    }

    private func drawGrandfatherClock(ctx: inout GraphicsContext, r: CGRect, t: Double, solved: Bool) {
        // Crown arch
        ctx.fill(Path(roundedRect: CGRect(x: r.minX - 4, y: r.minY, width: r.width + 8, height: 36), cornerRadius: 18), with: .color(Color(hex: 0x3D2719)))
        // Main mahogany tower
        ctx.fill(Path(roundedRect: CGRect(x: r.minX, y: r.minY + 18, width: r.width, height: r.height - 18), cornerRadius: 6), with: .linearGradient(Gradient(colors: [Color(hex: 0x452C1D), Color(hex: 0x24150D)]), startPoint: CGPoint(x: r.minX, y: r.midY), endPoint: CGPoint(x: r.maxX, y: r.midY)))
        ctx.stroke(Path(roundedRect: CGRect(x: r.minX, y: r.minY + 18, width: r.width, height: r.height - 18), cornerRadius: 6), with: .color(Color(hex: 0x7A5638)), lineWidth: 2)

        // Cream clock face
        let dialR = CGRect(x: r.midX - r.width * 0.36, y: r.minY + 34, width: r.width * 0.72, height: r.width * 0.72)
        ctx.fill(Path(ellipseIn: dialR), with: .color(Color(hex: 0xEFE4CC)))
        ctx.stroke(Path(ellipseIn: dialR), with: .color(Color(hex: 0xC89B54)), lineWidth: 3)
        // Hands (frozen at 12:00 until solved -> 03:45)
        let hAngle: Double = solved ? 112.5 : 0
        let mAngle: Double = solved ? 270.0 : 0
        var hands = Path()
        hands.move(to: CGPoint(x: dialR.midX, y: dialR.midY))
        hands.addLine(to: CGPoint(x: dialR.midX + CGFloat(sin(hAngle * .pi / 180.0)) * 14.0, y: dialR.midY - CGFloat(cos(hAngle * .pi / 180.0)) * 14.0))
        hands.move(to: CGPoint(x: dialR.midX, y: dialR.midY))
        hands.addLine(to: CGPoint(x: dialR.midX + CGFloat(sin(mAngle * .pi / 180.0)) * 20.0, y: dialR.midY - CGFloat(cos(mAngle * .pi / 180.0)) * 20.0))
        ctx.stroke(hands, with: .color(Color(hex: 0x1A1512)), lineWidth: 2.2)

        // Pendulum glass cabinet
        let glass = CGRect(x: r.minX + 14, y: dialR.maxY + 20, width: r.width - 28, height: r.height * 0.42)
        ctx.fill(Path(roundedRect: glass, cornerRadius: 5), with: .color(Color(hex: 0x120D0A)))
        ctx.stroke(Path(roundedRect: glass, cornerRadius: 5), with: .color(Color(hex: 0x8F6A40)), lineWidth: 1.6)

        let swing: Double = solved ? (sin(t * 2.8) * 0.24) : 0.0
        let pivot = CGPoint(x: glass.midX, y: glass.minY + 10)
        let bob = CGPoint(x: pivot.x + CGFloat(sin(swing)) * (glass.height - 32), y: pivot.y + CGFloat(cos(swing)) * (glass.height - 32))
        var rod = Path()
        rod.move(to: pivot); rod.addLine(to: bob)
        ctx.stroke(rod, with: .color(Color(hex: 0xD4A855)), lineWidth: 2.5)
        ctx.fill(Path(ellipseIn: CGRect(x: bob.x - 11, y: bob.y - 11, width: 22, height: 22)), with: .color(Color(hex: 0xEAB308)))
    }
}

// MARK: - ROOM 3: MIRROR & MUSIC ROOM (Кімната Дзеркал)

struct MirrorRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                RoomPainter.drawDamaskWall(
                    ctx: &ctx, w: sz.width, h: sz.height,
                    topCol: Color(hex: 0x14202C), botCol: Color(hex: 0x0B131B), woodCol: Color(hex: 0x221A18)
                )

                // 1. Tall Arched Cracked Mirror + Candle Ledge (Upper Left)
                let mirR = CGRect(x: w * 0.11, y: h * 0.09, width: w * 0.38, height: h * 0.39)
                drawOrnateMirror(ctx: &ctx, r: mirR, t: t, candlePlaced: store.mirrorCandlePlaced, candleLit: store.mirrorCandleLit, portalOpen: store.isSolved("mirror_ritual"))

                // 2. Glass Curio Shelf with 5 LIVE Jars (Upper Right)
                let shelfR = CGRect(x: w * 0.56, y: h * 0.14, width: w * 0.38, height: h * 0.21)
                drawFiveJarsCabinet(ctx: &ctx, r: shelfR, order: store.jarOrder, solved: store.isSolved("jars_shelf"))

                // 3. Antique Wooden Clavichord (Lower Left)
                let pianoR = CGRect(x: w * 0.06, y: h * 0.57, width: w * 0.52, height: h * 0.28)
                drawClavichord(ctx: &ctx, r: pianoR, hasSheet: store.collectedEver.contains(.sheetPart1))

                // 4. Heavy Iron-Bound Cellar Door (Right)
                let doorR = CGRect(x: w * 0.64, y: h * 0.43, width: w * 0.30, height: h * 0.38)
                drawCellarDoor(ctx: &ctx, r: doorR, open: store.unlockedRooms.contains(.cellar))

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t)
            }

            SceneHitbox(x: w * 0.30, y: h * 0.29, width: w * 0.38, height: h * 0.40) { store.tapHotspot("mirror_glass") }
            SceneHitbox(x: w * 0.75, y: h * 0.245, width: w * 0.38, height: h * 0.22) { store.tapHotspot("mirror_jars") }
            SceneHitbox(x: w * 0.32, y: h * 0.70, width: w * 0.52, height: h * 0.28) { store.tapHotspot("mirror_clavichord") }
            SceneHitbox(x: w * 0.79, y: h * 0.62, width: w * 0.30, height: h * 0.38) { store.tapHotspot("mirror_cellar_door") }
        }
    }

    private func drawOrnateMirror(ctx: inout GraphicsContext, r: CGRect, t: Double, candlePlaced: Bool, candleLit: Bool, portalOpen: Bool) {
        let glassPath = Path(roundedRect: r, cornerRadius: r.width * 0.48)
        let c1 = portalOpen ? Color(hex: 0x2563EB) : (candleLit ? Color(hex: 0x1E3A5F) : Color(hex: 0x253545))
        let c2 = portalOpen ? Color(hex: 0x0F172A) : Color(hex: 0x0E161E)
        ctx.fill(glassPath, with: .linearGradient(Gradient(colors: [c1, c2]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))

        // Ghostly raven reflection inside mirror
        var ghost = Path()
        ghost.addEllipse(in: CGRect(x: r.midX - 18, y: r.midY - 26, width: 36, height: 56))
        ctx.fill(ghost, with: .color(.black.opacity(portalOpen ? 0.15 : 0.42)))

        // Cracks across mirror glass
        var cracks = Path()
        cracks.move(to: CGPoint(x: r.minX + r.width * 0.25, y: r.minY + r.height * 0.28))
        cracks.addLine(to: CGPoint(x: r.midX + 6, y: r.midY - 8))
        cracks.addLine(to: CGPoint(x: r.maxX - 12, y: r.midY + 24))
        cracks.move(to: CGPoint(x: r.midX + 6, y: r.midY - 8))
        cracks.addLine(to: CGPoint(x: r.minX + 18, y: r.maxY - 34))
        ctx.stroke(cracks, with: .color(portalOpen ? Color(hex: 0x93C5FD, opacity: 0.85) : .white.opacity(0.28)), lineWidth: portalOpen ? 2 : 1.2)

        if portalOpen {
            let p = 0.22 + 0.16 * sin(t * 3.0)
            ctx.fill(Path(ellipseIn: r.insetBy(dx: -14, dy: -14)), with: .color(Color(hex: 0x38BDF8, opacity: p)))
        }

        // Antique bronze frame
        ctx.stroke(glassPath, with: .color(Color(hex: 0xA8824A)), lineWidth: 6)
        // Marble shelf below mirror
        let ledge = CGRect(x: r.minX - 10, y: r.maxY + 2, width: r.width + 20, height: 10)
        ctx.fill(Path(roundedRect: ledge, cornerRadius: 3), with: .color(Color(hex: 0x475569)))

        // Black candle on shelf
        if candlePlaced {
            let cx = r.midX
            ctx.fill(Path(CGRect(x: cx - 5, y: ledge.minY - 24, width: 10, height: 24)), with: .color(Color(hex: 0x18181B)))
            if candleLit {
                let fl = 0.85 + 0.15 * sin(t * 10.0)
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 22, y: ledge.minY - 52, width: 44, height: 44)), with: .color(Color(hex: 0x38BDF8, opacity: 0.35 * fl)))
                ctx.fill(Path(ellipseIn: CGRect(x: cx - 4, y: ledge.minY - 36, width: 8, height: 13)), with: .color(Color(hex: 0xBAE6FD)))
            }
        }
    }

    private func drawFiveJarsCabinet(ctx: inout GraphicsContext, r: CGRect, order: [Int], solved: Bool) {
        ctx.fill(Path(roundedRect: r, cornerRadius: 6), with: .color(Color(hex: 0x261B15)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 6), with: .color(solved ? Color(hex: 0x4ADE80, opacity: 0.65) : Color(hex: 0x8F683D)), lineWidth: 2.5)

        // Shelf plank
        let shelfY = r.maxY - 14
        ctx.fill(Path(CGRect(x: r.minX + 4, y: shelfY, width: r.width - 8, height: 5)), with: .color(Color(hex: 0x4A3525)))

        let colors: [Color] = [Color(hex: 0xEF4444), Color(hex: 0xA855F7), Color(hex: 0xF59E0B), Color(hex: 0x38BDF8), Color(hex: 0xE2C799)]
        let step = (r.width - 16) / 5.0
        for i in 0..<5 {
            let jarIdx = i < order.count ? order[i] : i
            let jx = r.minX + 8 + CGFloat(i) * step + step * 0.5
            let jarR = CGRect(x: jx - step * 0.38, y: shelfY - 46, width: step * 0.76, height: 46)
            // Glass cylinder & fluid
            ctx.fill(Path(roundedRect: jarR, cornerRadius: 5), with: .color(Color(hex: 0x94A3B8, opacity: 0.22)))
            ctx.fill(Path(roundedRect: CGRect(x: jarR.minX + 2, y: jarR.minY + 12, width: jarR.width - 4, height: jarR.height - 14), cornerRadius: 3), with: .color(colors[jarIdx].opacity(0.32)))
            // Specimen core glow inside jar
            ctx.fill(Path(ellipseIn: CGRect(x: jarR.midX - 5, y: jarR.midY - 2, width: 10, height: 10)), with: .color(colors[jarIdx]))
            // Cork stopper
            ctx.fill(Path(CGRect(x: jarR.midX - 5, y: jarR.minY - 5, width: 10, height: 6)), with: .color(Color(hex: 0x8B5A2B)))
            ctx.stroke(Path(roundedRect: jarR, cornerRadius: 5), with: .color(.white.opacity(0.35)), lineWidth: 1)
        }
    }

    private func drawClavichord(ctx: inout GraphicsContext, r: CGRect, hasSheet: Bool) {
        // Legs
        ctx.fill(Path(CGRect(x: r.minX + 12, y: r.minY + 46, width: 10, height: r.height - 46)), with: .color(Color(hex: 0x241710)))
        ctx.fill(Path(CGRect(x: r.maxX - 22, y: r.minY + 46, width: 10, height: r.height - 46)), with: .color(Color(hex: 0x241710)))

        // Music stand & sheet music
        let stand = CGRect(x: r.midX - 34, y: r.minY - 26, width: 68, height: 32)
        ctx.fill(Path(stand), with: .color(Color(hex: 0x3B261A)))
        if hasSheet {
            ctx.fill(Path(stand.insetBy(dx: 8, dy: 4)), with: .color(Color(hex: 0xEFE4CC)))
        }

        // Main case
        let body = CGRect(x: r.minX, y: r.minY, width: r.width, height: 54)
        ctx.fill(Path(roundedRect: body, cornerRadius: 6), with: .linearGradient(Gradient(colors: [Color(hex: 0x4A301F), Color(hex: 0x291910)]), startPoint: CGPoint(x: r.midX, y: body.minY), endPoint: CGPoint(x: r.midX, y: body.maxY)))
        ctx.stroke(Path(roundedRect: body, cornerRadius: 6), with: .color(Color(hex: 0x8F683D)), lineWidth: 2)

        // Ivory & ebony keys
        let keyArea = CGRect(x: body.minX + 12, y: body.minY + 18, width: body.width - 24, height: 26)
        ctx.fill(Path(keyArea), with: .color(Color(hex: 0xF1E8D6)))
        let whiteW = keyArea.width / 10.0
        for k in 0..<10 {
            let kx = keyArea.minX + CGFloat(k) * whiteW
            ctx.stroke(Path(CGRect(x: kx, y: keyArea.minY, width: whiteW, height: keyArea.height)), with: .color(.black.opacity(0.35)), lineWidth: 0.8)
            if k % 7 != 2 && k % 7 != 6 && k < 9 {
                ctx.fill(Path(CGRect(x: kx + whiteW * 0.65, y: keyArea.minY, width: whiteW * 0.65, height: keyArea.height * 0.58)), with: .color(Color(hex: 0x151313)))
            }
        }
    }

    private func drawCellarDoor(ctx: inout GraphicsContext, r: CGRect, open: Bool) {
        // Stone archway frame
        let arch = Path(roundedRect: r.insetBy(dx: -5, dy: -5), cornerRadius: 16)
        ctx.fill(arch, with: .color(Color(hex: 0x333840)))

        if open {
            // Open archway showing emerald-lit stairs going down
            ctx.fill(Path(roundedRect: r, cornerRadius: 12), with: .linearGradient(Gradient(colors: [Color(hex: 0x061614), Color(hex: 0x10B981, opacity: 0.35)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))
            for step in 0..<6 {
                let sy = r.minY + r.height * 0.45 + CGFloat(step) * 14
                ctx.fill(Path(CGRect(x: r.minX + 10, y: sy, width: r.width - 20, height: 5)), with: .color(Color(hex: 0x1F2937)))
            }
        } else {
            // Heavy oak plank door with iron straps & brass keyhole
            ctx.fill(Path(roundedRect: r, cornerRadius: 12), with: .linearGradient(Gradient(colors: [Color(hex: 0x3E291D), Color(hex: 0x22160F)]), startPoint: CGPoint(x: r.minX, y: r.midY), endPoint: CGPoint(x: r.maxX, y: r.midY)))
            for strapY in [r.minY + 34, r.maxY - 42] {
                ctx.fill(Path(CGRect(x: r.minX + 4, y: strapY, width: r.width - 8, height: 8)), with: .color(Color(hex: 0x1F242B)))
            }
            ctx.fill(Path(roundedRect: CGRect(x: r.minX + 14, y: r.midY - 12, width: 14, height: 26), cornerRadius: 4), with: .color(Color(hex: 0xC89B54)))
            ctx.fill(Path(ellipseIn: CGRect(x: r.minX + 18, y: r.midY - 6, width: 6, height: 6)), with: .color(.black))
        }
    }
}

// MARK: - ROOM 4: HALL & LAKE GATE (Хол Шлюзу)

struct HallRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                RoomPainter.drawDamaskWall(
                    ctx: &ctx, w: sz.width, h: sz.height,
                    topCol: Color(hex: 0x192126), botCol: Color(hex: 0x0E1418), woodCol: Color(hex: 0x241B15)
                )

                // 1. Attic Tower Hatch + Folding Ladder (Top Center)
                drawTowerHatch(ctx: &ctx, w: w, h: h, open: store.unlockedRooms.contains(.tower))

                // 2. Circular Concentric Painting «Чотири Пори Озера» (Left Wall)
                let paintCenter = CGPoint(x: w * 0.21, y: h * 0.40)
                drawConcentricPaintingOnWall(ctx: &ctx, center: paintCenter, radius: min(w * 0.16, 62), rings: store.paintingRings, solved: store.isSolved("concentric_painting"))

                // 3. Industrial Electrical Switchboard (Right Wall)
                let pwrR = CGRect(x: w * 0.67, y: h * 0.29, width: w * 0.26, height: h * 0.24)
                drawPowerSwitchboard(ctx: &ctx, r: pwrR, lamps: store.powerSwitches)

                // 4. Massive Iron Lake Gate with 4 Cube Sockets (Center)
                let gateR = CGRect(x: w * 0.34, y: h * 0.42, width: w * 0.32, height: h * 0.38)
                drawIronLakeGate(ctx: &ctx, r: gateR, placed: store.gateCubesPlaced, open: store.unlockedRooms.contains(.lakePier), t: t)

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t)
            }

            SceneHitbox(x: w * 0.50, y: h * 0.15, width: w * 0.38, height: h * 0.18) { store.tapHotspot("hall_tower_hatch") }
            SceneHitbox(x: w * 0.21, y: h * 0.40, width: w * 0.32, height: h * 0.26) { store.tapHotspot("hall_painting") }
            SceneHitbox(x: w * 0.80, y: h * 0.41, width: w * 0.28, height: h * 0.26) { store.tapHotspot("hall_power") }
            SceneHitbox(x: w * 0.50, y: h * 0.61, width: w * 0.34, height: h * 0.38) { store.tapHotspot("hall_gate") }
        }
    }

    private func drawTowerHatch(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, open: Bool) {
        let hatch = CGRect(x: w * 0.33, y: h * 0.05, width: w * 0.34, height: 22)
        ctx.fill(Path(roundedRect: hatch, cornerRadius: 4), with: .color(open ? Color(hex: 0x091322) : Color(hex: 0x3A271B)))
        ctx.stroke(Path(roundedRect: hatch, cornerRadius: 4), with: .color(Color(hex: 0x9C7543)), lineWidth: 2)

        if open {
            // Wooden ladder rails & rungs descending from open hatch!
            let lx1 = w * 0.42
            let lx2 = w * 0.58
            let ly1 = hatch.maxY
            let ly2 = h * 0.38
            ctx.fill(Path(CGRect(x: lx1, y: ly1, width: 6, height: ly2 - ly1)), with: .color(Color(hex: 0x6B4B32)))
            ctx.fill(Path(CGRect(x: lx2 - 6, y: ly1, width: 6, height: ly2 - ly1)), with: .color(Color(hex: 0x6B4B32)))
            var ry = ly1 + 16
            while ry < ly2 - 8 {
                ctx.fill(Path(CGRect(x: lx1 + 4, y: ry, width: lx2 - lx1 - 8, height: 5)), with: .color(Color(hex: 0x8F6843)))
                ry += 22
            }
        } else {
            // Brass pull ring hanging high
            ctx.stroke(Path(ellipseIn: CGRect(x: hatch.midX - 8, y: hatch.maxY + 2, width: 16, height: 16)), with: .color(Color(hex: 0xC89B54)), lineWidth: 2)
        }
    }

    private func drawConcentricPaintingOnWall(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, rings: [Int], solved: Bool) {
        ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius - 6, y: center.y - radius - 6, width: (radius + 6) * 2, height: (radius + 6) * 2)), with: .color(Color(hex: 0x8F683D)))
        ctx.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)), with: .color(Color(hex: 0x0C1A28)))

        for i in 0..<4 {
            let r = radius * (0.90 - CGFloat(i) * 0.20)
            let pos = i < rings.count ? rings[i] : 0
            let aligned = pos == 0
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)), with: .color(aligned ? Color(hex: 0x4ADE80, opacity: 0.75) : Color(hex: 0xC89B54, opacity: 0.55)), lineWidth: 3)
            let angle = Double(pos) * .pi / 4.0 - .pi * 0.5
            let mx = center.x + CGFloat(cos(angle)) * r
            let my = center.y + CGFloat(sin(angle)) * r
            ctx.fill(Path(ellipseIn: CGRect(x: mx - 3.5, y: my - 3.5, width: 7, height: 7)), with: .color(solved || aligned ? Color(hex: 0x4ADE80) : Color(hex: 0xF5B951)))
        }
    }

    private func drawPowerSwitchboard(ctx: inout GraphicsContext, r: CGRect, lamps: [Bool]) {
        ctx.fill(Path(roundedRect: r, cornerRadius: 8), with: .color(Color(hex: 0x262B32)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 8), with: .color(Color(hex: 0x64748B)), lineWidth: 2.5)
        // Copper conduit pipe going up to ceiling hatch
        ctx.fill(Path(CGRect(x: r.midX - 4, y: 14, width: 8, height: r.minY - 14)), with: .color(Color(hex: 0x8A5A32)))

        // 6 live glowing lamps
        for i in 0..<6 {
            let col = i % 3
            let row = i / 3
            let lx = r.minX + 18 + CGFloat(col) * ((r.width - 36) / 2)
            let ly = r.minY + 24 + CGFloat(row) * 32
            let isOn = i < lamps.count ? lamps[i] : false
            ctx.fill(Path(ellipseIn: CGRect(x: lx - 6, y: ly - 6, width: 12, height: 12)), with: .color(isOn ? Color(hex: 0x4ADE80) : Color(hex: 0x111418)))
            ctx.stroke(Path(ellipseIn: CGRect(x: lx - 6, y: ly - 6, width: 12, height: 12)), with: .color(Color(hex: 0xC89B54)), lineWidth: 1)
        }
        // Brass master lever below
        ctx.fill(Path(roundedRect: CGRect(x: r.midX - 18, y: r.maxY - 26, width: 36, height: 12), cornerRadius: 3), with: .color(Color(hex: 0xC89B54)))
    }

    private func drawIronLakeGate(ctx: inout GraphicsContext, r: CGRect, placed: Set<ItemID>, open: Bool, t: Double) {
        let arch = Path(roundedRect: r.insetBy(dx: -7, dy: -7), cornerRadius: 24)
        ctx.fill(arch, with: .color(Color(hex: 0x333B44)))

        if open {
            let pulse = 0.75 + 0.20 * sin(t * 2.0)
            ctx.fill(Path(roundedRect: r, cornerRadius: 18), with: .linearGradient(Gradient(colors: [Color(hex: 0x0C2338), Color(hex: 0x38BDF8, opacity: 0.35 * pulse)]), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY)))
        } else {
            ctx.fill(Path(roundedRect: r, cornerRadius: 18), with: .linearGradient(Gradient(colors: [Color(hex: 0x262D35), Color(hex: 0x14181E)]), startPoint: CGPoint(x: r.minX, y: r.midY), endPoint: CGPoint(x: r.maxX, y: r.midY)))
            ctx.stroke(Path(roundedRect: r, cornerRadius: 18), with: .color(Color(hex: 0x525F6E)), lineWidth: 3)

            // 4 Cube sockets arranged in diamond on iron gate
            let cubeDefs: [(ItemID, CGPoint)] = [
                (.cubeDawn,     CGPoint(x: r.midX, y: r.minY + 38)),
                (.cubeShadow,   CGPoint(x: r.minX + 26, y: r.midY - 6)),
                (.cubeSilence,  CGPoint(x: r.maxX - 26, y: r.midY - 6)),
                (.cubeEternity, CGPoint(x: r.midX, y: r.midY + 38))
            ]
            for (cube, pt) in cubeDefs {
                let isIn = placed.contains(cube)
                let box = CGRect(x: pt.x - 11, y: pt.y - 11, width: 22, height: 22)
                ctx.fill(Path(roundedRect: box, cornerRadius: 3), with: .color(isIn ? cube.accentColor : Color(hex: 0x0B0E12)))
                ctx.stroke(Path(roundedRect: box, cornerRadius: 3), with: .color(isIn ? .white : Color(hex: 0xC89B54, opacity: 0.65)), lineWidth: 1.6)
            }
        }
    }
}
