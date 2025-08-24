package com.company.expenses.ui.kpi;

import java.awt.*;
import java.awt.geom.RoundRectangle2D;
import java.text.NumberFormat;
import java.util.Locale;
import java.util.ResourceBundle;
import java.util.Objects;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;
import javax.swing.*;
import javax.swing.border.EmptyBorder;
import javax.swing.BoxLayout;
import javax.swing.SwingConstants;
import javax.swing.event.ComponentAdapter;
import javax.swing.event.ComponentEvent;
import javax.accessibility.AccessibleContext;
import javax.accessibility.AccessibleRole;

public class KpiCardView extends JPanel {

    public enum FormatHint {
        NONE,
        NUMBER,
        CURRENCY
    }

    public interface ThemeProvider {
        Color getCardBackground();
        Color getCardBorder();
        Color getTitleColor();
        Color getValueColor();
        Font getTitleFont();
        Font getValueFont();
        int getCornerRadius();
    }

    private String titleKey;
    private String explicitTitle;
    private String currentTitle;

    private JLabel titleLabel;
    private JLabel valueLabel;
    private JPanel contentPanel;

    private ThemeProvider theme;
    private FormatHint formatHint;

    private static final Map<String, String> TRANSLATION_CACHE = new ConcurrentHashMap<>();

    private transient AccessibleContext accessibleContext;

    public KpiCardView(String titleKey, ThemeProvider theme) {
        this.titleKey = titleKey;
        this.theme = Objects.requireNonNull(theme, "ThemeProvider is required");
        this.formatHint = FormatHint.NONE;
        initUI();
        refreshLocalizedTitle();
        updateTypography();
        updateAccessibleName();
        addComponentListener(new ComponentAdapter() {
            @Override
            public void componentResized(ComponentEvent e) {
                updateTypography();
            }
        });
    }

    private void initUI() {
        setOpaque(false);
        setLayout(new BorderLayout());
        setBorder(new EmptyBorder(12, 12, 12, 12));

        titleLabel = new JLabel();
        titleLabel.setForeground(theme.getTitleColor());
        titleLabel.setFont(theme.getTitleFont());

        valueLabel = new JLabel("", SwingConstants.LEFT);
        valueLabel.setForeground(theme.getValueColor());
        valueLabel.setFont(theme.getValueFont());

        contentPanel = new JPanel();
        contentPanel.setOpaque(false);
        contentPanel.setLayout(new BoxLayout(contentPanel, BoxLayout.Y_AXIS));
        contentPanel.add(Box.createVerticalStrut(8));
        contentPanel.add(titleLabel);
        contentPanel.add(Box.createVerticalStrut(6));
        contentPanel.add(valueLabel);
        contentPanel.add(Box.createVerticalStrut(8));

        add(contentPanel, BorderLayout.CENTER);

        // Accessibility hints for tiles
        titleLabel.getAccessibleContext().setAccessibleName("KPI Title");
        valueLabel.getAccessibleContext().setAccessibleName("KPI Value");
    }

    public void setTitleKey(String key) {
        this.titleKey = key;
        this.explicitTitle = null;
        refreshLocalizedTitle();
        updateTitleLabel();
        updateAccessibleName();
    }

    public String getTitleKey() {
        return titleKey;
    }

    public void setTitle(String title) {
        this.explicitTitle = title;
        updateTitleLabel();
        updateAccessibleName();
    }

    public String getTitle() {
        return currentTitle;
    }

    public void setValue(String value) {
        String formatted = formatValue(value);
        valueLabel.setText(formatted);
        valueLabel.getAccessibleContext().setAccessibleName((currentTitle != null ? currentTitle : getLocalizedTitle(titleKey)) + " value");
        valueLabel.getAccessibleContext().setAccessibleDescription("Value for " + (currentTitle != null ? currentTitle : getLocalizedTitle(titleKey)));
    }

    public void setFormatHint(FormatHint hint) {
        this.formatHint = hint;
    }

    public void setThemeProvider(ThemeProvider theme) {
        this.theme = Objects.requireNonNull(theme);
        updateUIFromTheme();
        repaint();
    }

    private void updateUIFromTheme() {
        titleLabel.setForeground(theme.getTitleColor());
        titleLabel.setFont(theme.getTitleFont());
        valueLabel.setForeground(theme.getValueColor());
        valueLabel.setFont(theme.getValueFont());
        revalidate();
        repaint();
    }

