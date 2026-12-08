import SwiftUI

// MARK: - ROOM 5: ALCHEMIST'S CELLAR (Підвал Алхіміка)

struct CellarRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                // Vaulted damp stone brick wall
                ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x10181A), Color(hex: 0x0B1012), Color(hex: 0x07090A)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

                // Stone masonry mortar lines
                for row in 0..<12 {
                    let y = CGFloat(row) * (h / 12.0)
                    ctx.fill(Path(CGRect(x: 0, y: y, width: w, height: 1.2)), with: .color(.black.opacity(0.45)))
                    let offset: CGFloat = (row % 2 == 0) ? 0 : 28
                    var x = offset
                    while x < w {
                        ctx.fill(Path(CGRect(x: x, y: y, width: 1.2, height: h / 12.0)), with: .color(.black.opacity(0.35)))
                        x += 56
                    }
                }

                // Hanging brass lantern glow at top center
                let flick = 0.86 + 0.14 * sin(t * 5.2)
                ctx.fill(Path(ellipseIn: CGRect(x: w * 0.5 - 120, y: 10, width: 240, height: 220)), with: .radialGradient(Gradient(colors: [Color(hex: 0xF59E0B, opacity: 0.22 * flick), .clear]), center: CGPoint(x: w * 0.5, y: 74), startRadius: 5, endRadius: 120))
                ctx.fill(Path(CGRect(x: w * 0.5 - 2, y: 0, width: 4, height: 48)), with: .color(Color(hex: 0x475569)))
                ctx.fill(Path(roundedRect: CGRect(x: w * 0.5 - 12, y: 46, width: 24, height: 32), cornerRadius: 5), with: .color(Color(hex: 0xFCD34D, opacity: 0.85)))
                ctx.stroke(Path(roundedRect: CGRect(x: w * 0.5 - 12, y: 46, width: 24, height: 32), cornerRadius: 5), with: .color(Color(hex: 0x78350F)), lineWidth: 2.5)

                // 1. Hydraulic Water Jugs 8/5/3L on Timber Rack (Upper Left)
                let jugsR = CGRect(x: w * 0.06, y: h * 0.17, width: w * 0.42, height: h * 0.24)
                drawCellarJugs(ctx: &ctx, r: jugsR, levels: store.jugs, solved: store.isSolved("water_jugs"))

                // 2. Brass Scales of Truth on Stone Pedestal (Upper Right)
                let scaleR = CGRect(x: w * 0.54, y: h * 0.17, width: w * 0.40, height: h * 0.24)
                drawCellarScales(ctx: &ctx, r: scaleR, solved: store.isSolved("truth_scales"))

                // 3. Alchemical Workbench with Coiled Condenser & Flasks (Lower Left)
                let alchR = CGRect(x: w * 0.05, y: h * 0.49, width: w * 0.52, height: h * 0.28)
                drawAlchemyBench(ctx: &ctx, r: alchR, t: t, solved: store.isSolved("alchemy_all"))

                // 4. Cast-Iron 4x4 Runic Safe built into Right Wall (Lower Right)
                let safeR = CGRect(x: w * 0.62, y: h * 0.49, width: w * 0.32, height: h * 0.25)
                drawRunicSafeOnWall(ctx: &ctx, r: safeR, grid: store.safeGrid, revealed: store.safeSymbolRevealed, solved: store.isSolved("runic_safe"))

                // 5. Stone Exit Stairs going up (Bottom Center)
                drawExitStairsUp(ctx: &ctx, r: CGRect(x: w * 0.30, y: h * 0.81, width: w * 0.40, height: h * 0.15))

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t, tint: Color(hex: 0x6EE7B7))
            }

            SceneHitbox(x: w * 0.27, y: h * 0.29, width: w * 0.42, height: h * 0.24) { store.tapHotspot("cellar_jugs") }
            SceneHitbox(x: w * 0.74, y: h * 0.29, width: w * 0.40, height: h * 0.24) { store.tapHotspot("cellar_scales") }
            SceneHitbox(x: w * 0.31, y: h * 0.63, width: w * 0.52, height: h * 0.28) { store.tapHotspot("cellar_alchemy") }
            SceneHitbox(x: w * 0.78, y: h * 0.615, width: w * 0.32, height: h * 0.25) { store.tapHotspot("cellar_safe") }
            SceneHitbox(x: w * 0.50, y: h * 0.885, width: w * 0.42, height: h * 0.14) { store.tapHotspot("cellar_exit") }
        }
    }

    private func drawCellarJugs(ctx: inout GraphicsContext, r: CGRect, levels: [Int], solved: Bool) {
        // Wooden rack & copper pipe
        ctx.fill(Path(CGRect(x: r.minX, y: r.maxY - 12, width: r.width, height: 10)), with: .color(Color(hex: 0x3D2A1E)))
        ctx.fill(Path(CGRect(x: r.minX + 8, y: r.minY + 12, width: r.width - 16, height: 5)), with: .color(Color(hex: 0x9A6638)))

        let caps = [8, 5, 3]
        let step = (r.width - 16) / 3.0
        for i in 0..<3 {
            let maxH = CGFloat(caps[i]) * 11.5
            let cur = i < levels.count ? levels[i] : 0
            let curH = CGFloat(cur) * 11.5
            let jx = r.minX + 8 + CGFloat(i) * step + step * 0.5
            let jr = CGRect(x: jx - 18, y: r.maxY - 12 - maxH, width: 36, height: maxH)
            ctx.fill(Path(roundedRect: jr, cornerRadius: 6), with: .color(Color(hex: 0x94A3B8, opacity: 0.16)))
            if cur > 0 {
                ctx.fill(Path(roundedRect: CGRect(x: jr.minX + 2, y: jr.maxY - curH + 1, width: jr.width - 4, height: max(4, curH - 2)), cornerRadius: 4), with: .color(solved ? Color(hex: 0x34D399, opacity: 0.7) : Color(hex: 0x0EA5E9, opacity: 0.65)))
            }
            ctx.stroke(Path(roundedRect: jr, cornerRadius: 6), with: .color(.white.opacity(0.42)), lineWidth: 1.4)
        }
    }

    private func drawCellarScales(ctx: inout GraphicsContext, r: CGRect, solved: Bool) {
        // Stone pedestal
        ctx.fill(Path(CGRect(x: r.minX + 12, y: r.maxY - 22, width: r.width - 24, height: 22)), with: .color(Color(hex: 0x2F3740)))
        // Brass central pillar
        ctx.fill(Path(CGRect(x: r.midX - 4, y: r.minY + 24, width: 8, height: r.height - 46)), with: .color(Color(hex: 0xC89B54)))
        // Horizontal balance beam
        let beamY = r.minY + 34
        var beam = Path()
        beam.move(to: CGPoint(x: r.minX + 20, y: beamY + (solved ? 0 : 7)))
        beam.addLine(to: CGPoint(x: r.maxX - 20, y: beamY + (solved ? 0 : -7)))
        ctx.stroke(beam, with: .color(Color(hex: 0xF5D08A)), lineWidth: 4)

        // Hanging pans
        for side in [0, 1] {
            let px = side == 0 ? r.minX + 24 : r.maxX - 24
            let py = beamY + (solved ? 0 : (side == 0 ? 7 : -7))
            var chains = Path()
            chains.move(to: CGPoint(x: px, y: py)); chains.addLine(to: CGPoint(x: px - 16, y: py + 44))
            chains.move(to: CGPoint(x: px, y: py)); chains.addLine(to: CGPoint(x: px + 16, y: py + 44))
            ctx.stroke(chains, with: .color(Color(hex: 0xC89B54, opacity: 0.7)), lineWidth: 1.2)
            ctx.fill(Path(roundedRect: CGRect(x: px - 20, y: py + 44, width: 40, height: 8), cornerRadius: 4), with: .color(Color(hex: 0xD4A855)))
        }
        // Golden feather glint on right pan
        ctx.fill(Path(ellipseIn: CGRect(x: r.maxX - 34, y: beamY + (solved ? 34 : 27), width: 20, height: 8)), with: .color(Color(hex: 0xFEF08A)))
    }

    private func drawAlchemyBench(ctx: inout GraphicsContext, r: CGRect, t: Double, solved: Bool) {
        // Heavy oak workbench
        ctx.fill(Path(roundedRect: CGRect(x: r.minX, y: r.maxY - 38, width: r.width, height: 38), cornerRadius: 5), with: .color(Color(hex: 0x2B1E17)))
        ctx.stroke(Path(roundedRect: CGRect(x: r.minX, y: r.maxY - 38, width: r.width, height: 38), cornerRadius: 5), with: .color(Color(hex: 0x5E4331)), lineWidth: 1.8)

        let surfaceY = r.maxY - 38
        // Bubbling emerald & cyan flasks
        let glow = 0.25 + 0.14 * sin(t * 3.8)
        ctx.fill(Path(ellipseIn: CGRect(x: r.midX - 60, y: surfaceY - 82, width: 120, height: 95)), with: .radialGradient(Gradient(colors: [Color(hex: 0x10B981, opacity: glow), .clear]), center: CGPoint(x: r.midX, y: surfaceY - 32), startRadius: 5, endRadius: 65))

        // Left round flask + burner
        let f1 = CGRect(x: r.minX + 26, y: surfaceY - 56, width: 42, height: 42)
        ctx.fill(Path(ellipseIn: f1), with: .color(Color(hex: 0x10B981, opacity: 0.48)))
        ctx.stroke(Path(ellipseIn: f1), with: .color(.white.opacity(0.55)), lineWidth: 1.5)
        ctx.fill(Path(ellipseIn: CGRect(x: f1.midX - 7, y: surfaceY - 12, width: 14, height: 12)), with: .color(Color(hex: 0xFB923C)))

        // Copper distillation coil connecting to right beaker
        var coil = Path()
        coil.move(to: CGPoint(x: f1.midX, y: f1.minY))
        coil.addCurve(to: CGPoint(x: r.maxX - 46, y: surfaceY - 34), control1: CGPoint(x: f1.midX + 18, y: r.minY), control2: CGPoint(x: r.maxX - 60, y: r.minY + 12))
        ctx.stroke(coil, with: .color(Color(hex: 0xD97706)), lineWidth: 3)

        // Right glowing cyan alembic flask
        let f2 = CGRect(x: r.maxX - 66, y: surfaceY - 46, width: 38, height: 46)
        ctx.fill(Path(roundedRect: f2, cornerRadius: 10), with: .color(solved ? Color(hex: 0x38BDF8, opacity: 0.6) : Color(hex: 0x0EA5E9, opacity: 0.35)))
        ctx.stroke(Path(roundedRect: f2, cornerRadius: 10), with: .color(.white.opacity(0.5)), lineWidth: 1.5)

        // Open Leather Alchemy Treatise book on desk
        ctx.fill(Path(roundedRect: CGRect(x: r.midX - 24, y: surfaceY - 14, width: 48, height: 16), cornerRadius: 2), with: .color(Color(hex: 0xE7D7B7)))
    }

    private func drawRunicSafeOnWall(ctx: inout GraphicsContext, r: CGRect, grid: [Bool], revealed: Bool, solved: Bool) {
        ctx.fill(Path(roundedRect: r, cornerRadius: 10), with: .linearGradient(Gradient(colors: [Color(hex: 0x272C33), Color(hex: 0x15181D)]), startPoint: CGPoint(x: r.minX, y: r.minY), endPoint: CGPoint(x: r.maxX, y: r.maxY)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 10), with: .color(solved ? Color(hex: 0x4ADE80) : Color(hex: 0x64748B)), lineWidth: 3)

        // Live 4x4 rune squares on the safe door!
        let pad: CGFloat = 14
        let cellW = (r.width - pad * 2 - 9) / 4.0
        let cellH = (r.height - pad * 2 - 9) / 4.0
        for i in 0..<16 {
            let col = i % 4
            let row = i / 4
            let cx = r.minX + pad + CGFloat(col) * (cellW + 3)
            let cy = r.minY + pad + CGFloat(row) * (cellH + 3)
            let on = i < grid.count ? grid[i] : false
            ctx.fill(Path(roundedRect: CGRect(x: cx, y: cy, width: cellW, height: cellH), cornerRadius: 2), with: .color(on ? Color(hex: 0xF5B951, opacity: revealed ? 0.85 : 0.42) : Color(hex: 0x0B0E12)))
        }
    }

    private func drawExitStairsUp(ctx: inout GraphicsContext, r: CGRect) {
        ctx.fill(Path(roundedRect: r, cornerRadius: 10), with: .color(Color(hex: 0x182026)))
        ctx.stroke(Path(roundedRect: r, cornerRadius: 10), with: .color(Color(hex: 0x9C7543, opacity: 0.65)), lineWidth: 1.5)
        for s in 0..<4 {
            let inset = CGFloat(s) * 10
            ctx.fill(Path(CGRect(x: r.minX + 12 + inset, y: r.maxY - 14 - CGFloat(s) * 14, width: r.width - 24 - inset * 2, height: 6)), with: .color(Color(hex: 0x475569)))
        }
    }
}

