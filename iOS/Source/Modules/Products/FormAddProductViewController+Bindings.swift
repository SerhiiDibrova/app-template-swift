import UIKit
import Combine

private enum PickerKind {
    case master
    case vendor
    case sub
}

private final class PickerAdapter: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
    let kind: PickerKind
    var items: [(id: String, name: String)] = []
    var onSelect: ((String) -> Void)?

    init(kind: PickerKind) {
        self.kind = kind
        super.init()
    }

    func update(with items: [(id: String, name: String)]) {
        self.items = items
    }

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return items.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard row < items.count else { return nil }
        return items[row].name
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard row >= 0 && row < items.count else { return }
        onSelect?(items[row].id)
    }
}

public protocol FormAddProductViewModelPublishers {
    var masterCategoriesPublisher: AnyPublisher<[(id: String, name: String)], Never> { get }
    var vendorsPublisher: AnyPublisher<[(id: String, name: String)], Never> { get }
    var subCategoriesPublisher: AnyPublisher<[(id: String, name: String)], Never> { get }
    var selectedMasterCategoryIdPublisher: AnyPublisher<String?, Never> { get }
    var selectedVendorIdPublisher: AnyPublisher<String?, Never> { get }
    var selectedSubCategoryIdPublisher: AnyPublisher<String?, Never> { get }
    var isValidPublisher: AnyPublisher<Bool, Never> { get }
    var saveResultPublisher: AnyPublisher<Bool, Never> { get }

    func selectMasterCategory(id: String)
    func selectVendor(id: String)
    func selectSubCategory(id: String)
}

private class BindingsStore {
    var masterAdapter: PickerAdapter?
    var vendorAdapter: PickerAdapter?
    var subAdapter: PickerAdapter?
    var cancellables = Set<AnyCancellable>()
}

private var bindingsKey: UInt8 = 0

extension FormAddProductViewController {
    private var bindings: BindingsStore? {
        get {
            return objc_getAssociatedObject(self, &bindingsKey) as? BindingsStore
        }
        set {
            objc_setAssociatedObject(self, &bindingsKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    public func bindFormAddProductViewModel(_ viewModel: FormAddProductViewModelPublishers) {
        if bindings == nil {
            bindings = BindingsStore()
        }

        // Setup adapters for pickers
        if bindings?.masterAdapter == nil {
            let masterAdapter = PickerAdapter(kind: .master)
            masterAdapter.onSelect = { id in viewModel.selectMasterCategory(id: id) }
            self.masterCategoryPicker?.dataSource = masterAdapter
            self.masterCategoryPicker?.delegate = masterAdapter
            bindings?.masterAdapter = masterAdapter
        }

        if bindings?.vendorAdapter == nil {
            let vendorAdapter = PickerAdapter(kind: .vendor)
            vendorAdapter.onSelect = { id in viewModel.selectVendor(id: id) }
            self.vendorPicker?.dataSource = vendorAdapter
            self.vendorPicker?.delegate = vendorAdapter
            bindings?.vendorAdapter = vendorAdapter
        }

        if bindings?.subAdapter == nil {
            let subAdapter = PickerAdapter(kind: .sub)
            subAdapter.onSelect = { id in viewModel.selectSubCategory(id: id) }
            self.subCategoryPicker?.dataSource = subAdapter
            self.subCategoryPicker?.delegate = subAdapter
            bindings?.subAdapter = subAdapter
        }

        // Bind master categories
        viewModel.masterCategoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                guard let self = self, let adapter = self.bindings?.masterAdapter else { return }
                adapter.update(with: items)
                self.masterCategoryPicker?.reloadAllComponents()
            }
            .store(in: &bindings!.cancellables)

        // Bind vendors
        viewModel.vendorsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                guard let self = self, let adapter = self.bindings?.vendorAdapter else { return }
                adapter.update(with: items)
                self.vendorPicker?.reloadAllComponents()
            }
            .store(in: &bindings!.cancellables)

        // Bind subcategories
        viewModel.subCategoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                guard let self = self, let adapter = self.bindings?.subAdapter else { return }
                adapter.update(with: items)
                self.subCategoryPicker?.reloadAllComponents()
            }
            .store(in: &bindings!.cancellables)

        // Selection bindings
        viewModel.selectedMasterCategoryIdPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] selectedId in
                guard let self = self, let adapter = self.bindings?.masterAdapter else { return }
                if let id = selectedId, let idx = adapter.items.firstIndex(where: { $0.id == id }) {
                    self.masterCategoryPicker?.selectRow(idx, inComponent: 0, animated: true)
                }
            }
            .store(in: &bindings!.cancellables)

        viewModel.selectedVendorIdPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] selectedId in
                guard let self = self, let adapter = self.bindings?.vendorAdapter else { return }
                if let id = selectedId, let idx = adapter.items.firstIndex(where: { $0.id == id }) {
                    self.vendorPicker?.selectRow(idx, inComponent: 0, animated: true)
                }
            }
            .store(in: &bindings!.cancellables)

        viewModel.selectedSubCategoryIdPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] selectedId in
                guard let self = self, let adapter = self.bindings?.subAdapter else { return }
                if let id = selectedId, let idx = adapter.items.firstIndex(where: { $0.id == id }) {
                    self.subCategoryPicker?.selectRow(idx, inComponent: 0, animated: true)
                }
            }
            .store(in: &bindings!.cancellables)

        // Validation state
        viewModel.isValidPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isValid in
                self?.saveButton?.isEnabled = isValid
                self?.updateInlineValidation(show: isValid)
            }
            .store(in: &bindings!.cancellables)

        // Save outcome
        viewModel.saveResultPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] success in
                if success {
                    self?.handleSaveSuccess()
                } else {
                    self?.handleSaveFailure()
                }
            }
            .store(in: &bindings!.cancellables)

        // Accessibility and localization
        self.masterCategoryPicker?.accessibilityLabel = NSLocalizedString("Master category picker", comment: "")
        self.vendorPicker?.accessibilityLabel = NSLocalizedString("Vendor picker", comment: "")
        self.subCategoryPicker?.accessibilityLabel = NSLocalizedString("Subcategory picker", comment: "")
        self.saveButton?.accessibilityLabel = NSLocalizedString("Save product", comment: "")
        self.masterCategoryPicker?.reloadAllComponents()
        self.vendorPicker?.reloadAllComponents()
        self.subCategoryPicker?.reloadAllComponents()
    }

    private func updateInlineValidation(show isValid: Bool) {
        let empty = ""
        self.masterCategoryErrorLabel?.text = isValid ? empty : NSLocalizedString("Please select a master category.", comment: "")
        self.masterCategoryErrorLabel?.isHidden = isValid

        self.vendorErrorLabel?.text = isValid ? empty : NSLocalizedString("Please select a vendor.", comment: "")
        self.vendorErrorLabel?.isHidden = isValid

        self.subCategoryErrorLabel?.text = isValid ? empty : NSLocalizedString("Please select a subcategory.", comment: "")
        self.subCategoryErrorLabel?.isHidden = isValid
    }

    private func handleSaveSuccess() {
        let alert = UIAlertController(title: NSLocalizedString("Success", comment: ""),
                                      message: NSLocalizedString("Product saved successfully.", comment: ""),
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }))
        self.present(alert, animated: true, completion: nil)
    }

    private func handleSaveFailure() {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""),
                                      message: NSLocalizedString("Failed to save product. Please try again.", comment: ""),
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}