import CoreText
import SwiftUI
import WidgetKit

/// Today's word on the home screen. The app hands over a month of words, so this works while the app is closed.
struct Word: Decodable {
  let day, ethiopic, latin, meaning, review: String
}

struct Handed: Decodable {
  let title, note: String
  let days: [Word]

  static func read() -> Handed? {
    let text = UserDefaults(suiteName: "group.com.obssah.harariDictionary")?.string(forKey: "content")
    return text.flatMap { try? JSONDecoder().decode(Handed.self, from: Data($0.utf8)) }
  }
}

struct Moment: TimelineEntry {
  let date: Date
  let note: String
  let word: Word?
}

struct Words: TimelineProvider {
  private static let days: DateFormatter = {
    let format = DateFormatter()
    format.calendar = Calendar(identifier: .gregorian)
    format.locale = Locale(identifier: "en_US_POSIX")
    format.dateFormat = "yyyy-MM-dd"
    return format
  }()

  func placeholder(in context: Context) -> Moment { Moment(date: Date(), note: "", word: nil) }

  func getSnapshot(in context: Context, completion: @escaping (Moment) -> Void) { completion(moments()[0]) }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Moment>) -> Void) {
    // The last word stays when the month runs out.
    completion(Timeline(entries: moments(), policy: .never))
  }

  /// Today first, then every day that the app planned.
  private func moments() -> [Moment] {
    guard let handed = Handed.read(), let first = handed.days.first else { return [Moment(date: Date(), note: "", word: nil)] }
    let today = Self.days.string(from: Date())
    let now = handed.days.last { $0.day <= today } ?? first
    return [Moment(date: Date(), note: handed.note, word: now)]
      + handed.days.filter { $0.day > today }.compactMap { word in
        Self.days.date(from: word.day).map { Moment(date: $0, note: handed.note, word: word) }
      }
  }
}

struct WordView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let moment: Moment

  private var dark: Bool { scheme == .dark }
  private var wide: Bool { family != .systemSmall }
  private var wall: Color { wide ? (dark ? Color(hex: 0x1F2428) : Color(hex: 0xF5F2EB)) : (dark ? Color(hex: 0xF48ABB) : Color(hex: 0xB3206A)) }
  private var ink: Color { wide ? (dark ? Color(hex: 0xF3F1EC) : Color(hex: 0x1B1A17)) : (dark ? Color(hex: 0x14171A) : .white) }

  var body: some View {
    Group {
      if let word = moment.word {
        HStack(spacing: 16) {
          VStack(alignment: .leading, spacing: 2) {
            if !moment.note.isEmpty { Text(moment.note).font(.caption) }
            Text(word.ethiopic).font(.custom(harariFont, size: wide ? 40 : 34)).bold().lineLimit(1).minimumScaleFactor(0.4)
            if !word.latin.isEmpty { Text(word.latin).font(.subheadline).lineLimit(1).minimumScaleFactor(0.6) }
            Text(word.meaning).font(.body.weight(.semibold)).lineLimit(2).minimumScaleFactor(0.7)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          if wide {
            VStack(spacing: 4) {
              Basket(star: Color(hex: dark ? 0xF799C4 : 0x9C1A5B), other: ink).frame(width: 80, height: 80).accessibilityHidden(true)
              if !word.review.isEmpty { Text(word.review).font(.caption) }
            }
          }
        }
      } else {
        Text(Self.empty).font(.body)
      }
    }
    .foregroundColor(ink)
    .onWall(wall)
  }

  /// An iPhone has no Amharic or Afaan Oromo of its own, so the app's language decides.
  private static var empty: String {
    switch Bundle.main.preferredLocalizations.first ?? Locale.preferredLanguages.first?.prefix(2).description {
    case "am": return "ቃላትን ለመምረጥ መተግበሪያውን ክፈት"
    case "om": return "Jechoota filachuuf appii bani"
    default: return "Open the app to choose words"
    }
  }
}

/// The same weave as in lib/core/drawings.dart.
struct Basket: View {
  let star, other: Color
  var body: some View {
    Canvas { canvas, size in
      canvas.scaleBy(x: size.width / 200, y: size.height / 200)
      canvas.fill(Path(ellipseIn: CGRect(x: 92, y: 92, width: 16, height: 16)), with: .color(star))
      for ring in 0..<6 {
        for part in 0..<24 {
          var arc = Path()
          let from = Double(part) * 15 - 90
          arc.addArc(center: CGPoint(x: 100, y: 100), radius: 16.5 + Double(ring) * 15, startAngle: .degrees(from), endAngle: .degrees(from + 13.8), clockwise: false)
          canvas.stroke(arc, with: .color((part + ring) % 6 < ring % 3 + 1 ? star : other), lineWidth: 13)
        }
      }
    }
  }
}

/// The app's own Harari font, read from the app that this widget lives in.
private let harariFont: String = {
  let app = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
  let file = app.appendingPathComponent("Frameworks/App.framework/flutter_assets/assets/fonts/NotoSansEthiopic.ttf")
  CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil)
  return "NotoSansEthiopic-Regular"
}()

extension Color {
  init(hex: UInt32) {
    self.init(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
  }
}

extension View {
  @ViewBuilder func onWall(_ colour: Color) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(colour, for: .widget)
    } else {
      padding(14).frame(maxWidth: .infinity, maxHeight: .infinity).background(colour)
    }
  }
}

@main
struct WordWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "WordWidget", provider: Words()) { WordView(moment: $0) }
      .configurationDisplayName("Word of the day")
      .description("A new word each day")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}
