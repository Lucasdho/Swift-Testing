import SwiftData
import Foundation

/// Owns the persistent store's lifecycle and is the only place that opens one.
@MainActor
enum DataStoreService {

    /// Bump whenever any `@Model` type changes shape.
    private static let schemaVersion = "v2"
    private static let schemaVersionKey = "sd.schemaVersion"
    private static let storeName = "default"

    /// Opens the on-disk store, recovering once if it will not open, and seeds it when empty.
    static func load() throws -> DIContainer {
        let url = PersistenceStack.storeURL(named: storeName)

        // Must run BEFORE the open: a schema mismatch traps inside SwiftData, where no catch reaches it.
        if UserDefaults.standard.string(forKey: schemaVersionKey) != schemaVersion {
            PersistenceStack.wipeStoreFiles(at: url)
            UserDefaults.standard.set(schemaVersion, forKey: schemaVersionKey)
        }

        let stack: PersistenceStack
        do {
            stack = try PersistenceStack(modelTypes: DIContainer.allModelTypes, storeURL: url)
        } catch {
            // A store left corrupt mid-write is recoverable; a second failure is environmental and propagates.
            PersistenceStack.wipeStoreFiles(at: url)
            stack = try PersistenceStack(modelTypes: DIContainer.allModelTypes, storeURL: url)
        }

        let container = DIContainer(stack: stack)
        try seedIfEmpty(container.stack.context)
        return container
    }

    /// Empty in-memory store — tests that supply their own fixtures.
    static func inMemory() throws -> DIContainer {
        DIContainer(stack: try PersistenceStack(modelTypes: DIContainer.allModelTypes))
    }

    /// In-memory store pre-populated with the full catalogue — previews.
    static func inMemorySeeded() throws -> DIContainer {
        let container = try inMemory()
        SeedData.insert(into: container.stack.context)
        return container
    }

    /// Covers both a fresh install and a store that either recovery path just wiped.
    private static func seedIfEmpty(_ context: ModelContext) throws {
        guard try context.fetchCount(FetchDescriptor<Painting>()) == 0 else { return }
        SeedData.insert(into: context)
    }
}
