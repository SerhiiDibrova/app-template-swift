package com.example.shell.coordinator;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class VendorsModuleCoordinator {

    private VendorsSplitViewController splitViewController;
    private VendorsListViewController listViewController;
    private VendorDetailEditorViewController detailEditorViewController;
    private VendorRepository repository;

    private Vendor selectedVendor;
    private boolean moduleLoaded = false;

    public VendorsModuleCoordinator() {
        this.repository = new VendorRepository();
    }

    public void loadModule() {
        if (moduleLoaded) {
            return;
        }

        splitViewController = new VendorsSplitViewController();
        listViewController = new VendorsListViewController();
        detailEditorViewController = new VendorDetailEditorViewController();

        // Wire up listeners
        listViewController.setSelectionListener(new VendorSelectionListener() {
            @Override
            public void onVendorSelected(Vendor vendor) {
                onVendorSelectedInternal(vendor);
            }
        });

        detailEditorViewController.setEditorListener(new VendorEditorListener() {
            @Override
            public void onVendorSaved(Vendor vendor) {
                onVendorSavedInternal(vendor);
            }

            @Override
            public void onVendorEditCancelled() {
                onVendorEditCancelledInternal();
            }
        });

        splitViewController.setListViewController(listViewController);
        splitViewController.setDetailEditorViewController(detailEditorViewController);

        // Initial data load
        refreshVendors();

        splitViewController.show();

        moduleLoaded = true;
    }

    // Shell-action hooks
    public void requestNewVendor() {
        splitViewController.displayNewVendorEditor();
        selectedVendor = null;
    }

    public void requestEditSelectedVendor() {
        if (selectedVendor != null) {
            splitViewController.displayVendorDetails(selectedVendor);
        }
    }

    public void requestDeleteSelectedVendor() {
        if (selectedVendor != null) {
            repository.deleteVendor(selectedVendor.getId());
            selectedVendor = null;
            refreshVendors();
        }
    }

    public void requestRefresh() {
        refreshVendors();
    }

    // Internal handlers
    private void onVendorSelectedInternal(Vendor vendor) {
        selectedVendor = vendor;
        // Propagate to editor to view details
        detailEditorViewController.setVendor(vendor);
    }

    private void onVendorSavedInternal(Vendor vendor) {
        if (vendor == null) {
            return;
        }
        if (vendor.getId() == -1) {
            // New vendor
            int newId = repository.getNextId();
            vendor.setId(newId);
            repository.addVendor(vendor);
        } else {
            repository.updateVendor(vendor);
        }
        // Refresh list and clear selection
        selectedVendor = vendor;
        refreshVendors();
        detailEditorViewController.setVendor(null);
    }

    private void onVendorEditCancelledInternal() {
        // Clear any temporary state if necessary
        detailEditorViewController.setVendor(null);
    }

    private void refreshVendors() {
        List<Vendor> vendors = repository.getVendors();
        listViewController.loadVendors(vendors);
        // If there was a previously selected vendor, try to preserve it
        if (selectedVendor != null) {
            // Ensure it still exists
            Optional<Vendor> opt = vendors.stream()
                    .filter(v -> v.getId() == selectedVendor.getId())
                    .findFirst();
            if (opt.isPresent()) {
                selectedVendor = opt.get();
            } else {
                selectedVendor = null;
            }
        }
        // Update detail editor to reflect current selection
        if (selectedVendor != null) {
            detailEditorViewController.setVendor(selectedVendor);
        } else {
            detailEditorViewController.setVendor(null);
        }
    }

    // Nested classes and interfaces representing the UI components and data

    public static class Vendor {
        private int id;
        private String name;

        public Vendor() {}

        public Vendor(int id, String name) {
            this.id = id;
            this.name = name;
        }

        public int getId() {
            return id;
        }

        public void setId(int id) {
            this.id = id;
        }

        public String getName() {
            return name;
        }

        public void setName(String name) {
            this.name = name;
        }

        @Override
        public String toString() {
            return "Vendor{id=" + id + ", name='" + name + "'}";
        }
    }

    public interface VendorSelectionListener {
        void onVendorSelected(Vendor vendor);
    }

    public interface VendorEditorListener {
        void onVendorSaved(Vendor vendor);

        void onVendorEditCancelled();
    }

    public static class VendorRepository {
        private final List<Vendor> vendors = new ArrayList<>();

        public VendorRepository() {
            // Seed with sample data
            vendors.add(new Vendor(1, "Acme Supplies"));
            vendors.add(new Vendor(2, "Global Parts Co."));
            vendors.add(new Vendor(3, "Nova Industrial"));
        }

        public List<Vendor> getVendors() {
            // Return a shallow copy to simulate read-only view
            return new ArrayList<>(vendors);
        }

        public void addVendor(Vendor vendor) {
            vendors.add(vendor);
        }

        public void updateVendor(Vendor vendor) {
            for (int i = 0; i < vendors.size(); i++) {
                if (vendors.get(i).getId() == vendor.getId()) {
                    vendors.set(i, vendor);
                    return;
                }
            }
        }

        public void deleteVendor(int id) {
            vendors.removeIf(v -> v.getId() == id);
        }

        public int getNextId() {
            int max = 0;
            for (Vendor v : vendors) {
                if (v.getId() > max) max = v.getId();
            }
            return max + 1;
        }
    }

    public static class VendorsListViewController {
        private List<Vendor> vendors = new ArrayList<>();
        private VendorSelectionListener selectionListener;

        public void setSelectionListener(VendorSelectionListener listener) {
            this.selectionListener = listener;
        }

        public void loadVendors(List<Vendor> vendors) {
            this.vendors = new ArrayList<>(vendors);
        }

        // Simulation hook to mimic user selecting a vendor in UI
        public void simulateUserSelectsVendor(Vendor vendor) {
            if (selectionListener != null && vendor != null) {
                selectionListener.onVendorSelected(vendor);
            }
        }

        public List<Vendor> getVendors() {
            return new ArrayList<>(vendors);
        }
    }

    public static class VendorDetailEditorViewController {
        private Vendor currentVendor;
        private VendorEditorListener editorListener;

        public void setVendor(Vendor vendor) {
            this.currentVendor = vendor;
        }

        public Vendor getVendor() {
            return currentVendor;
        }

        public void setEditorListener(VendorEditorListener listener) {
            this.editorListener = listener;
        }

        // Simulation of user actions in editor
        public void save() {
            if (editorListener != null) {
                editorListener.onVendorSaved(currentVendor);
            }
        }

        public void cancel() {
            if (editorListener != null) {
                editorListener.onVendorEditCancelled();
            }
        }
    }

    public static class VendorsSplitViewController {
        private VendorsListViewController listViewController;
        private VendorDetailEditorViewController detailEditorViewController;

        public void setListViewController(VendorsListViewController listViewController) {
            this.listViewController = listViewController;
        }

        public void setDetailEditorViewController(VendorDetailEditorViewController detailEditorViewController) {
            this.detailEditorViewController = detailEditorViewController;
        }

        public void show() {
            // In a real app this would present the UI. Here it's a no-op.
        }

        public void displayNewVendorEditor() {
            if (detailEditorViewController != null) {
                Vendor newVendor = new Vendor(-1, "");
                detailEditorViewController.setVendor(newVendor);
            }
        }

        public void displayVendorDetails(Vendor vendor) {
            if (detailEditorViewController != null) {
                detailEditorViewController.setVendor(vendor);
            }
        }
    }
}