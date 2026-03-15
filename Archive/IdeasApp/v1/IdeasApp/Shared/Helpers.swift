//
//  Helpers.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import Foundation

func slugify(_ s: String) -> String {
    s.lowercased()
     .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
     .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
}

func yyyymmdd(_ d: Date = .now) -> String {
    let f = DateFormatter(); f.dateFormat = "yyyyMMdd"; return f.string(from: d)
}
