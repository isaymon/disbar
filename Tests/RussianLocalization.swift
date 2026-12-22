// Run from the repository root after ./build.sh with swift Tests/RussianLocalization.swift.
import Foundation

let locale = Locale(identifier: "ru")
guard let ru = Bundle(path: "build/Disbar.app/Contents/Resources/ru.lproj") else {
    fatalError("Build Disbar with Russian resources first.")
}

let data = try Data(contentsOf: URL(fileURLWithPath: "Localizable.xcstrings"))
let catalog = try JSONSerialization.jsonObject(with: data) as! [String: Any]
let strings = catalog["strings"] as! [String: [String: Any]]
for (key, entry) in strings {
    let languages = entry["localizations"] as? [String: [String: Any]]
    guard let translation = languages?["ru"], let unit = translation["stringUnit"] as? [String: String],
          unit["state"] == "translated", let value = unit["value"], !value.isEmpty else {
        fatalError("Missing Russian translation for \(key)")
    }
    if translation["substitutions"] == nil {
        let compiled = ru.localizedString(forKey: key, value: "MISSING", table: nil)
        precondition(compiled == value, "Incorrect bundle value for \(key)")
    }
}
print("PASS: \(strings.count) Russian catalog entries and compiled strings")

// Use the same interpolation as MainStatusHeader. The count excludes the named app.
let name = "Finder"
for (count, noun) in [(1, "приложение"), (2, "приложения"), (5, "приложений"),
                      (11, "приложений"), (12, "приложений"), (14, "приложений"),
                      (21, "приложение"), (22, "приложения"), (25, "приложений")] {
    let messages = [
        String(localized: "\(name) and \(count) more aren't trusted, but no indicator is shown.", bundle: ru, locale: locale),
        String(localized: "\(name) and \(count) more aren't trusted, so the menu bar icon is showing.", bundle: ru, locale: locale),
        String(localized: "\(name) and \(count) more aren't trusted, so the Live Activity is showing.", bundle: ru, locale: locale)
    ]
    for message in messages {
        precondition(message.contains(name) && message.contains("\(count) \(noun) "), message)
    }
}
print("PASS: Russian plural forms for all three indicator choices")
