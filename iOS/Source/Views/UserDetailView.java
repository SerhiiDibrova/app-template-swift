package com.example.app.views;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.robovm.apple.uikit.UIColor;
import org.robovm.apple.uikit.UILabel;
import org.robovm.apple.uikit.UITextField;
import org.robovm.apple.uikit.UIView;
import org.robovm.apple.uikit.UITextBorderStyle;
import org.robovm.apple.uikit.UISwitch;
import org.robovm.apple.uikit.UIPickerView;
import org.robovm.apple.uikit.UIPickerViewDataSource;
import org.robovm.apple.uikit.UIPickerViewDelegate;
import org.robovm.apple.coregraphics.CGRect;
import org.robovm.apple.uikit.UIViewAutoresizing;

/**
 * UserDetailView is a presentation component responsible for rendering and binding UI controls
 * used to view/edit a User. It exposes methods to populate from a UI model, collect data
 * back into a UI model, and display validation errors inline.
 */
public class UserDetailView extends UIView implements UIPickerViewDataSource, UIPickerViewDelegate {

    // UI Controls
    private UITextField tfUserName;
    private UITextField tfPassword;
    private UITextField tfFullName;
    private UITextField tfEmail;
    private UITextField tfRole; // Role picker bound to UIPickerView
    private UIPickerView rolePicker;
    private UISwitch swIsActive;
    private UILabel lblCreatedDate;
    private UILabel lblLastLogin;

    // Inline error labels
    private final Map<String, UILabel> errorLabels = new HashMap<>();
    // Role options (used by the view for display and picker)
    private final List<String> roleOptions = Arrays.asList("Admin", "Editor", "Viewer");

    public UserDetailView(CGRect frame) {
        super(frame);
        initView();
    }

