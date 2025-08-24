import UIKit
import CoreImage

enum BarcodeFormat {
    case code128
    case qr
}

protocol BarCodeGenerator {
    func generateBarcode(from data: String, symbology: BarcodeFormat) -> UIImage?
}

protocol ProductsRepo {
    func fetchAllProducts() -> [Product]
}

struct Product {
    let id: String
    let name: String
    let barcode: String
}

class CoreImageBarCodeGenerator: BarCodeGenerator {
    func generateBarcode(from data: String, symbology: BarcodeFormat) -> UIImage? {
        var inputData: Data
        switch symbology {
        case .code128:
            inputData = data.data(using: .ascii) ?? Data()
        case .qr:
            inputData = data.data(using: .utf8) ?? Data()
        }

        let filterName: String
        switch symbology {
        case .code128:
            filterName = "CICode128BarcodeGenerator"
        case .qr:
            filterName = "CIQRCodeGenerator"
        }

        guard let filter = CIFilter(name: filterName) else { return nil }
        if symbology == .code128 {
            filter.setValue(inputData, forKey: "inputMessage")
            filter.setValue(0, forKey: "inputQuietSpace")
        } else {
            filter.setValue(inputData, forKey: "inputMessage")
            filter.setValue("M", forKey: "inputCorrectionLevel")
        }

        guard let outputImage = filter.outputImage else { return nil }

        let scaleX: CGFloat = (symbology == .code128) ? 3.0 : 6.0
        let scaledImage = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleX))

        let context = CIContext()
        if let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) {
            return UIImage(cgImage: cgImage)
        }

        return nil
    }
}

class BarCodeMakerViewController: UIViewController {

    private let barCodeGenerator: BarCodeGenerator
    private let productsRepo: ProductsRepo?

    private var products: [Product] = []
    private var selectedProduct: Product?

