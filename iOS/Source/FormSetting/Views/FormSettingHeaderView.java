package com.company.ios.formsetting.views;

import javax.swing.*;
import javax.swing.BorderFactory;
import java.awt.*;
import java.awt.geom.RoundRectangle2D;
import java.util.ResourceBundle;

public class FormSettingHeaderView extends JPanel {
    private static final int CORNER_RADIUS = 12;
    private static final int LEFT_PANEL_WIDTH = 140;
    private static final int HEADER_HEIGHT = 56;

    private final JLabel titleLabel;
    private final JPanel leftPanel;

    public FormSettingHeaderView() {
        setOpaque(false);
        setLayout(new BoxLayout(this, BoxLayout.X_AXIS));

        setName("FormSettingHeader");
        setAccessibleName("Form Setting Header");

        leftPanel = new JPanel(new BorderLayout());
        leftPanel.setOpaque(false);
        leftPanel.setPreferredSize(new Dimension(LEFT_PANEL_WIDTH, HEADER_HEIGHT));
        leftPanel.setBorder(BorderFactory.createMatteBorder(0, 0, 0, 1, new Color(192, 192, 192)));

        titleLabel = new JLabel("Setting");
        titleLabel.setFont(titleLabel.getFont().deriveFont(Font.BOLD, 16f));
        titleLabel.setBorder(BorderFactory.createEmptyBorder(0, 12, 0, 0));
        titleLabel.setHorizontalAlignment(SwingConstants.LEFT);
        titleLabel.setVerticalAlignment(SwingConstants.CENTER);
        titleLabel.getAccessibleContext().setAccessibleName("Setting Title");

        leftPanel.add(titleLabel, BorderLayout.CENTER);

        add(leftPanel);
        add(Box.createRigidArea(new Dimension(8, 0)));
        add(Box.createHorizontalGlue());

        getAccessibleContext().setAccessibleName("Form Setting Header");
        getAccessibleContext().setAccessibleDescription("Header region for the Form Setting screen");

        setTitleFromResourceKey("SETTING_TITLE");
    }

    public void setTitle(String text) {
        titleLabel.setText(text);
        revalidate();
        repaint();
    }

    public String getTitle() {
        return titleLabel.getText();
    }

    public void setTitleFont(Font font) {
        titleLabel.setFont(font);
        revalidate();
        repaint();
    }

    public void setTitleFromResourceKey(String key) {
        String value = resolveLocalizedString(key);
        if (value == null || value.isEmpty()) value = key;
        setTitle(value);
    }

    private String resolveLocalizedString(String key) {
        try {
            ResourceBundle rb = ResourceBundle.getBundle("FormSettingHeaderResources");
            if (rb.containsKey(key)) {
                return rb.getString(key);
            }
        } catch (Exception ignored) {
        }
        return key;
    }

    @Override
    public Dimension getPreferredSize() {
        return new Dimension(LEFT_PANEL_WIDTH + 400, HEADER_HEIGHT);
    }

    @Override
    protected void paintComponent(Graphics g) {
        super.paintComponent(g);
        int w = getWidth();
        int h = getHeight();

        Graphics2D g2 = (Graphics2D) g.create();
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);

        RoundRectangle2D.Float rr = new RoundRectangle2D.Float(0.5f, 0.5f, w - 1f, h - 1f, CORNER_RADIUS, CORNER_RADIUS);
        g2.setColor(Color.WHITE);
        g2.fill(rr);

        g2.setColor(new Color(192, 192, 192));
        g2.setStroke(new BasicStroke(1f));
        g2.draw(rr);

        g2.dispose();
    }
}