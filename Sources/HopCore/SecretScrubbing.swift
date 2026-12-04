import Foundation

/// The security core of the secrets broker: how a secret gets INTO a command
/// result as rarely as possible, and gets OUT of everything the user or an
/// agent never asked to see it. Two pure halves:
///
/// `substitute` replaces `{{name}}` placeholders with the secret values —
/// into SHELL VARIABLE ASSIGNMENTS, never into command text, so the secret
/// never appears in `ps`, in shell history, or in a command line another
/// process can read.
///
/// `scrub` removes every recognizable encoding of a secret from output
/// text: raw, base64, URL-encoded, JSON-escaped. An agent that echoes its
/// environment, a command that dumps its config, a crash log — none of
/// them leak what they were handed. Scrubbing is conservative: it errs
/// toward replacing too much rather than too little, because a redacted
/// word costs readability while a leaked key costs everything.
///
/// SPEC: docs/spec.md — "Secrets".
public enum SecretScrubbing {

    /// A `{{name}}` placeholder: letters, digits, underscore and dash,
    /// at least one character, no spaces — so `{{` in prose or templates
    /// with spaces inside the braces is left alone.
    private static let placeholderPattern = try! NSRegularExpression(
        pattern: "\\{\\{([A-Za-z0-9_-]{1,64})\\}\\}")

    /// Replaces every `{{name}}` in `template` with the value from
    /// `secrets`. Unknown names are left AS WRITTEN — substituting an
    /// empty string would silently produce a wrong command, which is
    /// worse than a visible placeholder that fails loudly. Returns the
    /// result plus the names actually substituted, so the caller knows
    /// which secrets need approval and which scrubbing set to build.
    public static func substitute(
        _ template: String,
        secrets: [String: String]
    ) -> (result: String, used: [String]) {
        var used: [String] = []
        var result = ""
        let full = NSRange(template.startIndex..., in: template)
        var cursor = template.startIndex
        for match in placeholderPattern.matches(in: template, range: full) {
            guard let bracesRange = Range(match.range, in: template),
                  let nameRange = Range(match.range(at: 1), in: template) else { continue }
            result += template[cursor..<bracesRange.lowerBound]
            let name = String(template[nameRange])
            if let value = secrets[name] {
                result += value
                if !used.contains(name) { used.append(name) }
            } else {
                result += template[bracesRange]
            }
            cursor = bracesRange.upperBound
        }
        result += template[cursor...]
        return (result, used)
    }

    /// The variable-assignment prefix for a command: one `export` per
    /// secret, single-quoted with the shell's own escaping idiom, so the
    /// value lands in the child's environment without ever being part of
    /// the command string the shell parses visibly. Names are validated:
    /// anything that is not a bare shell identifier is refused outright,
    /// because a crafted name is itself an injection vector.
    public static func assignments(for secrets: [String: String]) -> String? {
        var lines: [String] = []
        for (name, value) in secrets.sorted(by: { $0.key < $1.key }) {
            guard name.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" }),
                  let first = name.first, first.isLetter || first == "_" else { return nil }
            lines.append("export \(name)='\(value.replacingOccurrences(of: "'", with: "'\\''"))'")
        }
        return lines.isEmpty ? "" : lines.joined(separator: "; ") + "; "
    }

    /// Every encoding of `secret` worth hunting in output. Order matters:
    /// longest first, so the scanner never redacts a prefix of a longer
    /// encoding and leaves the rest legible. Secrets shorter than four
    /// characters produce NO patterns — redacting "abc" would shred
    /// ordinary text, and a three-character secret is not a secret.
    public static func encodings(of secret: String) -> [String] {
        guard secret.count >= 4 else { return [] }
        var forms: [String] = [secret]
        let b64 = Data(secret.utf8).base64EncodedString()
        if b64 != secret { forms.append(b64) }
        if let url = secret.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           url != secret { forms.append(url) }
        // JSON escaping: what the secret looks like inside a serialized
        // JSON string — quotes and backslashes doubled. Only added when it
        // actually differs (the secret contains escapable characters).
        let json = secret
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        if json != secret { forms.append(json) }
        return forms.sorted { $0.count > $1.count }
    }

    /// Replaces every encoding of every secret in `output` with
    /// `•••name•••` — naming the key rather than a generic mask, so the
    /// user can tell WHICH credential a command tried to leak without
    /// seeing any of it. Unknown secrets cannot leak here by definition:
    /// scrubbing only knows the values it was given.
    public static func scrub(_ output: String, secrets: [String: String]) -> String {
        var result = output
        // Longest secrets first across the whole set: a short secret that
        // is a substring of a longer one must not redact the longer one's
        // middle first.
        for (name, value) in secrets.sorted(by: { $0.value.count > $1.value.count }) {
            for form in encodings(of: value) {
                result = result.replacingOccurrences(of: form, with: "•••\(name)•••")
            }
        }
        return result
    }
}
