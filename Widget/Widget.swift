import WidgetKit
import SwiftUI
import AppIntents

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: PwdGenConfiguration(), passwords: ["Loading..."])
    }

    func snapshot(for configuration: PwdGenConfiguration, in context: Context) async -> SimpleEntry {
        let passwords = Generator.generatePasswords(
            count: 5,
            mode: configuration.mode,
            length: configuration.length,
            upper: configuration.uppercase,
            lower: true,
            numbers: configuration.numbers,
            symbols: configuration.symbols,
            language: configuration.language
        )
        return SimpleEntry(date: Date(), configuration: configuration, passwords: passwords)
    }
    
    func timeline(for configuration: PwdGenConfiguration, in context: Context) async -> Timeline<SimpleEntry> {
        let passwords = Generator.generatePasswords(
            count: 5,
            mode: configuration.mode,
            length: configuration.length,
            upper: configuration.uppercase,
            lower: true,
            numbers: configuration.numbers,
            symbols: configuration.symbols,
            language: configuration.language
        )
        let entry = SimpleEntry(date: Date(), configuration: configuration, passwords: passwords)
        
        // Refresh every 5 minutes
        let nextUpdateDate = Calendar.current.date(byAdding: .minute, value: 5, to: Date())!
        return Timeline(entries: [entry], policy: .after(nextUpdateDate))
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: PwdGenConfiguration
    let passwords: [String]
}

struct PwdGenWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 8) {
            ForEach(entry.passwords, id: \.self) { pwd in
                Button(intent: CopyPasswordIntent(password: pwd)) {
                    HStack {
                        Circle()
                            .fill(Generator.strengthColor(for: pwd))
                            .frame(width: 8, height: 8)
                        Text(pwd)
                            .font(.system(.subheadline, design: .monospaced))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(8)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .containerBackground(Color(red: 0.12, green: 0.12, blue: 0.14), for: .widget)
    }
}

@main
struct PwdGenWidget: Widget {
    let kind: String = "PwdGenWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: PwdGenConfiguration.self, provider: Provider()) { entry in
            PwdGenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Password Generator")
        .description("Generates secure passwords dynamically.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
