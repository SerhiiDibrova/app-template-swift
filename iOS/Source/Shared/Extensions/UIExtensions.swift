package UIExtensions

import UIKit
import ObjectiveC

public final class Debouncer {
    private let delay: TimeInterval
    private let queue: DispatchQueue
    private var workItem: DispatchWorkItem?
    private let syncQueue = DispatchQueue(label: "UIExtensions.DebouncerSync")

    public init(delay: TimeInterval, queue: DispatchQueue = .main) {
        self.delay = delay
        self.queue = queue
    }

    public func call(_ block: @escaping () -> Void) {
        syncQueue.async {
            self.workItem?.cancel()
            let item = DispatchWorkItem(block: block)
            self.workItem = item
            self.queue.asyncAfter(deadline: .now() + self.delay, execute: item)
        }
    }

    public func cancel() {
        syncQueue.async {
            self.workItem?.cancel()
            self.workItem = nil
        }
    }
}

public final class MainThreadDispatcher {
    public static func run(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async {
                block()
            }
        }
    }
}

private final class AlertDismissDelegate: NSObject, UIAdaptivePresentationControllerDelegate {
    private let onDismiss: () -> Void
    init(onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
    }
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onDismiss()
    }
}

extension UIAlertController {
    private struct AssociatedKeys {
        static var DismissDelegate = "UIAlertController.DismissDelegate"
    }
    var associatedDismissDelegate: AlertDismissDelegate? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.DismissDelegate) as? AlertDismissDelegate
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.DismissDelegate, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

extension UIViewController {
    func presentAlert(title: String,
                      message: String,
                      actions: [UIAlertAction]? = nil,
                      preferredStyle: UIAlertController.Style = .alert,
                      completion: (() -> Void)? = nil,
                      onDismiss: (() -> Void)? = nil) {
        MainThreadDispatcher.run { [weak self] in
            guard let self = self, self.isViewLoaded, self.view.window != nil else {
                return
            }
            let alert = UIAlertController(title: title, message: message, preferredStyle: preferredStyle)

            if let actions = actions, !actions.isEmpty {
                for action in actions {
                    alert.addAction(action)
                }
            } else {
                let ok = UIAlertAction(title: "OK", style: .default) { _ in
                    completion?()
                }
                alert.addAction(ok)
            }

            if let onDismiss = onDismiss {
                let delegate = AlertDismissDelegate(onDismiss: onDismiss)
                alert.presentationController?.delegate = delegate
                alert.associatedDismissDelegate = delegate
            }

            self.present(alert, animated: true, completion: completion)
        }
    }
}