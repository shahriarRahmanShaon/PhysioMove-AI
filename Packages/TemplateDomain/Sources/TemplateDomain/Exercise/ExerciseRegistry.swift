import Foundation

/// Central registry of exercise analyzer factories.
///
/// The app never imports individual exercise modules directly — it resolves
/// analyzers by `ExerciseID`. Exercise packages register their factories at
/// boot time, keeping the graph unidirectional and letting us scale to 50+
/// exercises without cross-exercise imports.
public final class ExerciseRegistry: @unchecked Sendable {
    public static let shared = ExerciseRegistry()

    private let lock = NSLock()
    private var factories: [ExerciseID: ExerciseAnalyzerFactory] = [:]
    private var backendOverrides: [ExerciseID: AnalyzerBackendKind] = [:]

    public init() {}

    public func register(_ factory: ExerciseAnalyzerFactory) {
        lock.lock(); defer { lock.unlock() }
        factories[factory.exerciseID] = factory
    }

    public func registerAll(_ factories: [ExerciseAnalyzerFactory]) {
        for factory in factories { register(factory) }
    }

    public func factory(for id: ExerciseID) -> ExerciseAnalyzerFactory? {
        lock.lock(); defer { lock.unlock() }
        return factories[id]
    }

    public func metadata(for id: ExerciseID) -> ExerciseMetadata? {
        factory(for: id)?.metadata
    }

    public func allMetadata() -> [ExerciseMetadata] {
        lock.lock(); defer { lock.unlock() }
        return factories.values.map { $0.metadata }
    }

    public func metadata(in region: BodyRegion) -> [ExerciseMetadata] {
        allMetadata().filter { $0.region == region }.sorted { $0.title < $1.title }
    }

    public func setBackend(_ backend: AnalyzerBackendKind, for id: ExerciseID) {
        lock.lock(); defer { lock.unlock() }
        backendOverrides[id] = backend
    }

    public func backend(for id: ExerciseID) -> AnalyzerBackendKind {
        lock.lock(); defer { lock.unlock() }
        return backendOverrides[id] ?? .ruleBased
    }

    /// Resolve the analyzer for a given exercise using the currently-selected backend.
    /// If the requested backend isn't supported, fall back to the first supported one.
    public func makeAnalyzer(for id: ExerciseID) -> ExerciseAnalyzer? {
        guard let factory = factory(for: id) else { return nil }
        let requested = backend(for: id)
        let backend = factory.supportedBackends.contains(requested)
            ? requested
            : (factory.supportedBackends.first ?? .ruleBased)
        return factory.makeAnalyzer(backend: backend)
    }
}
