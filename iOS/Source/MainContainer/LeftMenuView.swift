package com.example.leftmenu
import UIKit

protocol LeftMenuViewDelegate: AnyObject {
    func leftMenuView(_ leftMenuView: LeftMenuView, didSelectIndex index: Int)
}

class BrandHeaderView: UIView {
    private let imageView = UIImageView()
    private let placeholderLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false

        imageView.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false

        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white

        placeholderLabel.textColor = .white
        placeholderLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)

        addSubview(imageView)
        addSubview(placeholderLabel)

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 40),
            imageView.heightAnchor.constraint(equalToConstant: 40),

            placeholderLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 12),
            placeholderLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            placeholderLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        placeholderLabel.text = "Brand"
        placeholderLabel.isHidden = false
        imageView.image = nil
    }

    func updateBrandingImage(imageName: String?) {
        if let name = imageName, let img = UIImage(named: name) {
            imageView.image = img
            placeholderLabel.isHidden = true
        } else {
            imageView.image = nil
            placeholderLabel.text = "Brand"
            placeholderLabel.isHidden = false
        }
    }
}

class LeftMenuButton: UIControl {
    let index: Int
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()

    init(index: Int, image: UIImage?, titleKey: String) {
        self.index = index
        super.init(frame: .zero)
        setup(image: image, titleKey: titleKey)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup(image: UIImage?, titleKey: String) {
        translatesAutoresizingMaskIntoConstraints = false

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        if let img = image {
            iconImageView.image = img.withRenderingMode(.alwaysTemplate)
        } else {
            iconImageView.image = nil
        }
        iconImageView.tintColor = .white
        iconImageView.contentMode = .scaleAspectFit

        titleLabel.text = NSLocalizedString(titleKey, comment: "")
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 15)
        titleLabel.numberOfLines = 1

        addSubview(iconImageView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            iconImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
        ])

        heightAnchor.constraint(equalToConstant: 44).isActive = true

        isAccessibilityElement = true
        accessibilityLabel = NSLocalizedString(titleKey, comment: "")
        accessibilityTraits = .button

        addTarget(self, action: #selector(didTap), for: .touchUpInside)
    }

    @objc private func didTap() {
        sendActions(for: .touchUpInside)
    }

    override var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }

    private func updateAppearance() {
        let color = isSelected ? UIColor.white : UIColor(white: 1.0, alpha: 0.84)
        titleLabel.textColor = color
        iconImageView.tintColor = isSelected ? .white : UIColor(white: 1.0, alpha: 0.8)
    }

    func updateTitle(_ titleKey: String) {
        titleLabel.text = NSLocalizedString(titleKey, comment: "")
        accessibilityLabel = NSLocalizedString(titleKey, comment: "")
    }
}

