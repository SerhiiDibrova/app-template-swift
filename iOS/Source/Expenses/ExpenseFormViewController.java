package com.example.expenses.ui;

import javax.swing.*;
import javax.swing.border.*;
import javax.swing.event.ListSelectionEvent;
import javax.swing.event.ListSelectionListener;
import javax.swing.table.AbstractTableModel;
import java.awt.*;
import java.awt.event.*;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.List;

public class ExpenseFormViewController extends JPanel {

    // Data models
    public static class Expense {
        public String id;
        public Date date;
        public String category;
        public String vendor;
        public double amount;
        public String description;

        public Expense() {
        }

        public Expense(String id, Date date, String category, String vendor, double amount, String description) {
            this.id = id;
            this.date = date;
            this.category = category;
            this.vendor = vendor;
            this.amount = amount;
            this.description = description;
        }
    }

    public static class KPIData {
        public double totalAmount;
        public int expenseCount;
        public int uniqueCategories;
        public int uniqueVendors;

        public KPIData() {
        }

        public KPIData(double totalAmount, int expenseCount, int uniqueCategories, int uniqueVendors) {
            this.totalAmount = totalAmount;
            this.expenseCount = expenseCount;
            this.uniqueCategories = uniqueCategories;
            this.uniqueVendors = uniqueVendors;
        }
    }

    public interface ExpenseViewModel {
        void saveExpense(Expense e);

        void deleteExpense(Expense e);

        List<Expense> getExpenses();

        void setOnExpensesChanged(Consumer<List<Expense>> listener);

        void setOnKPIsChanged(Consumer<KPIData> listener);

        List<String> getCategories();

        List<String> getVendors();
    }

    // Minimal functional interface to mimic java.util.function.Consumer without imports
    public interface Consumer<T> {
        void accept(T t);
    }

    // UI components
    private final ExpenseViewModel viewModel;

    private final JSpinner dateSpinner;
    private final JComboBox<String> categoryCombo;
    private final JComboBox<String> vendorCombo;
    private final JTextField amountField;
    private final JTextArea descriptionArea;

    private final JButton newButton;
    private final JButton saveButton;
    private final JButton updateButton;
    private final JButton deleteButton;
    private final JButton clearButton;

    private final JTable expensesTable;
    private final ExpensesTableModel tableModel;

    private final JLabel totalAmountLabel;
    private final JLabel totalExpensesLabel;
    private final JLabel categoriesLabel;

    private enum Mode { CREATE, UPDATE }
    private Mode currentMode = Mode.CREATE;
    private Expense selectedExpense = null;

    private final SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");

    // Localization (ResourceBundle-based)
    private final ResourceBundle bundle = new LocalizedBundle_en();
    private String t(String key) {
        try {
            return bundle.getString(key);
        } catch (MissingResourceException ex) {
            return key;
        }
    }

    public ExpenseFormViewController(ExpenseViewModel viewModel) {
        this.viewModel = viewModel;
        setLayout(new BorderLayout());
        Color cardBG = new Color(250, 250, 255);

        // Initialize UI sections
        JPanel detailsCard = buildDetailsCard(cardBG);
        JPanel kpiPanel = buildKPIPanel(cardBG);
        JPanel listPanel = buildListPanel(cardBG);

        add(detailsCard, BorderLayout.NORTH);
        add(kpiPanel, BorderLayout.CENTER);
        add(listPanel, BorderLayout.SOUTH);

        // Bind to ViewModel
        bindViewModel();

        // Initial load
        refreshKPIsFromModel();
        refreshTableFromModel();
        populateSelectors();
    }

