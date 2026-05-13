import SwiftUI

struct AopCoreChamberView: View {
    let profile: RebuildProfile
    var recentRewards: [String] = ["Workout proof logged", "Fuel XP banked", "Streak signal held"]
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }
    @State private var isShowingPetDetails = false
    @State private var chamberPath: [AopChamberRoute] = []

    private let service = MabuoV2DashboardService()

    private var snapshot: AopGrowthSnapshot {
        service.aopGrowthSnapshot(profile: profile, recentRewards: recentRewards)
    }

    var body: some View {
        NavigationStack(path: $chamberPath) {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        AopPetHero(
                            profile: profile,
                            snapshot: snapshot,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        AopPetActionRow(
                            onOpenLoadout: { chamberPath = [.loadoutLab] },
                            onOpenVault: { chamberPath = [.unlockVault] },
                            onOpenDetails: { isShowingPetDetails = true }
                        )

                        AopNextUnlockCard(profile: profile, unlock: snapshot.nextUnlock)

                        AopRecentProofCard(rewards: snapshot.recentRewards)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 34)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AopChamberRoute.self) { route in
                switch route {
                case .loadoutLab:
                    AopLoadoutLabView(
                        profile: profile,
                        onOpenCore: { chamberPath = [] },
                        onOpenVault: { chamberPath = [.loadoutLab, .unlockVault] }
                    )
                case .unlockVault:
                    AopUnlockVaultView(
                        profile: profile,
                        onOpenCore: { chamberPath = [] },
                        onOpenLoadout: { chamberPath = [.loadoutLab] }
                    )
                }
            }
            .sheet(isPresented: $isShowingPetDetails) {
                AopPetDetailsSheet(profile: profile, snapshot: snapshot)
            }
        }
    }
}

private enum AopChamberRoute: Hashable {
    case loadoutLab
    case unlockVault
}

private struct AopPetHero: View {
    let profile: RebuildProfile
    let snapshot: AopGrowthSnapshot
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Aop")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)

                    Text("Your progress pet is growing from the proof you keep showing.")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Text("Rank \(snapshot.rank)")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.gold)
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(.white.opacity(0.10), in: Capsule())
            }

            HStack(alignment: .center, spacing: 16) {
                AopSpritePod(
                    pose: .celebrate,
                    label: snapshot.currentForm.rawValue,
                    size: 132,
                    onVisibilityChanged: onAopAnchorVisibilityChanged
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(snapshot.rebuiltPercent)% rebuilt")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text(snapshot.currentForm.rawValue)
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(AuroraTheme.cyan)

                    Text(moodLine)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            SwiftUI.ProgressView(value: Double(snapshot.rebuiltPercent), total: 100)
                .tint(AuroraTheme.violet)
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.13)
        .background {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AuroraTheme.violet.opacity(0.26), AuroraTheme.cyan.opacity(0.12), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    private var moodLine: String {
        if let reward = snapshot.recentRewards.first {
            return "Aop is still glowing from: \(reward)."
        }

        if snapshot.rebuiltPercent >= 70 {
            return "Aop looks steady, proud, and ready for the next proof."
        }

        return "Aop is awake and waiting for the next small win."
    }
}

private struct AopPetActionRow: View {
    let onOpenLoadout: () -> Void
    let onOpenVault: () -> Void
    let onOpenDetails: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            actionButton(title: "Loadout", symbol: "slider.horizontal.3", accent: AuroraTheme.cyan, action: onOpenLoadout)
            actionButton(title: "Vault", symbol: "shippingbox.and.arrow.backward.fill", accent: AuroraTheme.gold, action: onOpenVault)
            actionButton(title: "Details", symbol: "list.bullet.rectangle.portrait.fill", accent: AuroraTheme.violet, action: onOpenDetails)
        }
    }

    private func actionButton(title: String, symbol: String, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: symbol)
                    .font(.headline.weight(.black))
                Text(title)
                    .font(.caption.weight(.black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .foregroundStyle(AuroraTheme.primaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(accent.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(accent.opacity(0.24), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct AopNextUnlockCard: View {
    let profile: RebuildProfile
    let unlock: AvatarUnlock?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Next unlock", systemImage: "sparkles")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            if let unlock {
                VStack(alignment: .leading, spacing: 8) {
                    Text(unlock.name)
                        .font(.title3.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(unlock.description)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                    let currentXP = min(profile.xp(for: unlock.requiredStat), unlock.requiredXP)
                    Text("\(currentXP)/\(unlock.requiredXP) \(unlock.requiredStat.rawValue) XP")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.cyan)

                    SwiftUI.ProgressView(value: Double(currentXP), total: Double(unlock.requiredXP))
                        .tint(AuroraTheme.cyan)
                }
            } else {
                Text("Aop has every listed unlock online. Keep feeding the streak so the next arc has something real to honor.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.10)
    }
}

private struct AopRecentProofCard: View {
    let rewards: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Recent proof", systemImage: "checkmark.seal.fill")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            ForEach(rewards.prefix(3), id: \.self) { reward in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "heart.fill")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.mint)
                        .frame(width: 22, height: 22)
                        .background(AuroraTheme.mint.opacity(0.12), in: Circle())

                    Text(reward)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.10)
    }
}

private struct AopEvolutionPathView: View {
    let steps: [AopEvolutionStep]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Evolution Path")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            HStack(spacing: 8) {
                ForEach(steps) { step in
                    VStack(spacing: 8) {
                        Circle()
                            .fill(step.isCurrent ? AuroraTheme.gold : (step.isUnlocked ? AuroraTheme.cyan : .white.opacity(0.12)))
                            .frame(width: 18, height: 18)
                            .overlay {
                                Circle().stroke(.white.opacity(0.18), lineWidth: 1)
                            }

                        Text(shortFormName(step.form))
                            .font(.caption2.weight(.black))
                            .foregroundStyle(step.isCurrent ? AuroraTheme.primaryText : AuroraTheme.secondaryText)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.72)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(14)
            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private func shortFormName(_ form: AvatarForm) -> String {
        switch form {
        case .comeback: "Comeback"
        case .training: "Training"
        case .lockedIn: "Locked-In"
        case .proForm: "Pro"
        }
    }
}

private struct AopStatNodeGrid: View {
    let profile: RebuildProfile

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
            ForEach(AopProgressionCatalog.statNodes) { node in
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: node.symbolName)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AuroraTheme.accent(for: node.stat))

                    Text(node.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)

                    Text("\(profile.xp(for: node.stat)) XP")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }
}

private struct AopTrajectoryCard: View {
    let profile: RebuildProfile
    let rewards: [String]
    var isCompact = false

    private var points: [Double] {
        let base = Double(max(8, profile.bodyRebuiltPercent))
        return [base * 0.38, base * 0.46, base * 0.42, base * 0.58, base * 0.68, base * 0.64, base]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Growth Trajectory")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Label("Report", systemImage: "doc.text.magnifyingglass")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(isCompact ? AuroraTheme.cyan : AuroraTheme.tertiaryText)
            }

            AopTrajectoryLine(points: points)
                .frame(height: isCompact ? 66 : 88)

            if !isCompact {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(rewards.prefix(3), id: \.self) { reward in
                        Label(reward, systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AuroraTheme.secondaryText)
                    }
                }
            }
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.10)
    }
}