// MARK: - ROOM 6: OBSERVATORY TOWER (Вежа Обсерваторії)

struct TowerRoomScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                // Deep starry night sky visible through the observatory dome slit
                ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x050C1A), Color(hex: 0x122238), Color(hex: 0x0D1119)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

                for i in 0..<38 {
                    let sx = CGFloat((i * 73 + 19) % Int(max(10, w)))
                    let sy = CGFloat((i * 41 + 11) % Int(max(10, h * 0.54)))
                    let alpha = 0.25 + 0.6 * abs(sin(t * 1.3 + Double(i)))
                    ctx.fill(Path(ellipseIn: CGRect(x: sx, y: sy, width: 2.5, height: 2.5)), with: .color(.white.opacity(alpha)))
                }

                // Curved riveted brass observatory dome ribs
                var domeArch = Path()
                domeArch.addArc(center: CGPoint(x: w * 0.5, y: h * 0.56), radius: w * 0.56, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
                ctx.stroke(domeArch, with: .color(Color(hex: 0x7A5B32, opacity: 0.7)), lineWidth: 8)

                // Wooden circular tower floor
                ctx.fill(Path(CGRect(x: 0, y: h * 0.66, width: w, height: h * 0.34)), with: .linearGradient(Gradient(colors: [Color(hex: 0x261B14), Color(hex: 0x0C0806)]), startPoint: CGPoint(x: 0, y: h * 0.66), endPoint: CGPoint(x: 0, y: h)))

                // 1. Large Brass Refractor Telescope on Tripod (Upper-Mid Left)
                drawTelescopeArt(ctx: &ctx, base: CGPoint(x: w * 0.31, y: h * 0.45), lens: store.telescopeLens)

                // 2. Ornate Celestial Astrolabe on Pedestal (Right)
                drawAstrolabeArt(ctx: &ctx, center: CGPoint(x: w * 0.74, y: h * 0.43), dials: store.astrolabeDials, solved: store.isSolved("astrolabe"))

                // 3. Brass Birdcage with Mechanical Raven on Left Table (Lower Left)
                drawRavenCageArt(ctx: &ctx, r: CGRect(x: w * 0.11, y: h * 0.55, width: w * 0.34, height: h * 0.24), solved: store.isSolved("mechanical_raven"), hasEye: store.ravenPartsPlaced.contains(.rubyEye))

                // 4. Floor Hatch Down to Hall (Lower Right)
                let hatchR = CGRect(x: w * 0.58, y: h * 0.79, width: w * 0.30, height: h * 0.12)
                ctx.fill(Path(roundedRect: hatchR, cornerRadius: 6), with: .color(Color(hex: 0x120E0B)))
                ctx.stroke(Path(roundedRect: hatchR, cornerRadius: 6), with: .color(Color(hex: 0xB88A44)), lineWidth: 2.5)
                for rung in 0..<3 {
                    ctx.fill(Path(CGRect(x: hatchR.minX + 18, y: hatchR.minY + 14 + CGFloat(rung) * 18, width: hatchR.width - 36, height: 5)), with: .color(Color(hex: 0x6B4C35)))
                }

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t, tint: Color(hex: 0xBAE6FD))
            }

            SceneHitbox(x: w * 0.31, y: h * 0.34, width: w * 0.44, height: h * 0.26) { store.tapHotspot("tower_telescope") }
            SceneHitbox(x: w * 0.74, y: h * 0.45, width: w * 0.36, height: h * 0.32) { store.tapHotspot("tower_astrolabe") }
            SceneHitbox(x: w * 0.28, y: h * 0.67, width: w * 0.36, height: h * 0.26) { store.tapHotspot("tower_raven") }
            SceneHitbox(x: w * 0.73, y: h * 0.85, width: w * 0.32, height: h * 0.14) { store.tapHotspot("tower_exit") }
        }
    }

    private func drawTelescopeArt(ctx: inout GraphicsContext, base: CGPoint, lens: String) {
        // Mahogany tripod legs
        var legs = Path()
        legs.move(to: base); legs.addLine(to: CGPoint(x: base.x - 42, y: base.y + 82))
        legs.move(to: base); legs.addLine(to: CGPoint(x: base.x + 42, y: base.y + 82))
        legs.move(to: base); legs.addLine(to: CGPoint(x: base.x, y: base.y + 88))
        ctx.stroke(legs, with: .color(Color(hex: 0x4A301F)), lineWidth: 5)

        // Angled brass telescope tube pointing up-left toward dome sky
        var tube = Path()
        tube.move(to: CGPoint(x: base.x + 42, y: base.y + 18))
        tube.addLine(to: CGPoint(x: base.x - 56, y: base.y - 68))
        ctx.stroke(tube, with: .color(Color(hex: 0xD4A855)), lineWidth: 16)
        ctx.stroke(tube, with: .color(Color(hex: 0xFEF08A, opacity: 0.45)), lineWidth: 4)

        // Glowing colored lens glint at front objective
        let lensCol: Color = lens == "blue" ? Color(hex: 0x38BDF8) : (lens == "red" ? Color(hex: 0xEF4444) : Color(hex: 0xE2E8F0))
        ctx.fill(Path(ellipseIn: CGRect(x: base.x - 68, y: base.y - 80, width: 24, height: 24)), with: .color(lensCol.opacity(0.85)))
    }

    private func drawAstrolabeArt(ctx: inout GraphicsContext, center: CGPoint, dials: [Int], solved: Bool) {
        // Brass pedestal column
        ctx.fill(Path(CGRect(x: center.x - 7, y: center.y + 44, width: 14, height: 110)), with: .color(Color(hex: 0x7A5623)))
        ctx.fill(Path(roundedRect: CGRect(x: center.x - 28, y: center.y + 146, width: 56, height: 12), cornerRadius: 4), with: .color(Color(hex: 0xB88A44)))

        let colors: [Color] = [Color(hex: 0xF5B951), Color(hex: 0x93C5FD), Color(hex: 0xC084FC)]
        for i in 0..<3 {
            let r: CGFloat = 54 - CGFloat(i) * 14
            ctx.stroke(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)), with: .color(solved ? Color(hex: 0x4ADE80) : colors[i].opacity(0.78)), lineWidth: 3)
            let pos = i < dials.count ? dials[i] : 0
            let ang = Double(pos) * .pi / 6.0 - .pi * 0.5
            let px = center.x + CGFloat(cos(ang)) * r
            let py = center.y + CGFloat(sin(ang)) * r
            ctx.fill(Path(ellipseIn: CGRect(x: px - 4, y: py - 4, width: 8, height: 8)), with: .color(colors[i]))
        }
    }

    private func drawRavenCageArt(ctx: inout GraphicsContext, r: CGRect, solved: Bool, hasEye: Bool) {
        let dome = Path(roundedRect: r, cornerRadius: r.width * 0.45)
        ctx.fill(dome, with: .color(Color.black.opacity(0.35)))
        // Mechanical raven silhouette inside cage
        var bird = Path()
        bird.move(to: CGPoint(x: r.midX - 18, y: r.maxY - 14))
        bird.addQuadCurve(to: CGPoint(x: r.midX + 6, y: r.midY - 12), control: CGPoint(x: r.midX - 16, y: r.midY - 4))
        bird.addLine(to: CGPoint(x: r.midX + 24, y: r.midY - 6))
        bird.addLine(to: CGPoint(x: r.midX + 10, y: r.midY + 4))
        bird.addLine(to: CGPoint(x: r.midX + 16, y: r.maxY - 14))
        bird.closeSubpath()
        ctx.fill(bird, with: .color(Color(hex: 0x1E222B)))

        // Glowing ruby eye if installed!
        if hasEye || solved {
            ctx.fill(Path(ellipseIn: CGRect(x: r.midX + 5, y: r.midY - 10, width: 6, height: 6)), with: .color(Color(hex: 0xEF4444)))
        }

        // Brass vertical cage bars
        var bx = r.minX + 14
        while bx < r.maxX - 10 {
            ctx.fill(Path(CGRect(x: bx, y: r.minY + 12, width: 2, height: r.height - 20)), with: .color(Color(hex: 0xC89B54, opacity: 0.72)))
            bx += 14
        }
        ctx.stroke(dome, with: .color(solved ? Color(hex: 0x4ADE80) : Color(hex: 0xD4A855)), lineWidth: 3)
        ctx.fill(Path(roundedRect: CGRect(x: r.minX - 6, y: r.maxY - 8, width: r.width + 12, height: 10), cornerRadius: 4), with: .color(Color(hex: 0x7A5623)))
    }
}

