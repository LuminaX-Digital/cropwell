import AppKit
import Vision

/// Finds sensitive text in an image: e-mail, phone, IBAN, card numbers, IPv4, long secrets/tokens.
enum Redactor {
    static let patterns: [NSRegularExpression] = [
        #"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#,                                   // e-mail
        #"\b[A-Z]{2}\d{2}(?:[ ]?[A-Z0-9]{4}){3,7}(?:[ ]?[A-Z0-9]{1,4})?\b"#,          // IBAN
        #"\b(?:\d[ -]?){13,19}\b"#,                                                   // card numbers
        #"\b(?:\d{1,3}\.){3}\d{1,3}\b"#,                                              // IPv4
        #"(?:\+|00)\d{1,3}[ \-/]?(?:\(?\d{1,5}\)?[ \-/]?){2,5}\d{2,}"#,               // international phone
        #"\b0\d{2,5}[ \-/]?\d{3,}[ \-/]?\d{0,6}\b"#,                                  // national phone
        #"\b(?:sk|pk|rk|ghp|gho|xox[bap]|AKIA|AIza|eyJ)[A-Za-z0-9_\-\.]{12,}"#,       // known key prefixes
        #"\b[A-Za-z0-9_\-]{32,}\b"#,                                                  // long tokens
    ].compactMap { try? NSRegularExpression(pattern: $0, options: [.caseInsensitive]) }

    /// Returns normalised Vision boxes (bottom-left origin) of every match.
    static func find(in image: CGImage, completion: @escaping ([CGRect]) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let req = VNRecognizeTextRequest()
            req.recognitionLevel = .accurate
            req.usesLanguageCorrection = false
            try? VNImageRequestHandler(cgImage: image, options: [:]).perform([req])
            var boxes: [CGRect] = []
            for obs in req.results ?? [] {
                guard let cand = obs.topCandidates(1).first else { continue }
                let s = cand.string
                let ns = s as NSString
                var covered: [NSRange] = []
                for re in patterns {
                    for m in re.matches(in: s, range: NSRange(location: 0, length: ns.length)) {
                        if covered.contains(where: { NSIntersectionRange($0, m.range).length > 0 }) { continue }
                        // Digits-only matches shorter than 7 are likely prices or dates, not secrets.
                        let digits = ns.substring(with: m.range).filter(\.isNumber).count
                        if m.range.length < 7 || (digits == m.range.length && digits < 7) { continue }
                        guard let r = Range(m.range, in: s), let box = try? cand.boundingBox(for: r) else { continue }
                        covered.append(m.range)
                        boxes.append(box.boundingBox)
                    }
                }
            }
            DispatchQueue.main.async { completion(boxes) }
        }
    }
}
