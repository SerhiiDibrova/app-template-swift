import UIKit

final class LeftActiveIndicator: UIView {

    private let indicatorWidth: CGFloat = 6.0
    private let indicatorHeight: CGFloat = 40.0
    private var topConstraint: NSLayoutConstraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        translatesAutoresizingMaskIntoConstraints = false
        isAccessibilityElement = false
        backgroundColor = UIColor(red: 76.0/255.0, green: 218.0/255.0, blue: 255.0/255.0, alpha: 1.0)

        widthAnchor.constraint(equalToConstant: indicatorWidth).isActive = true
        heightAnchor.constraint(equalToConstant: indicatorHeight).isActive = true
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard let superview = superview else { return }

        // Align to the left edge of the superview (left edge of the active menu button container)
        let leadingConstraint = leadingAnchor.constraint(equalTo: superview.leadingAnchor)
        leadingConstraint.isActive = true

        // Top constraint to allow animated movement
        topConstraint = topAnchor.constraint(equalTo: superview.topAnchor, constant: 0)
        topConstraint?.isActive = true
    }

    func moveTo(yPosition: CGFloat, animated: Bool) {
        guard let topConstraint = topConstraint else { return }
        topConstraint.constant = yPosition

        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut], animations: {
                self.superview?.layoutIfNeeded()
            }, completion: nil)
        } else {
            self.superview?.layoutIfNeeded()
        }
    }
}