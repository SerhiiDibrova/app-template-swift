import Foundation

extension String {
    func slugified() -> String {
        var s = self
        s = s.folding(options: .diacriticInsensitive, locale: .current)
        s = s.lowercased()
        let parts = s.components(separatedBy: CharacterSet.alphanumerics.inverted)
        let filtered = parts.filter { !$0.isEmpty }
        var slug = filtered.joined(separator: "-")
        while slug.contains("--") {
            slug = slug.replacingOccurrences(of: "--", with: "-")
        }
        slug = slug.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return slug
    }

    func toAutoCode(withPrefix prefix: String? = nil) -> String {
        let code = self.slugified()
        if let p = prefix, !p.isEmpty {
            return "\(p)-\(code)"
        }
        return code
    }

    func trimmed() -> String {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isNotEmpty: Bool { !self.isEmpty }

    func toInt() -> Int? { Int(self) }

    func toDouble() -> Double? { Double(self) }
    
    func toDate(format: String) -> Date? {
        DateFormatter.withFormat(format).date(from: self)
    }
}

extension DateFormatter {
    static func withFormat(_ format: String, locale: Locale = Locale(identifier: "en_US_POSIX"), timeZone: TimeZone? = nil) -> DateFormatter {
        let df = DateFormatter()
        df.locale = locale
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = format
        if let tz = timeZone {
            df.timeZone = tz
        }
        return df
    }

    static var iso8601: DateFormatter {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        df.timeZone = TimeZone(secondsFromGMT: 0)
        return df
    }
}

extension Date {
    func string(format: String) -> String {
        DateFormatter.withFormat(format).string(from: self)
    }

    func toISO8601String() -> String {
        DateFormatter.iso8601.string(from: self)
    }

    static func from(string: String, format: String) -> Date? {
        DateFormatter.withFormat(format).date(from: string)
    }
}

final class Bindable<T> {
    typealias Listener = (T) -> Void
    private var listener: Listener?
    var value: T {
        didSet { listener?(value) }
    }

    init(_ value: T) {
        self.value = value
    }

    func bind(_ listener: @escaping Listener) {
        self.listener = listener
        listener(value)
    }
}