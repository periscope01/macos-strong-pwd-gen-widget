import AppIntents
import Foundation
import AppKit

struct PwdGenConfiguration: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Password Settings"
    static var description = IntentDescription("Configure generator options.")
    
    @Parameter(title: "Mode", default: .characters)
    var mode: GeneratorMode
    
    @Parameter(title: "Length", default: 16)
    var length: Int
    
    @Parameter(title: "Include Uppercase", default: true)
    var uppercase: Bool
    
    @Parameter(title: "Include Numbers", default: true)
    var numbers: Bool
    
    @Parameter(title: "Include Symbols", default: true)
    var symbols: Bool
    
    @Parameter(title: "Word Language", default: .english)
    var language: WordLanguage
}

enum GeneratorMode: String, AppEnum {
    case characters, words
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Mode"
    static var caseDisplayRepresentations: [GeneratorMode: DisplayRepresentation] = [
        .characters: "Characters",
        .words: "Words"
    ]
}

enum WordLanguage: String, AppEnum {
    case english, spanish, french, german
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Language"
    static var caseDisplayRepresentations: [WordLanguage: DisplayRepresentation] = [
        .english: "English",
        .spanish: "Spanish",
        .french: "French",
        .german: "German"
    ]
}

struct CopyPasswordIntent: AppIntent {
    static var title: LocalizedStringResource = "Copy Password"
    
    @Parameter(title: "Password")
    var password: String
    
    init() {}
    init(password: String) { self.password = password }
    
    func perform() async throws -> some IntentResult {
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(password, forType: .string)
        #endif
        return .result()
    }
}
