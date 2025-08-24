package com.example.vendors.views;

import java.util.ArrayList;
import java.util.List;

import org.robovm.apple.coregraphics.CGRect;
import org.robovm.apple.foundation.NSArray;
import org.robovm.apple.uikit.UIBarButtonItem;
import org.robovm.apple.uikit.UIBarButtonItemStyle;
import org.robovm.apple.uikit.UITableView;
import org.robovm.apple.uikit.UITableViewCell;
import org.robovm.apple.uikit.UITableViewDelegate;
import org.robovm.apple.uikit.UITableViewDataSource;
import org.robovm.apple.uikit.UITableViewCellStyle;
import org.robovm.apple.uikit.UITextField;
import org.robovm.apple.uikit.UISearchBar;
import org.robovm.apple.uikit.UISearchBarDelegate;
import org.robovm.apple.uikit.UIToolbar;
import org.robovm.apple.uikit.UIColor;
import org.robovm.apple.uikit.UIViewController;
import org.robovm.apple.uikit.UIBarButtonItemSettings;
import org.robovm.objc.block.VoidBlock1;
import org.robovm.apple.uikit.UITapGestureRecognizer;
import org.robovm.apple.uikit.UIScreen;
import org.robovm.apple.coregraphics.CGPoint;
import org.robovm.apple.uikit.NSIndexPath;

