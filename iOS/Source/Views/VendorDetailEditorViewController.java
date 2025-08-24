package com.mycompany.vendorapp.views;

import java.util.ArrayList;
import java.util.List;

import org.robovm.apple.coregraphics.CGRect;
import org.robovm.apple.foundation.NSBundle;
import org.robovm.apple.uikit.UIColor;
import org.robovm.apple.uikit.UIControlState;
import org.robovm.apple.uikit.UIReturnKeyType;
import org.robovm.apple.uikit.UITextField;
import org.robovm.apple.uikit.UITextView;
import org.robovm.apple.uikit.UILabel;
import org.robovm.apple.uikit.UIButton;
import org.robovm.apple.uikit.UIButtonType;
import org.robovm.apple.uikit.UITextFieldDelegate;
import org.robovm.apple.uikit.UIViewController;
import org.robovm.objc.block.VoidBlock0;
import org.robovm.objc.Selector;

/**
 * VendorDetailEditorViewController
 * iOS vendor detail editor in a two-column stacked form with inline validation and
 * real localization binding hooks.
 */
public class VendorDetailEditorViewController extends UIViewController {

    public enum Mode {
        INSERT,
        EDIT
    }

    // Domain model
    public static class Vendor {
        private String code;
        private String name;
        private String address;
        private String notes;

        public String getCode() { return code; }
        public void setCode(String code) { this.code = code; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getAddress() { return address; }
        public void setAddress(String address) { this.address = address; }
        public String getNotes() { return notes; }
        public void setNotes(String notes) { this.notes = notes; }
    }

    // Form model bound to UI
    public static class VendorFormModel {
        public String code;
        public String name;
        public String address;
        public String notes;
    }

    // Repository interface
    public interface VendorRepository {
        boolean saveVendor(Vendor v);
    }

    // In-memory repository implementation (stub)
    public static class InMemoryVendorRepository implements VendorRepository {
        @Override
        public boolean saveVendor(Vendor v) {
            // In a real implementation, persist to DB or remote.
            return true;
        }
    }

    // UI controls
    private UITextField tfCode;
    private UITextField tfName;
    private UITextView tvAddress;
    private UITextView tvNotes;

    private UILabel lblCode;
    private UILabel lblName;
    private UILabel lblAddress;
    private UILabel lblNotes;

    private UILabel lblErrorSummary;

    private UIButton btnSave;
    private UIButton btnCancel;

    private Mode mode;
    private Vendor vendorEntity;
    private VendorFormModel formModel;

    private VendorRepository repository;

    // Localization helper (real binding to Localizable.strings)
    private String L(String key) {
        try {
            // Fetch localized string; fallback to key on failure
            return NSBundle.getMainBundle().getLocalizedStringForKey(key, key, null);
        } catch (Throwable t) {
            return key;
        }
    }

    public VendorDetailEditorViewController(Mode mode, Vendor vendor) {
        super();
        this.mode = mode;
        this.vendorEntity = vendor;
        this.formModel = new VendorFormModel();

        this.repository = new InMemoryVendorRepository();

        if (vendor != null && mode == Mode.EDIT) {
            mapVendorToForm(vendor, formModel);
        }

        // UI setup is performed in viewDidLoad for proper life-cycle
    }

    @Override
    public void viewDidLoad() {
        super.viewDidLoad();
        this.getView().setBackgroundColor(UIColor.white());

        setupUI();
        populateUIFromForm();
    }

