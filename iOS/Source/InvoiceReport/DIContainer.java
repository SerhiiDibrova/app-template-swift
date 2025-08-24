package com.mycompany.invoiceReport;

import java.util.List;
import java.util.Arrays;
import java.util.ArrayList;
import java.util.Collections;

public class DIContainer {
    private OrdersRepo ordersRepo;
    private FillEntity mapper;
    private InvoiceReportViewModel viewModel;

    public DIContainer() {
        this(new MockOrdersRepo(), new FillEntityImpl());
    }

    public DIContainer(OrdersRepo repo, FillEntity mapper) {
        if (repo == null) {
            repo = new MockOrdersRepo();
        }
        if (mapper == null) {
            mapper = new FillEntityImpl();
        }
        this.ordersRepo = repo;
        this.mapper = mapper;
        recreateViewModel();
    }

    public InvoiceReportViewModel getInvoiceReportViewModel() {
        return viewModel;
    }

    public void setOrdersRepo(OrdersRepo repo) {
        this.ordersRepo = (repo != null) ? repo : new MockOrdersRepo();
        recreateViewModel();
    }

    public void setMapper(FillEntity mapper) {
        this.mapper = (mapper != null) ? mapper : new FillEntityImpl();
        recreateViewModel();
    }

    private void recreateViewModel() {
        try {
            this.viewModel = new InvoiceReportViewModel(this.ordersRepo, this.mapper);
        } catch (Exception e) {
            throw new IllegalStateException("Failed to initialize InvoiceReportViewModel with provided dependencies.", e);
        }
    }
}

interface OrdersRepo {
    List<Order> fetchAllOrders();
}

interface FillEntity {
    InvoiceReportItem map(Order order);
}

class MockOrdersRepo implements OrdersRepo {
    public List<Order> fetchAllOrders() {
        return Arrays.asList(
            new Order(1, "Alice", 120.50, "2024-01-01"),
            new Order(2, "Bob", 75.00, "2024-01-02"),
            new Order(3, "Charlie", 200.99, "2024-01-03")
        );
    }
}

class FillEntityImpl implements FillEntity {
    public InvoiceReportItem map(Order order) {
        return new InvoiceReportItem(order.id, order.customerName, order.amount, order.date);
    }
}

class InvoiceReportViewModel {
    private final OrdersRepo repo;
    private final FillEntity mapper;

    public InvoiceReportViewModel(OrdersRepo repo, FillEntity mapper) {
        if (repo == null || mapper == null) {
            throw new IllegalArgumentException("Dependencies cannot be null");
        }
        this.repo = repo;
        this.mapper = mapper;
    }

    public List<InvoiceReportItem> getInvoiceReportItems() {
        try {
            List<Order> orders = repo.fetchAllOrders();
            List<InvoiceReportItem> items = new ArrayList<>();
            if (orders != null) {
                for (Order o : orders) {
                    items.add(mapper.map(o));
                }
            }
            return items;
        } catch (Exception e) {
            return Collections.emptyList();
        }
    }
}

class Order {
    public int id;
    public String customerName;
    public double amount;
    public String date;

    public Order(int id, String customerName, double amount, String date) {
        this.id = id;
        this.customerName = customerName;
        this.amount = amount;
        this.date = date;
    }
}

class InvoiceReportItem {
    public int id;
    public String customerName;
    public double amount;
    public String date;

    public InvoiceReportItem(int id, String customerName, double amount, String date) {
        this.id = id;
        this.customerName = customerName;
        this.amount = amount;
        this.date = date;
    }
}