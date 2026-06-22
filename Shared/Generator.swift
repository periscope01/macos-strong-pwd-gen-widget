import Foundation
import SwiftUI

struct Generator {
    static let englishWords = ["apple", "banana", "orange", "grape", "melon", "tiger", "lion", "bear", "wolf", "fox", "river", "ocean", "mountain", "valley", "forest", "cloud", "storm", "rain", "snow", "wind", "star", "moon", "sun", "planet", "comet", "galaxy", "nebula", "space", "earth", "mars", "happy", "brave", "calm", "eager", "gentle", "jolly", "kind", "lively", "proud", "silly", "swift", "strong", "wise", "bold", "clear", "fresh", "grand", "light", "neat", "quiet", "dance", "sing", "jump", "run", "swim", "fly", "climb", "hike", "walk", "skip", "read", "write", "paint", "draw", "build", "create", "make", "think", "dream", "play", "house", "door", "window", "roof", "wall", "floor", "room", "chair", "table", "bed", "clock", "lamp", "book", "pen", "paper", "desk", "phone", "computer", "screen", "mouse", "city", "town", "village", "street", "road", "path", "bridge", "park", "garden", "yard"]
    
    static let spanishWords = ["sol", "luna", "agua", "fuego", "cielo", "tierra", "flor", "gato", "perro", "rojo", "azul", "verde", "blanco", "negro", "noche", "dia", "luz", "sombra", "viento", "nube", "rio", "mar", "monte", "bosque", "piedra", "arena", "nieve", "hielo", "calor", "frio", "feliz", "triste", "fuerte", "debil", "rapido", "lento", "alto", "bajo", "grande", "pequeno", "cantar", "bailar", "saltar", "correr", "nadar", "volar", "andar", "leer", "comer", "beber", "casa", "puerta", "mesa", "silla", "cama", "libro", "lapiz", "papel", "reloj", "espejo"]
    
    static let frenchWords = ["soleil", "lune", "eau", "feu", "ciel", "terre", "fleur", "chat", "chien", "rouge", "bleu", "vert", "blanc", "noir", "nuit", "jour", "lumiere", "ombre", "vent", "nuage", "mer", "mont", "bois", "pierre", "sable", "neige", "glace", "chaud", "froid", "doux", "joyeux", "triste", "fort", "faible", "rapide", "lent", "haut", "bas", "grand", "petit", "chanter", "danser", "sauter", "courir", "nager", "voler", "marcher", "lire", "manger", "boire", "maison", "porte", "table", "chaise", "lit", "livre", "stylo", "papier", "montre", "miroir"]
    
    static let germanWords = ["sonne", "mond", "wasser", "feuer", "himmel", "erde", "blume", "katze", "hund", "rot", "blau", "gruen", "weiss", "schwarz", "nacht", "tag", "licht", "schatten", "wind", "wolke", "fluss", "meer", "berg", "wald", "stein", "sand", "schnee", "eis", "warm", "kalt", "froh", "traurig", "stark", "schwach", "schnell", "langsam", "hoch", "tief", "gross", "klein", "singen", "tanzen", "springen", "rennen", "schwimmen", "fliegen", "gehen", "lesen", "essen", "trinken", "haus", "tuer", "tisch", "stuhl", "bett", "buch", "stift", "papier", "uhr", "spiegel"]
    
    static let upperSet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    static let lowerSet = "abcdefghijklmnopqrstuvwxyz"
    static let numSet = "0123456789"
    static let symSet = "!@#$%^&*()_+~`|}{[]:;?><,./-="
    
    static func generatePasswords(count: Int = 5, mode: GeneratorMode, length: Int, upper: Bool, lower: Bool, numbers: Bool, symbols: Bool, language: WordLanguage) -> [String] {
        var passwords: [String] = []
        while passwords.count < count {
            let pwd = mode == .characters ? 
                generateChar(length: length, upper: upper, lower: lower, numbers: numbers, symbols: symbols) :
                generateWord(count: length, lang: language, numbers: numbers, symbols: symbols)
            
            if !passwords.contains(pwd) {
                passwords.append(pwd)
            }
        }
        return passwords
    }
    
    static func generateChar(length: Int, upper: Bool, lower: Bool, numbers: Bool, symbols: Bool) -> String {
        var pool = ""
        if upper { pool += upperSet }
        if lower { pool += lowerSet }
        if numbers { pool += numSet }
        if symbols { pool += symSet }
        if pool.isEmpty { pool = lowerSet }
        
        return String((0..<length).map { _ in pool.randomElement()! })
    }
    
    static func generateWord(count: Int, lang: WordLanguage, numbers: Bool, symbols: Bool) -> String {
        let list: [String]
        switch lang {
        case .english: list = englishWords
        case .spanish: list = spanishWords
        case .french: list = frenchWords
        case .german: list = germanWords
        }
        
        let wordsCount = max(2, count)
        let words = (0..<wordsCount).map { _ in list.randomElement()!.capitalized }
        var result = words.joined(separator: "-")
        
        if numbers { result += String(Int.random(in: 10...99)) }
        if symbols { result += String(symSet.randomElement()!) }
        
        return result
    }
    
    static func strengthColor(for pwd: String) -> Color {
        var score = 0
        if pwd.count >= 8 { score += 1 }
        if pwd.count >= 12 { score += 1 }
        if pwd.count >= 16 { score += 1 }
        if pwd.rangeOfCharacter(from: .uppercaseLetters) != nil { score += 1 }
        if pwd.rangeOfCharacter(from: .decimalDigits) != nil { score += 1 }
        if pwd.rangeOfCharacter(from: CharacterSet.alphanumerics.inverted) != nil { score += 1 }
        
        if score < 3 { return .red }
        if score < 5 { return .orange }
        return .green
    }
}