// MARK: - ROOM 7: MIRROR REALM (Дзеркальний Вимір)

struct MirrorRealmScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(Gradient(colors: [Color(hex: 0x070B1E), Color(hex: 0x1C0C26), Color(hex: 0x06060D)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

                // Floating eerie mirror shards in background
                for i in 0..<8 {
                    let fx = w * (0.12 + CGFloat(i) * 0.11)
                    let fy = h * 0.14 + CGFloat(sin(t * 1.1 + Double(i)) * 14)
                    ctx.fill(Path(CGRect(x: fx, y: fy, width: 10, height: 22)), with: .color(Color(hex: 0x818CF8, opacity: 0.16)))
                }

                // 1. Tall Hooded Shadow Silhouette of August Voron (Upper Center)
                let shCenter = CGPoint(x: w * 0.50, y: h * 0.27)
                let aura = 0.24 + 0.10 * sin(t * 2.2)
                ctx.fill(Path(ellipseIn: CGRect(x: shCenter.x - 86, y: shCenter.y - 96, width: 172, height: 192)), with: .radialGradient(Gradient(colors: [Color(hex: 0x818CF8, opacity: aura), .clear]), center: shCenter, startRadius: 10, endRadius: 92))
                var cloak = Path()
                cloak.move(to: CGPoint(x: shCenter.x - 42, y: shCenter.y + 78))
                cloak.addQuadCurve(to: CGPoint(x: shCenter.x, y: shCenter.y - 72), control: CGPoint(x: shCenter.x - 36, y: shCenter.y - 44))
                cloak.addQuadCurve(to: CGPoint(x: shCenter.x + 42, y: shCenter.y + 78), control: CGPoint(x: shCenter.x + 36, y: shCenter.y - 44))
                cloak.closeSubpath()
                ctx.fill(cloak, with: .color(Color(hex: 0x05060C)))
                // Glowing pale eyes
                let eyeColor = store.isSolved("knight_tour") ? Color(hex: 0xF5D08A) : Color(hex: 0xA5B4FC)
                ctx.fill(Path(ellipseIn: CGRect(x: shCenter.x - 13, y: shCenter.y - 36, width: 7, height: 5)), with: .color(eyeColor))
                ctx.fill(Path(ellipseIn: CGRect(x: shCenter.x + 6, y: shCenter.y - 36, width: 7, height: 5)), with: .color(eyeColor))

                // 2. Illuminated 4x4 Marble Chessboard Altar (Mid-Lower Center)
                let boardR = CGRect(x: w * 0.21, y: h * 0.49, width: w * 0.58, height: w * 0.42)
                let knightSolved = store.isSolved("knight_tour")
                ctx.fill(Path(roundedRect: boardR.insetBy(dx: -6, dy: -6), cornerRadius: 10), with: .color(Color(hex: 0x2E1A42)))
                let cw = boardR.width / 4.0
                let ch = boardR.height / 4.0
                let blocked: Set<Int> = [1, 3, 7, 8, 14]
                for i in 0..<16 {
                    let col = i % 4
                    let row = i / 4
                    let tr = CGRect(x: boardR.minX + CGFloat(col) * cw + 2, y: boardR.minY + CGFloat(row) * ch + 2, width: cw - 4, height: ch - 4)
                    if blocked.contains(i) {
                        ctx.fill(Path(tr), with: .color(.black.opacity(0.65)))
                    } else {
                        ctx.fill(Path(tr), with: .color(knightSolved ? Color(hex: 0x4ADE80, opacity: 0.42) : ((row + col) % 2 == 0 ? Color(hex: 0x312E81, opacity: 0.65) : Color(hex: 0x1E1B4B, opacity: 0.75))))
                    }
                }
                ctx.stroke(Path(roundedRect: boardR, cornerRadius: 6), with: .color(knightSolved ? Color(hex: 0x4ADE80) : Color(hex: 0xA5B4FC)), lineWidth: 2)

                // 3. Shimmering Mirror Return Portal (Bottom Center)
                let exitR = CGRect(x: w * 0.34, y: h * 0.82, width: w * 0.32, height: h * 0.12)
                ctx.fill(Path(ellipseIn: exitR), with: .radialGradient(Gradient(colors: [Color(hex: 0x38BDF8, opacity: 0.55), Color(hex: 0x1E3A8A, opacity: 0.15)]), center: CGPoint(x: exitR.midX, y: exitR.midY), startRadius: 4, endRadius: exitR.width * 0.5))
                ctx.stroke(Path(ellipseIn: exitR), with: .color(Color(hex: 0x93C5FD, opacity: 0.7)), lineWidth: 2)

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t, tint: Color(hex: 0xC4B5FD))
            }

            SceneHitbox(x: w * 0.50, y: h * 0.27, width: w * 0.44, height: h * 0.30) { store.tapHotspot("realm_shadow") }
            SceneHitbox(x: w * 0.50, y: h * 0.60, width: w * 0.60, height: h * 0.24) { store.tapHotspot("realm_knight") }
            SceneHitbox(x: w * 0.50, y: h * 0.88, width: w * 0.38, height: h * 0.14) { store.tapHotspot("realm_exit") }
        }
    }
}

