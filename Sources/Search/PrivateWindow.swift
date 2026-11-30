import SwiftUI

// How anything private looks.
//
// Private is meant to be seen at a glance. A private tab among the others
// wears violet on its row, faint at rest and stronger in front, and a
// violet struck-through eye beside its title, where it had only a small
// grey eye before.

/// The colour of anything private.
enum PrivateLook {
    /// Violet, of the space colours (Spaces.colours): the one no default
    /// space wears, and the one Safari's and Firefox's private windows have
    /// taught people to read as private.
    static let colour = 5
    static var tint: Color { Spaces.colours[colour] }
}

/// The violet laid over a private tab's row: faint at rest, stronger on the
/// tab in front. Under the title and the icon, over the row's grey.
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
