#if DEBUG
extension DIContainer {
    /// Shared in-memory `DIContainer` for SwiftUI Previews.
    ///
    /// Pre-seeded with the full `SeedData` catalogue (all paintings, sculptures,
    /// ceramics, jewelry and clothing). Never touches disk.
    @MainActor
    static let preview: DIContainer = {
        do {
            return try DataStoreService.inMemorySeeded()
        } catch {
            preconditionFailure("DIContainer.preview setup failed — \(error)")
        }
    }()
}
#endif
