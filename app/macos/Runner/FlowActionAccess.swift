import Cocoa
import FlutterMacOS

// [FLOW] Bookmarks for files a flow opens after a transfer. Keyed by path.

private let flowActionBookmarksKey = "flowActionBookmarks"

private func flowActionBookmarks() -> [String: Data] {
    guard let raw = UserDefaults.standard.dictionary(forKey: flowActionBookmarksKey) else { return [:] }
    var bookmarks: [String: Data] = [:]
    for (key, value) in raw {
        if let data = value as? Data {
            bookmarks[key] = data
        }
    }
    return bookmarks
}

private func setFlowActionBookmarks(_ bookmarks: [String: Data]) {
    UserDefaults.standard.set(bookmarks, forKey: flowActionBookmarksKey)
}

func saveFlowActionAccess(_ path: String) throws {
    let url = URL(fileURLWithPath: path)
    let bookmark = try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
    var all = flowActionBookmarks()
    all[path] = bookmark
    setFlowActionBookmarks(all)
    _ = url.startAccessingSecurityScopedResource()
}

func forgetFlowActionAccess(_ path: String) {
    guard let data = flowActionBookmarks()[path] else { return }
    var isStale = false
    if let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale) {
        url.stopAccessingSecurityScopedResource()
    }
    var all = flowActionBookmarks()
    all.removeValue(forKey: path)
    setFlowActionBookmarks(all)
}

func restoreFlowActionAccess() {
    for (_, data) in flowActionBookmarks() {
        var isStale = false
        if let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale), !isStale {
            _ = url.startAccessingSecurityScopedResource()
        }
    }
}

private func resolveFlowAction(_ path: String) -> URL? {
    if let data = flowActionBookmarks()[path] {
        var isStale = false
        if let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale), !isStale {
            _ = url.startAccessingSecurityScopedResource()
            return url
        }
    }
    return URL(fileURLWithPath: path)
}

func openFlowAction(_ arguments: Any?, result: @escaping FlutterResult) {
    let path: String
    let files: [String]
    if let text = arguments as? String {
        path = text
        files = []
    } else if let map = arguments as? [String: Any], let text = map["path"] as? String {
        path = text
        files = (map["files"] as? [String]) ?? []
    } else {
        result(false)
        return
    }
    guard let url = resolveFlowAction(path) else {
        result(false)
        return
    }
    let received = files.filter { !$0.isEmpty }
    if received.isEmpty {
        result(NSWorkspace.shared.open(url))
        return
    }
    let fileURLs = received.map { URL(fileURLWithPath: $0) }
    NSWorkspace.shared.open(fileURLs, withApplicationAt: url, configuration: NSWorkspace.OpenConfiguration()) { _, error in
        result(error == nil)
    }
}

func flowActionIcon(_ path: String) -> FlutterStandardTypedData? {
    guard let url = resolveFlowAction(path) else { return nil }
    let image = NSWorkspace.shared.icon(forFile: url.path)
    image.size = NSSize(width: 64, height: 64)
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        return nil
    }
    return FlutterStandardTypedData(bytes: png)
}
