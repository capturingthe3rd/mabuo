import SwiftUI
import SwiftData

struct AvatarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var profile: RebuildProfile?
    var onAopAnchorVisibilityChanged: (Bool) -> Void = { _ in }

    var body: some View {
        AopCoreChamberView(
            profile: activeProfile,
            onAopAnchorVisibilityChanged: onAopAnchorVisibilityChanged
        )
        .onAppear {
            profile = PersistenceController.fetchOrCreateProfile(in: modelContext)
        }
    }

    private var activeProfile: RebuildProfile {
        profile ?? SampleData.makeProfile()
    }
}

#Preview {
    AvatarView()
}