class LeftActiveIndicator: UIView {
    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .white
        layer.cornerRadius = 3
        heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public class LeftMenuView: UIView {

    weak var delegate: LeftMenuViewDelegate?

    private let brandingHeader = BrandHeaderView()
    private let divider = UIView()
    private let leftIndicator = LeftActiveIndicator()
    private let logoutButton = UIButton(type: .system)
    private let stackView = UIStackView()
    private var menuButtons: [LeftMenuButton] = []
    private var indicatorTopConstraint: NSLayoutConstraint?

    private let panelWidth: CGFloat = 260
    private let buttonHeight: CGFloat = 44

    private var currentIndex: Int = 0

    public init() {
        super.init(frame: .zero)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: panelWidth).isActive = true
        backgroundColor = UIColor(red: 0.12, green: 0.13, blue: 0.2, alpha: 1.0)

        brandingHeader.translatesAutoresizingMaskIntoConstraints = false
        addSubview(brandingHeader)

        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor(white: 1.0, alpha: 0.25)
        addSubview(divider)

        addSubview(leftIndicator)

        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        logoutButton.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.setTitle(NSLocalizedString("menu.logout", comment: ""), for: .normal)
        logoutButton.setTitleColor(.white, for: .normal)
        logoutButton.backgroundColor = UIColor(white: 1.0, alpha: 0.0)
        logoutButton.addTarget(self, action: #selector(handleLogout), for: .touchUpInside)
        logoutButton.accessibilityLabel = NSLocalizedString("menu.logout", comment: "")
        addSubview(logoutButton)

        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(spacer)

        NSLayoutConstraint.activate([
            brandingHeader.topAnchor.constraint(equalTo: topAnchor),
            brandingHeader.leadingAnchor.constraint(equalTo: leadingAnchor),
            brandingHeader.trailingAnchor.constraint(equalTo: trailingAnchor),
            brandingHeader.heightAnchor.constraint(equalToConstant: 88),

            divider.topAnchor.constraint(equalTo: brandingHeader.bottomAnchor, constant: 8),
            divider.leadingAnchor.constraint(equalTo: leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: trailingAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1),

            leftIndicator.leadingAnchor.constraint(equalTo: leadingAnchor),
            leftIndicator.widthAnchor.constraint(equalToConstant: 6),
            // top anchor will be set after first button is created

            stackView.leadingAnchor.constraint(equalTo: leftIndicator.trailingAnchor, constant: 12),
            stackView.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),

            spacer.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 8),
            spacer.bottomAnchor.constraint(equalTo: logoutButton.topAnchor),

            logoutButton.leadingAnchor.constraint(equalTo: leadingAnchor),
            logoutButton.trailingAnchor.constraint(equalTo: trailingAnchor),
            logoutButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            logoutButton.heightAnchor.constraint(equalToConstant: 40),
        ])

        let keys = ["menu.dashboard", "menu.exp", "menu.orders"]
        let images: [UIImage?] = [
            UIImage(systemName: "house"),
            UIImage(systemName: "doc.text"),
            UIImage(systemName: "cart")
        ]

        for i in 0..<3 {
            let btn = LeftMenuButton(index: i, image: images[i], titleKey: keys[i])
            btn.accessibilityLabel = NSLocalizedString(keys[i], comment: "")
            btn.addTarget(self, action: #selector(handleMenuButton(_:)), for: .touchUpInside)
            menuButtons.append(btn)
            stackView.addArrangedSubview(btn)
            btn.heightAnchor.constraint(equalToConstant: buttonHeight).isActive = true
        }

        if let first = menuButtons.first {
            indicatorTopConstraint = leftIndicator.topAnchor.constraint(equalTo: first.topAnchor)
            indicatorTopConstraint?.isActive = true
        }

        setActiveIndex(0, animated: false)
    }

    @objc private func handleMenuButton(_ sender: LeftMenuButton) {
        delegate?.leftMenuView(self, didSelectIndex: sender.index)
        setActiveIndex(sender.index, animated: true)
    }

    @objc private func handleLogout() {
        delegate?.leftMenuView(self, didSelectIndex: -1)
    }

    public func setActiveIndex(_ index: Int, animated: Bool) {
        guard index >= 0 && index < menuButtons.count else { return }
        currentIndex = index
        for (i, btn) in menuButtons.enumerated() {
            btn.isSelected = (i == index)
        }
        let target = menuButtons[index]
        indicatorTopConstraint?.isActive = false
        indicatorTopConstraint = leftIndicator.topAnchor.constraint(equalTo: target.topAnchor)
        indicatorTopConstraint?.isActive = true
        if animated {
            UIView.animate(withDuration: 0.25) { [weak self] in
                self?.layoutIfNeeded()
            }
        } else {
            layoutIfNeeded()
        }
    }

    public func updateLocalization() {
        let keys = ["menu.dashboard", "menu.exp", "menu.orders"]
        for (i, btn) in menuButtons.enumerated() {
            if i < keys.count {
                btn.updateTitle(keys[i])
            }
        }
        logoutButton.setTitle(NSLocalizedString("menu.logout", comment: ""), for: .normal)
        logoutButton.accessibilityLabel = NSLocalizedString("menu.logout", comment: "")
    }

    public func loadBrandingAsset(imageName: String?) {
        brandingHeader.updateBrandingImage(imageName: imageName)
    }
}