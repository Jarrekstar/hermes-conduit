//
//  V2PulseEdgeButton.swift
//  Conduit
//
//  Pulse at the screen's edge: a small tab the shell keeps over every
//  screen (a chat, Settings, Tasks, any tab), so a new card shows wherever
//  the user is and one tap opens the Pulse screen. It wears the count of
//  unseen cards the Pulse button's dot reads (`pulseUnseen`), and opens
//  through `openPulse(card:)`, the same request a Pulse push's tap makes.
//  Dragged, it moves up or down and to either edge, and stays where it's
//  left. Settings > Pulse turns it off.
//

import SwiftUI

struct V2PulseEdgeButton: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Where it sits down the screen, as a share of the shell's height.
    @AppStorage(V2PulseEdgeButton.heightKey) private var height = 0.4
    /// On the leading edge rather than the trailing one.
    @AppStorage(V2PulseEdgeButton.leadingKey) private var leading = false
    @State private var drag: CGSize = .zero

    /// Settings > Pulse's toggle, on this phone (on until turned off).
    static let shownKey = "conduit.pulseEdgeButton"
    static let heightKey = "conduit.pulseEdgeButton.height"
    static let leadingKey = "conduit.pulseEdgeButton.leading"

    private static let width: CGFloat = 38
    private static let tall: CGFloat = 50
    /// Clear of the top bar and of the tab bar and composer at the foot.
    private static let topClearance: CGFloat = 90
    private static let bottomClearance: CGFloat = 150

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let y = Self.clamped(height * size.height + drag.height, in: size.height)
            let x = (leading ? Self.width / 2 : size.width - Self.width / 2) + drag.width
            tab
                .position(x: x, y: y)
                .gesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { drag = $0.translation }
                        .onEnded { value in
                            let endY = Self.clamped(height * size.height + value.translation.height, in: size.height)
                            let endX = x - drag.width + value.translation.width
                            withAnimation(ConduitMotion.ease(reduceMotion: reduceMotion)) {
                                height = size.height > 0 ? endY / size.height : 0.4
                                leading = endX < size.width / 2
                                drag = .zero
                            }
                        }
                )
        }
    }

    private var unseen: Int { appState.pulseUnseen }

    private var tab: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: leading ? 0 : 14,
            bottomLeadingRadius: leading ? 0 : 14,
            bottomTrailingRadius: leading ? 14 : 0,
            topTrailingRadius: leading ? 14 : 0
        )
        return Image(systemName: "waveform.path.ecg")
            .font(.system(size: 16, weight: .semibold))
            .conduitFixedGlyph()
            .foregroundStyle(unseen > 0 ? Color.conduitAccent : Color.secondary)
            .frame(width: Self.width, height: Self.tall)
            .background(.ultraThinMaterial, in: shape)
            .overlay(shape.strokeBorder(unseen > 0 ? Color.conduitAccent.opacity(0.6) : Color.primary.opacity(0.08), lineWidth: 1))
            .overlay(alignment: leading ? .topTrailing : .topLeading) {
                if unseen > 0 {
                    // Fixed size: a count badge on the fixed-size edge tab; a larger Text Size would cover the tab.
                    Text(verbatim: unseen > 99 ? "99+" : "\(unseen)")
                        .font(.system(size: 11, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Capsule().fill(Color.conduitAccent))
                        .offset(x: leading ? 6 : -6, y: -6)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .shadow(color: .black.opacity(unseen > 0 ? 0.18 : 0.08), radius: 6, y: 2)
            .animation(ConduitMotion.ease(reduceMotion: reduceMotion), value: unseen > 0)
            .contentShape(Rectangle())
            .onTapGesture { open() }
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(unseen > 0
                ? AppLocalization.string("Pulse, new cards", table: .pulse)
                : AppLocalization.string("Pulse"))
            .accessibilityHint(AppLocalization.string("Opens the Pulse screen", table: .pulse))
            .accessibilityAction { open() }
            .accessibilityIdentifier("shell.pulse-edge")
    }

    private func open() {
        Haptics.selection()
        appState.openPulse(card: nil)
    }

    private static func clamped(_ y: CGFloat, in height: CGFloat) -> CGFloat {
        let low = topClearance
        let high = max(low, height - bottomClearance)
        return min(max(y, low), high)
    }
}