public class VendorsListViewController extends UIViewController
        implements UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    private static final String CELL_IDENTIFIER = "VendorCell";

    private UITableView tableView;
    private UISearchBar searchBar;
    private UIToolbar toolbar;

    private List<VendorInfo> allVendors = new ArrayList<>();
    private List<VendorInfo> filteredVendors = new ArrayList<>();
    private VendorInfo selectedVendor;

    private VendorActionListener actionListener;
    private VendorSelectionListener selectionListener;

    private boolean isFiltering = false;

    @Override
    public void viewDidLoad() {
        super.viewDidLoad();
        this.view().setBackgroundColor(UIColor.white());

        configureParentInterfaces();
        configureUI();
        loadData();
        configureGestureRecognizers();
    }

    private void configureParentInterfaces() {
        if (getParent() instanceof VendorActionListener) {
            actionListener = (VendorActionListener) getParent();
        }
        if (getParent() instanceof VendorSelectionListener) {
            selectionListener = (VendorSelectionListener) getParent();
        }
    }

    private void configureUI() {
        CGRect viewBounds = this.view().getBounds();

        // Search Bar
        searchBar = new UISearchBar(new CGRect(0, 0, viewBounds.getWidth(), 44));
        searchBar.setDelegate(this);
        searchBar.setPlaceholder("Search vendors...");
        searchBar.setAccessibilityLabel("Vendor search bar");
        this.view().addSubview(searchBar);

        // Table View
        CGRect tableFrame = new CGRect(0, searchBar.getFrame().getMaxY(),
                viewBounds.getWidth(), viewBounds.getHeight() - searchBar.getFrame().getMaxY() - 44);
        tableView = new UITableView(tableFrame);
        tableView.setDataSource(this);
        tableView.setDelegate(this);
        tableView.registerClassForCellReuseIdentifier(VendorTableViewCell.class, CELL_IDENTIFIER);
        this.view().addSubview(tableView);

        // Toolbar
        toolbar = new UIToolbar(new CGRect(0, viewBounds.getHeight() - 44, viewBounds.getWidth(), 44));

        UIBarButtonItem newButton = new UIBarButtonItem("New", UIBarButtonItemStyle.Plain, new VoidBlock1<UIBarButtonItem>() {
            @Override
            public void invoke(UIBarButtonItem item) {
                if (actionListener != null) {
                    actionListener.onNewVendor();
                }
            }
        });
        newButton.setAccessibilityLabel("New vendor button");

        UIBarButtonItem editButton = new UIBarButtonItem("Edit", UIBarButtonItemStyle.Plain, new VoidBlock1<UIBarButtonItem>() {
            @Override
            public void invoke(UIBarButtonItem item) {
                VendorInfo v = selectedVendor;
                if (v != null && actionListener != null) {
                    actionListener.onEditVendor(v);
                } else if (selectionListener != null && v != null) {
                    selectionListener.onVendorSelected(v);
                }
            }
        });
        editButton.setAccessibilityLabel("Edit vendor button");

        UIBarButtonItem deleteButton = new UIBarButtonItem("Delete", UIBarButtonItemStyle.Plain, new VoidBlock1<UIBarButtonItem>() {
            @Override
            public void invoke(UIBarButtonItem item) {
                VendorInfo v = selectedVendor;
                if (v != null && actionListener != null) {
                    actionListener.onDeleteVendor(v);
                }
            }
        });
        deleteButton.setAccessibilityLabel("Delete vendor button");

        UIBarButtonItem refreshButton = new UIBarButtonItem("Refresh", UIBarButtonItemStyle.Plain, new VoidBlock1<UIBarButtonItem>() {
            @Override
            public void invoke(UIBarButtonItem item) {
                if (actionListener != null) {
                    actionListener.onRefreshVendors();
                } else {
                    loadData();
                    tableView.reloadData();
                }
            }
        });
        refreshButton.setAccessibilityLabel("Refresh vendors button");

        NSArray<UIBarButtonItem> items = new NSArray<>(new UIBarButtonItem[]{newButton, editButton, deleteButton, refreshButton});
        toolbar.setItems(items, false);
        toolbar.setAccessibilityLabel("Vendors toolbar");
        this.view().addSubview(toolbar);
    }

    private void loadData() {
        allVendors.clear();
        filteredVendors.clear();
        selectedVendor = null;

        List<?> rawVendors = VendorsRepo.GetAll();
        if (rawVendors != null) {
            for (Object obj : rawVendors) {
                VendorInfo vi = new VendorInfo(
                        resolveField(obj, new String[]{"code", "Code"}),
                        resolveField(obj, new String[]{"name", "Name"}),
                        resolveField(obj, new String[]{"contactPerson", "contactPerson", "ContactPerson", "contact_person"}),
                        resolveField(obj, new String[]{"phone", "Phone"}),
                        resolveField(obj, new String[]{"email", "Email"}),
                        resolveField(obj, new String[]{"city", "City"}),
                        resolveField(obj, new String[]{"country", "Country"})
                );
                if (vi != null) {
                    allVendors.add(vi);
                }
            }
        }

        isFiltering = false;
        filteredVendors.clear();
        tableView.reloadData();
    }

    private String resolveField(Object obj, String... candidates) {
        for (String cand : candidates) {
            String value = getFieldFromObject(obj, cand);
            if (value != null && !value.isEmpty()) {
                return value;
            }
        }
        return "";
    }

    private String getFieldFromObject(Object obj, String fieldName) {
        if (obj == null) return "";
        try {
            String methodName = "get" + Character.toUpperCase(fieldName.charAt(0)) + fieldName.substring(1);
            Object val = obj.getClass().getMethod(methodName).invoke(obj);
            if (val != null) return val.toString();
        } catch (Exception ignored) {}
        try {
            Object val = obj.getClass().getField(fieldName).get(obj);
            if (val != null) return val.toString();
        } catch (Exception ignored) {}
        return "";
    }

    private void configureGestureRecognizers() {
        UITapGestureRecognizer doubleTap = new UITapGestureRecognizer(new VoidBlock1<UITapGestureRecognizer>() {
            @Override
            public void invoke(UITapGestureRecognizer gesture) {
                CGPoint point = gesture.getLocationInView(tableView);
                NSIndexPath indexPath = tableView.indexPathForRowAtPoint(point);
                if (indexPath != null) {
                    int row = (int) indexPath.getRow();
                    VendorInfo vi = vendorAtIndex(row);
                    if (vi != null && actionListener != null) {
                        actionListener.onEditVendor(vi);
                    }
                }
            }
        });
        doubleTap.setNumberOfTapsRequired(2);
        tableView.addGestureRecognizer(doubleTap);
    }

    private VendorInfo vendorAtIndex(int index) {
        List<VendorInfo> list = isFiltering ? filteredVendors : allVendors;
        if (index >= 0 && index < list.size()) {
            return list.get(index);
        }
        return null;
    }

    @Override
    public int numberOfSections(UITableView tableView) {
        return 1;
    }

    @Override
    public int tableView(UITableView tableView, int section) {
        List<VendorInfo> list = isFiltering ? filteredVendors : allVendors;
        return list.size();
    }

    @Override
    public UITableViewCell tableView(UITableView tableView, NSIndexPath indexPath) {
        List<VendorInfo> list = isFiltering ? filteredVendors : allVendors;
        VendorInfo vi = null;
        if (indexPath != null && indexPath.getRow() >= 0 && indexPath.getRow() < list.size()) {
            vi = list.get((int) indexPath.getRow());
        }

        VendorTableViewCell cell = (VendorTableViewCell) tableView.dequeueReusableCell(CELL_IDENTIFIER, indexPath);
        if (cell == null) {
            cell = new VendorTableViewCell();
        }
        if (vi != null) {
            cell.updateWithVendor(vi);
        }
        return cell;
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, UITableViewCell cell) {
        // Not used with RoboVM; kept for compatibility
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, boolean animated) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, boolean animated, NSIndexPath fromIndexPath) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, long section, long row) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, long row, long section) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, long section) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, long rowIndex) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, UITableViewCell cellForRowAtIndexPath) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, boolean animated, VoidBlock1<UITableView> block) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, UITableViewCell cell, int rowIndex) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, UITableViewCell cell, NSIndexPath fromIndexPath) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, UITableViewCell cell, boolean animated, NSIndexPath toIndexPath) {
        // Not used
    }

    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath, boolean animated, UITableViewCell cellForRow) {
        // Not used
    }

    // UITableViewDelegate didSelectRowAtIndexPath
    @Override
    public void tableView(UITableView tableView, NSIndexPath indexPath) {
        // This method is didSelectRowAtIndexPath in some bindings; handle selection here
        if (indexPath != null) {
            VendorInfo vi = vendorAtIndex((int) indexPath.getRow());
            selectedVendor = vi;
            if (selectionListener != null && vi != null) {
                selectionListener.onVendorSelected(vi);
            }
        }
    }

    // UISearchBarDelegate implementations
    @Override
    public void searchBarTextDidChange(UISearchBar searchBar, String searchText) {
        filterVendors(searchText);
    }

    @Override
    public void searchBarSearchButtonClicked(UISearchBar searchBar) {
        filterVendors(searchBar.getText());
        searchBar.resignFirstResponder();
    }

    @Override
    public void searchBarCancelButtonClicked(UISearchBar searchBar) {
        searchBar.setText("");
        isFiltering = false;
        filteredVendors.clear();
        tableView.reloadData();
    }

    private void filterVendors(String query) {
        if (query == null || query.trim().isEmpty()) {
            isFiltering = false;
            filteredVendors.clear();
        } else {
            isFiltering = true;
            filteredVendors.clear();
            String q = query.toLowerCase();
            for (VendorInfo vi : allVendors) {
                if ((vi.code != null && vi.code.toLowerCase().contains(q)) ||
                        (vi.name != null && vi.name.toLowerCase().contains(q)) ||
                        (vi.contact != null && vi.contact.toLowerCase().contains(q)) ||
                        (vi.email != null && vi.email.toLowerCase().contains(q)) {
                    filteredVendors.add(vi);
                } else if (vi.phone != null && vi.phone.toLowerCase().contains(q)) {
                    filteredVendors.add(vi);
                } else if (vi.city != null && vi.city.toLowerCase().contains(q)) {
                    filteredVendors.add(vi);
                } else if (vi.country != null && vi.country.toLowerCase().contains(q)) {
                    filteredVendors.add(vi);
                }
            }
        }
        tableView.reloadData();
    }

    public static class VendorInfo {
        public String code;
        public String name;
        public String contact;
        public String phone;
        public String email;
        public String city;
        public String country;

        public VendorInfo(String code, String name, String contact, String phone, String email, String city, String country) {
            this.code = code;
            this.name = name;
            this.contact = contact;
            this.phone = phone;
            this.email = email;
            this.city = city;
            this.country = country;
        }
    }

    private static class VendorTableViewCell extends UITableViewCell {
        public VendorTableViewCell() {
            super(UITableViewCellStyle.Default, CELL_IDENTIFIER);
        }

        public void updateWithVendor(VendorInfo vi) {
            StringBuilder sb = new StringBuilder();
            if (vi != null) {
                if (vi.code != null) sb.append(vi.code);
                sb.append(" | ");
                if (vi.name != null) sb.append(vi.name);
                sb.append(" | ");
                if (vi.contact != null) sb.append(vi.contact);
                sb.append(" | ");
                if (vi.phone != null) sb.append(vi.phone);
                sb.append(" | ");
                if (vi.email != null) sb.append(vi.email);
                sb.append(" | ");
                if (vi.city != null) sb.append(vi.city);
                sb.append(" | ");
                if (vi.country != null) sb.append(vi.country);
            }
            if (this.getTextLabel() != null) {
                this.getTextLabel().setText(sb.toString());
            }
            this.setAccessibilityLabel("Vendor row: " + (vi != null ? vi.name : ""));
        }
    }

    public interface VendorActionListener {
        void onNewVendor();
        void onEditVendor(VendorInfo vendor);
        void onDeleteVendor(VendorInfo vendor);
        void onRefreshVendors();
    }

    public interface VendorSelectionListener {
        void onVendorSelected(VendorInfo vendor);
    }
}