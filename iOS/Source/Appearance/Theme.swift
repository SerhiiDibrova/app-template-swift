import UIKit

final class Theme {

    static let shared = Theme()

    let primaryColor: UIColor
    let borderColor: UIColor
    let backgroundColor: UIColor
    let surfaceColor: UIColor
    let textPrimaryColor: UIColor
    let textSecondaryColor: UIColor
    let disabledColor: UIColor

    let headingFont: UIFont
    let bodyFont: UIFont
    let captionFont: UIFont

    init() {
        primaryColor = UIColor(red: 10.0/255.0, green: 74.0/255.0, blue: 136.0/255.0, alpha: 1.0)
        borderColor = UIColor(red: 210.0/255.0, green: 210.0/255.0, blue: 210.0/255.0, alpha: 1.0)
        backgroundColor = UIColor(white: 0.98, alpha: 1.0)
        surfaceColor = UIColor.white
        textPrimaryColor = UIColor.black
        textSecondaryColor = UIColor.darkGray
        disabledColor = UIColor.lightGray

        headingFont = UIFont.systemFont(ofSize: 18, weight: .bold)
        bodyFont = UIFont.systemFont(ofSize: 16, weight: .regular)
        captionFont = UIFont.systemFont(ofSize: 12, weight: .regular)
    }

    func contrastingTextColor(on background: UIColor) -> UIColor {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        if background.getRed(&r, green: &g, blue: &b, alpha: &a) {
            func lum(_ c: CGFloat) -> CGFloat {
                let v = c
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            let L = 0.2126 * lum(r) + 0.7152 * lum(g) + 0.0722 * lum(b)
            return L > 0.5 ? UIColor.black : UIColor.white
        }
        return UIColor.black
    }

    enum ButtonVariant {
        case primary
        case secondary
        case outline
    }

    func styleTextField(_ textField: UITextField) {
        textField.layer.borderColor = borderColor.cgColor
        textField.layer.borderWidth = 1.0
        textField.layer.cornerRadius = 8.0
        textField.clipsToBounds = true
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.font = bodyFont
        textField.textColor = textPrimaryColor
    }

    func styleButton(_ button: UIButton, variant: ButtonVariant) {
        button.titleLabel?.font = bodyFont
        button.layer.cornerRadius = 8.0
        button.clipsToBounds = true
        switch variant {
        case .primary:
            button.backgroundColor = primaryColor
            button.setTitleColor(contrastingTextColor(on: primaryColor), for: .normal)
            button.layer.borderWidth = 0
        case .secondary:
            button.backgroundColor = backgroundColor
            button.setTitleColor(textPrimaryColor, for: .normal)
            button.layer.borderWidth = 0
        case .outline:
            button.backgroundColor = UIColor.clear
            button.setTitleColor(primaryColor, for: .normal)
            button.layer.borderWidth = 1.0
            button.layer.borderColor = primaryColor.cgColor
        }
    }
}