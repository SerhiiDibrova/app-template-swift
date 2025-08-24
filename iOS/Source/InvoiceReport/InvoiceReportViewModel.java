package com.mycompany.invoicereport;

import java.beans.PropertyChangeListener;
import java.beans.PropertyChangeSupport;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Locale;
import java.util.ResourceBundle;

public class InvoiceReportViewModel {

    private final OrdersRepo ordersRepo;
    private final FillEntity mapper;
    private InvoiceViewModel currentInvoice;
    private String errorMessage;
    private final PropertyChangeSupport pcs = new PropertyChangeSupport(this);

    private String filterOrderId = "";
    private String filterCustomer = "";
    private LocalDate fromDate;
    private LocalDate toDate;
    private OrderStatus filterStatus = OrderStatus.ALL;

    public InvoiceReportViewModel(OrdersRepo repo, FillEntity mapper) {
        this.ordersRepo = repo;
        this.mapper = mapper;
        setupDefaults();
    }

    private void setupDefaults() {
        LocalDate now = LocalDate.now();
        this.fromDate = now.withDayOfMonth(1);
        this.toDate = now;
        this.filterOrderId = "";
        this.filterCustomer = "";
        this.filterStatus = OrderStatus.ALL;
    }

    public void loadInvoiceIfPossible(String orderId, LocalDate fromDate, LocalDate toDate, String customer, OrderStatus status) {
        this.filterOrderId = (orderId != null) ? orderId.trim() : "";
        if (fromDate != null) this.fromDate = fromDate;
        if (toDate != null) this.toDate = toDate;
        this.filterCustomer = (customer != null) ? customer : "";
        if (status != null) this.filterStatus = status;

        if (orderId != null && !orderId.trim().isEmpty()) {
            Optional<Order> found = ordersRepo.getOrderById(orderId.trim());
            if (found.isPresent()) {
                InvoiceViewModel mapped = mapper.mapOrderToInvoiceViewModel(found.get());
                currentInvoice = mapped;
                computeTotals(currentInvoice);
                errorMessage = null;
                refreshUI();
            } else {
                errorMessage = Resources.get("ORDER_NOT_FOUND");
                currentInvoice = null;
                refreshUI();
            }
        } else {
            boolean hasFilters = (fromDate != null && toDate != null) || (customer != null && !customer.isEmpty()) || (status != null && status != OrderStatus.ALL);
            if (hasFilters) {
                currentInvoice = null;
                errorMessage = Resources.get("NO_DATA_MATCHING_FILTERS");
                refreshUI();
            } else {
                currentInvoice = null;
                errorMessage = null;
                refreshUI();
            }
        }
    }

    private void computeTotals(InvoiceViewModel invoice) {
        if (invoice == null) return;

        BigDecimal subtotal = BigDecimal.ZERO;
        BigDecimal totalTax = BigDecimal.ZERO;

        List<LineItemModel> items = invoice.getLineItems();
        if (items != null) {
            for (LineItemModel line : items) {
                BigDecimal unit = line.getUnitPrice() != null ? line.getUnitPrice() : BigDecimal.ZERO;
                int qty = line.getQuantity();
                BigDecimal lineTotal = line.getLineTotal();
                if (lineTotal == null) {
                    lineTotal = unit.multiply(new BigDecimal(qty));
                    line.setLineTotal(lineTotal);
                }
                subtotal = subtotal.add(lineTotal);

                BigDecimal lineTax = line.getLineTax();
                if (lineTax != null) {
                    totalTax = totalTax.add(lineTax);
                } else {
                    line.setLineTax(BigDecimal.ZERO);
                }
            }
        }

        BigDecimal shipping = invoice.getShipping() != null ? invoice.getShipping() : BigDecimal.ZERO;
        BigDecimal discount = invoice.getDiscountTotal() != null ? invoice.getDiscountTotal() : BigDecimal.ZERO;
        BigDecimal grand = subtotal.add(totalTax).add(shipping).subtract(discount);

        invoice.setSubtotal(subtotal);
        invoice.setTaxTotal(totalTax);
        invoice.setShipping(shipping);
        invoice.setGrandTotal(grand);
        invoice.setDiscountTotal(discount);
        refreshUI();
    }