private struct AopPetDetailsSheet: View {
    @Environment(\.dismiss) private var dismiss
    let profile: RebuildProfile
    let snapshot: AopGrowthSnapshot

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        AuroraPageHeader(
                            eyebrow: "Progress Pet",
                            title: "Aop Details",
                            subtitle: "The deeper unlocks, skills, stats, and evolution path live here when you want to check them.",
                            symbolName: "pawprint.fill"
                        )

                        AopTrajectoryCard(profile: profile, rewards: snapshot.recentRewards, isCompact: false)

                        AopEvolutionPathView(steps: snapshot.evolutionPath)

                        AopStatNodeGrid(profile: profile)

                        AopOperatorSkillStrip(skills: snapshot.operatorSkills)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            trajectoryMetric(title: "Rebuilt", value: "\(profile.bodyRebuiltPercent)%", symbol: "figure.run")
                            trajectoryMetric(title: "Rank", value: profile.rank, symbol: "shield.lefthalf.filled")
                            trajectoryMetric(title: "Strength", value: "\(profile.strengthXP) XP", symbol: AthleteStat.strength.symbolName)
                            trajectoryMetric(title: "Fuel", value: "\(profile.fuelXP) XP", symbol: AthleteStat.fuel.symbolName)
                        }

                        AopTrajectoryReport(profile: profile, rewards: snapshot.recentRewards)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recent Proof")
                                .font(.headline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)

                            ForEach(snapshot.recentRewards, id: \.self) { reward in
                                Label(reward, systemImage: "checkmark.seal.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AuroraTheme.secondaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                        }
                        .auroraGlassCard(cornerRadius: 8, opacity: 0.10)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .presentationDetents([.large])
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.weight(.black))
                    }
                }
            }
        }
    }

    private func trajectoryMetric(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.cyan)
            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
            Text(value)
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, minHeight: 86, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.white.opacity(0.11), lineWidth: 1)
        }
    }
}

private struct AopTrajectoryReport: View {
    let profile: RebuildProfile
    let rewards: [String]

    private var leadingStat: AthleteStat {
        let rankedStats: [(AthleteStat, Int)] = [
            (.strength, profile.strengthXP),
            (.fuel, profile.fuelXP),
            (.recovery, profile.recoveryXP),
            (.discipline, profile.disciplineXP)
        ]

        return rankedStats.max { $0.1 < $1.1 }?.0 ?? .discipline
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trajectory Report")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            reportRow(
                title: "Primary driver",
                value: "\(leadingStat.rawValue.capitalized) is carrying the strongest signal.",
                symbol: leadingStat.symbolName
            )

