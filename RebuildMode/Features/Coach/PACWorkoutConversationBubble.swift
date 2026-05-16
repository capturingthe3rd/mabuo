import SwiftUI

struct PACWorkoutConversationBubble: View {
    let messages: [PACWorkoutConversationMessage]
    let presenceState: PACPresenceState
    @Binding var draftText: String
    var onSend: (String) -> Void
    var onAction: (PACWorkoutActionChip) -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            messageList
            inputRow
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.24), lineWidth: 1)
        }
        .shadow(color: AuroraTheme.cyan.opacity(0.18), radius: 22, y: 10)
    }

    private var header: some View {
        HStack(spacing: 10) {
            PACOrbView(state: presenceState, size: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text("PAC Training Chat")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text("Ask, adjust, or log without leaving the set.")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            Spacer(minLength: 0)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 34, height: 34)
                    .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(messages) { message in
                        PACWorkoutMessageRow(message: message, onAction: onAction)
                            .id(message.id)
                    }
                }
                .padding(.vertical, 2)
            }
            .frame(maxHeight: 280)
            .onChange(of: messages.count) { _, _ in
                if let last = messages.last {
                    withAnimation(AuroraTheme.motionQuick) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var inputRow: some View {
        HStack(spacing: 10) {
            TextField("Tell PAC what changed...", text: $draftText)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.send)
                .onSubmit { sendDraft() }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 17, style: .continuous))

            Button(action: sendDraft) {
                Image(systemName: "arrow.up")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.onyx)
                    .frame(width: 46, height: 46)
                    .background(AuroraTheme.cyan, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
        }
    }

    private func sendDraft() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        draftText = ""
        onSend(trimmed)
    }
}

private struct PACWorkoutMessageRow: View {
    let message: PACWorkoutConversationMessage
    var onAction: (PACWorkoutActionChip) -> Void

    var body: some View {
        VStack(alignment: message.isUser ? .trailing : .leading, spacing: 8) {
            Text(message.text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AuroraTheme.primaryText)
                .padding(.horizontal, 13)
                .padding(.vertical, 11)
                .background(messageBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .frame(maxWidth: 310, alignment: message.isUser ? .trailing : .leading)

            if message.actions.isEmpty == false {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], spacing: 8) {
                    ForEach(message.actions) { chip in
                        Button {
                            onAction(chip)
                        } label: {
                            Text(chip.title)
                                .font(.caption.weight(.black))
                                .foregroundStyle(AuroraTheme.onyx)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(AuroraTheme.cyan, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
    }

    private var messageBackground: Color {
        message.isUser ? AuroraTheme.alabaster.opacity(0.10) : AuroraTheme.cyan.opacity(0.14)
    }
}
