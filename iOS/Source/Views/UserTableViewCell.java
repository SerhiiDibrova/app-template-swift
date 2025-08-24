package com.mycompany.enterprise.ui.views;

import javax.swing.*;
import javax.swing.border.EmptyBorder;
import javax.swing.event.CellEditorListener;
import javax.swing.event.ChangeEvent;
import javax.swing.table.TableCellEditor;
import javax.swing.table.TableCellRenderer;
import javax.swing.table.TableColumn;
import java.awt.*;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.util.ArrayList;
import java.util.EventObject;
import java.util.List;

public class UserTableViewCell extends JPanel implements TableCellRenderer, TableCellEditor {

    private JLabel lblUserName;
    private JLabel lblFullName;
    private JLabel lblEmail;
    private JLabel lblRoleName;
    private BadgeLabel badgeActive;

    private UserUI currentUI;

    private boolean editing = false;
    private List<CellEditorListener> editorListeners = new ArrayList<>();

    public UserTableViewCell() {
        initUI();
        initHoverEffect();
        addMouseListener(new MouseAdapter() {
            @Override
            public void mousePressed(MouseEvent e) {
                if (!editing) {
                    // Start editing if requested by the table (minimal implementation)
                    editing = true;
                    jframeHack();
                    // notify editors that editing started
                } else {
                    // stop editing on click
                    stopCellEditing();
                }
            }
        });
    }

    private void jframeHack() {
        // No-op placeholder to simulate lifecycle; actual editing lifecycle is managed by JTable
    }

    private void initUI() {
        setLayout(new GridBagLayout());
        setBorder(new EmptyBorder(6, 8, 6, 8));
        setBackground(Color.WHITE);

        lblUserName = new JLabel();
        lblUserName.setFont(new Font("Arial", Font.BOLD, 14));
        lblUserName.setForeground(new Color(18, 52, 110));

        lblFullName = new JLabel();
        lblFullName.setFont(new Font("Arial", Font.PLAIN, 13));
        lblFullName.setForeground(new Color(60, 60, 60));

        lblEmail = new JLabel();
        lblEmail.setFont(new Font("Arial", Font.PLAIN, 12));
        lblEmail.setForeground(new Color(100, 100, 100));

        lblRoleName = new JLabel();
        lblRoleName.setFont(new Font("Arial", Font.PLAIN, 12));
        lblRoleName.setForeground(new Color(60, 60, 60));

        badgeActive = new BadgeLabel();
        badgeActive.setText("Active");
        badgeActive.setActive(true);
        badgeActive.setHorizontalAlignment(SwingConstants.CENTER);
        badgeActive.setBorder(BorderFactory.createEmptyBorder(6, 12, 6, 12));

        JPanel leftPanel = new JPanel();
        leftPanel.setLayout(new BoxLayout(leftPanel, BoxLayout.Y_AXIS));
        leftPanel.setOpaque(false);
        leftPanel.add(lblUserName);
        leftPanel.add(Box.createVerticalStrut(2));
        leftPanel.add(lblFullName);
        leftPanel.add(Box.createVerticalStrut(2));
        leftPanel.add(lblEmail);
        leftPanel.add(Box.createVerticalStrut(2));
        leftPanel.add(lblRoleName);

        GridBagConstraints c = new GridBagConstraints();
        c.insets = new Insets(4, 6, 4, 6);
        c.gridx = 0;
        c.gridy = 0;
        c.weightx = 1.0;
        c.anchor = GridBagConstraints.WEST;
        c.fill = GridBagConstraints.HORIZONTAL;
        add(leftPanel, c);

        c.gridx = 1;
        c.gridy = 0;
        c.gridheight = 3;
        c.weightx = 0;
        c.anchor = GridBagConstraints.NORTHEAST;
        c.fill = GridBagConstraints.NONE;
        add(badgeActive, c);
    }

    private void initHoverEffect() {
        addMouseListener(new java.awt.event.MouseAdapter() {
            @Override
            public void mouseEntered(java.awt.event.MouseEvent e) {
                setBackground(new Color(235, 246, 255));
                repaint();
            }

            @Override
            public void mouseExited(java.awt.event.MouseEvent e) {
                setBackground(Color.WHITE);
                repaint();
            }
        });
    }

    public void prepareForReuse() {
        lblUserName.setText("");
        lblFullName.setText("");
        lblEmail.setText("");
        lblRoleName.setText("");
        badgeActive.setActive(false);
        badgeActive.setVisible(false);
        setAccessibleName(null);
        setToolTipText(null);
        currentUI = null;
        editing = false;
    }