// MARK: - ROOM 8: BLACK LAKE PIER (Причал Чорного Озера — Фінал)

struct LakePierScene: View {
    @ObservedObject var store: MysteryGameStore
    let t: Double
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height

        ZStack {
            Canvas { ctx, sz in
                let horizonY = h * 0.50
                // Twilight sky
                ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: horizonY)), with: .linearGradient(Gradient(colors: [Color(hex: 0x050C18), Color(hex: 0x162A3B)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: horizonY)))
                // Still black lake
                ctx.fill(Path(CGRect(x: 0, y: horizonY, width: w, height: h - horizonY)), with: .linearGradient(Gradient(colors: [Color(hex: 0x0B1B28), Color(hex: 0x03060A)]), startPoint: CGPoint(x: 0, y: horizonY), endPoint: CGPoint(x: 0, y: h)))

                // Pale full moon + shimmering reflection on water
                let moonPt = CGPoint(x: w * 0.74, y: h * 0.16)
                ctx.fill(Path(ellipseIn: CGRect(x: moonPt.x - 48, y: moonPt.y - 48, width: 96, height: 96)), with: .color(Color(hex: 0xF5ECD6, opacity: 0.14)))
                ctx.fill(Path(ellipseIn: CGRect(x: moonPt.x - 28, y: moonPt.y - 28, width: 56, height: 56)), with: .color(Color(hex: 0xF5ECD6, opacity: 0.92)))