    private void initView() {
        // Initialize controls with simple layout (vertical stacking)
        int paddingLeft = 20;
        int paddingTop = 20;
        int fieldW = 280;
        int fieldH = 30;
        int gap = 12;

        // UserName
        tfUserName = new UITextField(new CGRect(paddingLeft, paddingTop, fieldW, fieldH));
        tfUserName.setPlaceholder("User Name");
        tfUserName.setBorderStyle(UITextBorderStyle.Rounded);
        tfUserName.setAccessibilityIdentifier("UserNameField");
        tfUserName.setAccessibilityLabel("User Name");
        tfUserName.setBackgroundColor(UIColor.whiteColor());
        this.addSubview(tfUserName);

        // UserName error label
        UILabel errUserName = new UILabel(new CGRect(paddingLeft, paddingTop + fieldH - 6, fieldW, 14));
        errUserName.setTextColor(UIColor.redColor());
        errUserName.setHidden(true);
        errUserName.setAccessibilityIdentifier("UserNameError");
        this.addSubview(errUserName);
        errorLabels.put("UserName", errUserName);

        // Password
        tfPassword = new UITextField(new CGRect(paddingLeft, paddingTop + (fieldH + gap), fieldW, fieldH));
        tfPassword.setPlaceholder("Password");
        tfPassword.setBorderStyle(UITextBorderStyle.Rounded);
        tfPassword.setSecureTextEntry(true);
        tfPassword.setAccessibilityIdentifier("PasswordField");
        tfPassword.setAccessibilityLabel("Password");
        tfPassword.setBackgroundColor(UIColor.whiteColor());
        this.addSubview(tfPassword);

        UILabel errPassword = new UILabel(new CGRect(paddingLeft, paddingTop + (fieldH + gap) + fieldH - 6, fieldW, 14));
        errPassword.setTextColor(UIColor.redColor());
        errPassword.setHidden(true);
        errPassword.setAccessibilityIdentifier("PasswordError");
        this.addSubview(errPassword);
        errorLabels.put("Password", errPassword);

        // Full Name
        tfFullName = new UITextField(new CGRect(paddingLeft, paddingTop + 2 * (fieldH + gap), fieldW, fieldH));
        tfFullName.setPlaceholder("Full Name");
        tfFullName.setBorderStyle(UITextBorderStyle.Rounded);
        tfFullName.setAccessibilityIdentifier("FullNameField");
        tfFullName.setAccessibilityLabel("Full Name");
        tfFullName.setBackgroundColor(UIColor.whiteColor());
        this.addSubview(tfFullName);

        UILabel errFullName = new UILabel(new CGRect(paddingLeft, paddingTop + 2 * (fieldH + gap) + fieldH - 6, fieldW, 14));
        errFullName.setTextColor(UIColor.redColor());
        errFullName.setHidden(true);
        errFullName.setAccessibilityIdentifier("FullNameError");
        this.addSubview(errFullName);
        errorLabels.put("FullName", errFullName);

        // Email
        tfEmail = new UITextField(new CGRect(paddingLeft, paddingTop + 3 * (fieldH + gap), fieldW, fieldH));
        tfEmail.setPlaceholder("Email");
        tfEmail.setBorderStyle(UITextBorderStyle.Rounded);
        tfEmail.setAccessibilityIdentifier("EmailField");
        tfEmail.setAccessibilityLabel("Email");
        tfEmail.setBackgroundColor(UIColor.whiteColor());
        this.addSubview(tfEmail);

        UILabel errEmail = new UILabel(new CGRect(paddingLeft, paddingTop + 3 * (fieldH + gap) + fieldH - 6, fieldW, 14));
        errEmail.setTextColor(UIColor.redColor());
        errEmail.setHidden(true);
        errEmail.setAccessibilityIdentifier("EmailError");
        this.addSubview(errEmail);
        errorLabels.put("Email", errEmail);

        // Role (real UIPickerView bound to tfRole)
        tfRole = new UITextField(new CGRect(paddingLeft, paddingTop + 4 * (fieldH + gap), fieldW, fieldH));
        tfRole.setPlaceholder("Role");
        tfRole.setBorderStyle(UITextBorderStyle.Rounded);
        tfRole.setAccessibilityIdentifier("RoleField");
        tfRole.setAccessibilityLabel("Role");
        tfRole.setBackgroundColor(UIColor.whiteColor());
        this.addSubview(tfRole);

        // Role picker setup
        rolePicker = new UIPickerView();
        rolePicker.setDataSource(this);
        rolePicker.setDelegate(this);
        tfRole.setInputView(rolePicker);

        UILabel errRole = new UILabel(new CGRect(paddingLeft, paddingTop + 4 * (fieldH + gap) + fieldH - 6, fieldW, 14));
        errRole.setTextColor(UIColor.redColor());
        errRole.setHidden(true);
        errRole.setAccessibilityIdentifier("RoleError");
        this.addSubview(errRole);
        errorLabels.put("Role", errRole);

        // IsActive switch
        swIsActive = new UISwitch();
        swIsActive.setFrame(new CGRect(paddingLeft, paddingTop + 5 * (fieldH + gap), 0, 0));
        swIsActive.setAccessibilityIdentifier("IsActiveSwitch");
        swIsActive.setAccessibilityLabel("Is Active");
        this.addSubview(swIsActive);

        // CreatedDate (read-only)
        lblCreatedDate = new UILabel(new CGRect(paddingLeft, paddingTop + 5 * (fieldH + gap) + 40, fieldW, 20));
        lblCreatedDate.setText("Created: -");
        lblCreatedDate.setTextColor(UIColor.grayColor());
        this.addSubview(lblCreatedDate);

        // LastLogin (read-only)
        lblLastLogin = new UILabel(new CGRect(paddingLeft, paddingTop + 5 * (fieldH + gap) + 60, fieldW, 20));
        lblLastLogin.setText("Last Login: -");
        lblLastLogin.setTextColor(UIColor.grayColor());
        this.addSubview(lblLastLogin);

        // Ensure the view resizes properly if used with Auto Layout
        this.setAutoresizingMask(UIViewAutoresizing.FlexibleWidth | UIViewAutoresizing.FlexibleRightMargin);
        this.setBackgroundColor(UIColor.whiteColor());
    }

    // Populate UI fields from a UserUI model. Password is cleared to indicate no change in edit mode.
    public void populateFromUI(UserUI ui) {
        if (ui == null) return;

        tfUserName.setText(ui.userName != null ? ui.userName : "");
        tfPassword.setText(""); // Clear password on populate
        tfFullName.setText(ui.fullName != null ? ui.fullName : "");
        tfEmail.setText(ui.email != null ? ui.email : "");
        tfRole.setText(ui.role != null ? ui.role : "");
        swIsActive.setOn(ui.isActive);

        lblCreatedDate.setText(ui.createdDate != null ? "Created: " + ui.createdDate : "Created: -");
        lblLastLogin.setText(ui.lastLogin != null ? "Last Login: " + ui.lastLogin : "Last Login: -");

        // Visually grey out read-only fields
        lblCreatedDate.setTextColor(UIColor.grayColor());
        lblLastLogin.setTextColor(UIColor.grayColor());

        // If a role is provided, set the picker to the corresponding row
        if (ui.role != null) {
            int idx = roleOptions.indexOf(ui.role);
            if (idx >= 0) {
                rolePicker.selectRow((long) idx, 0, false);
            }
        }

        // Clear any previous validation styling
        clearValidationStates();
    }

