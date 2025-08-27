import Foundation

public final class ServiceLocator {
    public static let shared = ServiceLocator()

    private var factories: [String: () -> Any] = [:]
    private var instances: [String: Any] = [:]
    private let queue = DispatchQueue(label: "com.app.servicelocator.queue", attributes: .concurrent)

    private init() {}

    public func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        let key = String(describing: type)
        queue.sync(flags: .barrier) {
            self.factories[key] = { factory() as Any }
            self.instances.removeValue(forKey: key)
        }
    }

    public func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        var result: T?
        queue.sync {
            if let instance = self.instances[key] as? T {
                result = instance
                return
            }
            if let factory = self.factories[key] {
                let instance = factory()
                self.instances[key] = instance
                result = instance as? T
            }
        }
        return result
    }

    public func resetAll() {
        queue.sync(flags: .barrier) {
            self.factories.removeAll()
            self.instances.removeAll()
        }
    }
}