                for i in 0..<10 {
                    let ry = horizonY + 18 + CGFloat(i) * 22
                    let sway = CGFloat(sin(t * 1.7 + Double(i)) * 9.0)
                    let rw = max(14, 54 - CGFloat(i) * 4)
                    ctx.fill(Path(CGRect(x: moonPt.x - rw * 0.5 + sway, y: ry, width: rw, height: 3)), with: .color(Color(hex: 0xF5ECD6, opacity: 0.26 - Double(i) * 0.02)))
                }

                // Distant island horizon silhouette
                var distIsl = Path()
                distIsl.move(to: CGPoint(x: 0, y: horizonY))
                distIsl.addQuadCurve(to: CGPoint(x: w * 0.55, y: horizonY), control: CGPoint(x: w * 0.24, y: horizonY - 34))
                distIsl.closeSubpath()
                ctx.fill(distIsl, with: .color(Color(hex: 0x08111A)))

                // Perspective wooden pier planks
                var pier = Path()
                pier.move(to: CGPoint(x: w * 0.34, y: h * 0.56))
                pier.addLine(to: CGPoint(x: w * 0.66, y: h * 0.56))
                pier.addLine(to: CGPoint(x: w * 0.90, y: h))
                pier.addLine(to: CGPoint(x: w * 0.10, y: h))
                pier.closeSubpath()
                ctx.fill(pier, with: .linearGradient(Gradient(colors: [Color(hex: 0x2B2019), Color(hex: 0x120D0A)]), startPoint: CGPoint(x: w * 0.5, y: h * 0.56), endPoint: CGPoint(x: w * 0.5, y: h)))

