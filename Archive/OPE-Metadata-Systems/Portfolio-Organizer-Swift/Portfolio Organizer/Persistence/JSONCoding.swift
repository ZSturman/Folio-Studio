//
//  JSONCoding.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation

enum JSONCoding {
    static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return e
    }()
    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom { decoder in
            let c = try decoder.singleValueContainer()
            if let s = try? c.decode(String.self) {
                // Try ISO8601 with fractional seconds first
                let fmt = ISO8601DateFormatter()
                fmt.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                if let d1 = fmt.date(from: s) { return d1 }
                // Fallback without fractional seconds
                let fmt2 = ISO8601DateFormatter()
                fmt2.formatOptions = [.withInternetDateTime]
                if let d2 = fmt2.date(from: s) { return d2 }
                // As a last resort, try DateFormatter RFC3339 style
                let df = DateFormatter()
                df.locale = Locale(identifier: "en_US_POSIX")
                df.dateFormat = "yyyy-MM-dd'T'HH:mm:ssXXXXX"
                if let d3 = df.date(from: s) { return d3 }
                throw DecodingError.dataCorruptedError(in: c, debugDescription: "Invalid date string: \(s)")
            }
            // If it's already a numeric timestamp or a date, try those
            if let t = try? c.decode(Double.self) { return Date(timeIntervalSince1970: t) }
            if let d = try? c.decode(Date.self) { return d }
            throw DecodingError.dataCorruptedError(in: c, debugDescription: "Unsupported date value")
        }
        return d
    }()
}
