//
//  FileUtil.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import Foundation

enum FileUtil {
    static func ensureFolder(at url: URL) throws {
        var isDir: ObjCBool = false
        if !FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }

    static func relativePath(from base: URL, to target: URL) -> String {
        let rel = target.path.replacingOccurrences(of: base.path + "/", with: "")
        return rel
    }

    static func copyItem(_ source: URL, into destDir: URL) throws -> URL {
        try ensureFolder(at: destDir)
        let targetURL = destDir.appendingPathComponent(source.lastPathComponent)
        var finalURL = targetURL
        var idx = 2
        while FileManager.default.fileExists(atPath: finalURL.path) {
            let name = source.deletingPathExtension().lastPathComponent
            let ext = source.pathExtension
            let newName = "\(name) \(idx)"
            finalURL = destDir.appendingPathComponent(ext.isEmpty ? newName : "\(newName).\(ext)")
            idx += 1
        }
        try FileManager.default.copyItem(at: source, to: finalURL)
        return finalURL
    }

    static func isImage(_ url: URL) -> Bool {
        let exts = ["png","jpg","jpeg","gif","heic","tiff","bmp","webp","pdf"]
        return exts.contains(url.pathExtension.lowercased())
    }
}