                // Moored dark wooden boat beside pier with warm lantern
                var boat = Path()
                boat.move(to: CGPoint(x: w * 0.08, y: h * 0.65))
                boat.addQuadCurve(to: CGPoint(x: w * 0.32, y: h * 0.65), control: CGPoint(x: w * 0.20, y: h * 0.72))
                boat.closeSubpath()
                ctx.fill(boat, with: .color(Color(hex: 0x1A1310)))
                ctx.fill(Path(ellipseIn: CGRect(x: w * 0.26 - 14, y: h * 0.61 - 14, width: 28, height: 28)), with: .color(Color(hex: 0xF59E0B, opacity: 0.35)))
                ctx.fill(Path(ellipseIn: CGRect(x: w * 0.26 - 4, y: h * 0.61 - 4, width: 8, height: 8)), with: .color(Color(hex: 0xFEF08A)))

                // Tall Carved Obsidian Stone Monolith of Memory at end of pier!
                let monoR = CGRect(x: w * 0.37, y: h * 0.27, width: w * 0.26, height: h * 0.35)
                let glowP = 0.25 + 0.15 * sin(t * 2.4)
                ctx.fill(Path(ellipseIn: monoR.insetBy(dx: -24, dy: -16)), with: .radialGradient(Gradient(colors: [Color(hex: 0xF5B951, opacity: glowP), .clear]), center: CGPoint(x: monoR.midX, y: monoR.midY), startRadius: 8, endRadius: monoR.width * 0.9))
                ctx.fill(Path(roundedRect: monoR, cornerRadius: 12), with: .linearGradient(Gradient(colors: [Color(hex: 0x1E2530), Color(hex: 0x0B0E14)]), startPoint: CGPoint(x: monoR.midX, y: monoR.minY), endPoint: CGPoint(x: monoR.midX, y: monoR.maxY)))
                ctx.stroke(Path(roundedRect: monoR, cornerRadius: 12), with: .color(Color(hex: 0xD4A855, opacity: 0.75)), lineWidth: 2.5)