    private JPanel buildDetailsCard(Color bg) {
        JPanel card = new JPanel();
        card.setBackground(bg);
        card.setBorder(new CompoundBorder(new EmptyBorder(10, 10, 10, 10),
                new TitledBorder(new EtchedBorder(), t("expense_details"))));
        card.setLayout(new GridBagLayout());

        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(6, 6, 6, 6);
        gbc.anchor = GridBagConstraints.WEST;
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.weightx = 0.0;

        // Row 0: Date, Category, Vendor
        gbc.gridx = 0;
        gbc.gridy = 0;
        card.add(new JLabel(t("date") + ":"), gbc);

        dateSpinner = new JSpinner(new SpinnerDateModel());
        JSpinner.DateEditor dateEditor = new JSpinner.DateEditor(dateSpinner, "yyyy-MM-dd");
        dateSpinner.setEditor(dateEditor);
        dateSpinner.setPreferredSize(new Dimension(150, 28));
        dateSpinner.getAccessibleContext().setAccessibleName(t("date"));
        gbc.gridx = 1;
        card.add(dateSpinner, gbc);

        gbc.gridx = 2;
        card.add(new JLabel(t("category") + ":"), gbc);

        categoryCombo = new JComboBox<>();
        categoryCombo.setPreferredSize(new Dimension(150, 28));
        categoryCombo.getAccessibleContext().setAccessibleName(t("category"));
        gbc.gridx = 3;
        card.add(categoryCombo, gbc);

        gbc.gridx = 0;
        gbc.gridy = 1;
        card.add(new JLabel(t("vendor") + ":"), gbc);

        vendorCombo = new JComboBox<>();
        vendorCombo.setPreferredSize(new Dimension(150, 28));
        vendorCombo.getAccessibleContext().setAccessibleName(t("vendor"));
        gbc.gridx = 1;
        card.add(vendorCombo, gbc);

        // Row 1: Amount
        gbc.gridx = 0;
        gbc.gridy = 2;
        card.add(new JLabel(t("amount") + ":"), gbc);

        amountField = new JTextField(12);
        amountField.setToolTipText(t("amount"));
        amountField.setAccessibleName(t("amount"));
        gbc.gridx = 1;
        card.add(amountField, gbc);

        // Row 1: Description
        gbc.gridx = 0;
        gbc.gridy = 3;
        card.add(new JLabel(t("description") + ":"), gbc);

        descriptionArea = new JTextArea(4, 20);
        JScrollPane descScroll = new JScrollPane(descriptionArea);
        descScroll.setPreferredSize(new Dimension(400, 80));
        gbc.gridwidth = 3;
        gbc.gridx = 1;
        card.add(descScroll, gbc);
        gbc.gridwidth = 1;

        // Row 2: Buttons
        gbc.gridx = 0;
        gbc.gridy = 4;
        gbc.gridwidth = 1;
        newButton = new JButton(t("new"));
        newButton.setPreferredSize(new Dimension(90, 30));
        newButton.setMnemonic(KeyEvent.VK_N);
        newButton.setBackground(new Color(230, 230, 255));
        newButton.setFocusable(true);
        newButton.getAccessibleContext().setAccessibleName(t("new"));
        card.add(newButton, gbc);

        gbc.gridx = 1;
        saveButton = new JButton(t("save"));
        saveButton.setPreferredSize(new Dimension(90, 30));
        saveButton.getAccessibleContext().setAccessibleName(t("save"));
        card.add(saveButton, gbc);

        gbc.gridx = 2;
        updateButton = new JButton(t("update"));
        updateButton.setPreferredSize(new Dimension(90, 30));
        updateButton.setEnabled(false);
        updateButton.getAccessibleContext().setAccessibleName(t("update"));
        card.add(updateButton, gbc);

        gbc.gridx = 3;
        deleteButton = new JButton(t("delete"));
        deleteButton.setPreferredSize(new Dimension(90, 30));
        deleteButton.setEnabled(false);
        deleteButton.getAccessibleContext().setAccessibleName(t("delete"));
        card.add(deleteButton, gbc);

        gbc.gridx = 4;
        clearButton = new JButton(t("clear"));
        clearButton.setPreferredSize(new Dimension(90, 30));
        clearButton.getAccessibleContext().setAccessibleName(t("clear"));
        card.add(clearButton, gbc);

        setupButtonActions();

        return card;
    }