    // Create and arrange UI controls in a simple stacked two-column form
    private void setupUI() {
        // Basic spacing constants
        float leftLabelX = 16f;
        float topY = 80f;
        float labelW = 90f;
        float fieldX = 130f;
        float fieldW = 210f;
        float rowH = 34f;
        float gapY = 12f;

        // Code row
        lblCode = new UILabel(new CGRect(leftLabelX, topY, labelW, 20f));
        lblCode.setText(L("Code"));
        tfCode = new UITextField(new CGRect(fieldX, topY, fieldW, 34f));
        tfCode.setBorderStyle(org.robovm.apple.uikit.UITextField.BorderStyle.Rounded);
        tfCode.setAccessibilityLabel(L("Vendor Code"));
        tfCode.setDelegate(new UITextFieldDelegateAdapter() {
            @Override public boolean shouldReturn(UITextField textField) {
                tfName.becomeFirstResponder();
                return true;
            }
        });
        tfCode.setAccessibilityHint(L("Enter vendor code"));
        tfCode.setReturnKeyType(UIReturnKeyType.Next);

        // Name row
        lblName = new UILabel(new CGRect(leftLabelX, topY + rowH + gapY, labelW, 20f));
        lblName.setText(L("Name"));
        tfName = new UITextField(new CGRect(fieldX, topY + rowH + gapY, fieldW, 34f));
        tfName.setBorderStyle(org.robovm.apple.uikit.UITextField.BorderStyle.Rounded);
        tfName.setAccessibilityLabel(L("Vendor Name"));
        tfName.setDelegate(new UITextFieldDelegateAdapter() {
            @Override public boolean shouldReturn(UITextField textField) {
                // Return-to-Save behavior: trigger save on return from name field
                onSaveAction();
                return true;
            }
        });
        tfName.setAccessibilityHint(L("Enter vendor name"));
        tfName.setReturnKeyType(UIReturnKeyType.Done);

        // Address label and text view
        lblAddress = new UILabel(new CGRect(leftLabelX, topY + 2 * (rowH + gapY), labelW, 20f));
        lblAddress.setText(L("Address"));
        tvAddress = new UITextView(new CGRect(fieldX, topY + 2 * (rowH + gapY), fieldW, 90f));
        tvAddress.setAccessibilityLabel(L("Vendor Address"));

        // Notes label and text view
        lblNotes = new UILabel(new CGRect(leftLabelX, topY + 2 * (rowH + gapY) + 100f, labelW, 20f));
        lblNotes.setText(L("Notes"));
        tvNotes = new UITextView(new CGRect(fieldX, topY + 2 * (rowH + gapY) + 100f, fieldW, 90f));
        tvNotes.setAccessibilityLabel(L("Vendor Notes"));

        // Error summary
        lblErrorSummary = new UILabel(new CGRect(leftLabelX, topY + 2 * (rowH + gapY) + 100f + 100f, fieldW + 60f, 40f));
        lblErrorSummary.setTextColor(UIColor.redColor());

        // Save and Cancel buttons
        btnSave = UIButton.buttonWithType(UIButtonType.System);
        btnSave.setFrame(new CGRect(fieldX, topY + 2 * (rowH + gapY) + 100f + 100f + 60f, 95f, 40f));
        btnSave.setTitleForState(L("Save"), UIControlState.Normal);
        btnSave.addTargetAction(new VoidBlock0() {
            @Override public void invoke() {
                onSaveAction();
            }
        }, Selector.fromString("onSave"));

        btnCancel = UIButton.buttonWithType(UIButtonType.System);
        btnCancel.setFrame(new CGRect(fieldX + 110f, topY + 2 * (rowH + gapY) + 100f + 100f + 60f, 95f, 40f));
        btnCancel.setTitleForState(L("Cancel"), UIControlState.Normal);
        btnCancel.addTargetAction(new VoidBlock0() {
            @Override public void invoke() {
                onCancelAction();
            }
        }, Selector.fromString("onCancel"));

        // Add to view
        getView().addSubview(lblCode);
        getView().addSubview(tfCode);
        getView().addSubview(lblName);
        getView().addSubview(tfName);
        getView().addSubview(lblAddress);
        getView().addSubview(tvAddress);
        getView().addSubview(lblNotes);
        getView().addSubview(tvNotes);
        getView().addSubview(lblErrorSummary);
        getView().addSubview(btnSave);
        getView().addSubview(btnCancel);

        // Adjust immutable fields for Edit mode
        if (mode == Mode.EDIT) {
            tfCode.setEnabled(false); // Code immutable in edit
        } else {
            tfCode.setEnabled(true);
        }

        // Keyboard UX
        // tfCode return handled above; tfName return handled above
    }

    // Bind domain data to the form
    private void populateUIFromForm() {
        if (formModel == null) return;
        tfCode.setText(formModel.code != null ? formModel.code : "");
        tfName.setText(formModel.name != null ? formModel.name : "");
        tvAddress.setText(formModel.address != null ? formModel.address : "");
        tvNotes.setText(formModel.notes != null ? formModel.notes : "");
    }

    // Map Vendor to form model
    private void mapVendorToForm(Vendor vendor, VendorFormModel form) {
        if (vendor == null || form == null) return;
        form.code = vendor.getCode();
        form.name = vendor.getName();
        form.address = vendor.getAddress();
        form.notes = vendor.getNotes();
    }