                // 4 glowing concentric memory rings carved on the monolith
                for i in 0..<4 {
                    let r = (monoR.width * 0.38) - CGFloat(i) * 8
                    ctx.stroke(Path(ellipseIn: CGRect(x: monoR.midX - r, y: monoR.midY - r - 12, width: r * 2, height: r * 2)), with: .color(Color(hex: 0xF5D08A, opacity: 0.85 - Double(i) * 0.15)), lineWidth: 1.8)
                }

                // Back-to-Manor lantern post at bottom
                ctx.fill(Path(roundedRect: CGRect(x: w * 0.36, y: h * 0.85, width: w * 0.28, height: 30), cornerRadius: 8), with: .color(Color(hex: 0x1A1512, opacity: 0.85)))
                ctx.stroke(Path(roundedRect: CGRect(x: w * 0.36, y: h * 0.85, width: w * 0.28, height: 30), cornerRadius: 8), with: .color(Color(hex: 0xC89B54, opacity: 0.55)), lineWidth: 1.2)

                RoomPainter.drawDustAndVignette(ctx: &ctx, w: sz.width, h: sz.height, t: t, tint: Color(hex: 0xE2E8F0))
            }

            SceneHitbox(x: w * 0.50, y: h * 0.45, width: w * 0.34, height: h * 0.38) { store.tapHotspot("pier_monolith") }
            SceneHitbox(x: w * 0.50, y: h * 0.865, width: w * 0.34, height: h * 0.10) { store.tapHotspot("pier_back") }
        }
    }
}
