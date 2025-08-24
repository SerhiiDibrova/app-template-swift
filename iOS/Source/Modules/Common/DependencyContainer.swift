package com.app.dependency

import Foundation

final class DependencyContainer {

    static let shared = DependencyContainer()

    private var registry: [ObjectIdentifier: Any] = [:]
    private var bootstrapActions: [() -> Void] = []
    private let registryQueue = DispatchQueue(label: "com.app.DependencyContainer.RegistryQueue")

    private init() {}

    func register<T>(type: T.Type, instance: T) {
        let key = ObjectIdentifier(type)
        registryQueue.sync {
            registry[key] = instance
        }
    }

    func resolve<T>() -> T {
        let key = ObjectIdentifier(T.self)
        var value: T?
        registryQueue.sync {
            value = registry[key] as? T
        }
        guard let result = value else {
            fatalError("No dependency registered for type \(T.self). Ensure it is registered before resolving.")
        }
        return result
    }

    func reset() {
        registryQueue.sync {
            registry.removeAll()
        }
    }

    func addBootstrapAction(_ action: @escaping () -> Void) {
        registryQueue.sync {
            bootstrapActions.append(action)
        }
    }

    func bootstrap() {
        registryQueue.sync {
            let actions = bootstrapActions
            bootstrapActions.removeAll()
            for action in actions {
                action()
            }
        }
    }
}