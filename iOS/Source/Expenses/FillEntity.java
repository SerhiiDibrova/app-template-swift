package com.example.expenses.mapper;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.UUID;

interface ExpenseUIMapper {
    Expense mapUIToExpense(UIState uiState);
    UIState mapExpenseToUI(Expense expense);
    UIState validateAndNormalize(UIState uiState);
}

class UIState {
    private String expenseId;
    private String dateString;
    private String categoryId;
    private String categoryName;
    private String vendorId;
    private String vendorName;
    private String amount;
    private String description;
    private String mode;
    private boolean error;
    private String errorMessage;

    UIState() {
        this.error = false;
        this.errorMessage = null;
    }

    public String getExpenseId() {
        return expenseId;
    }

    public void setExpenseId(String expenseId) {
        this.expenseId = expenseId;
    }

    public String getDateString() {
        return dateString;
    }

    public void setDateString(String dateString) {
        this.dateString = dateString;
    }

    public String getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(String categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public String getVendorId() {
        return vendorId;
    }

    public void setVendorId(String vendorId) {
        this.vendorId = vendorId;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public String getAmount() {
        return amount;
    }

    public void setAmount(String amount) {
        this.amount = amount;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getMode() {
        return mode;
    }

    public void setMode(String mode) {
        this.mode = mode;
    }

    public boolean isError() {
        return error;
    }

    public void setError(boolean error) {
        this.error = error;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public void setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
    }
}

class Expense {
    private String expenseId;
    private LocalDateTime date;
    private String categoryId;
    private String categoryName;
    private String vendorId;
    private String vendorName;
    private BigDecimal amount;
    private String description;

    public Expense() {}

    public String getExpenseId() {
        return expenseId;
    }

    public void setExpenseId(String expenseId) {
        this.expenseId = expenseId;
    }

    public LocalDateTime getDate() {
        return date;
    }

    public void setDate(LocalDateTime date) {
        this.date = date;
    }

    public String getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(String categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public String getVendorId() {
        return vendorId;
    }

    public void setVendorId(String vendorId) {
        this.vendorId = vendorId;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}

public class FillEntity implements ExpenseUIMapper {

    private static final int MAX_CATEGORY_NAME_LENGTH = 100;
    private static final int MAX_VENDOR_NAME_LENGTH = 100;
    private static final int MAX_DESCRIPTION_LENGTH = 500;
    private static final DateTimeFormatter ISO_FORMATTER = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    private static class DateParseResult {
        LocalDateTime date;
        boolean success;

        DateParseResult(LocalDateTime date, boolean success) {
            this.date = date;
            this.success = success;
        }
    }

    @Override
    public Expense mapUIToExpense(UIState uiState) {
        if (uiState == null) {
            return null;
        }

        String expenseId = null;
        String mode = uiState.getMode();
        if (mode != null && mode.equalsIgnoreCase("UPDATE") && uiState.getExpenseId() != null && !uiState.getExpenseId().isEmpty()) {
            expenseId = uiState.getExpenseId();
        } else {
            expenseId = UUID.randomUUID().toString();
        }

        DateParseResult dateParse = parseDateWithStatus(uiState.getDateString());
        BigDecimal amount = parseAmount(uiState.getAmount());

        Expense expense = new Expense();
        expense.setExpenseId(expenseId);
        expense.setDate(dateParse.date);
        expense.setCategoryId(uiState.getCategoryId());
        expense.setCategoryName(uiState.getCategoryName());
        expense.setVendorId(uiState.getVendorId());
        expense.setVendorName(uiState.getVendorName());
        expense.setAmount(amount);
        expense.setDescription(uiState.getDescription());

        return expense;
    }

    @Override
    public UIState mapExpenseToUI(Expense expense) {
        UIState ui = new UIState();
        if (expense == null) {
            return ui;
        }

        ui.setExpenseId(expense.getExpenseId());
        ui.setDateString(expense.getDate() != null ? expense.getDate().format(ISO_FORMATTER) : null);
        ui.setCategoryId(expense.getCategoryId());
        ui.setCategoryName(expense.getCategoryName());
        ui.setVendorId(expense.getVendorId());
        ui.setVendorName(expense.getVendorName());
        ui.setAmount(expense.getAmount() != null ? expense.getAmount().toPlainString() : null);
        ui.setDescription(expense.getDescription());
        ui.setMode(expense.getExpenseId() != null ? "UPDATE" : "CREATE");
        return ui;
    }

    @Override
    public UIState validateAndNormalize(UIState uiState) {
        if (uiState == null) {
            return new UIState();
        }

        boolean hasError = uiState.isError();
        String currentErrorMessage = uiState.getErrorMessage();

        // Trim and normalize strings
        uiState.setExpenseId(safeTrim(uiState.getExpenseId()));
        uiState.setDateString(safeTrim(uiState.getDateString()));
        uiState.setCategoryId(safeTrim(uiState.getCategoryId()));
        uiState.setCategoryName(truncateSafe(safeTrim(uiState.getCategoryName()), MAX_CATEGORY_NAME_LENGTH));
        uiState.setVendorId(safeTrim(uiState.getVendorId()));
        uiState.setVendorName(truncateSafe(safeTrim(uiState.getVendorName()), MAX_VENDOR_NAME_LENGTH));
        uiState.setAmount(safeTrim(uiState.getAmount()));
        uiState.setDescription(truncateSafe(safeTrim(uiState.getDescription()), MAX_DESCRIPTION_LENGTH));

        // Normalize date with status
        DateParseResult dateParse = parseDateWithStatus(uiState.getDateString());
        uiState.setDateString(dateParse.date != null ? dateParse.date.format(ISO_FORMATTER) : null);
        if (!dateParse.success) {
            hasError = true;
            currentErrorMessage = "Invalid date format.";
        }

        // Normalize amount
        boolean amountOriginalParsable = isAmountOriginalParsable(uiState.getAmount());
        BigDecimal amount = parseAmount(uiState.getAmount());
        uiState.setAmount(amount != null ? amount.toPlainString() : "0");
        if (!amountOriginalParsable) {
            hasError = true;
            currentErrorMessage = "Invalid amount format.";
        }

        // Update error state
        uiState.setError(hasError);
        uiState.setErrorMessage(currentErrorMessage);

        if (!hasError) {
            uiState.setError(false);
            uiState.setErrorMessage(null);
        }

        return uiState;
    }

    private String safeTrim(String input) {
        return input == null ? null : input.trim();
    }

    private String truncateSafe(String input, int max) {
        if (input == null) return null;
        return input.length() <= max ? input : input.substring(0, max);
    }

    private DateParseResult parseDateWithStatus(String dateString) {
        if (dateString == null || dateString.trim().isEmpty()) {
            return new DateParseResult(LocalDateTime.now(ZoneId.systemDefault()), true);
        }
        String s = dateString.trim();

        // Try multiple formats
        LocalDateTime parsed = null;
        boolean ok = false;

        try {
            parsed = LocalDateTime.parse(s, ISO_FORMATTER);
            ok = true;
        } catch (DateTimeParseException ex) {
            // ignore
        }

        if (!ok) {
            try {
                parsed = LocalDateTime.parse(s, DateTimeFormatter.ISO_DATE_TIME);
                ok = true;
            } catch (DateTimeParseException ex) {
                // ignore
            }
        }

        if (!ok) {
            try {
                DateTimeFormatter f = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
                parsed = LocalDateTime.parse(s, f);
                ok = true;
            } catch (DateTimeParseException ex) {
                // ignore
            }
        }

        if (ok && parsed != null) {
            // Normalize to system local time zone representation (no offset in LocalDateTime)
            LocalDateTime normalized = LocalDateTime.of(
                    parsed.toLocalDate(),
                    parsed.toLocalTime()
            );
            return new DateParseResult(normalized, true);
        }

        // Fallback with error
        return new DateParseResult(LocalDateTime.now(ZoneId.systemDefault()), false);
    }

    private BigDecimal parseAmount(String amountString) {
        if (amountString == null) {
            return BigDecimal.ZERO;
        }
        String trimmed = amountString.trim();
        if (trimmed.isEmpty()) {
            return BigDecimal.ZERO;
        }
        try {
            return new BigDecimal(trimmed);
        } catch (NumberFormatException ex) {
            return BigDecimal.ZERO;
        }
    }

    private boolean isAmountOriginalParsable(String amountString) {
        if (amountString == null) return true;
        String t = amountString.trim();
        if (t.isEmpty()) return true;
        try {
            new BigDecimal(t);
            return true;
        } catch (NumberFormatException ex) {
            return false;
        }
    }
}