    // Map form to Vendor
    private void mapFormToVendor(Vendor vendor, VendorFormModel form) {
        if (vendor == null || form == null) return;
        vendor.setCode(form.code);
        vendor.setName(form.name);
        vendor.setAddress(form.address);
        vendor.setNotes(form.notes);
    }

    // Update form model from UI
    private void updateFormFromUI() {
        formModel.code = tfCode.getText();
        formModel.name = tfName.getText();
        formModel.address = tvAddress.getText();
        formModel.notes = tvNotes.getText();
    }

    // Validation
    private boolean validateForm(List<String> errors) {
        errors.clear();

        boolean valid = true;
        // Code is required
        String code = (formModel.code != null) ? formModel.code.trim() : "";
        if (code.isEmpty()) {
            valid = false;
            errors.add(L("Code is required."));
            setFieldError(tfCode, true);
        } else {
            setFieldError(tfCode, false);
        }

        // Name is required
        String name = (formModel.name != null) ? formModel.name.trim() : "";
        if (name.isEmpty()) {
            valid = false;
            errors.add(L("Name is required."));
            setFieldError(tfName, true);
        } else {
            setFieldError(tfName, false);
        }

        // Address and Notes are optional
        if (valid) {
            clearFieldError(tfCode);
            clearFieldError(tfName);
        }

        return valid;
    }

    // Inline error styling helpers
    private void setFieldError(UITextField field, boolean error) {
        if (field == null) return;
        if (error) {
            field.getLayer().setBorderColor(UIColor.redColor().getCGColor());
            field.getLayer().setBorderWidth(1f);
            field.setBackgroundColor(UIColor.colorWithRedGreenBlueA(1f, 0.95f, 0.92f, 1f));
        } else {
            field.getLayer().setBorderWidth(0f);
            field.setBackgroundColor(UIColor.white());
        }
    }

    private void clearFieldError(UITextField field) {
        if (field != null) {
            field.getLayer().setBorderWidth(0f);
            field.setBackgroundColor(UIColor.white());
        }
    }

    // Save action
    @Selector("onSave")
    private void onSaveAction() {
        saveEntity();
    }

    // Cancel action
    @Selector("onCancel")
    private void onCancelAction() {
        cancelEdit();
    }

    private void saveEntity() {
        updateFormFromUI();

        List<String> errors = new ArrayList<>();
        boolean isValid = validateForm(errors);

        if (!isValid) {
            // Show consolidated error messages
            StringBuilder sb = new StringBuilder();
            for (String e : errors) {
                if (sb.length() > 0) sb.append(" ");
                sb.append(e);
            }
            lblErrorSummary.setText(sb.toString());
            return;
        }

        // Build domain object
        Vendor toSave;
        if (vendorEntity == null) {
            toSave = new Vendor();
        } else {
            toSave = vendorEntity;
        }
        mapFormToVendor(toSave, formModel);

        // Persist via repository
        boolean success = repository.saveVendor(toSave);
        if (success) {
            lblErrorSummary.setText(L("Vendor saved successfully."));
            // Dismiss/Pop view controller
            this.getNavigationController().popViewControllerAnimated(true);
        } else {
            lblErrorSummary.setText(L("Failed to save vendor. Please try again."));
        }
    }

    private void cancelEdit() {
        // Simply pop back
        this.getNavigationController().popViewControllerAnimated(true);
    }

    // Binding hook for FillEntity
    public void FillEntity(Vendor vendor) {
        this.vendorEntity = vendor;
        if (vendor != null) {
            mapVendorToForm(vendor, formModel);
            populateUIFromForm();
            if (tfCode != null) {
                tfCode.setEnabled(mode == Mode.INSERT);
            }
        }
    }

    // Simple adapter to satisfy UITextFieldDelegate
    private static class UITextFieldDelegateAdapter implements UITextFieldDelegate {
        @Override public boolean shouldBeginEditing(UITextField textField) { return true; }
        @Override public void didBeginEditing(UITextField textField) { }
        @Override public boolean shouldEndEditing(UITextField textField) { return true; }
        @Override public void didEndEditing(UITextField textField) { }
        @Override public boolean shouldReturn(UITextField textField) { return true; }
    }
}