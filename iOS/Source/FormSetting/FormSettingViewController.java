package iOS.Source.FormSetting;

import javax.swing.*;
import javax.swing.border.LineBorder;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class FormSettingViewController extends JPanel implements ActionListener {

    private JButton btnBackupDB;
    private JButton btnDBRestore;

    private JTextField txtServer;
    private JTextField txtDatabase;
    private JTextField txtUsername;
    private JPasswordField txtPassword;

    private JLabel lblStatus;
    private JLabel lblPersent;
    private JProgressBar progressBar;

    private JLabel label7;
    private JLabel label5;
    private JLabel label4;
    private JLabel label2;
    private JLabel label1;
    private JLabel label8;

    private FormSettingListener formSettingListener;

    public FormSettingViewController() {
        initUI();
    }

    private void initUI() {
        // Overall layout: vertical stack
        this.setLayout(new BoxLayout(this, BoxLayout.Y_AXIS));
        this.setBackground(Color.WHITE);

        // Header panel (rounded white surface with silver border)
        RoundedPanel headerPanel = new RoundedPanel(20);
        headerPanel.setBackground(Color.WHITE);
        headerPanel.setBorder(new LineBorder(new Color(192, 192, 192), 1, true));
        headerPanel.setPreferredSize(new Dimension(0, 73)); // height ~73
        headerPanel.setLayout(new BorderLayout());

        // Left sub-panel with fixed size hosting title
        JPanel leftSubPanel = new JPanel();
        leftSubPanel.setOpaque(false);
        leftSubPanel.setPreferredSize(new Dimension(358, 73));
        leftSubPanel.setLayout(new FlowLayout(FlowLayout.LEFT, 10, 18));

        JLabel lblTitle = new JLabel(getLocalizedString("FORMSETTING_TITLE", "Setting"));
        lblTitle.setFont(new Font("Segoe UI", Font.BOLD, 22));
        leftSubPanel.add(lblTitle);

        // Spacer (22px) to the right of the left sub-panel
        JPanel spacerLeft = new JPanel();
        spacerLeft.setOpaque(false);
        spacerLeft.setPreferredSize(new Dimension(22, 1));

        headerPanel.add(leftSubPanel, BorderLayout.WEST);
        headerPanel.add(spacerLeft, BorderLayout.EAST);

        this.add(headerPanel);

        // Top separator beneath header (16px height)
        JPanel topSeparator = new JPanel();
        topSeparator.setBackground(new Color(230, 230, 230));
        topSeparator.setMaximumSize(new Dimension(Integer.MAX_VALUE, 16));
        topSeparator.setPreferredSize(new Dimension(0, 16));
        this.add(topSeparator);

        // Content area with edge panels (frame)
        JPanel contentPanel = new JPanel(new BorderLayout());
        contentPanel.setBackground(Color.WHITE);

        // Docked edge panels
        JPanel leftEdge = new JPanel();
        leftEdge.setPreferredSize(new Dimension(15, 0));
        contentPanel.add(leftEdge, BorderLayout.WEST);

        JPanel rightEdge = new JPanel();
        rightEdge.setPreferredSize(new Dimension(15, 0));
        contentPanel.add(rightEdge, BorderLayout.EAST);

        JPanel topEdge = new JPanel();
        topEdge.setPreferredSize(new Dimension(0, 16));
        contentPanel.add(topEdge, BorderLayout.NORTH);

        JPanel bottomEdge = new JPanel();
        bottomEdge.setPreferredSize(new Dimension(0, 16));
        contentPanel.add(bottomEdge, BorderLayout.SOUTH);

        // Main content area: white rounded surface inside contentPanel
        RoundedPanel mainWhitePanel = new RoundedPanel(16);
        mainWhitePanel.setBackground(Color.WHITE);
        mainWhitePanel.setBorder(new LineBorder(new Color(192, 192, 192), 1, true));
        mainWhitePanel.setLayout(new BorderLayout());

        // Bottom panel (57px) containing the action row
        JPanel bottomPanel = new JPanel(new BorderLayout());
        bottomPanel.setPreferredSize(new Dimension(0, 57));
        bottomPanel.setOpaque(false);
        mainWhitePanel.add(bottomPanel, BorderLayout.SOUTH);

        // Action row (five-column layout with two primary actions)
        JPanel actionRowContainer = new JPanel();
        actionRowContainer.setOpaque(false);
        actionRowContainer.setLayout(new GridBagLayout());
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(0, 0, 0, 0);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.gridy = 0;

        // 8px top spacer
        // We'll simulate top space by adding an empty panel in a dedicated row above buttons if needed.
        // For simplicity, place buttons in the second row, with a spacer above.

        // First spacer row
        gbc.gridx = 0;
        gbc.gridy = 0;
        gbc.weightx = 0.5;
        gbc.gridwidth = 5;
        actionRowContainer.add(Box.createVerticalStrut(8), gbc);

        // Inner row with two buttons in separate columns (col1 and col3)
        gbc.gridy = 1;
        gbc.weightx = 0;
        gbc.gridwidth = 1;
        gbc.insets = new Insets(0, 0, 0, 0);

        // Left spacer column (col0) - occupies 50% width
        JPanel leftFlexibleSpacer = new JPanel();
        leftFlexibleSpacer.setOpaque(false);
        gbc.gridx = 0;
        gbc.weightx = 0.5;
        actionRowContainer.add(leftFlexibleSpacer, gbc);

        // Left button panel (col1, width 225)
        JPanel leftButtonPanel = new JPanel(new BorderLayout());
        leftButtonPanel.setOpaque(false);
        btnBackupDB = createActionButton(
                getLocalizedString("FORMSETTING_BACKUP_BTN", "Backup DB"),
                "/FinalPoject.Resources/icons8_edit_image_480px_1.png",
                "/FinalPoject.Resources/icons8_edit_image_480px.png"
        );
        leftButtonPanel.add(btnBackupDB, BorderLayout.CENTER);
        leftButtonPanel.setPreferredSize(new Dimension(225, 40));
        gbc.gridx = 1;
        gbc.weightx = 0;
0;
        actionRowContainer.add(leftButtonPanel, gbc);

        // Spacer between buttons (col2)
        gbc.gridx = 2;
        gbc.weightx = 0;
        JPanel spacer12 = Box.createRigidArea(new Dimension(12, 0));
        actionRowContainer.add(spacer12, gbc);

        // Right button panel (col3, width 225)
        JPanel rightButtonPanel = new JPanel(new BorderLayout());
        rightButtonPanel.setOpaque(false);
        btnDBRestore = createActionButton(
                getLocalizedString("FORMSETTING_RESTORE_BTN", "DB Restore"),
                "/FinalPoject.Resources/icons8_edit_image_480px_1.png",
                "/FinalPoject.Resources/icons8_edit_image_480px.png"
        );
        rightButtonPanel.add(btnDBRestore, BorderLayout.CENTER);
        rightButtonPanel.setPreferredSize(new Dimension(225, 40));
        gbc.gridx = 3;
        gbc.weightx = 0;
        actionRowContainer.add(rightButtonPanel, gbc);

        // Right flexible spacer (col4)
        gbc.gridx = 4;
        gbc.weightx = 0.5;
        JPanel rightFlexibleSpacer = new JPanel();
        rightFlexibleSpacer.setOpaque(false);
        actionRowContainer.add(rightFlexibleSpacer, gbc);

        // Assemble action row
        bottomPanel.add(actionRowContainer, BorderLayout.CENTER);

        // Credentials/status area (center)
        JPanel credentialsPanel = new JPanel(new GridBagLayout());
        credentialsPanel.setOpaque(false);
        gbc = new GridBagConstraints();
        gbc.insets = new Insets(6, 8, 6, 8);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        // Guidance label
        label7 = new JLabel(getLocalizedString("FORMSETTING_GUIDANCE_1", "Please configure the server credentials below"));
        label7.setFont(new Font("Segoe UI", Font.PLAIN, 12));
        gbc.gridx = 0;
        gbc.gridy = 0;
        gbc.gridwidth = 4;
        credentialsPanel.add(label7, gbc);

        // Row 1: Server and Database
        label4 = new JLabel(getLocalizedString("FORMSETTING_LABEL_SERVER", "Server"));
        gbc.gridx = 0;
        gbc.gridy = 1;
        gbc.gridwidth = 1;
        credentialsPanel.add(label4, gbc);

        txtServer = new JTextField();
        txtServer.setPreferredSize(new Dimension(250, 24));
        gbc.gridx = 1;
        gbc.gridy = 1;
        gbc.gridwidth = 1;
        credentialsPanel.add(txtServer, gbc);

        label2 = new JLabel(getLocalizedString("FORMSETTING_LABEL_DATABASE", "Database"));
        gbc.gridx = 2;
        gbc.gridy = 1;
        gbc.gridwidth = 1;
        credentialsPanel.add(label2, gbc);

        txtDatabase = new JTextField();
        txtDatabase.setPreferredSize(new Dimension(250, 24));
        gbc.gridx = 3;
        gbc.gridy = 1;
        gbc.gridwidth = 1;
        credentialsPanel.add(txtDatabase, gbc);

        // Row 2: Username and Password
        label1 = new JLabel(getLocalizedString("FORMSETTING_LABEL_USERNAME", "Username"));
        gbc.gridx = 0;
        gbc.gridy = 2;
        gbc.gridwidth = 1;
        credentialsPanel.add(label1, gbc);

        txtUsername = new JTextField();
        txtUsername.setPreferredSize(new Dimension(250, 24));
        gbc.gridx = 1;
        gbc.gridy = 2;
        gbc.gridwidth = 1;
        credentialsPanel.add(txtUsername, gbc);

        label8 = new JLabel(getLocalizedString("FORMSETTING_LABEL_PASSWORD", "Password"));
        gbc.gridx = 2;
        gbc.gridy = 2;
        gbc.gridwidth = 1;
        credentialsPanel.add(label8, gbc);

        txtPassword = new JPasswordField();
        txtPassword.setPreferredSize(new Dimension(250, 24));
        gbc.gridx = 3;
        gbc.gridy = 2;
        gbc.gridwidth = 1;
        credentialsPanel.add(txtPassword, gbc);

        // Status indicators and progress bar
        lblStatus = new JLabel(getLocalizedString("FORMSETTING_STATUS_IDLE", "Idle"));
        gbc.gridx = 0;
        gbc.gridy = 3;
        gbc.gridwidth = 2;
        credentialsPanel.add(lblStatus, gbc);

        lblPersent = new JLabel("0%");
        gbc.gridx = 2;
        gbc.gridy = 3;
        gbc.gridwidth = 1;
        credentialsPanel.add(lblPersent, gbc);

        progressBar = new JProgressBar(0, 100);
        progressBar.setValue(0);
        progressBar.setStringPainted(true);
        gbc.gridx = 0;
        gbc.gridy = 4;
        gbc.gridwidth = 4;
        gbc.fill = GridBagConstraints.HORIZONTAL;
        credentialsPanel.add(progressBar, gbc);

        // Additional guidance label5
        label5 = new JLabel(getLocalizedString("FORMSETTING_GUIDANCE_2", "Status and progress will be shown here"));
        gbc.gridx = 0;
        gbc.gridy = 5;
        gbc.gridwidth = 4;
        credentialsPanel.add(label5, gbc);

        // Internal partitioning container to support layout
        JPanel internalPartition = new JPanel();
        internalPartition.setOpaque(false);
        internalPartition.setLayout(new BorderLayout());
        internalPartition.add(credentialsPanel, BorderLayout.CENTER);

        // Add internal partition to main content center
        mainWhitePanel.add(internalPartition, BorderLayout.CENTER);

        // Assemble content panel
        contentPanel.add(mainWhitePanel, BorderLayout.CENTER);

        this.add(contentPanel);

        // Wire up actions
        btnBackupDB.addActionListener(this);
        btnDBRestore.addActionListener(this);

        // Initialize idle state
        setIdleState();

        // Ensure a reasonable tab focus order
        setFocusTraversalPolicy(new FocusTraversalPolicy() {
            @Override
            public Component getComponentAfter(Container aContainer, Component aComponent) {
                if (aComponent == txtServer) return txtDatabase;
                if (aComponent == txtDatabase) return txtUsername;
                if (aComponent == txtUsername) return txtPassword;
                if (aComponent == txtPassword) return btnBackupDB;
                if (aComponent == btnBackupDB) return btnDBRestore;
                if (aComponent == btnDBRestore) return txtServer;
                return txtServer;
            }

            @Override
            public Component getComponentBefore(Container aContainer, Component aComponent) {
                if (aComponent == txtDatabase) return txtServer;
                if (aComponent == txtUsername) return txtDatabase;
                if (aComponent == txtPassword) return txtUsername;
                if (aComponent == btnBackupDB) return txtPassword;
                if (aComponent == btnDBRestore) return btnBackupDB;
                if (aComponent == txtServer) return btnDBRestore;
                return btnBackupDB;
            }

            @Override
            public Component getDefaultComponent(Container aContainer) {
                return txtServer;
            }

            @Override
            public Component getLastComponent(Container aContainer) {
                return btnDBRestore;
            }

            @Override
            public Component getFirstComponent(Container aContainer) {
                return txtServer;
            }
        });
    }

    private JButton createActionButton(String text, String defaultIconPath, String hoverIconPath) {
        JButton button = new JButton(text);
        // Visual styling
        button.setBackground(new Color(203, 255, 203)); // light green
        button.setForeground(new Color(5, 173, 27)); // green
        button.setFocusPainted(false);
        button.setFont(new Font("Segoe UI", Font.BOLD, 11));
        button.setOpaque(true);
        button.setBorderPainted(false);
        // Icons (attempt to load, ignore if not found)
        ImageIcon defaultIcon = loadIcon(defaultIconPath);
        ImageIcon hoverIcon = loadIcon(hoverIconPath);
        if (defaultIcon != null) {
            button.setIcon(defaultIcon);
            button.setHorizontalAlignment(SwingConstants.LEFT);
            button.setIconTextGap(8);
        }
        if (hoverIcon != null) {
            button.setRolloverIcon(hoverIcon);
        }
        // Simple padding
        button.setPreferredSize(new Dimension(225, 40));
        return button;
    }

    private ImageIcon loadIcon(String path) {
        if (path == null) return null;
        try {
            return new ImageIcon(getClass().getResource(path));
        } catch (Exception ex) {
            return null;
        }
    }

    private void setIdleState() {
        if (txtServer != null) txtServer.setText("");
        if (txtDatabase != null) txtDatabase.setText("");
        if (txtUsername != null) txtUsername.setText("");
        if (txtPassword != null) txtPassword.setText("");

        if (lblStatus != null) lblStatus.setText(getLocalizedString("FORMSETTING_STATUS_IDLE", "Idle"));
        if (lblPersent != null) lblPersent.setText("0%");
        if (progressBar != null) progressBar.setValue(0);
        enableAllActions(true);
    }

    private void enableAllActions(boolean enable) {
        if (btnBackupDB != null) btnBackupDB.setEnabled(enable);
        if (btnDBRestore != null) btnDBRestore.setEnabled(enable);
        if (txtServer != null) txtServer.setEnabled(enable);
        if (txtDatabase != null) txtDatabase.setEnabled(enable);
        if (txtUsername != null) txtUsername.setEnabled(enable);
        if (txtPassword != null) txtPassword.setEnabled(enable);
    }

    // Action handling
    @Override
    public void actionPerformed(ActionEvent e) {
        Object src = e.getSource();
        if (src == btnBackupDB) {
            btnBackupDB_Click(e);
        } else if (src == btnDBRestore) {
            btnDBRestore_Click(e);
        }
    }

    // Handlers to be wired with actual logic in FormSetting.cs (Java equivalent)
    private void btnBackupDB_Click(ActionEvent event) {
        // Notify external controller if provided
        if (formSettingListener != null) {
            setOperationInProgress(true);
            formSettingListener.onBackupRequested();
        } else {
            // Fallback: no-op, keep idle but show a quick status
            if (progressBar != null) progressBar.setValue(0);
            if (lblStatus != null) lblStatus.setText(getLocalizedString("FORMSETTING_STATUS_NOOP", "No operation bound"));
        }
    }

    private void btnDBRestore_Click(ActionEvent event) {
        // Notify external controller if provided
        if (formSettingListener != null) {
            setOperationInProgress(true);
            formSettingListener.onRestoreRequested();
        } else {
            // Fallback: no-op
            if (progressBar != null) progressBar.setValue(0);
            if (lblStatus != null) lblStatus.setText(getLocalizedString("FORMSETTING_STATUS_NOOP", "No operation bound"));
        }
    }

    // External components can update progress/status through this method
    public void updateProgress(int percent, String status) {
        if (progressBar != null) progressBar.setValue(Math.max(0, Math.min(100, percent)));
        if (lblPersent != null) lblPersent.setText(percent + "%");
        if (lblStatus != null && status != null) lblStatus.setText(status);
    }

    public void setOperationInProgress(boolean busy) {
        enableAllActions(!busy);
        if (busy) {
            if (progressBar != null) progressBar.setIndeterminate(false);
        }
    }

    // Set a listener to connect to business logic
    public void setFormSettingListener(FormSettingListener listener) {
        this.formSettingListener = listener;
    }

    // Helper to mimic localization retrieval
    private String getLocalizedString(String key, String fallback) {
        try {
            // The real application would fetch from FormSettingStrings
            // Use reflection to avoid compile-time dependency in this isolated UI
            Class<?> cls = Class.forName("FormSettingStrings");
            try {
                java.lang.reflect.Field f = cls.getField(key);
                Object val = f.get(null);
                if (val != null) return val.toString();
            } catch (NoSuchFieldException ignored) {
            }
        } catch (Exception ignored) {
        }
        return fallback;
    }

    // Disposal
    public void dispose() {
        for (Component c : this.getComponents()) {
            remove(c);
        }
        revalidate();
        repaint();
    }

    // Public API for external UI binding
    public interface FormSettingListener {
        void onBackupRequested();
        void onRestoreRequested();
    }

    // RoundedPanel with rounded corners drawing
    private static class RoundedPanel extends JPanel {
        private final int cornerRadius;

        RoundedPanel(int radius) {
            this.cornerRadius = radius;
            setOpaque(false);
        }

        @Override
        protected void paintComponent(Graphics g) {
            super.paintComponent(g);
            Dimension arcs = new Dimension(cornerRadius, cornerRadius);
            int width = getWidth();
            int height = getHeight();
            Graphics2D graphics = (Graphics2D) g;
            graphics.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            // Draw rounded background
            Color bg = getBackground();
            if (bg != null) {
                graphics.setColor(bg);
                graphics.fillRoundRect(0, 0, width - 1, height - 1, arcs.width, arcs.height);
            }
            // Clip for children
            graphics.setClip(new java.awt.geom.RoundRectangle2D.Float(0, 0, width, height, arcs.width, arcs.height));
        }
    }
}