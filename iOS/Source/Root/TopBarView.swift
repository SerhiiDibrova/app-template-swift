package ios
import UIKit

protocol TopBarViewDelegate: AnyObject {
    func topBarView(_ topBarView: TopBarView, didChangeSearchText text: String)
    func topBarViewDidTapTheme(_ topBarView: TopBarView)
    func topBarViewDidTapHelp(_ topBarView: TopBarView)
    func topBarViewDidTapLogout(_ topBarView: TopBarView)
}

enum ThemeColor {
    case background
    case surface
    case text
    case secondaryText
    case accent
    case border
}

class ThemeManager {
    static let shared = ThemeManager()
    
    enum Theme { case light, dark }
    var currentTheme: Theme = .light {
        didSet {
            NotificationCenter.default.post(name: ThemeManager.themeDidChangeNotification, object: nil)
        }
    }
    
    static let themeDidChangeNotification = Notification.Name("ThemeDidChangeNotification")
    
    func color(for key: ThemeColor) -> UIColor {
        switch key {
        case .background:
            return currentTheme == .light ? UIColor.systemBackground : UIColor.black
        case .surface:
            return currentTheme == .light ? UIColor.secondarySystemBackground : UIColor.darkGray
        case .text:
            return currentTheme == .light ? UIColor.label : UIColor.white
        case .secondaryText:
            return currentTheme == .light ? UIColor.secondaryLabel : UIColor.lightGray
        case .accent:
            return currentTheme == .light ? UIColor.systemBlue : UIColor.cyan
        case .border:
            return currentTheme == .light ? UIColor.separator : UIColor.lightGray
        }
    }
    
    var cornerRadius: CGFloat { return 8.0 }
}

class TopBarView: UIView, UISearchBarDelegate {
    
    weak var delegate: TopBarViewDelegate?
    
    private let titleBreadcrumbLabel = UILabel()
    private let searchBar = UISearchBar()
    
    private let rightStackView = UIStackView()
    private let userInfoStack = UIStackView()
    private let usernameLabel = UILabel()
    private let roleLabel = UILabel()
    private let actionStackView = UIStackView()
    private let themeButton = UIButton(type: .system)
    private let helpButton = UIButton(type: .system)
    private let logoutButton = UIButton(type: .system)
    
    private var isProgrammaticSearchUpdate = false
    private var searchDebounceTimer: Timer?
    
    // Public API
    
    func setTitle(_ title: String) {
        titleBreadcrumbLabel.text = title
        titleBreadcrumbLabel.accessibilityLabel = NSLocalizedString("TopBar_Title", comment: "") + ": " + title
    }
    
    func setBreadcrumbs(_ items: [String]) {
        if items.isEmpty {
            titleBreadcrumbLabel.text = ""
        } else {
            titleBreadcrumbLabel.text = items.joined(separator: " > ")
        }
        titleBreadcrumbLabel.accessibilityLabel = "Breadcrumbs: " + (titleBreadcrumbLabel.text ?? "")
    }
    
    func setSearchText(_ text: String) {
        if text == searchBar.text {
            return
        }
        isProgrammaticSearchUpdate = true
        searchBar.text = text
        isProgrammaticSearchUpdate = false
    }
    
