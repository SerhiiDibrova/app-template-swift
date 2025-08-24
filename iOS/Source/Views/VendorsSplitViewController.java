package com.example.app.views;

import javax.swing.*;
import javax.swing.event.ListSelectionEvent;
import javax.swing.event.ListSelectionListener;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.util.*;
import java.util.List;
import java.util.prefs.Preferences;

public class VendorsSplitViewController extends JPanel {

    private VendorsListViewController listController;
    private VendorDetailEditorViewController editorController;

    private VendorRepository repository;
    private VendorMapper mapper;

    private Vendor currentSelectedVendor;
    private boolean isNewVendor;
    private boolean canEdit;

    private JSplitPane splitPane;
    private JToolBar toolBar;
    private JButton btnNew;
    private JButton btnEdit;
    private JButton btnDelete;
    private JButton btnRefresh;

    private Preferences prefs = Preferences.userRoot().node(this.getClass().getName());

    public VendorsSplitViewController(VendorRepository repository, VendorMapper mapper, boolean canEdit) {
        this.repository = repository;
        this.mapper = mapper;
        this.canEdit = canEdit;

        initializeUI();
        wireCallbacks();
        loadVendors();
    }

    private void initializeUI() {
        this.setLayout(new BorderLayout());

        listController = new VendorsListViewController();
        editorController = new VendorDetailEditorViewController();
        editorController.setMapper(mapper);

        // Toolbar with global actions
        toolBar = new JToolBar();
        toolBar.setFloatable(false);

        btnNew = new JButton("New");
        btnEdit = new JButton("Edit");
        btnDelete = new JButton("Delete");
        btnRefresh = new JButton("Refresh");

        toolBar.add(btnNew);
        toolBar.add(btnEdit);
        toolBar.add(btnDelete);
        toolBar.addSeparator();
        toolBar.add(btnRefresh);

        // Split pane with master (list) and detail (editor)
        splitPane = new JSplitPane(JSplitPane.HORIZONTAL_SPLIT, listController, editorController);
        int dividerLocation = prefs.getInt("dividerLocation", 300);
        splitPane.setDividerLocation(dividerLocation);

        // Persist divider location changes
        splitPane.addPropertyChangeListener("dividerLocation", evt -> {
            int loc = splitPane.getDividerLocation();
            prefs.putInt("dividerLocation", loc);
        });

        this.add(toolBar, BorderLayout.NORTH);
        this.add(splitPane, BorderLayout.CENTER);
    }

    private void wireCallbacks() {
        // List selections
        listController.setOnVendorSelected(v -> onVendorSelected(v));

        // New/Global actions
        btnNew.addActionListener(e -> onNewVendor());
        btnEdit.addActionListener(e -> onEditVendor());
        btnDelete.addActionListener(e -> onDeleteVendor());
        btnRefresh.addActionListener(e -> onRefresh());

        // Editor actions
        editorController.setOnSaveListener(form -> onSaveVendor(form));
        editorController.setOnCancelListener(() -> onCancelEditor());
    }

    private void loadVendors() {
        List<Vendor> vendors = repository.fetchVendors();
        listController.setVendors(vendors);

        // Preserve previously selected vendor by id if possible
        if (currentSelectedVendor != null) {
            String selectedId = currentSelectedVendor.getId();
            listController.setSelectedVendor(new Vendor(selectedId, null, null));
            // Editor can refresh form to reflect current vendor
            Vendor v = findVendorById(vendors, selectedId);
            if (v != null) {
                currentSelectedVendor = v;
                editorController.mapVendorToForm(v);
                editorController.setEditable(false);
            }
        } else {
            // Clear editor if nothing selected
            editorController.bindToNewVendor();
            editorController.setEditable(canEdit);
        }
    }

    private Vendor findVendorById(List<Vendor> vendors, String id) {
        if (vendors == null || id == null) return null;
        for (Vendor v : vendors) {
            if (id.equals(v.getId())) return v;
        }
        return null;
    }

    // Handlers

    private void onVendorSelected(Vendor v) {
        currentSelectedVendor = v;
        isNewVendor = false;
        editorController.bindToExistingVendor(v);
        editorController.setEditable(false);
    }

