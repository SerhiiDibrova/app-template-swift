package iOS.Source.InvoiceReport;

import java.time.LocalDate;
import java.util.List;
import java.util.Arrays;
import java.util.Optional;
import java.util.ArrayList;

public class InvoiceReportViewController {

    // Dependency injection container and services
    private final DIContainer diContainer;
    private final OrdersRepo ordersRepo;
    private final PrintExportManager printExportManager;
    private final Localizer localization;
    private final InvoiceReportViewModel viewModel;
    private final InvoiceUIBinder uiBinder;

    // UI abstractions (placeholders for programmatic UI in MVVM)
    private TextField inputOrderId;
    private DatePicker fromDatePicker;
    private DatePicker toDatePicker;
    private TextField inputCustomer;
    private Dropdown statusDropdown;
    private Button loadButton;
    private Panel contentPanel;
    private Button printButton;
    private Button exportPdfButton;

    // Current bound invoice
    private InvoiceViewModel currentInvoiceVM;

    public InvoiceReportViewController(DIContainer diContainer) {
        this.diContainer = diContainer;
        this.ordersRepo = diContainer.getOrdersRepo();
        this.printExportManager = diContainer.getPrintExportManager();
        this.localization = diContainer.getLocalizer();
        this.viewModel = diContainer.getInvoiceReportViewModel();
        this.uiBinder = diContainer.getInvoiceUIBinder();

        initializeUI();
        // Initialize defaults in the ViewModel
        if (this.viewModel != null) {
            this.viewModel.setDefaults();
            reflectDefaultsIntoUI();
        }
        // Ensure the UI is in a consistent initial state
        viewDidLoad();
    }

    public void viewDidLoad() {
        // Additional bootstrapping if needed by host application
        // For accessibility and testing readiness
        if (loadButton != null) {
            loadButton.setAccessibleName(localize("load_button_title"));
        }
        if (printButton != null) {
            printButton.setAccessibleName(localize("print_button_title"));
        }
        if (exportPdfButton != null) {
            exportPdfButton.setAccessibleName(localize("export_pdf_button_title"));
        }
        if (statusDropdown != null) {
            statusDropdown.setAccessibleName(localize("status_filter_label"));
        }
        if (inputOrderId != null) {
            inputOrderId.setAccessibleName(localize("order_id_input_label"));
        }
        if (inputCustomer != null) {
            inputCustomer.setAccessibleName(localize("customer_input_label"));
        }
        if (fromDatePicker != null) {
            fromDatePicker.setAccessibleName(localize("from_date_input_label"));
        }
        if (toDatePicker != null) {
            toDatePicker.setAccessibleName(localize("to_date_input_label"));
        }
    }

    private void reflectDefaultsIntoUI() {
        if (viewModel == null) return;
        LocalDate from = viewModel.getFromDate();
        LocalDate to = viewModel.getToDate();
        String orderId = viewModel.getOrderIdFilter();
        String customer = viewModel.getCustomerFilter();
        String status = viewModel.getStatusFilter();

        if (fromDatePicker != null) fromDatePicker.setDate(from != null ? from : LocalDate.now().withDayOfMonth(1));
        if (toDatePicker != null) toDatePicker.setDate(to != null ? to : LocalDate.now());
        if (inputOrderId != null) inputOrderId.setText(orderId != null ? orderId : "");
        if (inputCustomer != null) inputCustomer.setText(customer != null ? customer : "");
        if (statusDropdown != null) statusDropdown.setSelected(status != null ? status : localize("status_all"));
    }

    // Binding and data flow
    private void onLoadClicked() {
        String orderId = inputOrderId != null ? inputOrderId.getText() : "";
        LocalDate fromDate = fromDatePicker != null ? fromDatePicker.getDate() : null;
        LocalDate toDate = toDatePicker != null ? toDatePicker.getDate() : null;
        String customer = inputCustomer != null ? inputCustomer.getText() : "";
        String status = statusDropdown != null ? statusDropdown.getSelected() : "";

        boolean hasOrderId = orderId != null && !orderId.trim().isEmpty();
        boolean hasValidDateRange = (fromDate != null && toDate != null) && !fromDate.isAfter(toDate);

        if (!hasOrderId && !hasValidDateRange) {
            displayError(localize("invalid_input_message"));
            return;
        }

        Order loadedOrder = null;
        if (hasOrderId) {
            loadedOrder = ordersRepo.getOrderById(orderId);
            if (loadedOrder == null) {
                displayError(localize("order_not_found_message"));
                return;
            }
        }

        InvoiceViewModel invoiceVM;
        if (loadedOrder != null) {
            invoiceVM = viewModel.buildFromOrder(loadedOrder);
        } else {
            LocalDate f = fromDate != null ? fromDate : LocalDate.now().withDayOfMonth(1);
            LocalDate t = toDate != null ? toDate : LocalDate.now();
            invoiceVM = viewModel.buildFromFilters(f, t, customer, status);
        }

        if (invoiceVM != null) {
            bindInvoiceToUI(invoiceVM);
        } else {
            displayInfo(localize("no_invoice_found_message"));
        }
    }

    // Atomic bind operation
    private void bindInvoiceToUI(InvoiceViewModel invoiceVM) {
        this.currentInvoiceVM = invoiceVM;
        uiBinder.bind(invoiceVM, this);
    }

    private void onPrintClicked() {
        if (currentInvoiceVM == null) {
            displayError(localize("no_invoice_loaded_message"));
            return;
        }
        printExportManager.print(currentInvoiceVM);
    }