    private String formatValue(String raw) {
        if (raw == null) return "";
        try {
            double d = Double.parseDouble(raw);
            Locale locale = Locale.getDefault();
            NumberFormat nf;
            if (formatHint == FormatHint.CURRENCY) {
                nf = NumberFormat.getCurrencyInstance(locale);
            } else {
                nf = NumberFormat.getNumberInstance(locale);
                nf.setGroupingUsed(true);
            }
            return nf.format(d);
        } catch (Exception e) {
            return raw;
        }
    }

    private String localizeTitle(String key) {
        Locale locale = Locale.getDefault();
        String localeKey = key + "|" + locale.toString();
        String cached = TRANSLATION_CACHE.get(localeKey);
        if (cached != null) return cached;

        String result = key;
        try {
            ResourceBundle bundle = ResourceBundle.getBundle("KpiStrings", locale);
            result = bundle.getString(key);
        } catch (Exception e1) {
            try {
                ResourceBundle eng = ResourceBundle.getBundle("KpiStrings", Locale.ENGLISH);
                result = eng.getString(key);
            } catch (Exception e2) {
                result = key;
            }
        }
        TRANSLATION_CACHE.put(localeKey, result);
        return result;
    }

    private void refreshLocalizedTitle() {
        if (explicitTitle != null) {
            currentTitle = explicitTitle;
        } else {
            currentTitle = localizeTitle(titleKey);
        }
    }

    private void refreshCurrentTitle() {
        if (explicitTitle != null) {
            currentTitle = explicitTitle;
        } else {
            currentTitle = localizeTitle(titleKey);
        }
    }

    private void updateTitleLabel() {
        refreshCurrentTitle();
        titleLabel.setText(currentTitle);
    }

    private void updateAccessibleName() {
        String displayTitle = (explicitTitle != null) ? explicitTitle : localizeTitle(titleKey);
        currentTitle = displayTitle;
        this.getAccessibleContext().setAccessibleName(displayTitle + " KPI");
        this.getAccessibleContext().setAccessibleDescription("KPI tile showing " + displayTitle + " and its value");
        if (valueLabel != null) {
            valueLabel.getAccessibleContext().setAccessibleName(displayTitle + " value");
            valueLabel.getAccessibleContext().setAccessibleDescription("Value for " + displayTitle);
        }
    }

    public void onLocaleChanged() {
        if (explicitTitle == null) {
            // Re-resolve localized title on locale change
            refreshLocalizedTitle();
            updateTitleLabel();
            updateAccessibleName();
        } else {
            // Even with explicit title, ensure accessibility reflects current explicit title
            updateAccessibleName();
        }
    }

    private void updateTypography() {
        int w = getWidth();
        float scale = Math.max(0.9f, Math.min(1.4f, w / 320f));
        Font titleFont = theme.getTitleFont().deriveFont(theme.getTitleFont().getStyle(),
                theme.getTitleFont().getSize2D() * scale * 0.9f);
        Font valueFont = theme.getValueFont().deriveFont(theme.getValueFont().getStyle(),
                theme.getValueFont().getSize2D() * scale * 1.0f);
        titleLabel.setFont(titleFont);
        valueLabel.setFont(valueFont);
        revalidate();
        repaint();
    }

    @Override
    protected void paintComponent(Graphics g) {
        super.paintComponent(g);
        Graphics2D g2 = (Graphics2D) g.create();
        int w = getWidth();
        int h = getHeight();
        int r = theme != null ? theme.getCornerRadius() : 12;

        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setColor(theme != null ? theme.getCardBackground() : new Color(245, 245, 245));
        RoundRectangle2D.Float rr = new RoundRectangle2D.Float(0, 0, w, h, r, r);
        g2.fill(rr);

        g2.setColor(theme != null ? theme.getCardBorder() : new Color(210, 210, 210));
        g2.draw(rr);

        g2.dispose();
    }

    @Override
    protected AccessibleContext getAccessibleContext() {
        if (accessibleContext == null) {
            accessibleContext = new KpiCardAccessibleContext();
        }
        return accessibleContext;
    }

    private class KpiCardAccessibleContext extends javax.accessibility.AccessibleContext {
        @Override
        public String getAccessibleName() {
            String displayTitle = (explicitTitle != null) ? explicitTitle : localizeTitle(titleKey);
            return displayTitle + " KPI";
        }

        @Override
        public String getAccessibleDescription() {
            String displayTitle = (explicitTitle != null) ? explicitTitle : localizeTitle(titleKey);
            return "KPI tile showing " + displayTitle + " and its value";
        }

        @Override
        public javax.accessibility.AccessibleRole getAccessibleRole() {
            return AccessibleRole.PANEL;
        }
    }
}