    private JPanel buildKPIPanel(Color bg) {
        JPanel panel = new JPanel();
        panel.setBackground(bg);
        panel.setBorder(new EmptyBorder(6, 6, 6, 6));
        panel.setLayout(new GridLayout(1, 3, 12, 12));

        JPanel totalCard = new JPanel();
        totalCard.setBorder(new TitledBorder(new EtchedBorder(), t("kp_total_amount")));
        totalCard.setLayout(new GridBagLayout());
        totalCard.setBackground(Color.white);
        totalAmountLabel = new JLabel("$0.00");
        totalAmountLabel.setFont(new Font("Arial", Font.BOLD, 22));
        totalCard.add(totalAmountLabel);

        JPanel countCard = new JPanel();
        countCard.setBorder(new TitledBorder(new EtchedBorder(), t("kp_expense_count")));
        countCard.setLayout(new GridBagLayout());
        countCard.setBackground(Color.white);
        totalExpensesLabel = new JLabel("0");
        totalExpensesLabel.setFont(new Font("Arial", Font.BOLD, 22));
        countCard.add(totalExpensesLabel);

        JPanel catCard = new JPanel();
        catCard.setBorder(new TitledBorder(new EtchedBorder(), t("kp_categories")));
        catCard.setLayout(new GridBagLayout());
        catCard.setBackground(Color.white);
        categoriesLabel = new JLabel("0");
        categoriesLabel.setFont(new Font("Arial", Font.BOLD, 22));
        catCard.add(categoriesLabel);

        panel.add(totalCard);
        panel.add(countCard);
        panel.add(catCard);

        return panel;
    }

    private JPanel buildListPanel(Color bg) {
        JPanel panel = new JPanel(new BorderLayout());
        panel.setBackground(bg);
        panel.setBorder(new EmptyBorder(6, 6, 6, 6));

        tableModel = new ExpensesTableModel();
        expensesTable = new JTable(tableModel);
        expensesTable.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        expensesTable.setFillsViewportHeight(true);
        expensesTable.setAutoCreateRowSorter(true);

        JScrollPane scrollPane = new JScrollPane(expensesTable);
        scrollPane.setPreferredSize(new Dimension(800, 200));
        panel.add(scrollPane, BorderLayout.CENTER);

        setupTableSelectionListener();

        JLabel caption = new JLabel(bundle.getString("expenses_caption"));
        panel.add(caption, BorderLayout.NORTH);

        return panel;
    }

    private void setupButtonActions() {
        newButton.addActionListener(e -> onNew());
        saveButton.addActionListener(e -> onSave());
        updateButton.addActionListener(e -> onUpdate());
        deleteButton.addActionListener(e -> onDelete());
        clearButton.addActionListener(e -> onClear());

        // Accessibility hints
        amountField.addKeyListener(new KeyAdapter() {
            @Override
            public void keyPressed(KeyEvent e) {
                if (e.getKeyCode() == KeyEvent.VK_ENTER) {
                    onSave();
                }
            }
        });
    }

    private void setupTableSelectionListener() {
        expensesTable.getSelectionModel().addListSelectionListener(new ListSelectionListener() {
            @Override
            public void valueChanged(ListSelectionEvent e) {
                if (!e.getValueIsAdjusting()) {
                    int row = expensesTable.getSelectedRow();
                    if (row >= 0) {
                        int modelRow = expensesTable.convertRowIndexToModel(row);
                        Expense exp = tableModel.getExpenseAt(modelRow);
                        populateFormFromExpense(exp);
                        selectedExpense = exp;
                        currentMode = Mode.UPDATE;
                        updateButton.setEnabled(true);
                        deleteButton.setEnabled(true);
                    }
                }
            }
        });
    }

    private void bindViewModel() {
        // Bind to expenses changes
        viewModel.setOnExpensesChanged(list -> {
            SwingUtilities.invokeLater(() -> {
                tableModel.setExpenses(list);
            });
        });

        // Bind to KPI changes
        viewModel.setOnKPIsChanged(kpi -> {
            SwingUtilities.invokeLater(this::refreshKPIsFromModel);
        });

        // Initialize with existing data
        List<Expense> initial = viewModel.getExpenses();
        if (initial != null) {
            tableModel.setExpenses(initial);
            refreshKPIsFromModel();
        }
    }

    private void refreshTableFromModel() {
        List<Expense> data = viewModel.getExpenses();
        if (data != null) {
            tableModel.setExpenses(data);
        }
    }