    // UI Elements
    private let dataTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Enter data to encode"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .allCharacters
        return tf
    }()

    private let barcodeImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        iv.clipsToBounds = true
        return iv
    }()

    private let statusLabel: UILabel = {
        let lbl = UILabel()
        lbl.textColor = .darkGray
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.numberOfLines = 0
        return lbl
    }()

    private let generateButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Generate", for: .normal)
        return b
    }()

    private let saveButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Save", for: .normal)
        return b
    }()

    private let exportButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Export", for: .normal)
        return b
    }()

    private let printButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Print", for: .normal)
        return b
    }()

    private let symbologyControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Code128", "QR"])
        sc.selectedSegmentIndex = 0
        return sc
    }()

    private let productPicker: UIPickerView = UIPickerView()

    // Init
    init(barCodeGenerator: BarCodeGenerator, productsRepo: ProductsRepo? = nil) {
        self.barCodeGenerator = barCodeGenerator
        self.productsRepo = productsRepo
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        if let repo = productsRepo {
            self.products = repo.fetchAllProducts()
            if !products.isEmpty {
                selectedProduct = products.first
                dataTextField.text = selectedProduct?.barcode
            } else {
                // Empty list gracefully handled
                statusLabel.text = "No products available. Please enter data manually."
            }
        }
        updateUIForCurrentData()
        // Accessibility
        dataTextField.accessibilityLabel = "Data to encode"
        barcodeImageView.isAccessibilityElement = true
        barcodeImageView.accessibilityLabel = "Generated barcode image"
        statusLabel.accessibilityLabel = "Status"
        generateButton.accessibilityLabel = "Generate barcode"
        saveButton.accessibilityLabel = "Save barcode to Photos"
        exportButton.accessibilityLabel = "Export barcode"
        printButton.accessibilityLabel = "Print barcode"
        symbologyControl.accessibilityLabel = "Symbology selector"
        if productsRepo != nil {
            productPicker.accessibilityLabel = "Product selector"
        }
    }

    // UI Setup
    private func setupUI() {
        // Add subviews
        view.addSubview(productPicker)
        view.addSubview(symbologyControl)
        view.addSubview(dataTextField)
        view.addSubview(barcodeImageView)
        view.addSubview(statusLabel)
        view.addSubview(generateButton)
        view.addSubview(saveButton)
        view.addSubview(exportButton)
        view.addSubview(printButton)

        // Targets
        generateButton.addTarget(self, action: #selector(onGenerate), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        exportButton.addTarget(self, action: #selector(onExport), for: .touchUpInside)
        printButton.addTarget(self, action: #selector(onPrint), for: .touchUpInside)
        symbologyControl.addTarget(self, action: #selector(onSymbologyChanged), for: .valueChanged)

        // Product picker
        if let _ = productsRepo {
            view.addSubview(productPicker)
            productPicker.dataSource = self
            productPicker.delegate = self
        }

        // Layout
        dataTextField.translatesAutoresizingMaskIntoConstraints = false
        barcodeImageView.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        generateButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        exportButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.translatesAutoresizingMaskIntoConstraints = false
        symbologyControl.translatesAutoresizingMaskIntoConstraints = false
        productPicker.translatesAutoresizingMaskIntoConstraints = false

        var constraints: [NSLayoutConstraint] = []
        let guide = view.safeAreaLayoutGuide

        var topAnchor: NSLayoutYAxisAnchor = guide.topAnchor

        if productsRepo != nil {
            constraints += [
                productPicker.topAnchor.constraint(equalTo: topAnchor, constant: 12),
                productPicker.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),
                productPicker.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),
                productPicker.heightAnchor.constraint(equalToConstant: 120)
            ]
            topAnchor = productPicker.bottomAnchor
        }

        constraints += [
            symbologyControl.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            symbologyControl.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),
            symbologyControl.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),

            dataTextField.topAnchor.constraint(equalTo: symbologyControl.bottomAnchor, constant: 12),
            dataTextField.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),
            dataTextField.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),
            dataTextField.heightAnchor.constraint(equalToConstant: 40),

            barcodeImageView.topAnchor.constraint(equalTo: dataTextField.bottomAnchor, constant: 12),
            barcodeImageView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),
            barcodeImageView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),
            barcodeImageView.heightAnchor.constraint(equalTo: barcodeImageView.widthAnchor, multiplier: 0.5),

            statusLabel.topAnchor.constraint(equalTo: barcodeImageView.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),

            generateButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            generateButton.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 12),

            saveButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            saveButton.centerXAnchor.constraint(equalTo: guide.centerXAnchor),

            exportButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            exportButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),

            printButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            printButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -12),
            barcodeImageView.bottomAnchor.constraint(lessThanOrEqualTo: guide.bottomAnchor, constant: -20)
        ]

        NSLayoutConstraint.activate(constraints)
    }

    private func updateUIForCurrentData() {
        let text = dataTextField.text ?? ""
        statusLabel.text = text.isEmpty ? "Enter data to encode" : "Ready to generate barcode"
        let hasImage = barcodeImageView.image != nil
        saveButton.isEnabled = hasImage
        exportButton.isEnabled = hasImage
        printButton.isEnabled = hasImage
    }

    // Actions
    @objc private func onGenerate() {
        guard let data = dataTextField.text, !data.isEmpty else {
            showAlert(title: "Input required", message: "Please enter data to encode into the barcode.")
            return
        }

        let symbology: BarcodeFormat = (symbologyControl.selectedSegmentIndex == 0) ? .code128 : .qr
        let barcodeImage = barCodeGenerator.generateBarcode(from: data, symbology: symbology)
        if let image = barcodeImage {
            barcodeImageView.image = image
            statusLabel.text = "Barcode generated (\(symbologyControl.selectedSegmentIndex == 0 ? "Code128" : "QR"))"
        } else {
            statusLabel.text = "Failed to generate barcode"
            barcodeImageView.image = nil
        }
        updateUIForCurrentData()
    }

    @objc private func onSave() {
        guard let image = barcodeImageView.image else {
            showAlert(title: "No barcode", message: "Please generate a barcode image before saving.")
            return
        }
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func onExport() {
        guard let image = barcodeImageView.image else {
            showAlert(title: "No barcode", message: "Please generate a barcode image before exporting.")
            return
        }
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = self.view
            popover.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        present(activityVC, animated: true, completion: nil)
    }

    @objc private func onPrint() {
        guard let image = barcodeImageView.image else {
            showAlert(title: "No barcode", message: "Please generate a barcode image before printing.")
            return
        }
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo(dictionary: nil)
        printInfo.outputType = .general
        printInfo.jobName = "Barcode"
        printController.printInfo = printInfo
        printController.printingItem = image
        printController.present(animated: true, completionHandler: nil)
    }

    @objc private func onSymbologyChanged() {
        // Regenerate using the currently entered data if any
        if let text = dataTextField.text, !text.isEmpty {
            let symbology: BarcodeFormat = (symbologyControl.selectedSegmentIndex == 0) ? .code128 : .qr
            let barcodeImage = barCodeGenerator.generateBarcode(from: text, symbology: symbology)
            barcodeImageView.image = barcodeImage
            statusLabel.text = "Barcode updated to \(symbologyControl.selectedSegmentIndex == 0 ? "Code128" : "QR")"
            updateUIForCurrentData()
        }
    }

    // Helpers
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            showAlert(title: "Save failed", message: error.localizedDescription)
        } else {
            showAlert(title: "Saved", message: "Barcode image saved to Photos.")
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - UIPickerViewDataSource & Delegate
extension BarCodeMakerViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return products.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard row < products.count else { return nil }
        let p = products[row]
        return "\(p.name) - \(p.barcode)"
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard row < products.count else { return }
        selectedProduct = products[row]
        dataTextField.text = selectedProduct?.barcode
        onGenerate()
    }
}