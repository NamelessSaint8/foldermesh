import FileProvider

final class SmokeProvider: NSObject, NSFileProviderReplicatedExtension {
    private let domain: NSFileProviderDomain

    required init(domain: NSFileProviderDomain) {
        self.domain = domain
    }

    func invalidate() {}

    func item(for identifier: NSFileProviderItemIdentifier, request: NSFileProviderRequest,
              completionHandler: @escaping (NSFileProviderItem?, Error?) -> Void) -> Progress {
        if identifier == .rootContainer || identifier == SmokeItem.document {
            completionHandler(SmokeItem(identifier), nil)
        } else {
            completionHandler(nil, NSFileProviderError(.noSuchItem))
        }
        return Progress(totalUnitCount: 0)
    }

    func fetchContents(for itemIdentifier: NSFileProviderItemIdentifier, version: NSFileProviderItemVersion?,
                       request: NSFileProviderRequest,
                       completionHandler: @escaping (URL?, NSFileProviderItem?, Error?) -> Void) -> Progress {
        do {
            let url = try materialize(itemIdentifier)
            completionHandler(url, SmokeItem(itemIdentifier), nil)
        } catch {
            completionHandler(nil, nil, error)
        }
        return Progress(totalUnitCount: 0)
    }

    private func materialize(_ identifier: NSFileProviderItemIdentifier) throws -> URL {
        guard identifier == SmokeItem.document,
              let shared = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.dev.foldermesh.smoke"),
              let manager = NSFileProviderManager(for: domain) else {
            throw NSFileProviderError(.noSuchItem)
        }
        let snapshot = try Data(contentsOf: shared.appendingPathComponent("smoke.txt"))
        let destination = try manager.temporaryDirectoryURL().appendingPathComponent(UUID().uuidString)
        try snapshot.write(to: destination, options: .atomic)
        let receipt = Data(ISO8601DateFormatter().string(from: Date()).utf8)
        try receipt.write(to: shared.appendingPathComponent("fetch-receipt.txt"), options: .atomic)
        return destination
    }

    func enumerator(for containerItemIdentifier: NSFileProviderItemIdentifier,
                    request: NSFileProviderRequest) throws -> NSFileProviderEnumerator {
        guard containerItemIdentifier == .rootContainer || containerItemIdentifier == .workingSet else {
            throw NSFileProviderError(.noSuchItem)
        }
        return SmokeEnumerator()
    }

    func createItem(basedOn itemTemplate: NSFileProviderItem, fields: NSFileProviderItemFields,
                    contents url: URL?, options: NSFileProviderCreateItemOptions, request: NSFileProviderRequest,
                    completionHandler: @escaping (NSFileProviderItem?, NSFileProviderItemFields, Bool, Error?) -> Void) -> Progress {
        completionHandler(nil, [], false, CocoaError(.fileWriteNoPermission))
        return Progress(totalUnitCount: 0)
    }

    func modifyItem(_ item: NSFileProviderItem, baseVersion version: NSFileProviderItemVersion,
                    changedFields: NSFileProviderItemFields, contents newContents: URL?, options: NSFileProviderModifyItemOptions,
                    request: NSFileProviderRequest,
                    completionHandler: @escaping (NSFileProviderItem?, NSFileProviderItemFields, Bool, Error?) -> Void) -> Progress {
        completionHandler(nil, [], false, CocoaError(.fileWriteNoPermission))
        return Progress(totalUnitCount: 0)
    }

    func deleteItem(identifier: NSFileProviderItemIdentifier, baseVersion version: NSFileProviderItemVersion,
                    options: NSFileProviderDeleteItemOptions, request: NSFileProviderRequest,
                    completionHandler: @escaping (Error?) -> Void) -> Progress {
        completionHandler(CocoaError(.fileWriteNoPermission))
        return Progress(totalUnitCount: 0)
    }
}
