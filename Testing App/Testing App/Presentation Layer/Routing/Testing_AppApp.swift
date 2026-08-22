import SwiftUI
import SwiftData

@main
@MainActor
struct Testing_AppApp: App {
    /// The store is opened once, at launch, and the outcome is kept as-is: either a live
    /// `DIContainer` or the error that stopped it. Nothing is force-unwrapped and nothing traps —
    /// a device that cannot open the store gets a screen explaining that, not a crash report.
    @State private var store = Result { try DataStoreService.load() }

    var body: some Scene {
        WindowGroup {
            switch store {
            case .success(let di):
                ContentView()
                    .modelContainer(di.modelContainer)
                    .environment(di)
            case .failure(let error):
                StoreUnavailableView(error: error) { store = Result { try DataStoreService.load() } }
            }
        }
    }
}

/// Launch-failure screen. Reached only when SwiftData cannot open the store even after the
/// recovery wipe in ``DataStoreService/load()`` — a full disk or a restricted container.
private struct StoreUnavailableView: View {
    let error: Error
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Store Unavailable", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}
