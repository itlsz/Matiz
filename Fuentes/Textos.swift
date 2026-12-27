import Foundation

let ent = ProcessInfo.processInfo.environment
/// Texto en español o en inglés, según el idioma de la Mac.
let enEspanol = (ent["IDIOMA"] ?? Locale.preferredLanguages.first ?? "en").hasPrefix("es")
func T(_ es: String, _ en: String) -> String { enEspanol ? es : en }