    private void onNewVendor() {
        currentSelectedVendor = null;
        isNewVendor = true;
        editorController.bindToNewVendor();
        editorController.setEditable(true);
    }

    private void onEditVendor() {
        if (currentSelectedVendor != null) {
            isNewVendor = false;
            editorController.setEditable(true);
            editorController.mapVendorToForm(currentSelectedVendor);
        }
    }

    private void onDeleteVendor() {
        if (currentSelectedVendor != null) {
            repository.deleteVendor(currentSelectedVendor.getId());
            currentSelectedVendor = null;
            editorController.bindToNewVendor();
            editorController.setEditable(canEdit);
            loadVendors();
        }
    }

    private void onRefresh() {
        loadVendors();
    }

    private void onSaveVendor(VendorForm form) {
        Vendor v = mapper.mapFormToVendor(form, isNewVendor);
        Vendor saved = repository.saveVendor(v);
        currentSelectedVendor = saved;
        isNewVendor = false;
        editorController.setEditable(false);
        loadVendors();
        // Re-select saved vendor
        listController.setSelectedVendor(saved);
        currentSelectedVendor = saved;
        editorController.mapVendorToForm(saved);
    }

    private void onCancelEditor() {
        if (currentSelectedVendor != null) {
            editorController.mapVendorToForm(currentSelectedVendor);
            editorController.setEditable(false);
        } else {
            editorController.bindToNewVendor();
            editorController.setEditable(false);
        }
    }

    // Public static nested classes and interfaces (Model, Mapper, Repository, Views)

    public static class Vendor {
        private String id;
        private String name;
        private String address;

        public Vendor() {
        }

        public Vendor(String id, String name, String address) {
            this.id = id;
            this.name = name;
            this.address = address;
        }

        public String getId() {
            return id;
        }

        public void setId(String id) {
            this.id = id;
        }

        public String getName() {
            return name;
        }

        public void setName(String name) {
            this.name = name;
        }

        public String getAddress() {
            return address;
        }

        public void setAddress(String address) {
            this.address = address;
        }

        @Override
        public String toString() {
            return name != null ? name : "Vendor";
        }
    }

    public static class VendorForm {
        public String id;
        public String name;
        public String address;

        public VendorForm() {
        }

        public VendorForm(String id, String name, String address) {
            this.id = id;
            this.name = name;
            this.address = address;
        }
    }

    public interface VendorRepository {
        List<Vendor> fetchVendors();
        Vendor saveVendor(Vendor v);
        void deleteVendor(String id);
    }

    public static class InMemoryVendorRepository implements VendorRepository {
        private final List<Vendor> store = new ArrayList<>();

        public InMemoryVendorRepository() {
            // seed with sample data
            store.add(new Vendor(UUID.randomUUID().toString(), "Acme Corp", "123 Market St"));
            store.add(new Vendor(UUID.randomUUID().toString(), "Globex LLC", "456 Elm Ave"));
            store.add(new Vendor(UUID.randomUUID().toString(), "Stark Industries", "789 Oak Blvd"));
        }

        @Override
        public List<Vendor> fetchVendors() {
            // return a shallow copy to prevent external modification
            return new ArrayList<>(store);
        }

        @Override
        public Vendor saveVendor(Vendor v) {
            if (v == null) return null;
            if (v.getId() == null || v.getId().isEmpty()) {
                v.setId(UUID.randomUUID().toString());
                store.add(v);
            } else {
                // update existing
                for (int i = 0; i < store.size(); i++) {
                    if (Objects.equals(store.get(i).getId(), v.getId())) {
                        store.set(i, v);
                        break;
                    }
                }
            }
            return v;
        }

        @Override
        public void deleteVendor(String id) {
            store.removeIf(v -> Objects.equals(v.getId(), id));
        }
    }

    public static class VendorMapper {
        public Vendor mapFormToVendor(VendorForm form, boolean isNew) {
            if (form == null) return null;
            if (isNew) {
                Vendor v = new Vendor();
                v.setId(UUID.randomUUID().toString());
                v.setName(form.name);
                v.setAddress(form.address);
                return v;
            } else {
                Vendor v = new Vendor();
                v.setId(form.id);
                v.setName(form.name);
                v.setAddress(form.address);
                return v;
            }
        }

