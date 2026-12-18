import SwiftUI

/// The app's few colours and shared pieces. Everything else is standard iOS.
enum Theme {
    static let navy = Color(red: 0.12, green: 0.23, blue: 0.37)
    static let night = Color(red: 0.06, green: 0.09, blue: 0.16)
    static let gold = Color(red: 0.79, green: 0.66, blue: 0.38)
    static let background = adaptive(Color(red: 0.98, green: 0.97, blue: 0.95), Color(red: 0.05, green: 0.06, blue: 0.09))
    static let card = adaptive(.white, Color(red: 0.11, green: 0.13, blue: 0.18))
    /// Buttons and links. Light enough to read in dark mode.
    static let accent = adaptive(navy, Color(red: 0.55, green: 0.73, blue: 0.95))
    static let goldText = adaptive(Color(red: 0.49, green: 0.38, blue: 0.14), Color(red: 0.90, green: 0.78, blue: 0.52))

    private static func adaptive(_ light: Color, _ dark: Color) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light) })
    }
}

extension View {
    func card() -> some View {
        padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: 20))
    }

    /// Page colour and a comfortable width on iPad.
    func page() -> some View {
        frame(maxWidth: Layout.pageWidth).frame(maxWidth: .infinity).background(Theme.background.ignoresSafeArea())
    }

    /// Lists keep the same width as pages on iPad, centred, while still scrolling edge to edge.
    func readableList() -> some View { modifier(ReadableList()) }

    /// On iPad the big title would sit at the far left, away from the centred page,
    /// so it moves into the top bar there.
    func screenTitle(_ title: String) -> some View { modifier(ScreenTitle(title: title)) }

    /// Larger text on iPad, where the standard size looks lost on a big screen.
    func largerTextOnIPad() -> some View { modifier(LargerTextOnIPad()) }

    /// Bible text: serif, with more room between lines on iPad.
    func verseStyle() -> some View { modifier(VerseStyle()) }
}

enum Layout {
    static let pageWidth: CGFloat = 800
}

private struct ReadableList: ViewModifier {
    @State private var width: CGFloat = 0

    /// On a phone the list keeps its standard margins; only wider screens are changed.
    func body(content: Content) -> some View {
        Group {
            if width > Layout.pageWidth + 40 {
                content.contentMargins(.horizontal, (width - Layout.pageWidth) / 2, for: .scrollContent)
            } else {
                content
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

private struct ScreenTitle: ViewModifier {
    let title: String
    @Environment(\.horizontalSizeClass) private var sizeClass

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(sizeClass == .regular ? .inline : .automatic)
    }
}

private struct VerseStyle: ViewModifier {
    @Environment(\.horizontalSizeClass) private var sizeClass

    func body(content: Content) -> some View {
        content
            .font(sizeClass == .regular ? .title2 : .title3)
            .fontDesign(.serif)
            .lineSpacing(sizeClass == .regular ? 12 : 6)
    }
}

/// Space between verses: more on iPad, so each one stands on its own.
struct VerseSpacing {
    static func of(_ sizeClass: UserInterfaceSizeClass?) -> CGFloat { sizeClass == .regular ? 26 : 14 }
}

private struct LargerTextOnIPad: ViewModifier {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var size

    /// Never smaller than the size the person chose in Settings.
    func body(content: Content) -> some View {
        content.dynamicTypeSize(sizeClass == .regular ? max(size, .xxxLarge) : size)
    }
}

/// The one big button on a screen.
struct MainButton: View {
    let title: String
    var dark = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(dark ? Theme.navy : .white)
                .frame(maxWidth: .infinity, minHeight: 54)
                .padding(.horizontal, 12)
                .background(dark ? Theme.gold : Theme.navy, in: .rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

extension Bible.Verse {
    /// The text with its small gold number, and a bookmark if it is saved.
    func numbered(isSaved: Bool = false, hasNote: Bool = false) -> Text {
        var mark = Text("\(number) ")
        if isSaved { mark = Text("\(mark)\(Image(systemName: "bookmark.fill")) ") }
        if hasNote { mark = Text("\(mark)\(Image(systemName: "note.text")) ") }
        return Text("\(mark.font(.footnote.bold()).foregroundStyle(Theme.goldText))\(text)")
    }
}

/// Verses with small gold numbers.
struct VerseText: View {
    let verses: [Bible.Verse]
    var highlight: Int?
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        VStack(alignment: .leading, spacing: VerseSpacing.of(sizeClass)) {
            ForEach(verses) { verse in
                verse.numbered()
                    .verseStyle()
                    .padding(highlight == verse.number ? 12 : 0)
                    .background(highlight == verse.number ? Theme.gold.opacity(0.22) : .clear, in: .rect(cornerRadius: 12))
                    .accessibilityLabel("Verse \(verse.number). \(verse.text)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
