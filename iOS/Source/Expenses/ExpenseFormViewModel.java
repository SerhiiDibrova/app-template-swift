package com.example.expenses.viewmodel;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.function.Consumer;

public class ExpenseFormViewModel {

    public enum Mode { CREATE, UPDATE }

    public static class Expense {
        public Long id;
        public double amount;
        public LocalDate date;
        public Long categoryId;
        public Long vendorId;
        public String description;

        public Expense() {}

        public Expense(Long id, double amount, LocalDate date, Long categoryId, Long vendorId, String description) {
            this.id = id;
            this.amount = amount;
            this.date = date;
            this.categoryId = categoryId;
            this.vendorId = vendorId;
            this.description = description;
        }
    }

    public static class Category {
        public Long id;
        public String name;

        public Category() {}

        public Category(Long id, String name) {
            this.id = id;
            this.name = name;
        }
    }

    public static class Vendor {
        public Long id;
        public String name;

        public Vendor() {}

        public Vendor(Long id, String name) {
            this.id = id;
            this.name = name;
        }
    }

    public static class UIExpenseState {
        public Long id;
        public Double amount;
        public LocalDate date;
        public Long categoryId;
        public Long vendorId;
        public String description;

        public UIExpenseState() {}

        public UIExpenseState(Long id, Double amount, LocalDate date, Long categoryId, Long vendorId, String description) {
            this.id = id;
            this.amount = amount;
            this.date = date;
            this.categoryId = categoryId;
            this.vendorId = vendorId;
            this.description = description;
        }
    }

    public static class KPISummary {
        public final double total;
        public final int count;
        public final double average;

        public KPISummary(double total, int count, double average) {
            this.total = total;
            this.count = count;
            this.average = average;
        }
    }

    public interface FillEntity {
        Expense mapUIToExpense(UIExpenseState uiState) throws ValidationException;
        UIExpenseState mapExpenseToUI(Expense expense);
    }

    public interface ExpenseRepo {
        List<Expense> getAllExpenses();
        void addExpense(Expense expense);
        void updateExpense(Expense expense);
        void deleteExpense(Long id);
    }

    public interface CategoryRepo {
        List<Category> getAllCategories();
    }

    public interface VendorRepo {
        List<Vendor> getAllVendors();
    }

    public static class ValidationException extends Exception {
        public ValidationException(String message) {
            super(message);
        }
    }

    private final ExpenseRepo expenseRepo;
    private final CategoryRepo categoryRepo;
    private final VendorRepo vendorRepo;
    private final FillEntity fillEntity;

    private List<Expense> expenses = new ArrayList<>();
    private List<Category> categories = new ArrayList<>();
    private List<Vendor> vendors = new ArrayList<>();

    private UIExpenseState currentExpenseUI;
    private Mode mode = Mode.CREATE;

    private Consumer<List<Expense>> onExpensesChanged = l -> {};
    private Consumer<KPISummary> onKPIsChanged = k -> {};
    private Runnable onUIRefreshRequired = () -> {};

    public ExpenseFormViewModel(ExpenseRepo expenseRepo, CategoryRepo categoryRepo, VendorRepo vendorRepo, FillEntity fillEntity) {
        this.expenseRepo = Objects.requireNonNull(expenseRepo, "expenseRepo must not be null");
        this.categoryRepo = Objects.requireNonNull(categoryRepo, "categoryRepo must not be null");
        this.vendorRepo = Objects.requireNonNull(vendorRepo, "vendorRepo must not be null");
        this.fillEntity = Objects.requireNonNull(fillEntity, "fillEntity must not be null");
    }

    public void setOnExpensesChanged(Consumer<List<Expense>> onExpensesChanged) {
        this.onExpensesChanged = onExpensesChanged != null ? onExpensesChanged : l -> {};
    }

    public void setOnKPIsChanged(Consumer<KPISummary> onKPIsChanged) {
        this.onKPIsChanged = onKPIsChanged != null ? onKPIsChanged : k -> {};
    }

    public void setOnUIRefreshRequired(Runnable onUIRefreshRequired) {
        this.onUIRefreshRequired = onUIRefreshRequired != null ? onUIRefreshRequired : () -> {};
    }

    public void loadData() {
        List<Category> cats = categoryRepo.getAllCategories();
        categories = cats != null ? new ArrayList<>(cats) : new ArrayList<>();

        List<Vendor> vs = vendorRepo.getAllVendors();
        vendors = vs != null ? new ArrayList<>(vs) : new ArrayList<>();

        List<Expense> exps = expenseRepo.getAllExpenses();
        expenses = exps != null ? new ArrayList<>(exps) : new ArrayList<>();

        computeKPIs();
        if (onExpensesChanged != null) onExpensesChanged.accept(expenses);
        if (onUIRefreshRequired != null) onUIRefreshRequired.run();
    }

    public void selectExpense(Expense expense) {
        if (expense != null) {
            currentExpenseUI = fillEntity.mapExpenseToUI(expense);
            mode = Mode.UPDATE;
        } else {
            currentExpenseUI = null;
            mode = Mode.CREATE;
        }
        if (onUIRefreshRequired != null) onUIRefreshRequired.run();
    }

    public Expense createExpenseFromUI(UIExpenseState uiState) throws ValidationException {
        return fillEntity.mapUIToExpense(uiState);
    }

    public void saveExpense() throws ValidationException {
        if (currentExpenseUI == null) {
            return;
        }
        Expense expense = createExpenseFromUI(currentExpenseUI);
        if (mode == Mode.UPDATE) {
            expenseRepo.updateExpense(expense);
        } else {
            expenseRepo.addExpense(expense);
        }
        loadData();
    }

    public void deleteExpense(long id) {
        expenseRepo.deleteExpense(id);
        loadData();
    }

    private void computeKPIs() {
        double total = 0;
        for (Expense e : expenses) {
            total += e.amount;
        }
        int count = expenses.size();
        double average = count > 0 ? total / count : 0;
        KPISummary summary = new KPISummary(total, count, average);
        if (onKPIsChanged != null) onKPIsChanged.accept(summary);
    }

    public List<Expense> getExpenses() { return expenses; }
    public List<Category> getCategories() { return categories; }
    public List<Vendor> getVendors() { return vendors; }
    public UIExpenseState getCurrentExpenseUI() { return currentExpenseUI; }
    public Mode getMode() { return mode; }

}