        public VendorForm mapVendorToForm(Vendor v) {
            if (v == null) return null;
            VendorForm f = new VendorForm();
            f.id = v.getId();
            f.name = v.getName();
            f.address = v.getAddress();
            return f;
        }
    }

    public static class VendorsListViewController extends JPanel {
        private DefaultListModel<Vendor> listModel;
        private JList<Vendor> listView;

        private OnVendorSelectedListener onVendorSelected;
        private Runnable onNewVendorRequested;

        public VendorsListViewController() {
            this.setLayout(new BorderLayout());
            JLabel title = new JLabel("Vendors");
            title.setBorder(BorderFactory.createEmptyBorder(4, 4, 4, 4));
            this.add(title, BorderLayout.NORTH);

            listModel = new DefaultListModel<>();
            listView = new JList<>(listModel);
            listView.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
            JScrollPane scroll = new JScrollPane(listView);
            this.add(scroll, BorderLayout.CENTER);

            listView.addListSelectionListener(new ListSelectionListener() {
                @Override
                public void valueChanged(ListSelectionEvent e) {
                    if (!e.getValueIsAdjusting()) {
                        Vendor v = listView.getSelectedValue();
                        if (v != null && onVendorSelected != null) {
                            onVendorSelected.onVendorSelected(v);
                        }
                    }
                }
            });
        }

        public void setVendors(List<Vendor> vendors) {
            listModel.clear();
            if (vendors != null) {
                for (Vendor v : vendors) {
                    listModel.addElement(v);
                }
            }
        }

        public void setSelectedVendor(Vendor v) {
            if (v == null) {
                listView.clearSelection();
                return;
            }
            int idx = -1;
            for (int i = 0; i < listModel.getSize(); i++) {
                if (listModel.get(i).getId().equals(v.getId())) {
                    idx = i;
                    break;
                }
            }
            if (idx >= 0) {
                listView.setSelectedIndex(idx);
                listView.ensureIndexIsVisible(idx);
            }
        }

        public Vendor getSelectedVendor() {
            return listView.getSelectedValue();
        }

        public void setOnVendorSelected(OnVendorSelectedListener listener) {
            this.onVendorSelected = listener;
        }

        public void setOnNewVendorRequested(Runnable r) {
            this.onNewVendorRequested = r;
        }

        // Interfaces
        public interface OnVendorSelectedListener {
            void onVendorSelected(Vendor v);
        }
    }

    public static class VendorDetailEditorViewController extends JPanel {
        private VendorMapper mapper;
        private JTextField nameField;
        private JTextField addressField;
        private JLabel idLabel;
        private JButton btnSave;
        private JButton btnCancel;
        private VendorForm currentForm;
        private boolean editable;

        private OnSaveListener onSaveListener;
        private OnCancelListener onCancelListener;

