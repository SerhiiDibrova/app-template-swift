package ios.source.formsetting.views;

import javax.swing.*;
import javax.swing.border.EmptyBorder;
import java.awt.*;

public class FormSettingInputRowView extends JPanel {
    public final JLabel label;
    public final JTextField textField;

    public FormSettingInputRowView(String labelText, String placeholder, boolean isPassword) {
        super(new GridBagLayout());

        label = new JLabel(labelText);
        textField = isPassword ? new PlaceholderPasswordField() : new PlaceholderTextField();

        // Styling to match Windows enterprise design language
        Font uiFont = new Font("Segoe UI", Font.PLAIN, 12);
        label.setFont(uiFont);
        textField.setFont(uiFont);

        // Accessibility
        label.setLabelFor(textField);
        label.getAccessibleContext().setAccessibleName(labelText);
        textField.getAccessibleContext().setAccessibleName(isPassword ? "Password input" : labelText);

        // Placeholder
        if (placeholder != null) {
            if (textField instanceof PlaceholderTextField) {
                ((PlaceholderTextField) textField).setPlaceholder(placeholder);
            } else if (textField instanceof PlaceholderPasswordField) {
                ((PlaceholderPasswordField) textField).setPlaceholder(placeholder);
            }
        }

        // Layout and padding
        setBorder(new EmptyBorder(8, 12, 8, 12));
        GridBagConstraints gbc = new GridBagConstraints();

        gbc.gridx = 0;
        gbc.gridy = 0;
        gbc.insets = new Insets(0, 0, 0, 8);
        gbc.anchor = GridBagConstraints.LINE_END;
        gbc.weightx = 0;
        add(label, gbc);

        gbc.gridx = 1;
        gbc.gridy = 0;
        gbc.insets = new Insets(0, 0, 0, 0);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.weightx = 1.0;
        add(textField, gbc);

        // Focus order
        label.setFocusable(false);
        textField.setFocusable(true);
    }

    public void setLabelText(String text) {
        label.setText(text);
        label.getAccessibleContext().setAccessibleName(text);
        label.setLabelFor(textField);
    }

    public void setPlaceholder(String placeholder) {
        if (textField instanceof PlaceholderTextField) {
            ((PlaceholderTextField) textField).setPlaceholder(placeholder);
        } else if (textField instanceof PlaceholderPasswordField) {
            ((PlaceholderPasswordField) textField).setPlaceholder(placeholder);
        }
    }

    static class PlaceholderTextField extends JTextField {
        private String placeholder;

        public PlaceholderTextField() {
            super();
        }

        public PlaceholderTextField(int cols) {
            super(cols);
        }

        public void setPlaceholder(String placeholder) {
            this.placeholder = placeholder;
            repaint();
        }

        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);
            if (getText().length() == 0 && placeholder != null && !isFocusOwner()) {
                Graphics2D g2 = (Graphics2D) g.create();
                g2.setColor(Color.GRAY);
                Insets insets = getInsets();
                FontMetrics fm = g2.getFontMetrics();
                int x = insets.left;
                int y = getHeight() / 2 + fm.getAscent() / 2 - 2;
                g2.drawString(placeholder, x, y);
                g2.dispose();
            }
        }
    }

    static class PlaceholderPasswordField extends JPasswordField {
        private String placeholder;

        public PlaceholderPasswordField() {
            super();
        }

        public void setPlaceholder(String placeholder) {
            this.placeholder = placeholder;
            repaint();
        }

        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);
            if (getPassword().length == 0 && placeholder != null && !isFocusOwner()) {
                Graphics2D g2 = (Graphics2D) g.create();
                g2.setColor(Color.GRAY);
                FontMetrics fm = g2.getFontMetrics();
                Insets insets = getInsets();
                int x = insets.left;
                int y = getHeight() / 2 + fm.getAscent() / 2 - 2;
                g2.drawString(placeholder, x, y);
                g2.dispose();
            }
        }
    }
}