    // Collect current UI state into a UserUI model
    public UserUI collectToUI() {
        UserUI ui = new UserUI();
        ui.userName = tfUserName.getText();
        ui.password = tfPassword.getText();
        ui.fullName = tfFullName.getText();
        ui.email = tfEmail.getText();
        ui.role = tfRole.getText().trim().isEmpty() ? null : tfRole.getText();
        ui.isActive = swIsActive.isOn();
        String created = lblCreatedDate.getText();
        String last = lblLastLogin.getText();
        ui.createdDate = (created != null && created.startsWith("Created: ")) ? created.substring("Created: ".length()) : created;
        ui.lastLogin = (last != null && last.startsWith("Last Login: ")) ? last.substring("Last Login: ".length()) : last;
        return ui;
    }

    // Show inline validation errors
    public void showValidationErrors(Map<String, String> fieldErrors) {
        // Reset all
        resetFieldError("UserName");
        resetFieldError("Password");
        resetFieldError("FullName");
        resetFieldError("Email");
        resetFieldError("Role");

        if (fieldErrors == null) return;

        for (Map.Entry<String, String> entry : fieldErrors.entrySet()) {
            String key = entry.getKey();
            String message = entry.getValue();
            if (message == null || message.isEmpty()) continue;

            UILabel errLabel = errorLabels.get(key);
            UITextField field = getFieldForKey(key);

            if (errLabel != null) {
                errLabel.setText(message);
                errLabel.setHidden(false);
            }
            if (field != null) {
                field.setBackgroundColor(UIColor.redColor());
            }
        }
    }

    // Public wrapper methods to align with exact required API names
    public void PopulateFromUI(UserUI ui) {
        populateFromUI(ui);
    }

    public UserUI CollectToUI() {
        return collectToUI();
    }

    public void ShowValidationErrors(Map<String, String> fieldErrors) {
        showValidationErrors(fieldErrors);
    }

    // Helper to reset a specific field's error state
    private void resetFieldError(String key) {
        UILabel errLabel = errorLabels.get(key);
        UITextField field = getFieldForKey(key);
        if (errLabel != null) {
            errLabel.setText(null);
            errLabel.setHidden(true);
        }
        if (field != null) {
            field.setBackgroundColor(UIColor.whiteColor());
        }
    }

    // Helper to map a key to the corresponding field
    private UITextField getFieldForKey(String key) {
        switch (key) {
            case "UserName":
                return tfUserName;
            case "Password":
                return tfPassword;
            case "FullName":
                return tfFullName;
            case "Email":
                return tfEmail;
            case "Role":
                return tfRole;
            default:
                return null;
        }
    }

    // Clear validation styling without removing values
    private void clearValidationStates() {
        for (String key : errorLabels.keySet()) {
            resetFieldError(key);
        }
    }

    // UIPickerViewDataSource methods
    @Override
    public long getNumberOfComponents(UIPickerView pickerView) {
        return 1;
    }

    @Override
    public long getNumberOfRowsInComponent(UIPickerView pickerView, long component) {
        return roleOptions.size();
    }

    // UIPickerViewDelegate methods
    @Override
    public String getTitle(UIPickerView pickerView, long row, long component) {
        return roleOptions.get((int) row);
    }

    @Override
    public void didSelectRow(UIPickerView pickerView, long row, long component) {
        tfRole.setText(roleOptions.get((int) row));
    }

    // Simple UserUI model used for UI binding
    public static class UserUI {
        public String userName;
        public String password;
        public String fullName;
        public String email;
        public String role;
        public boolean isActive;
        public String createdDate;
        public String lastLogin;

        public UserUI() {
        }
    }

    // Expose a getter for role options (read-only for external binding if needed)
    public List<String> getRoleOptions() {
        return new ArrayList<>(roleOptions);
    }
}