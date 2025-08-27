import UIKit

func configureGlobalAppearance() {
    if #available(iOS 13.0, *) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    } else {
        UINavigationBar.appearance().barTintColor = UIColor.systemBlue
        UINavigationBar.appearance().tintColor = UIColor.white
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
    }
    UIWindow.appearance().tintColor = UIColor.systemBlue
}

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        configureGlobalAppearance()

        if #available(iOS 13.0, *) {
            // SceneDelegate manages the window
        } else {
            window = UIWindow(frame: UIScreen.main.bounds)
            window?.rootViewController = RootSplitViewController()
            window?.makeKeyAndVisible()
        }

        return true
    }

    // MARK: - Lifecycle stubs

    func applicationWillTerminate(_ application: UIApplication) { }

    func applicationDidEnterBackground(_ application: UIApplication) { }

    func applicationWillEnterForeground(_ application: UIApplication) { }

    func applicationWillResignActive(_ application: UIApplication) { }

    func applicationDidBecomeActive(_ application: UIApplication) { }
}

class RootSplitViewController: UISplitViewController, UISplitViewControllerDelegate {

    init() {
        if #available(iOS 14.0, *) {
            super.init(style: .doubleColumn)
        } else {
            super.init()
        }
        self.delegate = self
        self.preferredDisplayMode = .allVisible

        let master = MasterViewController()
        let detail = DetailViewController()

        let masterNav = UINavigationController(rootViewController: master)
        let detailNav = UINavigationController(rootViewController: detail)

        self.viewControllers = [masterNav, detailNav]

        if #available(iOS 14.0, *) {
            self.preferredPrimaryColumnWidthFraction = 0.4
        }
    }

    required init?(coder: NSCoder) {
        if #available(iOS 14.0, *) {
            super.init(coder: coder)
        } else {
            super.init(coder: coder)
        }
    }

    // Ensure proper behavior when collapsing/expanding
    func splitViewController(_ splitViewController: UISplitViewController,
                             collapseSecondary secondaryViewController: UIViewController,
                             onto primaryViewController: UIViewController) -> Bool {
        return true
    }
}

class MasterViewController: UITableViewController {

    let items = ["Overview", "Settings", "Profile", "Help"]

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Master"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
    }

    // MARK: - Table view data source

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.text = items[indexPath.row]
        return cell
    }

    // MARK: - Table view delegate

    override func tableView(_ tableView: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        let message = "Selected: \(items[indexPath.row])"

        if let split = self.splitViewController {
            if split.isCollapsed {
                // On compact width, push detail onto the master navigation stack
                let detailVC = DetailViewController()
                detailVC.detailText = message
                self.navigationController?.pushViewController(detailVC, animated: true)
            } else if let detailNav = split.viewControllers.last as? UINavigationController {
                let detailVC = DetailViewController()
                detailVC.detailText = message
                detailNav.setViewControllers([detailVC], animated: false)
            }
        }
    }
}

class DetailViewController: UIViewController {

    var detailText: String?

    private let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .systemBackground
        self.title = "Detail"

        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = detailText ?? "Detail"

        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        label.text = detailText ?? "Detail"
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        configureGlobalAppearance()
        guard let windowScene = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: windowScene)
        w.rootViewController = RootSplitViewController()
        w.makeKeyAndVisible()
        self.window = w
    }

    func sceneDidBecomeActive(_ scene: UIScene) { }

    func sceneWillResignActive(_ scene: UIScene) { }

    func sceneWillEnterForeground(_ scene: UIScene) { }

    func sceneDidEnterBackground(_ scene: UIScene) { }
}