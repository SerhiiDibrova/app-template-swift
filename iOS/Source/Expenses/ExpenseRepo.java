package com.example.expenses;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReadWriteLock;
import java.util.concurrent.locks.ReentrantReadWriteLock;

public interface ExpenseRepo {
    List<Expense> getAllExpenses();
    Expense addExpense(Expense expense);
    boolean updateExpense(Expense expense);
    boolean deleteExpense(String id);
}

class InMemoryExpenseRepo implements ExpenseRepo {
    private final Map<String, Expense> storage = new HashMap<>();
    private final ReadWriteLock rwLock = new ReentrantReadWriteLock();
    private final Lock readLock = rwLock.readLock();
    private final Lock writeLock = rwLock.writeLock();
    private final ExpenseViewModel viewModel;

    InMemoryExpenseRepo() {
        this(null);
    }

    InMemoryExpenseRepo(ExpenseViewModel viewModel) {
        this.viewModel = viewModel;
        seedInitialData();
    }

    @Override
    public List<Expense> getAllExpenses() {
        readLock.lock();
        try {
            return new ArrayList<>(storage.values());
        } finally {
            readLock.unlock();
        }
    }

    @Override
    public Expense addExpense(Expense expense) {
        if (expense == null) {
            throw new ExpenseRepoException("Expense cannot be null");
        }
        String id = expense.getId();
        if (id == null || id.isEmpty()) {
            writeLock.lock();
            try {
                id = generateId();
                expense.setId(id);
            } finally {
                writeLock.unlock();
            }
        } else {
            writeLock.lock();
            try {
                if (storage.containsKey(id)) {
                    throw new ExpenseRepoException("Expense with id already exists: " + id);
                }
            } finally {
                writeLock.unlock();
            }
        }
        writeLock.lock();
        try {
            storage.put(id, expense);
        } finally {
            writeLock.unlock();
        }
        notifyDataChanged();
        return expense;
    }

    @Override
    public boolean updateExpense(Expense expense) {
        if (expense == null || expense.getId() == null) {
            throw new ExpenseRepoException("Expense or expense ID is null");
        }
        String id = expense.getId();
        writeLock.lock();
        try {
            if (!storage.containsKey(id)) {
                return false;
            }
            storage.put(id, expense);
        } finally {
            writeLock.unlock();
        }
        notifyDataChanged();
        return true;
    }

    @Override
    public boolean deleteExpense(String id) {
        if (id == null) {
            throw new ExpenseRepoException("ID is null");
        }
        writeLock.lock();
        try {
            if (!storage.containsKey(id)) {
                return false;
            }
            storage.remove(id);
        } finally {
            writeLock.unlock();
        }
        notifyDataChanged();
        return true;
    }

    private void notifyDataChanged() {
        if (viewModel != null) {
            try {
                viewModel.onExpensesChanged();
            } catch (Exception ignored) {
            }
        }
    }

    private String generateId() {
        return UUID.randomUUID().toString();
    }

    private void seedInitialData() {
        writeLock.lock();
        try {
            storage.clear();
            long now = System.currentTimeMillis();
            List<Expense> initial = new ArrayList<>();
            initial.add(new Expense(null, "Coffee", 3.75, now - 86400000L));
            initial.add(new Expense(null, "Taxi", 12.50, now - 43200000L));
            initial.add(new Expense(null, "Lunch", 9.99, now - 21600000L));
            for (Expense e : initial) {
                String id = generateId();
                e.setId(id);
                storage.put(id, e);
            }
        } finally {
            writeLock.unlock();
        }
    }
}

class Expense {
    String id;
    String description;
    double amount;
    long timestamp;

    Expense(String id, String description, double amount, long timestamp) {
        this.id = id;
        this.description = description;
        this.amount = amount;
        this.timestamp = timestamp;
    }

    String getId() {
        return id;
    }

    void setId(String id) {
        this.id = id;
    }

    String getDescription() {
        return description;
    }

    void setDescription(String description) {
        this.description = description;
    }

    double getAmount() {
        return amount;
    }

    void setAmount(double amount) {
        this.amount = amount;
    }

    long getTimestamp() {
        return timestamp;
    }

    void setTimestamp(long timestamp) {
        this.timestamp = timestamp;
    }
}

class FillEntity {
    public static Expense toEntity(ExpenseUI ui) {
        if (ui == null) return null;
        return new Expense(ui.getId(), ui.getDescription(), ui.getAmount(), ui.getTimestamp());
    }

    public static ExpenseUI toUI(Expense e) {
        if (e == null) return null;
        return new ExpenseUI(e.getId(), e.getDescription(), e.getAmount(), e.getTimestamp());
    }
}

class ExpenseUI {
    String id;
    String description;
    double amount;
    long timestamp;

    ExpenseUI(String id, String description, double amount, long timestamp) {
        this.id = id;
        this.description = description;
        this.amount = amount;
        this.timestamp = timestamp;
    }

    String getId() {
        return id;
    }

    void setId(String id) {
        this.id = id;
    }

    String getDescription() {
        return description;
    }

    void setDescription(String description) {
        this.description = description;
    }

    double getAmount() {
        return amount;
    }

    void setAmount(double amount) {
        this.amount = amount;
    }

    long getTimestamp() {
        return timestamp;
    }

    void setTimestamp(long timestamp) {
        this.timestamp = timestamp;
    }
}

interface ExpenseViewModel {
    void onExpensesChanged();
}

class ExpenseRepoException extends RuntimeException {
    ExpenseRepoException(String message) {
        super(message);
    }

    ExpenseRepoException(String message, Throwable cause) {
        super(message, cause);
    }
}