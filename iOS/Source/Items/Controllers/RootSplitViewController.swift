package com.example.app
import UIKit

extension Notification.Name {
    static let productSelected = Notification.Name("ProductSelectedNotification")
    static let loadProduct = Notification.Name("LoadProductNotification")
    static let refreshProductList = Notification.Name("RefreshProductListNotification")
}

class RootSplitViewController: UISplitViewController, UISplitViewControllerDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()

        let editorController = ProductEditorController()
        let listController = ProductListController()

        let editorNav = UINavigationController(rootViewController: editorController)
        let listNav = UINavigationController(rootViewController: listController)

        self.viewControllers = [editorNav, listNav]
        self.delegate = self
        self.preferredDisplayMode = .allVisible

        stylePaneIfNeeded()

        NotificationCenter.default.addObserver(self, selector: #selector(handleProductSelected(_:)), name: .productSelected, object: nil)

        // Branding and localization
        if let editorNavTop = editorNav.topViewController {
            editorNavTop.navigationItem.title = NSLocalizedString("Brand_Title", comment: "Branding title")
        }
        if let listNavTop = listNav.topViewController {
            listNavTop.navigationItem.title = NSLocalizedString("Brand_Title_List", comment: "Branding list")
        }

        accessibilityHintsForTabs()
    }

    private func stylePaneIfNeeded() {
        if let editorNav = self.viewControllers.first as? UINavigationController {
            stylePane(view: editorNav.view)
        }
        if self.viewControllers.count > 1, let listNav = self.viewControllers.last as? UINavigationController {
            stylePane(view: listNav.view)
        }
    }

    private func stylePane(view: UIView) {
        view.layer.cornerRadius = 12.0
        view.layer.masksToBounds = false
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.15
        view.layer.shadowRadius = 6.0
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.borderColor = UIColor(white: 0.9, alpha: 1.0).cgColor
        view.layer.borderWidth = 1.0
    }

    private func accessibilityHintsForTabs() {
        if let editorNav = self.viewControllers.first as? UINavigationController {
            editorNav.view.accessibilityHint = NSLocalizedString("EditorPane", comment: "Editor pane")
        }
        if let listNav = self.viewControllers.last as? UINavigationController {
            listNav.view.accessibilityHint = NSLocalizedString("ListPane", comment: "List pane")
        }
    }

    @objc private func handleProductSelected(_ notification: Notification) {
        guard let productObject = notification.object as? Product else { return }

        if traitCollection.horizontalSizeClass == .compact {
            if let topController = topMostViewController() {
                let editor = ProductEditorController()
                // Present editor and then load product to ensure observer is registered
                topController.present(editor, animated: true) {
                    NotificationCenter.default.post(name: .loadProduct, object: productObject)
                }
            }
        } else {
            NotificationCenter.default.post(name: .loadProduct, object: productObject)
        }
    }

    private func topMostViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first,
              let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }) else {
            return nil
        }
        var top = keyWindow.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    // UISplitViewControllerDelegate
    func splitViewController(_ splitViewController: UISplitViewController, collapseSecondary secondaryViewController: UIViewController, onto primaryViewController: UIViewController) -> Bool {
        // Handle collapse by discarding the secondary (detail) and keeping the primary (master)
        // This ensures Master-Detail behavior on compact devices.
        return true
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}