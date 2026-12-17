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
        frame(maxWidth: 640).frame(maxWidth: .infinity).background(Theme.background.ignoresSafeArea())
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
    func numbered(isSaved: Bool = false) -> Text {
        let mark = isSaved ? Text("\(number) \(Image(systemName: "bookmark.fill")) ") : Text("\(number) ")
        return Text("\(mark.font(.footnote.bold()).foregroundStyle(Theme.goldText))\(text)")
    }
}

/// Verses with small gold numbers.
struct VerseText: View {
    let verses: [Bible.Verse]
    var highlight: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(verses) { verse in
                verse.numbered()
                    .font(.title3)
                    .fontDesign(.serif)
                    .lineSpacing(6)
                    .padding(highlight == verse.number ? 12 : 0)
                    .background(highlight == verse.number ? Theme.gold.opacity(0.22) : .clear, in: .rect(cornerRadius: 12))
                    .accessibilityLabel("Verse \(verse.number). \(verse.text)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