    private void refreshKPIsFromModel() {
        // Infer KPI data from current expenses
        List<Expense> data = viewModel.getExpenses();
        KPIData kpi = new KPIData();
        if (data != null) {
            kpi.expenseCount = data.size();
            double sum = 0.0;
            Set<String> cats = new HashSet<>();
            Set<String> vendors = new HashSet<>();
            for (Expense e : data) {
                sum += e.amount;
                if (e.category != null) cats.add(e.category);
                if (e.vendor != null) vendors.add(e.vendor);
            }
            kpi.totalAmount = sum;
            kpi.uniqueCategories = cats.size();
            kpi.uniqueVendors = vendors.size();
        }
        updateKPIViews(kpi);
    }

    private void updateKPIViews(KPIData kpi) {
        totalAmountLabel.setText(String.format("$%.2f", kpi.totalAmount));
        totalExpensesLabel.setText(String.valueOf(kpi.expenseCount));
        categoriesLabel.setText(String.valueOf(kpi.uniqueCategories));
    }

    private void onNew() {
        clearForm();
        currentMode = Mode.CREATE;
        selectedExpense = null;
        updateButton.setEnabled(false);
        deleteButton.setEnabled(false);
        descriptionArea.requestFocusInWindow();
    }

    private void onSave() {
        if (!validateForm()) {
            showValidationErrorDialog();
            return;
        }
        Expense exp = buildExpenseFromForm();
        if (currentMode == Mode.UPDATE && selectedExpense != null) {
            exp.id = selectedExpense.id;
        } else {
            exp.id = UUID.randomUUID().toString();
        }

        viewModel.saveExpense(exp);

        // After saving, refresh data
        refreshTableFromModel();
        refreshKPIsFromModel();

        if (currentMode == Mode.CREATE) {
            clearForm();
        }
    }

    private void onUpdate() {
        onSave();
        // keep in update mode after saving
        currentMode = Mode.UPDATE;
        updateButton.setEnabled(true);
        if (selectedExpense != null) {
            deleteButton.setEnabled(true);
        }
    }

    private void onDelete() {
        if (selectedExpense == null) {
            JOptionPane.showMessageDialog(this, t("no_selection"), t("confirm"), JOptionPane.WARNING_MESSAGE);
            return;
        }
        int res = JOptionPane.showConfirmDialog(this, t("confirm_delete"), t("confirm"), JOptionPane.YES_NO_OPTION);
        if (res == JOptionPane.YES_OPTION) {
            viewModel.deleteExpense(selectedExpense);
            clearForm();
            selectedExpense = null;
            currentMode = Mode.CREATE;
            updateButton.setEnabled(false);
            deleteButton.setEnabled(false);
            refreshTableFromModel();
            refreshKPIsFromModel();
        }
    }

    private void onClear() {
        clearForm();
        selectedExpense = null;
        currentMode = Mode.CREATE;
        updateButton.setEnabled(false);
        deleteButton.setEnabled(false);
    }

    private void populateFormFromExpense(Expense exp) {
        if (exp == null) return;
        dateSpinner.setValue(exp.date != null ? exp.date : new Date());
        categoryCombo.setSelectedItem(exp.category);
        vendorCombo.setSelectedItem(exp.vendor);
        amountField.setText(String.valueOf(exp.amount));
        descriptionArea.setText(exp.description);
    }

    private void clearForm() {
        dateSpinner.setValue(new Date());
        if (categoryCombo.getItemCount() > 0) categoryCombo.setSelectedIndex(0);
        if (vendorCombo.getItemCount() > 0) vendorCombo.setSelectedIndex(0);
        amountField.setText("");
        descriptionArea.setText("");
    }

    private Expense buildExpenseFromForm() {
        Expense e = new Expense();
        e.date = (Date) dateSpinner.getValue();
        e.category = (String) categoryCombo.getSelectedItem();
        e.vendor = (String) vendorCombo.getSelectedItem();
        String amtText = amountField.getText().trim();
        double amt = 0.0;
        try {
            amt = Double.parseDouble(amtText);
        } catch (NumberFormatException ex) {
            amt = 0.0;
        }
        e.amount = amt;
        e.description = descriptionArea.getText();
        return e;
    }

