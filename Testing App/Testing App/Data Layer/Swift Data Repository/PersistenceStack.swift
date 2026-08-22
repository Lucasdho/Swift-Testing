//
//  PersistenceStack.swift
//  MixtapeApp
//
//  Created by Lucas Oliveira on 03/10/25.
//

import SwiftData
import Foundation

/// Owns one `ModelContainer` and its main `ModelContext`.
///
/// Both are **non-optional by construction**: the initialiser throws when SwiftData cannot open
/// the store, so holding a `PersistenceStack` is proof that the store is open. Nothing downstream
/// branches on a nil context, and no write can silently degrade into a no-op.
///
/// In-memory versus on-disk is chosen by *which initialiser you call*, not by a flag — a
/// production caller cannot accidentally end up with a throwaway store.
@MainActor
public final class PersistenceStack {

    /// The container backing this stack. Pass to `.modelContainer()` so `@Query` reads the
    /// same store the repositories write to.
    public let container: ModelContainer

    /// The main-actor context every repository writes through.
    public let context: ModelContext

    /// Opens the on-disk store at `storeURL`, creating it if absent.
    /// - Throws: ``DataLayerError/storeUnavailable(_:)`` when SwiftData cannot open the store.
    public convenience init(modelTypes: [any PersistentModel.Type], storeURL: URL) throws {
        try self.init(schema: Schema(modelTypes), storeURL: storeURL)
    }

    /// Opens a store that exists only in memory — previews and tests.
    /// - Throws: ``DataLayerError/storeUnavailable(_:)`` when the schema itself is invalid.
    public convenience init(modelTypes: [any PersistentModel.Type]) throws {
        try self.init(schema: Schema(modelTypes), storeURL: nil)
    }

    private init(schema: Schema, storeURL: URL?) throws {
        let configuration = if let storeURL {
            ModelConfiguration(schema: schema, url: storeURL)
        } else {
            ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        }
        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            throw DataLayerError.storeUnavailable(error)
        }
        context = container.mainContext
    }

    /// Application Support URL for a named store. Naming the store explicitly is what makes
    /// ``wipeStoreFiles(at:)`` able to delete exactly one store and nothing else.
    public static func storeURL(named name: String) -> URL {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base.appending(path: "\(name).store")
    }

    /// Deletes a store together with its `-shm` and `-wal` companions.
    /// Leaving the companions behind is what makes a "reset" store reopen just as broken.
    public static func wipeStoreFiles(at url: URL) {
        let fileManager = FileManager.default
        let path = url.path
        for filePath in [path, path + "-shm", path + "-wal"] where fileManager.fileExists(atPath: filePath) {
            try? fileManager.removeItem(atPath: filePath)
        }
    }
}
