package com.example.expenses;

import java.io.Serializable;
import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.NumberFormat;
import java.util.Date;
import java.util.Locale;
import java.util.Map;
import java.util.HashMap;
import java.util.Objects;

public class Expense implements Serializable {

    private static final long serialVersionUID = 1L;

    private String expenseId;
    private Date date;
    private String categoryId;
    private String categoryName;
    private String vendorId;
    private String vendorName;
    private BigDecimal amount;
    private String description;

    public Expense(Date date, String categoryId, String categoryName, String vendorId, String vendorName, BigDecimal amount, String description) {
        this(null, date, categoryId, categoryName, vendorId, vendorName, amount, description);
    }

    public Expense(String expenseId, Date date, String categoryId, String categoryName, String vendorId, String vendorName, BigDecimal amount, String description) {
        this.expenseId = expenseId;
        this.date = date;
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.vendorId = vendorId;
        this.vendorName = vendorName;
        this.amount = amount;
        this.description = description;
    }

    public String getExpenseId() {
        return expenseId;
    }

    public void setExpenseId(String expenseId) {
        this.expenseId = expenseId;
    }

    public Date getDate() {
        return date;
    }

    public void setDate(Date date) {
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

    public String getFormattedDate() {
        if (date == null) {
            return "";
        }
        DateFormat df = DateFormat.getDateInstance(DateFormat.MEDIUM, Locale.getDefault());
        return df.format(date);
    }

    public String getFormattedAmount() {
        if (amount == null) {
            return "";
        }
        NumberFormat nf = NumberFormat.getCurrencyInstance(Locale.getDefault());
        return nf.format(amount);
    }

    public boolean isLoaded() {
        return expenseId != null && !expenseId.isEmpty();
    }

    public void validate() {
        if (date == null) {
            throw new IllegalStateException("Date is required");
        }
        if (amount == null) {
            throw new IllegalStateException("Amount is required");
        }
        if (amount.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalStateException("Amount cannot be negative");
        }
        if (categoryId == null || categoryId.isEmpty()) {
            throw new IllegalStateException("CategoryId is required");
        }
        if (vendorId == null || vendorId.isEmpty()) {
            throw new IllegalStateException("VendorId is required");
        }
        if (isLoaded() && (expenseId == null || expenseId.isEmpty())) {
            throw new IllegalStateException("Loaded expense must have an ID");
        }
    }

    public boolean isValid() {
        try {
            validate();
            return true;
        } catch (RuntimeException ex) {
            return false;
        }
    }

    public Map<String, Object> toMap() {
        Map<String, Object> map = new HashMap<>();
        map.put("expenseId", expenseId);
        map.put("date", date);
        map.put("categoryId", categoryId);
        map.put("categoryName", categoryName);
        map.put("vendorId", vendorId);
        map.put("vendorName", vendorName);
        map.put("amount", amount);
        map.put("description", description);
        return map;
    }

    public static Expense fromMap(Map<String, Object> map) {
        if (map == null) {
            return null;
        }
        String expenseId = (String) map.get("expenseId");
        Date date = (Date) map.get("date");
        String categoryId = (String) map.get("categoryId");
        String categoryName = (String) map.get("categoryName");
        String vendorId = (String) map.get("vendorId");
        String vendorName = (String) map.get("vendorName");
        BigDecimal amount = (BigDecimal) map.get("amount");
        String description = (String) map.get("description");
        return new Expense(expenseId, date, categoryId, categoryName, vendorId, vendorName, amount, description);
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Expense expense = (Expense) o;
        if (expenseId != null && expense.expenseId != null) {
            return expenseId.equals(expense.expenseId);
        }
        return Objects.equals(date, expense.date) &&
                Objects.equals(categoryId, expense.categoryId) &&
                Objects.equals(categoryName, expense.categoryName) &&
                Objects.equals(vendorId, expense.vendorId) &&
                Objects.equals(vendorName, expense.vendorName) &&
                Objects.equals(amount, expense.amount) &&
                Objects.equals(description, expense.description);
    }

    @Override
    public int hashCode() {
        if (expenseId != null) {
            return expenseId.hashCode();
        }
        int result = Objects.hashCode(date);
        result = 31 * result + Objects.hashCode(categoryId);
        result = 31 * result + Objects.hashCode(categoryName);
        result = 31 * result + Objects.hashCode(vendorId);
        result = 31 * result + Objects.hashCode(vendorName);
        result = 31 * result + Objects.hashCode(amount);
        result = 31 * result + Objects.hashCode(description);
        return result;
    }

    @Override
    public String toString() {
        return "Expense{" +
                "expenseId='" + expenseId + '\'' +
                ", date=" + date +
                ", categoryId='" + categoryId + '\'' +
                ", categoryName='" + categoryName + '\'' +
                ", vendorId='" + vendorId + '\'' +
                ", vendorName='" + vendorName + '\'' +
                ", amount=" + amount +
                ", description='" + description + '\'' +
                '}';
    }

    public static Expense createNew(Date date, String categoryId, String categoryName, String vendorId, String vendorName, BigDecimal amount, String description) {
        return new Expense(null, date, categoryId, categoryName, vendorId, vendorName, amount, description);
    }
}