    private boolean validateForm() {
        Expense tmp = buildExpenseFromForm();
        if (tmp.date == null || tmp.category == null || tmp.category.isEmpty() ||
                tmp.vendor == null || tmp.vendor.isEmpty() || tmp.amount <= 0.0) {
            return false;
        }
        Date today = new Date();
        // Normalize times for comparison by formatting date to string
        String dateStr = dateFormat.format(tmp.date);
        try {
            Date parsed = dateFormat.parse(dateStr);
            // ensure not in the future
            if (parsed.after(today)) {
                return false;
            }
        } catch (Exception ex) {
            // if parsing fails, consider invalid
            return false;
        }
        return true;
    }

    private void showValidationErrorDialog() {
        JOptionPane.showMessageDialog(this, t("validation_fields"),
                t("validation_fields"), JOptionPane.ERROR_MESSAGE);
    }

    private void populateSelectors() {
        List<String> cats = viewModel.getCategories();
        List<String> vets = viewModel.getVendors();

        DefaultComboBoxModel<String> catModel = new DefaultComboBoxModel<>();
        if (cats != null) {
            for (String c : cats) catModel.addElement(c);
        }
        categoryCombo.setModel(catModel);

        DefaultComboBoxModel<String> venModel = new DefaultComboBoxModel<>();
        if (vets != null) {
            for (String v : vets) venModel.addElement(v);
        }
        vendorCombo.setModel(venModel);
    }

    // Table model
    private class ExpensesTableModel extends AbstractTableModel {
        private List<Expense> data = new ArrayList<>();
        private String[] columns;

        public ExpensesTableModel() {
            columns = new String[]{
                    bundle.getString("column_date"),
                    bundle.getString("column_category"),
                    bundle.getString("column_vendor"),
                    bundle.getString("column_amount"),
                    bundle.getString("column_description")
            };
        }

        public void setExpenses(List<Expense> expenses) {
            this.data = expenses != null ? expenses : new ArrayList<>();
            fireTableDataChanged();
        }

        public Expense getExpenseAt(int row) {
            if (row < 0 || row >= data.size()) return null;
            return data.get(row);
        }

        @Override
        public int getRowCount() {
            return data.size();
        }

        @Override
        public int getColumnCount() {
            return columns.length;
        }

        @Override
        public String getColumnName(int column) {
            return columns[column];
        }

        @Override
        public Object getValueAt(int rowIndex, int columnIndex) {
            Expense e = data.get(rowIndex);
            switch (columnIndex) {
                case 0:
                    return e.date != null ? dateFormat.format(e.date) : "";
                case 1:
                    return e.category;
                case 2:
                    return e.vendor;
                case 3:
                    return String.format("$%.2f", e.amount);
                case 4:
                    return e.description;
                default:
                    return "";
            }
        }
    }

    // Localized resource bundle with English fallback
    private static final class LocalizedBundle_en extends java.util.ListResourceBundle {
        protected Object[][] getContents() {
            return new Object[][] {
                    {"new","New"},
                    {"save","Save"},
                    {"update","Update"},
                    {"delete","Delete"},
                    {"clear","Clear"},
                    {"date","Date"},
                    {"category","Category"},
                    {"vendor","Vendor"},
                    {"amount","Amount"},
                    {"description","Description"},
                    {"expense_details","Expense Details"},
                    {"kp_total_amount","Total Amount"},
                    {"kp_expense_count","Expenses"},
                    {"kp_categories","Categories"},
                    {"kp_vendors","Vendors"},
                    {"column_date","Date"},
                    {"column_category","Category"},
                    {"column_vendor","Vendor"},
                    {"column_amount","Amount"},
                    {"column_description","Description"},
                    {"confirm_delete","Are you sure you want to delete this expense?"},
                    {"confirm","Confirm"},
                    {"cancel","Cancel"},
                    {"validation_required","All fields marked with * are required."},
                    {"validation_date_future","Date cannot be in the future."},
                    {"validation_positive_amount","Amount must be greater than zero."},
                    {"validation_fields","Please fill in the required fields correctly."},
                    {"no_selection","No expense selected."},
                    {"choose_item","Choose item"},
                    {"expenses_caption","Expenses"},
                    {"date_format","yyyy-MM-dd"}
            };
        }
    }
}