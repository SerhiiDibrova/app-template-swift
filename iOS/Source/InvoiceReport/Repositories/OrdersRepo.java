package ios.invoicereport.repositories;

import java.util.List;

public interface OrdersRepo {
    Order getOrderById(String orderId);
    List<OrderItem> getItemsForOrder(String orderId);
}
---

package ios.invoicereport.repositories;

public class Order {
    private final String id;
    private final String customerName;
    private final String status;

    public Order(String id, String customerName, String status) {
        this.id = id;
        this.customerName = customerName;
        this.status = status;
    }

    public String getId() { return id; }
    public String getCustomerName() { return customerName; }
    public String getStatus() { return status; }
}
---

package ios.invoicereport.repositories;

public class OrderItem {
    private final String id;
    private final String orderId;
    private final String name;
    private final int quantity;
    private final double price;

    public OrderItem(String id, String orderId, String name, int quantity, double price) {
        this.id = id;
        this.orderId = orderId;
        this.name = name;
        this.quantity = quantity;
        this.price = price;
    }

    public String getId() { return id; }
    public String getOrderId() { return orderId; }
    public String getName() { return name; }
    public int getQuantity() { return quantity; }
    public double getPrice() { return price; }
}
---

package ios.invoicereport.repositories;

import java.util.*;

public class MockOrdersRepo implements OrdersRepo {

    private final Map<String, Order> orders = new HashMap<>();
    private final Map<String, List<OrderItem>> items = new HashMap<>();

    public MockOrdersRepo() {
        Order o1 = new Order("ORD-1001", "Acme Corp", "OPEN");
        Order o2 = new Order("ORD-1002", "Globex LLC", "COMPLETED");

        orders.put(o1.getId(), o1);
        orders.put(o2.getId(), o2);

        items.put(o1.getId(), Arrays.asList(
            new OrderItem("ITEM-1", o1.getId(), "Widget A", 2, 19.99),
            new OrderItem("ITEM-2", o1.getId(), "Widget B", 1, 29.99)
        ));

        items.put(o2.getId(), Arrays.asList(
            new OrderItem("ITEM-3", o2.getId(), "Widget C", 3, 9.99)
        ));
    }

    @Override
    public Order getOrderById(String orderId) {
        return orders.get(orderId);
    }

    @Override
    public List<OrderItem> getItemsForOrder(String orderId) {
        List<OrderItem> list = items.get(orderId);
        return list != null ? java.util.Collections.unmodifiableList(list) : java.util.Collections.unmodifiableList(new ArrayList<>());
    }
}