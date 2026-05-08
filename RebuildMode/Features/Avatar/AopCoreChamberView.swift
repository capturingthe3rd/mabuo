import SwiftUI

struct AopCoreChamberView: View {
    let profile: RebuildProfile
    var recentRewards: [String] = ["Workout proof logged", "Fuel XP banked", "Streak signal held"]
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }

    private let service = MabuoV2DashboardService()

    private var snapshot: AopGrowthSnapshot {
        service.aopGrowthSnapshot(profile: profile, recentRewards: recentRewards)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraPageBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        AopChamberHero(
                            profile: profile,
                            snapshot: snapshot,
                            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
                        )

                        AopEvolutionPathView(steps: snapshot.evolutionPath)

                        AopStatNodeGrid(profile: profile)

                        AopOperatorSkillStrip(skills: snapshot.operatorSkills)

                        NavigationLink {
                            AopLoadoutLabView(profile: profile)
                        } label: {
                            Label("Loadout Lab", systemImage: "slider.horizontal.3")
                                .font(.headline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(AuroraTheme.cyan.opacity(0.22), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(AuroraTheme.cyan.opacity(0.36), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 34)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct AopChamberHero: View {
    let profile: RebuildProfile
    let snapshot: AopGrowthSnapshot
    let onAopAnchorVisibilityChanged: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Aop Core Chamber")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)

                    Text("The same Aop moving through Mabuo upgrades from Paolo's real proof.")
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

                    if let nextUnlock = snapshot.nextUnlock {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Next unlock")
                                .font(.caption2.weight(.black))
                                .textCase(.uppercase)
                                .foregroundStyle(AuroraTheme.tertiaryText)
                            Text(nextUnlock.name)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                            Text("\(profile.xp(for: nextUnlock.requiredStat))/\(nextUnlock.requiredXP) \(nextUnlock.requiredStat.rawValue) XP")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AuroraTheme.secondaryText)
                        }
                    }
                }
            }

            SwiftUI.ProgressView(value: Double(snapshot.rebuiltPercent), total: 100)
                .tint(AuroraTheme.violet)

            AopTrajectoryCard(profile: profile, rewards: snapshot.recentRewards, isCompact: true)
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
                Text("7-signal read")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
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

private struct AopTrajectoryLine: View {
    let points: [Double]

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                guard let first = points.first else { return }
                let maxValue = max(points.max() ?? 1, 1)
                let step = proxy.size.width / CGFloat(max(points.count - 1, 1))
                path.move(to: CGPoint(x: 0, y: y(for: first, maxValue: maxValue, height: proxy.size.height)))

                for index in points.indices.dropFirst() {
                    path.addLine(to: CGPoint(
                        x: CGFloat(index) * step,
                        y: y(for: points[index], maxValue: maxValue, height: proxy.size.height)
                    ))
                }
            }
            .stroke(AuroraTheme.cyan, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        }
        .padding(.vertical, 8)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
