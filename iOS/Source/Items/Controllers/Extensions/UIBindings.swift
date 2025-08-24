import UIKit

public final class Observable<T> {
    public private(set) var value: T {
        get { return queue.sync { _value } }
        set {
            queue.async(flags: .barrier) {
                self._value = newValue
                let snapshot = Array(self.listeners.values)
                let v = newValue
                DispatchQueue.main.async {
                    for listener in snapshot {
                        listener(v)
                    }
                }
            }
        }
    }

    private var _value: T
    private var listeners: [UUID: (T) -> Void] = [:]
    private let queue = DispatchQueue(label: "com.observable.queue", attributes: .concurrent)

    public init(_ value: T) {
        self._value = value
    }

    @discardableResult
    public func bind(_ listener: @escaping (T) -> Void) -> UUID {
        let id = UUID()
        queue.async(flags: .barrier) {
            self.listeners[id] = listener
            let currentValue = self._value
            DispatchQueue.main.async {
                listener(currentValue)
            }
        }
        return id
    }

    public func unbind(_ id: UUID) {
        queue.async(flags: .barrier) {
            self.listeners.removeValue(forKey: id)
        }
    }
}

public extension UILabel {
    func bind<T>(_ observable: Observable<T>, formatter: @escaping (T) -> String = { String(describing: $0) }) {
        observable.bind { [weak self] value in
            self?.text = formatter(value)
        }
    }
}

public struct UIBindings {
    @discardableResult
    public static func bindGridReload<T>(observable: Observable<T>, onReload: @escaping () -> Void) -> UUID {
        return observable.bind { _ in
            DispatchQueue.main.async {
                onReload()
            }
        }
    }

    @discardableResult
    public static func bindDetailRefresh<T>(observable: Observable<T>, onRefresh: @escaping (T) -> Void) -> UUID {
        return observable.bind { value in
            DispatchQueue.main.async {
                onRefresh(value)
            }
        }
    }
}