        public VendorDetailEditorViewController() {
            this.setLayout(new BorderLayout());
            JPanel formPanel = new JPanel(new GridBagLayout());
            GridBagConstraints gbc = new GridBagConstraints();
            gbc.insets = new Insets(4, 4, 4, 4);
            gbc.anchor = GridBagConstraints.WEST;
            gbc.fill = GridBagConstraints.HORIZONTAL;

            // ID row
            gbc.gridx = 0; gbc.gridy = 0;
            formPanel.add(new JLabel("ID:"), gbc);
            idLabel = new JLabel();
            gbc.gridx = 1; gbc.gridy = 0;
            gbc.weightx = 1.0;
            formPanel.add(idLabel, gbc);
            gbc.weightx = 0;

            // Name
            gbc.gridx = 0; gbc.gridy = 1;
            formPanel.add(new JLabel("Name:"), gbc);
            nameField = new JTextField(20);
            gbc.gridx = 1; gbc.gridy = 1;
            gbc.weightx = 1.0;
            gbc.fill = GridBagConstraints.HORIZONTAL;
            formPanel.add(nameField, gbc);
            gbc.weightx = 0;
            gbc.fill = GridBagConstraints.HORIZONTAL;

            // Address
            gbc.gridx = 0; gbc.gridy = 2;
            formPanel.add(new JLabel("Address:"), gbc);
            addressField = new JTextField(20);
            gbc.gridx = 1; gbc.gridy = 2;
            gbc.weightx = 1.0;
            formPanel.add(addressField, gbc);
            gbc.weightx = 0;

            this.add(formPanel, BorderLayout.CENTER);

            JPanel bottomPanel = new JPanel(new FlowLayout(FlowLayout.RIGHT));
            btnSave = new JButton("Save");
            btnCancel = new JButton("Cancel");
            bottomPanel.add(btnSave);
            bottomPanel.add(btnCancel);
            this.add(bottomPanel, BorderLayout.SOUTH);

            // Actions
            btnSave.addActionListener(new ActionListener() {
                @Override
                public void actionPerformed(ActionEvent e) {
                    if (onSaveListener != null) {
                        if (currentForm != null) {
                            // Update form from fields
                            currentForm.name = nameField.getText();
                            currentForm.address = addressField.getText();
                            onSaveListener.onSave(currentForm);
                        } else {
                            VendorForm f = new VendorForm();
                            f.name = nameField.getText();
                            f.address = addressField.getText();
                            f.id = (idLabel.getText() != null && !idLabel.getText().isEmpty()) ? idLabel.getText() : null;
                            currentForm = f;
                            onSaveListener.onSave(currentForm);
                        }
                    }
                }
            });
            btnCancel.addActionListener(new ActionListener() {
                @Override
                public void actionPerformed(ActionEvent e) {
                    if (onCancelListener != null) onCancelListener.onCancel();
                }
            });
        }

        public void setMapper(VendorMapper mapper) {
            this.mapper = mapper;
        }

        public void setOnSaveListener(OnSaveListener listener) {
            this.onSaveListener = listener;
        }

        public void setOnCancelListener(OnCancelListener listener) {
            this.onCancelListener = listener;
        }

        public void bindToNewVendor() {
            idLabel.setText("New");
            nameField.setText("");
            addressField.setText("");
            currentForm = new VendorForm();
            currentForm.id = null;
        }

        public void bindToExistingVendor(Vendor v) {
            if (v == null) return;
            VendorForm f = (mapper != null) ? mapper.mapVendorToForm(v) : new VendorForm();
            idLabel.setText(v.getId());
            nameField.setText(v.getName() != null ? v.getName() : "");
            addressField.setText(v.getAddress() != null ? v.getAddress() : "");
            currentForm = f;
        }

        public void mapVendorToForm(Vendor v) {
            if (v == null) return;
            VendorForm f = (mapper != null) ? mapper.mapVendorToForm(v) : new VendorForm();
            idLabel.setText(v.getId());
            nameField.setText(v.getName() != null ? v.getName() : "");
            addressField.setText(v.getAddress() != null ? v.getAddress() : "");
            currentForm = f;
        }

        public void setEditable(boolean editable) {
            this.editable = editable;
            nameField.setEditable(editable);
            addressField.setEditable(editable);
            btnSave.setEnabled(editable);
        }

        public void clearForm() {
            idLabel.setText("");
            nameField.setText("");
            addressField.setText("");
            currentForm = new VendorForm();
            currentForm.id = null;
        }

        public VendorForm getForm() {
            if (currentForm == null) {
                currentForm = new VendorForm();
            }
            currentForm.name = nameField.getText();
            currentForm.address = addressField.getText();
            currentForm.id = idLabel.getText();
            return currentForm;
        }

        public void setCurrentForm(VendorForm form) {
            this.currentForm = form;
        }

        public interface OnSaveListener {
            void onSave(VendorForm form);
        }

        public interface OnCancelListener {
            void onCancel();
        }
    }

    // Convenience methods for external usage

    private void setDividerLocation(int location) {
        splitPane.setDividerLocation(location);
        prefs.putInt("dividerLocation", location);
    }

    public void dispose() {
        // Persist divider location
        prefs.putInt("dividerLocation", splitPane.getDividerLocation());
    }
}