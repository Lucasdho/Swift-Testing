import SwiftData
import Foundation

/// Single source of truth for the SwiftData stack and all repositories.
/// Owns the one ModelContainer; every repository is built from this same stack.
/// No other code should construct a PersistenceStack or ModelContainer.
@Observable
@MainActor
final class DIContainer {

    let stack: PersistenceStack

    // Repositories — all share the same stack, so they share the same ModelContext
    let cart: CartRepository
    let paintings: PaintingRepository
    let sculptures: SculptureRepository
    let ceramics: CeramicRepository
    let jewelry: JewelryRepository
    let cloths: ClothRepository
    let engagement: EngagementRepository

    /// The single ModelContainer to pass to .modelContainer() — keeps @Query in sync with repos.
    var modelContainer: ModelContainer { stack.container }

    // All model types registered in one place; must match what PersistenceStack receives.
    static let allModelTypes: [any PersistentModel.Type] = [
        Painting.self, Sculpture.self, Ceramic.self, Jewelry.self, Cloth.self,
        CartItem.self,
        ProductEngagement.self
    ]

    /// Builds every repository from one already-open stack.
    ///
    /// Non-throwing on purpose: an open ``PersistenceStack`` is the only precondition, and
    /// obtaining one is ``DataStoreService``'s job. Nothing here can fail, so nothing here
    /// needs a failure path. Do not construct a stack inside this type.
    init(stack: PersistenceStack) {
        self.stack = stack
        cart = CartRepository(stack: stack)
        paintings = PaintingRepository(stack: stack)
        sculptures = SculptureRepository(stack: stack)
        ceramics = CeramicRepository(stack: stack)
        jewelry = JewelryRepository(stack: stack)
        cloths = ClothRepository(stack: stack)
        engagement = EngagementRepository(stack: stack)
    }
}