            reportRow(
                title: "Upgrade pressure",
                value: "\(profile.bodyRebuiltPercent)% rebuilt keeps Aop moving toward the next chamber state.",
                symbol: "arrow.up.forward.circle.fill"
            )

            reportRow(
                title: "Proof cadence",
                value: "\(max(rewards.count, 1)) recent signals are feeding the current read.",
                symbol: "waveform.path.ecg"
            )
        }
        .auroraGlassCard(cornerRadius: 8, opacity: 0.10)
    }

    private func reportRow(title: String, value: String, symbol: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .font(.headline.weight(.bold))
                .foregroundStyle(AuroraTheme.cyan)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                Text(value)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct AopTrajectoryLine: View {
    let points: [Double]

    var body: some View {
        GeometryReader { proxy in
            let plottedPoints = plottedPoints(in: proxy.size)

            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { _ in
                        Rectangle()
                            .fill(.white.opacity(0.055))
                            .frame(height: 1)
                        Spacer(minLength: 0)
                    }
                }

                ForEach(plottedPoints.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == plottedPoints.indices.last ? AuroraTheme.gold.opacity(0.42) : AuroraTheme.cyan.opacity(0.18))
                        .frame(width: 10, height: max(12, proxy.size.height - plottedPoints[index].y))
                        .position(x: plottedPoints[index].x, y: (proxy.size.height + plottedPoints[index].y) / 2)
                }

                trajectoryFill(points: plottedPoints, size: proxy.size)
                    .fill(
                        LinearGradient(
                            colors: [AuroraTheme.cyan.opacity(0.34), AuroraTheme.violet.opacity(0.10), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                trajectoryPath(points: plottedPoints)
                    .stroke(AuroraTheme.cyan.opacity(0.32), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                    .blur(radius: 6)

                trajectoryPath(points: plottedPoints)
                    .stroke(
                        LinearGradient(
                            colors: [AuroraTheme.cyan, AuroraTheme.violet, AuroraTheme.gold],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
                    )

                ForEach(plottedPoints.indices, id: \.self) { index in
                    Circle()
                        .fill(index == plottedPoints.indices.last ? AuroraTheme.gold : AuroraTheme.cyan)
                        .frame(width: index == plottedPoints.indices.last ? 11 : 7, height: index == plottedPoints.indices.last ? 11 : 7)
                        .overlay {
                            Circle().stroke(.white.opacity(0.42), lineWidth: 1)
                        }
                        .shadow(color: (index == plottedPoints.indices.last ? AuroraTheme.gold : AuroraTheme.cyan).opacity(0.46), radius: 8)
                        .position(plottedPoints[index])
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(
            LinearGradient(
                colors: [.white.opacity(0.09), AuroraTheme.violet.opacity(0.10), .black.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
    }

    private func plottedPoints(in size: CGSize) -> [CGPoint] {
        guard points.isEmpty == false else { return [] }
        let maxValue = max(points.max() ?? 1, 1)
        let step = size.width / CGFloat(max(points.count - 1, 1))
        return points.enumerated().map { index, value in
            CGPoint(
                x: CGFloat(index) * step,
                y: y(for: value, maxValue: maxValue, height: size.height)
            )
        }
    }

    private func trajectoryPath(points: [CGPoint]) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)

            for index in points.indices.dropFirst() {
                path.addLine(to: points[index])
            }
        }
    }

    private func trajectoryFill(points: [CGPoint], size: CGSize) -> Path {
        Path { path in
            guard let first = points.first, let last = points.last else { return }
            path.move(to: CGPoint(x: first.x, y: size.height))
            path.addLine(to: first)
            for index in points.indices.dropFirst() {
                path.addLine(to: points[index])
            }
            path.addLine(to: CGPoint(x: last.x, y: size.height))
            path.closeSubpath()
        }
    }

    private func y(for value: Double, maxValue: Double, height: CGFloat) -> CGFloat {
        height - CGFloat(value / maxValue) * (height - 14) - 7
    }
}

private struct AopOperatorSkillStrip: View {
    let skills: [AopOperatorSkill]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Operator Skills")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 148), spacing: 10)], spacing: 10) {
                ForEach(skills) { skill in
                    VStack(alignment: .leading, spacing: 8) {
                        Label(skill.name, systemImage: skill.isUnlocked ? "bolt.badge.checkmark.fill" : "lock.fill")
                            .font(.caption.weight(.black))
                            .foregroundStyle(skill.isUnlocked ? AuroraTheme.mint : AuroraTheme.secondaryText)
                        Text(skill.behavior)
                            .font(.caption2)
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(.white.opacity(skill.isUnlocked ? 0.12 : 0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

#Preview {
    AopCoreChamberView(profile: RebuildProfile(strengthXP: 260, engineXP: 120, fuelXP: 190, recoveryXP: 180, disciplineXP: 280, bodyRebuiltPercent: 24))
}
