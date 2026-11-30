import Foundation

/// Address clean-up for a second search attempt when the pasted text finds nothing.
public enum AddressQuery {
    /// Leading postal codes that place search tends to treat as part of the name:
    /// Taiwan `337桃園市…` / `33743桃園市…` / `337001桃園市…`, Japan `〒060-0062 北海道…`.
    private static let leadingPostalCode = try! NSRegularExpression(
        pattern: #"^(?:〒\s*\d{3}-?\d{4}\s*|\d{3}(?:\d{2,3})?\s*(?=\p{Script=Han}))"#)

    /// The query without its leading postal code, or `nil` when nothing would change.
    public static func withoutPostalCode(_ query: String) -> String? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let stripped = replacing(leadingPostalCode, in: trimmed)
        return stripped.isEmpty || stripped == trimmed ? nil : stripped
    }

    /// Looser forms of an address that map data may hold only at area level.
    public struct Relaxed: Equatable, Sendable {
        /// Address text without country, postal code and then house number, loosest last.
        public let addresses: [String]
        /// A Japanese postal code (`999-4333`) found anywhere in the query.
        public let postalCode: String?
    }

    /// Trailing country names as Google Maps appends them (`…999-4333日本`, `…, Japan`).
    private static let trailingCountry = try! NSRegularExpression(
        pattern: #"[\s,，、]*(?:日本国?|Japan|臺灣|台灣|台湾|Taiwan)\s*$"#, options: .caseInsensitive)
    private static let japanesePostalCode = try! NSRegularExpression(pattern: #"〒?\s*(\d{3}-\d{4})"#)
    /// `446 Ginzanshinhata, …`, `6 Chome-1-1 Minami …`, `1600 Amphitheatre Pkwy`.
    private static let leadingHouseNumber = try! NSRegularExpression(
        pattern: #"^\d+(?:\s*Chome)?(?:[-‐–−]\d+)*\s*,?\s+(?=\p{L})"#, options: .caseInsensitive)
    /// `…銀山新畑446`, `…西6丁目1-1`, `…公路76號`.
    private static let trailingHouseNumber = try! NSRegularExpression(
        pattern: #"(?<=[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}])[0-9０-９]+(?:(?:丁目|番地|番|号|號|[-‐－−の])[0-9０-９]*)*\s*$"#)
    private static let separatorRuns = try! NSRegularExpression(pattern: #"^[\s,，、]+|[\s,，、]+$"#)
    private static let doubledSeparators = try! NSRegularExpression(pattern: #"\s*([,，、])(?:\s*[,，、])+\s*"#)

    /// Relaxed forms of `query`; empty when there is nothing to loosen.
    public static func relaxed(_ query: String) -> Relaxed {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let range = NSRange(trimmed.startIndex..., in: trimmed)
        let postalCode = japanesePostalCode.firstMatch(in: trimmed, range: range)
            .flatMap { Range($0.range(at: 1), in: trimmed) }
            .map { String(trimmed[$0]) }

        let base = withoutPostalCode(trimmed) ?? trimmed
        let withoutPostal = tidy(replacing(japanesePostalCode, in: replacing(trailingCountry, in: base)))
        let withoutHouse = tidy(replacing(trailingHouseNumber, in: replacing(leadingHouseNumber, in: withoutPostal)))

        var addresses: [String] = []
        for candidate in [withoutPostal, withoutHouse]
        where !candidate.isEmpty && candidate != trimmed && candidate != base && !addresses.contains(candidate) {
            addresses.append(candidate)
        }
        return Relaxed(addresses: addresses, postalCode: postalCode)
    }

    private static func tidy(_ text: String) -> String {
        replacing(separatorRuns, in: replacing(doubledSeparators, in: text, template: "$1 "))
    }

    private static func replacing(_ expression: NSRegularExpression, in text: String, template: String = "") -> String {
        let range = NSRange(text.startIndex..., in: text)
        return expression.stringByReplacingMatches(in: text, range: range, withTemplate: template)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
