package ios.source.invoicereport.repositories;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

import ios.source.invoicereport.domain.Order;
import ios.source.invoicereport.domain.OrderItem;
import ios.source.invoicereport.domain.Customer;
import ios.source.invoicereport.domain.Address;
import ios.source.invoicereport.ui.InvoiceViewModel;
import ios.source.invoicereport.ui.LineItemModel;
import ios.source.invoicereport.ui.CustomerModel;
import ios.source.invoicereport.ui.AddressModel;

public final class FillEntity {

    private FillEntity() {
    }

    public static InvoiceViewModel mapOrderToInvoiceViewModel(Order order) {
        if (order == null) {
            return null;
        }

        InvoiceViewModel invoice = new InvoiceViewModel();
        invoice.setInvoiceNumber(order.getInvoiceNumber());
        invoice.setInvoiceDate(order.getInvoiceDate());
        invoice.setDueDate(order.getDueDate());
        invoice.setTerms(order.getTerms());
        invoice.setStatus(order.getStatus());

        CustomerModel customerModel = mapCustomerToCustomerModel(order.getCustomer());
        invoice.setCustomer(customerModel);

        AddressModel billToAddress = mapAddress(order.getCustomer() != null ? order.getCustomer().getAddress() : null);
        invoice.setBillToAddress(billToAddress);

        List<OrderItem> items = order.getItems();
        List<LineItemModel> lineItems = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;
        BigDecimal taxTotal = BigDecimal.ZERO;

        if (items != null) {
            for (OrderItem item : items) {
                LineItemModel line = mapOrderItemToLineItemModel(item);
                if (line != null) {
                    lineItems.add(line);
                    BigDecimal lineTotal = line.getLineTotal();
                    BigDecimal lineTax = line.getLineTax();
                    if (lineTotal != null) {
                        subtotal = subtotal.add(lineTotal);
                    }
                    if (lineTax != null) {
                        taxTotal = taxTotal.add(lineTax);
                    }
                }
            }
        }

        invoice.setItems(lineItems);

        BigDecimal discountTotal = order.getDiscountTotal() != null ? order.getDiscountTotal() : BigDecimal.ZERO;
        BigDecimal shipping = order.getShipping() != null ? order.getShipping() : BigDecimal.ZERO;

        BigDecimal grandTotal = subtotal.add(taxTotal).subtract(discountTotal).add(shipping);

        invoice.setSubtotal(subtotal.setScale(2, RoundingMode.HALF_UP));
        invoice.setTaxTotal(taxTotal.setScale(2, RoundingMode.HALF_UP));
        invoice.setDiscountTotal(discountTotal.setScale(2, RoundingMode.HALF_UP));
        invoice.setShipping(shipping.setScale(2, RoundingMode.HALF_UP));
        invoice.setGrandTotal(grandTotal.setScale(2, RoundingMode.HALF_UP));

        return invoice;
    }

    public static LineItemModel mapOrderItemToLineItemModel(OrderItem item) {
        if (item == null) {
            return null;
        }

        LineItemModel line = new LineItemModel();

        line.setItemCode(item.getItemCode());
        line.setDescription(item.getDescription());

        BigDecimal unitPrice = item.getUnitPrice() != null ? item.getUnitPrice() : BigDecimal.ZERO;
        Integer quantityObj = item.getQuantity();
        int quantity = quantityObj != null ? quantityObj : 0;
        BigDecimal taxRate = item.getTaxRate() != null ? item.getTaxRate() : BigDecimal.ZERO;

        line.setUnitPrice(unitPrice);
        line.setQuantity(quantity);
        line.setTaxRate(taxRate);

        BigDecimal lineTotal = unitPrice.multiply(new BigDecimal(quantity));
        BigDecimal lineTax = lineTotal.multiply(taxRate);

        line.setLineTotal(lineTotal.setScale(2, RoundingMode.HALF_UP));
        line.setLineTax(lineTax.setScale(2, RoundingMode.HALF_UP));

        return line;
    }

    public static CustomerModel mapCustomerToCustomerModel(Customer customer) {
        if (customer == null) {
            return null;
        }

        CustomerModel model = new CustomerModel();
        model.setName(customer.getName());
        model.setEmail(customer.getEmail());
        model.setPhone(customer.getPhone());
        model.setAddress(mapAddress(customer.getAddress()));
        return model;
    }

    private static AddressModel mapAddress(Address address) {
        if (address == null) {
            return null;
        }

        AddressModel am = new AddressModel();
        am.setStreet(address.getStreet());
        am.setCity(address.getCity());
        am.setState(address.getState());
        am.setPostalCode(address.getPostalCode());
        am.setCountry(address.getCountry());
        return am;
    }
}