    private void onExportPdfClicked() {
        if (currentInvoiceVM == null) {
            displayError(localize("no_invoice_loaded_message"));
            return;
        }
        String suggestedName = "Invoice_" + currentInvoiceVM.getInvoiceNumber() + ".pdf";
        Optional<String> pathOpt = SaveFileDialog.showSaveDialog(suggestedName);
        if (!pathOpt.isPresent()) {
            // User cancelled the dialog
            return;
        }
        String path = pathOpt.get();
        boolean success = printExportManager.exportPdf(currentInvoiceVM, path);
        if (success) {
            displayInfo(localize("export_success_message"));
        } else {
            displayError(localize("export_error_message"));
        }
    }

    // Helpers
    private void displayError(String message) {
        Alert.showError(message);
    }

    private void displayInfo(String message) {
        Alert.showInfo(message);
    }

    private String localize(String key) {
        try {
            return localization.getString(key);
        } catch (Exception ex) {
            return key;
        }
    }

    // Public API for tests or external bindings if needed
    public InvoiceViewModel getCurrentInvoice() {
        return currentInvoiceVM;
    }

    // Interfaces and simple placeholder classes to enable single-file compilation
    public interface DIContainer {
        OrdersRepo getOrdersRepo();
        PrintExportManager getPrintExportManager();
        Localizer getLocalizer();
        InvoiceReportViewModel getInvoiceReportViewModel();
        InvoiceUIBinder getInvoiceUIBinder();
    }

    public interface OrdersRepo {
        Order getOrderById(String id);
    }

    public interface PrintExportManager {
        void print(InvoiceViewModel vm);
        boolean exportPdf(InvoiceViewModel vm, String path);
    }

    public interface Localizer {
        String getString(String key);
    }

    public interface InvoiceUIBinder {
        void bind(InvoiceViewModel vm, InvoiceReportViewController controller);
    }

    public static class Order {
        private final String id;
        public Order(String id) { this.id = id; }
        public String getId() { return id; }
    }

    public static class InvoiceViewModel {
        private final String invoiceNumber;
        public InvoiceViewModel(String invoiceNumber) {
            this.invoiceNumber = invoiceNumber;
        }
        public String getInvoiceNumber() { return invoiceNumber; }
    }

    public interface InvoiceReportViewModel {
        void setDefaults();
        LocalDate getFromDate();
        LocalDate getToDate();
        String getOrderIdFilter();
        String getCustomerFilter();
        String getStatusFilter();
        InvoiceViewModel buildFromOrder(Order order);
        InvoiceViewModel buildFromFilters(LocalDate from, LocalDate to, String customer, String status);
    }

    // UI element abstractions
    public interface TextField {
        String getText();
        void setText(String text);
        void setAccessibleName(String name);
        void setOnChange(Runnable listener);
    }

    public interface DatePicker {
        LocalDate getDate();
        void setDate(LocalDate date);
        void setAccessibleName(String name);
    }

    public interface Dropdown {
        String getSelected();
        void setItems(List<String> items);
        void setSelected(String selected);
        void setOnChange(Runnable listener);
        void setAccessibleName(String name);
    }

    public interface Button {
        void setOnClick(Runnable listener);
        String getLabel();
        void setAccessibleName(String name);
        // Optional helper to simulate UI action in tests
        default void click() { /* no-op by default */ }
    }

    public interface Panel {
        void addComponent(Object component);
    }

    // Save file dialog placeholder
    public static class SaveFileDialog {
        public static Optional<String> showSaveDialog(String suggestedName) {
            // Placeholder implementation: in real app, this would show OS-native dialog.
            // Here we simulate acceptance by returning a constructed path.
            String home = System.getProperty("user.home");
            String path = home + System.getProperty("file.separator") + suggestedName;
            return Optional.of(path);
        }
    }

    // Simple alert utility
    public static class Alert {
        public static void showInfo(String message) {
            System.out.println("INFO: " + message);
        }

        public static void showError(String message) {
            System.err.println("ERROR: " + message);
        }
    }

    // Simple in-file UI element implementations for compilation
    private static class SimpleTextField implements TextField {
        String text = "";
        String accessibleName;
        Runnable onChange;

        public SimpleTextField(String initial) {
            this.text = initial;
        }

        public String getText() { return text; }
        public void setText(String text) { this.text = text; if (onChange != null) onChange.run(); }
        public void setAccessibleName(String name) { this.accessibleName = name; }
        public void setOnChange(Runnable listener) { this.onChange = listener; }
    }

    private static class SimpleDatePicker implements DatePicker {
        LocalDate date = LocalDate.now();
        String accessibleName;

        public LocalDate getDate() { return date; }
        public void setDate(LocalDate date) { this.date = date; }
        public void setAccessibleName(String name) { this.accessibleName = name; }
    }

    private static class SimpleDropdown implements Dropdown {
        List<String> items = new ArrayList<>();
        String selected;
        String accessibleName;
        Runnable onChange;

        public String getSelected() { return selected; }
        public void setItems(List<String> items) {
            this.items = items != null ? items : new ArrayList<>();
            if (!this.items.isEmpty()) {
                this.selected = this.items.get(0);
            }
        }
        public void setSelected(String selected) { this.selected = selected; }
        public void setOnChange(Runnable listener) { this.onChange = listener; }
        public void setAccessibleName(String name) { this.accessibleName = name; }
    }

    private static class SimpleButton implements Button {
        String label;
        String accessibleName;
        Runnable onClick;

        public SimpleButton(String label) {
            this.label = label;
        }

        public void setOnClick(Runnable listener) { this.onClick = listener; }
        public String getLabel() { return label; }
        public void setAccessibleName(String name) { this.accessibleName = name; }
        public void click() { if (onClick != null) onClick.run(); }
    }

    private static class SimplePanel implements Panel {
        List<Object> components = new ArrayList<>();
        public void addComponent(Object component) { components.add(component); }
    }
}