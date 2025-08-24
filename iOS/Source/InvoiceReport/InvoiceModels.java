package com.company.invoicereport.ui;

import java.io.Serializable;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public final class InvoiceModels {
    private InvoiceModels() {
    }

    public enum Status {
        PAID,
        UNPAID,
        PARTIALLY_PAID
    }

    public static final class InvoiceViewModel implements Serializable {
        private static final long serialVersionUID = 1L;

        private String id;
        private String invoiceNumber;
        private LocalDate date;
        private LocalDate dueDate;
        private String terms;
        private String currencyCode;
        private CustomerModel customer;
        private List<LineItemModel> lineItems = new ArrayList<>();
        private BigDecimal subtotal;
        private BigDecimal totalTax;
        private BigDecimal totalAmount;
        private Status status;

        public InvoiceViewModel() {
            this.lineItems = new ArrayList<>();
            this.subtotal = BigDecimal.ZERO;
            this.totalTax = BigDecimal.ZERO;
            this.totalAmount = BigDecimal.ZERO;
        }

        public InvoiceViewModel(String id, String invoiceNumber, LocalDate date, LocalDate dueDate, String terms,
                              String currencyCode, CustomerModel customer, List<LineItemModel> lineItems,
                              BigDecimal subtotal, BigDecimal totalTax, BigDecimal totalAmount, Status status) {
            this.id = id;
            this.invoiceNumber = invoiceNumber;
            this.date = date;
            this.dueDate = dueDate;
            this.terms = terms;
            this.currencyCode = currencyCode;
            this.customer = customer;
            this.lineItems = lineItems != null ? lineItems : new ArrayList<>();
            this.subtotal = subtotal != null ? subtotal : BigDecimal.ZERO;
            this.totalTax = totalTax != null ? totalTax : BigDecimal.ZERO;
            this.totalAmount = totalAmount != null ? totalAmount : BigDecimal.ZERO;
            this.status = status;
        }

        public String getId() {
            return id;
        }

        public void setId(String id) {
            this.id = id;
        }

        public String getInvoiceNumber() {
            return invoiceNumber;
        }

        public void setInvoiceNumber(String invoiceNumber) {
            this.invoiceNumber = invoiceNumber;
        }

        public LocalDate getDate() {
            return date;
        }

        public void setDate(LocalDate date) {
            this.date = date;
        }

        public LocalDate getDueDate() {
            return dueDate;
        }

        public void setDueDate(LocalDate dueDate) {
            this.dueDate = dueDate;
        }

        public String getTerms() {
            return terms;
        }

        public void setTerms(String terms) {
            this.terms = terms;
        }

        public String getCurrencyCode() {
            return currencyCode;
        }

        public void setCurrencyCode(String currencyCode) {
            this.currencyCode = currencyCode;
        }

        public CustomerModel getCustomer() {
            return customer;
        }

        public void setCustomer(CustomerModel customer) {
            this.customer = customer;
        }

        public List<LineItemModel> getLineItems() {
            return lineItems;
        }

        public void setLineItems(List<LineItemModel> lineItems) {
            this.lineItems = lineItems != null ? lineItems : new ArrayList<>();
            computeTotalsFromItems();
        }

        public void addLineItem(LineItemModel item) {
            if (item != null) {
                this.lineItems.add(item);
                computeTotalsFromItems();
            }
        }

        public BigDecimal getSubtotal() {
            return subtotal;
        }

        public void setSubtotal(BigDecimal subtotal) {
            this.subtotal = subtotal;
        }

        public BigDecimal getTotalTax() {
            return totalTax;
        }

        public void setTotalTax(BigDecimal totalTax) {
            this.totalTax = totalTax;
        }

        public BigDecimal getTotalAmount() {
            return totalAmount;
        }

        public void setTotalAmount(BigDecimal totalAmount) {
            this.totalAmount = totalAmount;
        }

        public Status getStatus() {
            return status;
        }

        public void setStatus(Status status) {
            this.status = status;
        }

        public void computeTotalsFromItems() {
            BigDecimal sub = BigDecimal.ZERO;
            BigDecimal tax = BigDecimal.ZERO;
            if (lineItems != null) {
                for (LineItemModel item : lineItems) {
                    if (item != null) {
                        item.updateLineTotals();
                        sub = sub.add(item.getLineTotal() != null ? item.getLineTotal() : BigDecimal.ZERO);
                        tax = tax.add(item.getLineTax() != null ? item.getLineTax() : BigDecimal.ZERO);
                    }
                }
            }
            this.subtotal = sub;
            this.totalTax = tax;
            this.totalAmount = sub.add(tax);
        }
    }

    public static final class LineItemModel implements Serializable {
        private static final long serialVersionUID = 1L;

        private String itemCode;
        private String description;
        private BigDecimal unitPrice;
        private int quantity;
        private BigDecimal taxRate;
        private BigDecimal lineTotal;
        private BigDecimal lineTax;

        public LineItemModel() {
        }

        public LineItemModel(String itemCode, String description, BigDecimal unitPrice, int quantity, BigDecimal taxRate) {
            this.itemCode = itemCode;
            this.description = description;
            this.unitPrice = unitPrice;
            this.quantity = quantity;
            this.taxRate = taxRate;
       	}

        public String getItemCode() {
            return itemCode;
        }

        public void setItemCode(String itemCode) {
            this.itemCode = itemCode;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }

        public BigDecimal getUnitPrice() {
            return unitPrice;
        }

        public void setUnitPrice(BigDecimal unitPrice) {
            this.unitPrice = unitPrice;
        }

        public int getQuantity() {
            return quantity;
        }

        public void setQuantity(int quantity) {
            this.quantity = quantity;
        }

        public BigDecimal getTaxRate() {
            return taxRate;
        }

        public void setTaxRate(BigDecimal taxRate) {
            this.taxRate = taxRate;
        }

        public BigDecimal getLineTotal() {
            return lineTotal;
        }

        public void setLineTotal(BigDecimal lineTotal) {
            this.lineTotal = lineTotal;
        }

        public BigDecimal getLineTax() {
            return lineTax;
        }

        public void setLineTax(BigDecimal lineTax) {
            this.lineTax = lineTax;
        }

        public void updateLineTotals() {
            BigDecimal price = unitPrice != null ? unitPrice : BigDecimal.ZERO;
            BigDecimal qty = new BigDecimal(quantity);
            this.lineTotal = price.multiply(qty);
            if (this.lineTotal != null) {
                this.lineTotal = this.lineTotal.setScale(2, RoundingMode.HALF_UP);
            } else {
                this.lineTotal = BigDecimal.ZERO;
            }
            BigDecimal rate = taxRate != null ? taxRate : BigDecimal.ZERO;
            this.lineTax = (this.lineTotal != null) ? this.lineTotal.multiply(rate).divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP) : BigDecimal.ZERO;
            if (this.lineTax != null) {
                this.lineTax = this.lineTax.setScale(2, RoundingMode.HALF_UP);
            } else {
                this.lineTax = BigDecimal.ZERO;
            }
        }
    }

    public static final class CustomerModel implements Serializable {
        private static final long serialVersionUID = 1L;

        private String name;
        private String email;
        private String phone;
        private AddressModel address;

        public CustomerModel() {
        }

        public CustomerModel(String name, String email, String phone, AddressModel address) {
            this.name = name;
            this.email = email;
            this.phone = phone;
            this.address = address;
        }

        public String getName() {
            return name;
        }

        public void setName(String name) {
            this.name = name;
        }

        public String getEmail() {
            return email;
        }

        public void setEmail(String email) {
            this.email = email;
        }

        public String getPhone() {
            return phone;
        }

        public void setPhone(String phone) {
            this.phone = phone;
        }

        public AddressModel getAddress() {
            return address;
        }

        public void setAddress(AddressModel address) {
            this.address = address;
        }
    }

    public static final class AddressModel implements Serializable {
        private static final long serialVersionUID = 1L;

        private String street;
        private String city;
        private String state;
        private String postalCode;
        private String country;

        public AddressModel() {
        }

        public AddressModel(String street, String city, String state, String postalCode, String country) {
            this.street = street;
            this.city = city;
            this.state = state;
            this.postalCode = postalCode;
            this.country = country;
        }

        public String getStreet() {
            return street;
        }

        public void setStreet(String street) {
            this.street = street;
        }

        public String getCity() {
            return city;
        }

        public void setCity(String city) {
            this.city = city;
        }

        public String getState() {
            return state;
        }

        public void setState(String state) {
            this.state = state;
        }

        public String getPostalCode() {
            return postalCode;
        }

        public void setPostalCode(String postalCode) {
            this.postalCode = postalCode;
        }

        public String getCountry() {
            return country;
        }

        public void setCountry(String country) {
            this.country = country;
        }
    }
}