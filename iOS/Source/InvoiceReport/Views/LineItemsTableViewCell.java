package com.company.invoice.ui;

import javax.swing.*;
import javax.swing.border.EmptyBorder;
import java.awt.*;
import java.text.NumberFormat;
import java.util.Locale;

public class LineItemsTableViewCell extends JPanel {
    private final JLabel itemCodeLabel;
    private final JTextArea descriptionArea;
    private final JScrollPane descriptionScroll;
    private final JLabel unitPriceLabel;
    private final JLabel quantityLabel;
    private final JLabel taxRateLabel;
    private final JLabel lineTotalLabel;

    private final NumberFormat currencyFormat;
    private final NumberFormat percentFormat;

    public LineItemsTableViewCell() {
        super(new GridBagLayout());
        setBorder(new EmptyBorder(4, 4, 4, 4));

        currencyFormat = NumberFormat.getCurrencyInstance();
        percentFormat = NumberFormat.getPercentInstance();
        percentFormat.setMinimumFractionDigits(0);
        percentFormat.setMaximumFractionDigits(2);

        Font font = new Font("Arial", Font.PLAIN, 12);
        Color textColor = new Color(0x1B1B1B);

        itemCodeLabel = new JLabel();
        itemCodeLabel.setFont(font);
        itemCodeLabel.setForeground(textColor);
        itemCodeLabel.setHorizontalAlignment(JLabel.LEFT);
        itemCodeLabel.setPreferredSize(new Dimension(90, 40));
        itemCodeLabel.getAccessibleContext().setAccessibleName("Item code");

        descriptionArea = new JTextArea();
        descriptionArea.setFont(font);
        descriptionArea.setForeground(textColor);
        descriptionArea.setLineWrap(true);
        descriptionArea.setWrapStyleWord(true);
        descriptionArea.setEditable(false);
        descriptionArea.setFocusable(false);
        descriptionArea.setOpaque(false);
        descriptionArea.setRows(2);
        descriptionScroll = new JScrollPane(descriptionArea,
                JScrollPane.VERTICAL_SCROLLBAR_AS_NEEDED,
                JScrollPane.HORIZONTAL_SCROLLBAR_NEVER);
        descriptionScroll.setBorder(BorderFactory.createEmptyBorder());
        descriptionScroll.setViewportBorder(BorderFactory.createEmptyBorder());
        descriptionScroll.setPreferredSize(new Dimension(260, 60));

        unitPriceLabel = new JLabel();
        unitPriceLabel.setFont(font);
        unitPriceLabel.setForeground(textColor);
        unitPriceLabel.setHorizontalAlignment(SwingConstants.RIGHT);
        unitPriceLabel.setPreferredSize(new Dimension(90, 40));
        unitPriceLabel.getAccessibleContext().setAccessibleName("Unit price");

        quantityLabel = new JLabel();
        quantityLabel.setFont(font);
        quantityLabel.setForeground(textColor);
        quantityLabel.setHorizontalAlignment(SwingConstants.RIGHT);
        quantityLabel.setPreferredSize(new Dimension(70, 40));
        quantityLabel.getAccessibleContext().setAccessibleName("Quantity");

        taxRateLabel = new JLabel();
        taxRateLabel.setFont(font);
        taxRateLabel.setForeground(textColor);
        taxRateLabel.setHorizontalAlignment(SwingConstants.RIGHT);
        taxRateLabel.setPreferredSize(new Dimension(70, 40));
        taxRateLabel.getAccessibleContext().setAccessibleName("Tax rate");

        lineTotalLabel = new JLabel();
        lineTotalLabel.setFont(font);
        lineTotalLabel.setForeground(textColor);
        lineTotalLabel.setHorizontalAlignment(SwingConstants.RIGHT);
        lineTotalLabel.setPreferredSize(new Dimension(90, 40));
        lineTotalLabel.getAccessibleContext().setAccessibleName("Line total");

        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(4, 8, 4, 8);
        gbc.gridy = 0;

        gbc.gridx = 0;
        gbc.anchor = GridBagConstraints.NORTHWEST;
        gbc.fill = GridBagConstraints.HORIZONTAL;
        add(itemCodeLabel, gbc);

        gbc.gridx = 1;
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.weightx = 1.0;
        add(descriptionScroll, gbc);

        gbc.gridx = 2;
        gbc.weightx = 0.0;
        add(unitPriceLabel, gbc);

        gbc.gridx = 3;
        add(quantityLabel, gbc);

        gbc.gridx = 4;
        add(taxRateLabel, gbc);

        gbc.gridx = 5;
        add(lineTotalLabel, gbc);

        setFocusable(true);
        setAccessibleName("Line item row");
        itemCodeLabel.getAccessibleContext().setAccessibleName("Item code label");
        descriptionArea.getAccessibleContext().setAccessibleName("Description area");
        descriptionArea.setBorder(BorderFactory.createEmptyBorder());
        descriptionScroll.getAccessibleContext().setAccessibleName("Description scrollable area");
        descriptionScroll.setFocusable(false);
    }

    public void configure(LineItemModel item) {
        if (item == null) {
            return;
        }
        itemCodeLabel.setText(item.getItemCode());
        String desc = item.getDescription();
        applyEllipsizedDescription(desc != null ? desc : "");
        unitPriceLabel.setText(currencyFormat.format(item.getUnitPrice()));
        quantityLabel.setText(String.valueOf(item.getQuantity()));
        taxRateLabel.setText(percentFormat.format(item.getTaxRate()));
        lineTotalLabel.setText(currencyFormat.format(item.getLineTotal()));

        setAccessibleName("Line item row: " + itemCodeLabel.getText());
    }

    public void configureWith(LineItemModel item) {
        configure(item);
    }

    private void applyEllipsizedDescription(String text) {
        descriptionArea.setText(text);
        descriptionArea.setCaretPosition(0);
        descriptionArea.revalidate();
        descriptionArea.repaint();

        int maxLines = 2;
        // Layout-aware ellipsis based on actual rendered lines
        if (descriptionArea.getLineCount() <= maxLines) {
            return;
        }

        String t = text;
        while (descriptionArea.getLineCount() > maxLines && t.length() > 0) {
            int lastSpace = t.lastIndexOf(' ');
            if (lastSpace <= 0) {
                t = t.substring(0, Math.max(0, t.length() - 1));
            } else {
                t = t.substring(0, lastSpace).trim();
            }
            descriptionArea.setText(t + "...");
            descriptionArea.revalidate();
            descriptionArea.repaint();
        }
    }

    static class LineItemModel {
        private final String itemCode;
        private final String description;
        private final double unitPrice;
        private final int quantity;
        private final double taxRate;
        private final double lineTotal;

        public LineItemModel(String itemCode, String description, double unitPrice,
                             int quantity, double taxRate, double lineTotal) {
            this.itemCode = itemCode;
            this.description = description;
            this.unitPrice = unitPrice;
            this.quantity = quantity;
            this.taxRate = taxRate;
            this.lineTotal = lineTotal;
        }

        public String getItemCode() {
            return itemCode;
        }

        public String getDescription() {
            return description;
        }

        public double getUnitPrice() {
            return unitPrice;
        }

        public int getQuantity() {
            return quantity;
        }

        public double getTaxRate() {
            return taxRate;
        }

        public double getLineTotal() {
            return lineTotal;
        }
    }
}