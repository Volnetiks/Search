import SwiftUI

// Private windows, and how anything private looks.
//
// With Settings › Tabs › Private tabs open in a private window on, ⇧⌘N opens
// a window of its own, as Safari does, rather than a private tab among the
// others (Browser.privateWindow, Browsers.newPrivateWindow). Every tab in it
// keeps nothing, as a private tab always has: a store of its own, no
// history, no place in the session. The window has none of your spaces or
// pins: no dot, no space buttons, no swipe between spaces, no pinned rows or
// folders; it is never written to windows.json, never brought back by ⇧⌘T,
// and never the window a link from another app lands in. Tabs don't move
// between it and a regular window. Off, ⇧⌘N is the private tab it was.
//
// Either way, private is meant to be seen at a glance. A private window is
// washed violet, a little stronger than a space's Subtle wash, whatever
// colour the space it was opened from wears. A private tab in a regular
// window wears the same violet on its row, and its mark in that colour,
// where it had only a small grey eye before.

/// The colour of anything private.
enum PrivateLook {
    /// Violet, of the space colours (Spaces.colours): the one no default
    /// space wears, and the one Safari's and Firefox's private windows have
    /// taught people to read as private.
    static let colour = 5
    /// What a private window's chrome is washed with.
    static let wash: SpaceLook = .colour(colour)
    /// Rich: seen without being looked for, and the ink still reads on it
    /// (SpaceStrength.tone).
    static let strength: SpaceStrength = .rich
    static var tint: Color { Spaces.colours[colour] }
}

extension Browser {
    /// Whether the spaces show here: on in Settings, and not a private
    /// window, which has none.
    var showsSpaces: Bool { prefs.usesSpaces && !privateWindow }

    /// The spaces this window offers a button for: none in a private window.
    var shownSpaces: [Space] { privateWindow ? [] : spaces }
}

/// The violet laid over a private tab's row, in a regular window: faint at
/// rest, stronger on the tab in front. Under the title and the icon, over
/// the row's grey.
struct PrivateRowTint: View {
    let live: Bool
    var radius: CGFloat = 9

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(PrivateLook.tint.opacity(live ? 0.22 : 0.10))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(PrivateLook.tint.opacity(live ? 0.45 : 0.25), lineWidth: 1)
            )
            .allowsHitTesting(false)
    }
}

/// The mark beside a private tab's title: an eye struck through, in violet.
struct PrivateMark: View {
    var size: CGFloat = 10

    var body: some View {
        Image(systemName: "eye.slash.fill")
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(PrivateLook.tint)
            .help("Private: keeps no history, cookies or sign-ins")
            .accessibilityLabel("Private")
    }
}