    func setUserInfo(name: String, role: String) {
        usernameLabel.text = name
        roleLabel.text = role
        usernameLabel.accessibilityLabel = "User name: " + name
        roleLabel.accessibilityLabel = "User role: " + role
        // If localization placeholders were used previously, they are replaced by dynamic values now.
    }
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        setupViews()
        setupConstraints()
        setupTheme()
        // Listen for theme changes to re-apply styles
        NotificationCenter.default.addObserver(self, selector: #selector(handleThemeChange), name: ThemeManager.themeDidChangeNotification, object: nil)
        applyTheme()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: ThemeManager.themeDidChangeNotification, object: nil)
    }
    
    // MARK: - Setup
    
    private func setupTheme() {
        self.layer.cornerRadius = ThemeManager.shared.cornerRadius
        self.layer.masksToBounds = true
        self.backgroundColor = ThemeManager.shared.color(for: .surface)
    }
    
    private func applyTheme() {
        self.layer.cornerRadius = ThemeManager.shared.cornerRadius
        self.backgroundColor = ThemeManager.shared.color(for: .surface)
        titleBreadcrumbLabel.textColor = ThemeManager.shared.color(for: .text)
        if let textField = searchBar.value(forKey: "searchField") as? UITextField {
            textField.textColor = ThemeManager.shared.color(for: .text)
            textField.backgroundColor = ThemeManager.shared.color(for: .surface)
        }
        searchBar.barTintColor = ThemeManager.shared.color(for: .surface)
        usernameLabel.textColor = ThemeManager.shared.color(for: .text)
        roleLabel.textColor = ThemeManager.shared.color(for: .secondaryText)
        themeButton.tintColor = ThemeManager.shared.color(for: .accent)
        helpButton.tintColor = ThemeManager.shared.color(for: .accent)
        logoutButton.tintColor = ThemeManager.shared.color(for: .accent)
        // Trigger layout refresh to adapt to potential size/color changes
        setNeedsLayout()
        layoutIfNeeded()
    }
    
    private func setupViews() {
        // Title / Breadcrumb label
        titleBreadcrumbLabel.text = ""
        titleBreadcrumbLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleBreadcrumbLabel.textColor = ThemeManager.shared.color(for: .text)
        titleBreadcrumbLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleBreadcrumbLabel)
        
        // Search Bar
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = NSLocalizedString("TopBar_SearchPlaceholder", comment: "Search placeholder in top bar")
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(searchBar)
        if let textField = searchBar.value(forKey: "searchField") as? UITextField {
            textField.textColor = ThemeManager.shared.color(for: .text)
            textField.backgroundColor = ThemeManager.shared.color(for: .surface)
        }
        searchBar.barTintColor = ThemeManager.shared.color(for: .surface)
        
        // Right side: user info and actions
        usernameLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        usernameLabel.textColor = ThemeManager.shared.color(for: .text)
        usernameLabel.text = ""
        
        roleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        roleLabel.textColor = ThemeManager.shared.color(for: .secondaryText)
        roleLabel.text = ""
        
        userInfoStack.axis = .vertical
        userInfoStack.alignment = .leading
        userInfoStack.spacing = 2
        userInfoStack.distribution = .fillProportionally
        userInfoStack.translatesAutoresizingMaskIntoConstraints = false
        userInfoStack.addArrangedSubview(usernameLabel)
        userInfoStack.addArrangedSubview(roleLabel)
        addSubview(userInfoStack)
        
        // Actions
        themeButton.setImage(UIImage(systemName: "moon.fill"), for: .normal)
        themeButton.tintColor = ThemeManager.shared.color(for: .accent)
        themeButton.accessibilityLabel = NSLocalizedString("TopBar_ThemeToggle", comment: "")
        themeButton.translatesAutoresizingMaskIntoConstraints = false
        themeButton.addTarget(self, action: #selector(didTapTheme), for: .touchUpInside)
        
        helpButton.setImage(UIImage(systemName: "questionmark.circle"), for: .normal)
        helpButton.tintColor = ThemeManager.shared.color(for: .accent)
        helpButton.accessibilityLabel = NSLocalizedString("TopBar_Help", comment: "")
        helpButton.translatesAutoresizingMaskIntoConstraints = false
        helpButton.addTarget(self, action: #selector(didTapHelp), for: .touchUpInside)
        
        logoutButton.setImage(UIImage(systemName: "power"), for: .normal)
        logoutButton.tintColor = ThemeManager.shared.color(for: .accent)
        logoutButton.accessibilityLabel = NSLocalizedString("TopBar_Logout", comment: "")
        logoutButton.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.addTarget(self, action: #selector(didTapLogout), for: .touchUpInside)
        
        actionStackView.axis = .horizontal
        actionStackView.alignment = .center
        actionStackView.spacing = 12
        actionStackView.translatesAutoresizingMaskIntoConstraints = false
        actionStackView.addArrangedSubview(themeButton)
        actionStackView.addArrangedSubview(helpButton)
        actionStackView.addArrangedSubview(logoutButton)
        
        rightStackView.axis = .horizontal
        rightStackView.alignment = .center
        rightStackView.spacing = 12
        rightStackView.translatesAutoresizingMaskIntoConstraints = false
        rightStackView.addArrangedSubview(userInfoStack)
        rightStackView.addArrangedSubview(actionStackView)
        addSubview(rightStackView)
        
        // Accessibility
        self.isAccessibilityElement = false
        titleBreadcrumbLabel.isAccessibilityElement = true
        searchBar.isAccessibilityElement = true
        usernameLabel.isAccessibilityElement = true
        roleLabel.isAccessibilityElement = true
        themeButton.isAccessibilityElement = true
        helpButton.isAccessibilityElement = true
        logoutButton.isAccessibilityElement = true
    }
    
    private func setupConstraints() {
        // Title label constraints
        NSLayoutConstraint.activate([
            titleBreadcrumbLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            titleBreadcrumbLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        // Search bar constraints
        NSLayoutConstraint.activate([
            searchBar.centerYAnchor.constraint(equalTo: centerYAnchor),
            searchBar.leadingAnchor.constraint(equalTo: titleBreadcrumbLabel.trailingAnchor, constant: 12),
            searchBar.trailingAnchor.constraint(lessThanOrEqualTo: rightStackView.leadingAnchor, constant: -12),
            searchBar.heightAnchor.constraint(equalToConstant: 36)
        ])
        
        // Right stack constraints
        NSLayoutConstraint.activate([
            rightStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            rightStackView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        // Improve layout stability
        titleBreadcrumbLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        rightStackView.setContentHuggingPriority(.required, for: .horizontal)
        searchBar.setContentHuggingPriority(.defaultLow, for: .horizontal)
    }
    
    // MARK: - Actions
    
    @objc private func didTapTheme() {
        delegate?.topBarViewDidTapTheme(self)
    }
    
    @objc private func didTapHelp() {
        delegate?.topBarViewDidTapHelp(self)
    }
    
    @objc private func didTapLogout() {
        delegate?.topBarViewDidTapLogout(self)
    }
    
    // MARK: - UISearchBarDelegate
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if isProgrammaticSearchUpdate {
            return
        }
        debounceSearch(text: searchText)
    }
    
    private func debounceSearch(text: String) {
        searchDebounceTimer?.invalidate()
        searchDebounceTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.delegate?.topBarView(self, didChangeSearchText: text)
        }
    }
    
    // MARK: - Theme Change Handling
    
    @objc private func handleThemeChange() {
        applyTheme()
    }
}