    public void configure(UserUI ui) {
        if (ui == null) {
            prepareForReuse();
            return;
        }

        currentUI = ui;

        lblUserName.setText(ui.userName != null ? ui.userName : "");
        lblFullName.setText(ui.fullName != null ? ui.fullName : "");
        lblEmail.setText(ui.email != null ? ui.email : "");
        lblRoleName.setText(ui.roleName != null ? ui.roleName : "");
        badgeActive.setActive(ui.isActive);
        badgeActive.setVisible(true);

        String acc = "User: " + (ui.userName != null ? ui.userName : "") + ", " +
                (ui.fullName != null ? ui.fullName : "") + ", " +
                (ui.roleName != null ? ui.roleName : "") + ", " +
                (ui.isActive ? "Active" : "Inactive");
        setAccessibleName(acc);
        setToolTipText(acc);
        revalidate();
        repaint();
    }

    public static class UserUI {
        public String userName;
        public String fullName;
        public String email;
        public String roleName;
        public boolean isActive;

        public UserUI(String userName, String fullName, String email, String roleName, boolean isActive) {
            this.userName = userName;
            this.fullName = fullName;
            this.email = email;
            this.roleName = roleName;
            this.isActive = isActive;
        }
    }

    private static class BadgeLabel extends JLabel {
        private boolean active = true;

        public BadgeLabel() {
            super();
            setOpaque(false);
            setFont(new Font("Arial", Font.BOLD, 12));
            setForeground(Color.WHITE);
            setHorizontalAlignment(SwingConstants.CENTER);
            setBorder(BorderFactory.createEmptyBorder(4, 8, 4, 8));
        }

        public void setActive(boolean a) {
            this.active = a;
            if (a) {
                setText("Active");
                setForeground(Color.WHITE);
            } else {
                setText("Inactive");
                setForeground(Color.BLACK);
            }
            revalidate();
            repaint();
        }

        @Override
        protected void paintComponent(Graphics g) {
            Graphics2D g2 = (Graphics2D) g.create();
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            int w = getWidth();
            int h = getHeight();
            Color fill = active ? new Color(30, 144, 255) : new Color(220, 220, 220);
            g2.setColor(fill);
            g2.fillRoundRect(0, 0, w, h, 12, 12);
            g2.dispose();
            super.paintComponent(g);
        }

        @Override
        public Dimension getPreferredSize() {
            Dimension d = super.getPreferredSize();
            d.height = Math.max(d.height, 20);
            return d;
        }
    }

    // TableCellRenderer implementation
    @Override
    public Component getTableCellRendererComponent(JTable table, Object value, boolean isSelected, boolean hasFocus, int row, int column) {
        if (value instanceof UserUI) {
            configure((UserUI) value);
        } else {
            prepareForReuse();
        }

        if (isSelected) {
            setBackground(new Color(210, 232, 255));
        } else {
            setBackground(Color.WHITE);
        }

        return this;
    }

    // TableCellEditor implementation
    @Override
    public Component getTableCellEditorComponent(JTable table, Object value, boolean isSelected, int row, int column) {
        if (value instanceof UserUI) {
            configure((UserUI) value);
        } else {
            prepareForReuse();
        }
        editing = true;
        return this;
    }

    @Override
    public Object getCellEditorValue() {
        return currentUI;
    }

    @Override
    public boolean isCellEditable(EventObject anEvent) {
        return true;
    }

    @Override
    public boolean shouldSelectCell(EventObject anEvent) {
        return true;
    }

    @Override
    public boolean stopCellEditing() {
        if (editing) {
            editing = false;
            ChangeEvent ce = new ChangeEvent(this);
            for (CellEditorListener l : editorListeners) {
                l.editingStopped(ce);
            }
            return true;
        }
        return true;
    }

    @Override
    public void cancelCellEditing() {
        editing = false;
        ChangeEvent ce = new ChangeEvent(this);
        for (CellEditorListener l : editorListeners) {
            l.editingCanceled(ce);
        }
    }

    @Override
    public void addCellEditorListener(CellEditorListener l) {
        editorListeners.add(l);
    }

    @Override
    public void removeCellEditorListener(CellEditorListener l) {
        editorListeners.remove(l);
    }

    public static void register(JTable table, int columnIndex) {
        UserTableViewCell rendererAndEditor = new UserTableViewCell();
        TableColumn column = table.getColumnModel().getColumn(columnIndex);
        column.setCellRenderer(rendererAndEditor);
        column.setCellEditor(rendererAndEditor);
    }
}