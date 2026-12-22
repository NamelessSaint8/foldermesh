import FileProvider
import UniformTypeIdentifiers

final class SmokeItem: NSObject, NSFileProviderItem {
    static let document = NSFileProviderItemIdentifier("smoke.txt")
    private static let version = Data([1])
    let itemIdentifier: NSFileProviderItemIdentifier

    init(_ identifier: NSFileProviderItemIdentifier) {
        itemIdentifier = identifier
    }

    var parentItemIdentifier: NSFileProviderItemIdentifier { .rootContainer }
    var filename: String { itemIdentifier == .rootContainer ? "Foldermesh" : "smoke.txt" }
    var contentType: UTType { itemIdentifier == .rootContainer ? .folder : .plainText }
    var capabilities: NSFileProviderItemCapabilities {
        itemIdentifier == .rootContainer ? [.allowsReading, .allowsContentEnumerating] : [.allowsReading]
    }
    var itemVersion: NSFileProviderItemVersion {
        NSFileProviderItemVersion(contentVersion: Self.version, metadataVersion: Self.version)
    }
}

final class SmokeEnumerator: NSObject, NSFileProviderEnumerator {
    func invalidate() {}

    func enumerateItems(for observer: NSFileProviderEnumerationObserver, startingAt page: NSFileProviderPage) {
        observer.didEnumerate([SmokeItem(SmokeItem.document)])
        observer.finishEnumerating(upTo: nil)
    }

    func enumerateChanges(for observer: NSFileProviderChangeObserver, from anchor: NSFileProviderSyncAnchor) {
        observer.finishEnumeratingChanges(upTo: anchor, moreComing: false)
    }

    func currentSyncAnchor(completionHandler: @escaping (NSFileProviderSyncAnchor?) -> Void) {
        completionHandler(NSFileProviderSyncAnchor(Data([1])))
    }
}