    public InvoiceViewModel getInvoiceViewModel() {
        return currentInvoice;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public LocalDate getFromDate() { return fromDate; }
    public LocalDate getToDate() { return toDate; }
    public String getFilterOrderId() { return filterOrderId; }
    public String getFilterCustomer() { return filterCustomer; }
    public OrderStatus getFilterStatus() { return filterStatus; }

    public void addPropertyChangeListener(PropertyChangeListener listener) {
        pcs.addPropertyChangeListener(listener);
    }

    public void removePropertyChangeListener(PropertyChangeListener listener) {
        pcs.removePropertyChangeListener(listener);
    }

    public void refreshUI() {
        pcs.firePropertyChange("invoice", null, currentInvoice);
        pcs.firePropertyChange("errorMessage", null, errorMessage);
    }

    public interface OrdersRepo {
        Optional<Order> getOrderById(String orderId);
    }

    public interface FillEntity {
        InvoiceViewModel mapOrderToInvoiceViewModel(Order order);
    }

    public static class Order {
        private String id;
        private LocalDate date;
        private Customer customer;
        private List<OrderItem> items;
        private BigDecimal shipping;
        private BigDecimal discount;

        public String getId() { return id; }
        public void setId(String id) { this.id = id; }
        public LocalDate getDate() { return date; }
        public void setDate(LocalDate date) { this.date = date; }
        public Customer getCustomer() { return customer; }
        public void setCustomer(Customer customer) { this.customer = customer; }
        public List<OrderItem> getItems() { return items; }
        public void setItems(List<OrderItem> items) { this.items = items; }
        public BigDecimal getShipping() { return shipping; }
        public void setShipping(BigDecimal shipping) { this.shipping = shipping; }
        public BigDecimal getDiscount() { return discount; }
        public void setDiscount(BigDecimal discount) { this.discount = discount; }
    }

    public static class OrderItem {
        private String productName;
        private BigDecimal unitPrice;
        private int quantity;
        private BigDecimal tax;

        public String getProductName() { return productName; }
        public void setProductName(String productName) { this.productName = productName; }
        public BigDecimal getUnitPrice() { return unitPrice; }
        public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
        public int getQuantity() { return quantity; }
        public void setQuantity(int quantity) { this.quantity = quantity; }
        public BigDecimal getTax() { return tax; }
        public void setTax(BigDecimal tax) { this.tax = tax; }
    }

    public static class Customer {
        private String firstName;
        private String lastName;
        private Address address;
        private String email;

        public String getFirstName() { return firstName; }
        public void setFirstName(String firstName) { this.firstName = firstName; }
        public String getLastName() { return lastName; }
        public void setLastName(String lastName) { this.lastName = lastName; }
        public Address getAddress() { return address; }
        public void setAddress(Address address) { this.address = address; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
    }

    public static class Address {
        private String line1;
        private String city;
        private String state;
        private String zip;

        public String getLine1() { return line1; }
        public void setLine1(String line1) { this.line1 = line1; }
        public String getCity() { return city; }
        public void setCity(String city) { this.city = city; }
        public String getState() { return state; }
        public void setState(String state) { this.state = state; }
        public String getZip() { return zip; }
        public void setZip(String zip) { this.zip = zip; }
    }

    public static class InvoiceViewModel {
        private String orderId;
        private LocalDate date;
        private CustomerModel customer;
        private AddressModel billingAddress;
        private List<LineItemModel> lineItems = new ArrayList<>();
        private BigDecimal subtotal;
        private BigDecimal taxTotal;
        private BigDecimal discountTotal;
        private BigDecimal shipping;
        private BigDecimal grandTotal;

        public String getOrderId() { return orderId; }
        public void setOrderId(String orderId) { this.orderId = orderId; }
        public LocalDate getDate() { return date; }
        public void setDate(LocalDate date) { this.date = date; }
        public CustomerModel getCustomer() { return customer; }
        public void setCustomer(CustomerModel customer) { this.customer = customer; }
        public AddressModel getBillingAddress() { return billingAddress; }
        public void setBillingAddress(AddressModel billingAddress) { this.billingAddress = billingAddress; }
        public List<LineItemModel> getLineItems() { return lineItems; }
        public void setLineItems(List<LineItemModel> lineItems) { this.lineItems = lineItems; }
        public BigDecimal getSubtotal() { return subtotal; }
        public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
        public BigDecimal getTaxTotal() { return taxTotal; }
        public void setTaxTotal(BigDecimal taxTotal) { this.taxTotal = taxTotal; }
        public BigDecimal getDiscountTotal() { return discountTotal; }
        public void setDiscountTotal(BigDecimal discountTotal) { this.discountTotal = discountTotal; }
        public BigDecimal getShipping() { return shipping; }
        public void setShipping(BigDecimal shipping) { this.shipping = shipping; }
        public BigDecimal getGrandTotal() { return grandTotal; }
        public void setGrandTotal(BigDecimal grandTotal) { this.grandTotal = grandTotal; }
    }

    public static class LineItemModel {
        private String productName;
        private BigDecimal unitPrice;
        private int quantity;
        private BigDecimal lineTotal;
        private BigDecimal lineTax;

        public String getProductName() { return productName; }
        public void setProductName(String productName) { this.productName = productName; }
        public BigDecimal getUnitPrice() { return unitPrice; }
        public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
        public int getQuantity() { return quantity; }
        public void setQuantity(int quantity) { this.quantity = quantity; }
        public BigDecimal getLineTotal() { return lineTotal; }
        public void setLineTotal(BigDecimal lineTotal) { this.lineTotal = lineTotal; }
        public BigDecimal getLineTax() { return lineTax; }
        public void setLineTax(BigDecimal lineTax) { this.lineTax = lineTax; }
    }

    public static class CustomerModel {
        private String fullName;
        private String email;

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
    }

    public static class AddressModel {
        private String line1;
        private String city;
        private String state;
        private String zip;

        public String getLine1() { return line1; }
        public void setLine1(String line1) { this.line1 = line1; }
        public String getCity() { return city; }
        public void setCity(String city) { this.city = city; }
        public String getState() { return state; }
        public void setState(String state) { this.state = state; }
        public String getZip() { return zip; }
        public void setZip(String zip) { this.zip = zip; }
    }

    public enum OrderStatus {
        ALL, PENDING, PROCESSING, SHIPPED, COMPLETED, CANCELLED
    }

    public static class DefaultFillEntity implements FillEntity {
        @Override
        public InvoiceViewModel mapOrderToInvoiceViewModel(Order order) {
            if (order == null) return null;
            InvoiceViewModel vm = new InvoiceViewModel();
            vm.setOrderId(order.getId());
            vm.setDate(order.getDate());

            CustomerModel cm = new CustomerModel();
            if (order.getCustomer() != null) {
                Customer c = order.getCustomer();
                StringBuilder fullName = new StringBuilder();
                if (c.getFirstName() != null) fullName.append(c.getFirstName());
                if (c.getLastName() != null) {
                    if (fullName.length() > 0) fullName.append(" ");
                    fullName.append(c.getLastName());
                }
                cm.setFullName(fullName.toString());
                cm.setEmail(c.getEmail());

                Address a = c.getAddress();
                if (a != null) {
                    AddressModel am = new AddressModel();
                    am.setLine1(a.getLine1());
                    am.setCity(a.getCity());
                    am.setState(a.getState());
                    am.setZip(a.getZip());
                    vm.setBillingAddress(am);
                }
            }
            vm.setCustomer(cm);

            List<LineItemModel> lines = new ArrayList<>();
            BigDecimal subtotal = BigDecimal.ZERO;
            if (order.getItems() != null) {
                for (OrderItem oi : order.getItems()) {
                    LineItemModel line = new LineItemModel();
                    line.setProductName(oi.getProductName());
                    line.setUnitPrice(oi.getUnitPrice() != null ? oi.getUnitPrice() : BigDecimal.ZERO);
                    line.setQuantity(oi.getQuantity());
                    BigDecimal lineTotal = line.getUnitPrice().multiply(new BigDecimal(line.getQuantity()));
                    line.setLineTotal(lineTotal);
                    line.setLineTax(oi.getTax() != null ? oi.getTax() : BigDecimal.ZERO);
                    subtotal = subtotal.add(lineTotal);
                    lines.add(line);
                }
            }
            vm.setLineItems(lines);
            BigDecimal shipping = order.getShipping() != null ? order.getShipping() : BigDecimal.ZERO;
            vm.setShipping(shipping);
            vm.setDiscountTotal(order.getDiscount() != null ? order.getDiscount() : BigDecimal.ZERO);
            vm.setSubtotal(subtotal);
            BigDecimal taxTotal = BigDecimal.ZERO;
            for (LineItemModel l : lines) {
                if (l.getLineTax() != null) taxTotal = taxTotal.add(l.getLineTax());
            }
            vm.setTaxTotal(taxTotal);
            BigDecimal grand = subtotal.add(taxTotal).add(shipping).subtract(vm.getDiscountTotal() != null ? vm.getDiscountTotal() : BigDecimal.ZERO);
            vm.setGrandTotal(grand);
            return vm;
        }
    }

    private static class Resources {
        private static final ResourceBundle bundle = ResourceBundle.getBundle("Resources", Locale.getDefault());
        public static String get(String key) {
            try {
                return bundle.getString(key);
            } catch (Exception e) {
                return key;
            }
        }
    }
}