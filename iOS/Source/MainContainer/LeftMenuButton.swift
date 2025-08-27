import UIKit

final class LeftMenuButton: UIControl {

    static let height: CGFloat = 44.0

    private let button: UIButton = UIButton(type: .system)

    init(title: String, icon: UIImage) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setup(titleKey: title, icon: icon)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup(titleKey: String, icon: UIImage) {
        backgroundColor = .clear

        button.translatesAutoresizingMaskIntoConstraints = false
        addSubview(button)

        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.topAnchor.constraint(equalTo: topAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        let localizedTitle = NSLocalizedString(titleKey, comment: "")
        let templateImage = icon.withRenderingMode(.alwaysTemplate)
        button.setImage(templateImage, for: .normal)
        button.tintColor = .white
        button.setTitle(localizedTitle, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .regular)

        button.contentHorizontalAlignment = .left
        button.imageView?.contentMode = .scaleAspectFit
        button.imageView?.translatesAutoresizingMaskIntoConstraints = false
        if let imageView = button.imageView {
            imageView.widthAnchor.constraint(equalToConstant: 20).isActive = true
            imageView.heightAnchor.constraint(equalToConstant: 20).isActive = true
        }

        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: -12)

        button.addTarget(self, action: #selector(didTapInnerButton), for: .touchUpInside)
        button.addTarget(self, action: #selector(handleHighlightBegan), for: .touchDown)
        button.addTarget(self, action: #selector(handleHighlightEnded), for: [.touchUpInside, .touchCancel, .touchDragExit])

        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityLabel = localizedTitle
        accessibilityHint = "Opens \(localizedTitle) screen"

        setNeedsLayout()
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: LeftMenuButton.height)
    }

    @objc private func didTapInnerButton() {
        sendActions(for: .touchUpInside)
    }

    @objc private func handleHighlightBegan() {
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
    }

    @objc private func handleHighlightEnded() {
        backgroundColor = .clear
    }

    func update(title: String, icon: UIImage) {
        let localizedTitle = NSLocalizedString(title, comment: "")
        button.setTitle(localizedTitle, for: .normal)
        let templateImage = icon.withRenderingMode(.alwaysTemplate)
        button.setImage(templateImage, for: .normal)
        button.tintColor = .white
        accessibilityLabel = localizedTitle
        accessibilityHint = "Opens \(localizedTitle) screen"
        setNeedsLayout()
    }
}