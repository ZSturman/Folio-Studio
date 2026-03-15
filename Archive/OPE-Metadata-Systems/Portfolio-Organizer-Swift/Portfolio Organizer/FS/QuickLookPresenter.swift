//
//  QuickLookPresenter.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 10/8/25.
//

import Foundation
//#if os(macOS)
import Quartz
import QuickLookThumbnailing
//#endif

//#if os(macOS)
final class QuickLookPanelPresenter: NSObject, QLPreviewPanelDataSource, QLPreviewPanelDelegate {
    static let shared = QuickLookPanelPresenter()
    private var items: [URL] = []

    func preview(urls: [URL]) {
        items = urls
        if let panel = QLPreviewPanel.shared() {
            panel.dataSource = self
            panel.delegate = self
            panel.makeKeyAndOrderFront(nil)
        }
    }

    func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int { items.count }
    func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem {
        items[index] as QLPreviewItem
    }
}
//#endif
