package com.company.app.ui.controllers;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Objects;
import java.util.stream.Collectors;

public class FormUserViewController {

    // Dependencies
    private final UserRepo userRepo;
    private final FillEntity fillEntity;

    // Data/state
    private final List<UserUI> allUsers = new ArrayList<>();
    private final List<UserUI> filteredUsers = new ArrayList<>();
    private String currentQuery = "";
    private StatusFilter currentStatusFilter = StatusFilter.ALL;
    private String currentRoleFilter = null;

    private Mode currentMode = Mode.VIEW;
    private UserUI selectedUser = null;

    // Detail panel fields (UI representation)
    private String detailUserName;
    private String detailFullName;
    private String detailEmail;
    private String detailRoleName;
    private String detailPassword;
    private Date detailCreatedDate;
    private Date detailLastLogin;
    private String detailUserId;

    // Constructor + lifecycle
    public FormUserViewController(UserRepo userRepo, FillEntity fillEntity) {
        this.userRepo = userRepo;
        this.fillEntity = fillEntity;
    }

    // Lifecycle entry point
    public void viewDidLoad() {
        try {
            loadUsers();
            initFilters();
            setupEventHandlers();
            renderInitialUIState();
        } catch (Exception ex) {
            showErrorDialog(Resources.ERROR_INITIALIZATION + ": " + ex.getMessage());
        }
    }

    // Load users from repository and map to UI
    private void loadUsers() {
        try {
            List<UserDomain> domains = userRepo.GetAllUsers();
            allUsers.clear();
            allUsers.addAll(domains.stream().map(fillEntity::mapDomainToUI).collect(Collectors.toList()));
            applyFilters();
            bindUsersToGrid(filteredUsers);
        } catch (Exception ex) {
            showErrorDialog(Resources.ERROR_LOAD + ": " + ex.getMessage());
        }
    }

    // Filtering/binding
    private void bindUsersToGrid(List<UserUI> users) {
        // In a real app this would bind to UITableView data source.
        // Here we simulate by keeping the list and printing a representation.
        filteredUsers.clear();
        filteredUsers.addAll(users);
        renderGrid();
    }

    private void applyFilters() {
        String query = currentQuery == null ? "" : currentQuery.toLowerCase(Locale.ROOT).trim();
        List<UserUI> result = allUsers.stream()
                .filter(u -> matchesQuery(u, query))
                .filter(u -> matchesStatus(u))
                .filter(u -> matchesRole(u))
                .collect(Collectors.toList());
        bindUsersToGrid(result);
    }

    private boolean matchesQuery(UserUI u, String query) {
        if (query.isEmpty()) return true;
        return (u.userName != null && u.userName.toLowerCase(Locale.ROOT).contains(query)) ||
               (u.fullName != null && u.fullName.toLowerCase(Locale.ROOT).contains(query)) ||
               (u.email != null && u.email.toLowerCase(Locale.ROOT).contains(query));
    }

    private boolean matchesStatus(UserUI u) {
        switch (currentStatusFilter) {
            case ACTIVE:
                return u.isActive;
            case INACTIVE:
                return !u.isActive;
            default:
                return true;
        }
    }

    private boolean matchesRole(UserUI u) {
        if (currentRoleFilter == null || currentRoleFilter.isEmpty()) return true;
        return u.roleName != null && currentRoleFilter.equalsIgnoreCase(u.roleName);
    }

    // UI event handlers (wired in setupEventHandlers)
    public void onNewClicked() {
        currentMode = Mode.ADD;
        clearDetailFields();
        enableSave(true);
        // Password is required in ADD mode
        // Provide default UI cues if needed
        Resources.log("Entered ADD mode");
    }

    public void onEditClicked() {
        if (selectedUser == null) {
            showInfoDialog(Resources.NO_SELECTION);
            return;
        }
        currentMode = Mode.EDIT;
        populateDetailFromSelectedUser(selectedUser);
        detailPassword = "";
        enableSave(true);
    }

    public void onDeleteClicked() {
        if (selectedUser == null) {
            showInfoDialog(Resources.NO_SELECTION);
            return;
        }
        boolean confirmed = showConfirmationDialog(Resources.CONFIRM_DELETE);
        if (confirmed) {
            try {
                userRepo.DeleteUser(selectedUser.userId);
                loadUsers();
                clearDetailFields();
            } catch (Exception ex) {
                showErrorDialog(Resources.ERROR_DELETE + ": " + ex.getMessage());
            }
        }
    }

    public void onActivateDeactivateClicked() {
        if (selectedUser == null) {
            showInfoDialog(Resources.NO_SELECTION);
            return;
        }
        try {
            selectedUser.isActive = !selectedUser.isActive;
            UserDomain domain = fillEntity.mapUIToDomain(selectedUser);
            userRepo.UpdateUser(domain);
            loadUsers();
        } catch (Exception ex) {
            showErrorDialog(Resources.ERROR_UPDATE + ": " + ex.getMessage());
        }
    }

    public void onSaveClicked() {
        List<String> errors = new ArrayList<>();
        if (!validateDetailFields(errors)) {
            renderValidationErrors(errors);
            return;
        }

        UserUI ui = collectUIFromDetailFields();
        UserDomain domainToPersist;
        try {
            domainToPersist = fillEntity.mapUIToDomain(ui);
        } catch (Exception ex) {
            showErrorDialog(Resources.ERROR_MAPPING + ": " + ex.getMessage());
            return;
        }

        try {
            if (currentMode == Mode.ADD) {
                userRepo.AddUser(domainToPersist);
            } else if (currentMode == Mode.EDIT) {
                // Preserve IDs and read-only fields via mapping
                domainToPersist.userId = selectedUser != null ? selectedUser.userId : null;
                userRepo.UpdateUser(domainToPersist);
            }
            loadUsers();
            currentMode = Mode.VIEW;
            reselectAfterSave();
        } catch (Exception ex) {
            showErrorDialog(Resources.ERROR_PERSIST + ": " + ex.getMessage());
        }
    }

    public void onCancelClicked() {
        currentMode = Mode.VIEW;
        if (selectedUser != null) {
            populateDetailFromSelectedUser(selectedUser);
        } else {
            clearDetailFields();
        }
    }

    // Detail panel integration
    private void populateDetailFromSelectedUser(UserUI ui) {
        if (ui == null) {
            clearDetailFields();
            return;
        }
        detailUserId = ui.userId;
        detailUserName = ui.userName;
        detailFullName = ui.fullName;
        detailEmail = ui.email;
        detailRoleName = ui.roleName;
        detailPassword = "";
        detailCreatedDate = ui.createdDate;
        detailLastLogin = ui.lastLogin;
    }

    private void clearDetailFields() {
        detailUserId = null;
        detailUserName = "";
        detailFullName = "";
        detailEmail = "";
        detailRoleName = "";
        detailPassword = "";
        detailCreatedDate = null;
        detailLastLogin = null;
        selectedUser = null;
        renderDetailPanel();
    }

    private void populateDetailFields(UserUI ui) {
        populateDetailFromSelectedUser(ui);
    }

    // Validation
    private boolean validateDetailFields(List<String> errors) {
        // UserName
        if (isNullOrEmpty(detailUserName)) {
            errors.add(Resources.ERROR_USERNAME_REQUIRED);
        } else {
            boolean isAddMode = currentMode == Mode.ADD;
            boolean nameExists = allUsers.stream()
                    .anyMatch(u -> Objects.equals(u.userName, detailUserName)
                            && !Objects.equals(u.userId, detailUserId));
            if (nameExists) {
                errors.add(Resources.ERROR_USERNAME_EXISTS);
            }
        }
        // FullName
        if (isNullOrEmpty(detailFullName)) {
            errors.add(Resources.ERROR_FULLNAME_REQUIRED);
        }
        // Email
        if (isNullOrEmpty(detailEmail) || !isValidEmail(detailEmail)) {
            errors.add(Resources.ERROR_EMAIL_INVALID);
        } else {
            boolean emailExists = allUsers.stream()
                    .anyMatch(u -> Objects.equals(u.email, detailEmail)
                            && !Objects.equals(u.userId, detailUserId));
            if (emailExists) {
                errors.add(Resources.ERROR_EMAIL_EXISTS);
            }
        }
        // Role
        if (isNullOrEmpty(detailRoleName)) {
            errors.add(Resources.ERROR_ROLE_REQUIRED);
        }
        // Password: required in Add mode
        if (currentMode == Mode.ADD) {
            if (isNullOrEmpty(detailPassword)) {
                errors.add(Resources.ERROR_PASSWORD_REQUIRED);
            }
        }
        renderValidationErrors(errors);
        return errors.isEmpty();
    }

    // Mapping helpers
    private UserDomain mapUIToDomain(UserUI ui) {
        return fillEntity.mapUIToDomain(ui);
    }

    private UserUI mapDomainToUI(UserDomain domain) {
        return fillEntity.mapDomainToUI(domain);
    }

    private UserUI collectUIFromDetailFields() {
        UserUI ui = new UserUI();
        ui.userId = detailUserId;
        ui.userName = detailUserName;
        ui.fullName = detailFullName;
        ui.email = detailEmail;
        ui.roleName = detailRoleName;
        ui.password = detailPassword;
        ui.createdDate = detailCreatedDate;
        ui.lastLogin = detailLastLogin;
        return ui;
    }

    private void reselectAfterSave() {
        if (selectedUser != null) {
            String id = selectedUser.userId;
            selectedUser = filteredUsers.stream().filter(u -> Objects.equals(u.userId, id)).findFirst().orElse(null);
        }
        if (selectedUser != null) {
            populateDetailFromSelectedUser(selectedUser);
        } else {
            clearDetailFields();
        }
        renderGrid();
        renderDetailPanel();
    }

    // UI helpers
    private void initFilters() {
        currentQuery = "";
        currentStatusFilter = StatusFilter.ALL;
        currentRoleFilter = null;
    }

    private void setupEventHandlers() {
        // In a real app, wire up UI button clicks to the public methods above.
        // Here we keep a placeholder to illustrate intent.
    }

    private void renderInitialUIState() {
        renderGrid();
        renderDetailPanel();
    }

    private void renderGrid() {
        System.out.println("=== Grid ===");
        for (UserUI u : filteredUsers) {
            System.out.printf("ID: %s | UserName: %s | FullName: %s | Email: %s | Role: %s | Active: %b%n",
                    u.userId, u.userName, u.fullName, u.email, u.roleName, u.isActive);
        }
        System.out.println("============\n");
    }

    private void renderDetailPanel() {
        System.out.println("=== Detail Panel ===");
        System.out.println("UserName: " + (detailUserName == null ? "" : detailUserName));
        System.out.println("FullName: " + (detailFullName == null ? "" : detailFullName));
        System.out.println("Email: " + (detailEmail == null ? "" : detailEmail));
        System.out.println("Role: " + (detailRoleName == null ? "" : detailRoleName));
        System.out.println("Created: " + (detailCreatedDate == null ? "" : detailCreatedDate));
        System.out.println("LastLogin: " + (detailLastLogin == null ? "" : detailLastLogin));
        System.out.println("Password: " + (detailPassword == null ? "" : "****"));
        System.out.println("Mode: " + currentMode);
        System.out.println("====================\n");
    }

    private void renderValidationErrors(List<String> errors) {
        if (errors == null || errors.isEmpty()) {
            System.out.println(Resources.VALIDATION_OK);
            return;
        }
        System.out.println(Resources.VALIDATION_ERRORS);
        for (String e : errors) {
            System.out.println(" - " + e);
        }
        System.out.println();
    }

    private boolean isNullOrEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }

    private boolean isValidEmail(String email) {
        if (email == null) return false;
        return email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    }

    private void enableSave(boolean enable) {
        // In real UI, enable/disable Save button.
    }

    private void applyQuery(String query) {
        this.currentQuery = query;
        applyFilters();
    }

    private void setStatusFilter(StatusFilter filter) {
        this.currentStatusFilter = filter;
        applyFilters();
    }

    private void setRoleFilter(String role) {
        this.currentRoleFilter = role;
        applyFilters();
    }

    private void performSearch(String query) {
        applyQuery(query);
    }

    private void performStatusFilter(String status) {
        if (status == null) {
            this.currentStatusFilter = StatusFilter.ALL;
        } else {
            switch (status.toLowerCase(Locale.ROOT)) {
                case "active":
                    this.currentStatusFilter = StatusFilter.ACTIVE;
                    break;
                case "inactive":
                    this.currentStatusFilter = StatusFilter.INACTIVE;
                    break;
                default:
                    this.currentStatusFilter = StatusFilter.ALL;
            }
        }
        applyFilters();
    }

    private void performRoleFilter(String role) {
        this.currentRoleFilter = role;
        applyFilters();
    }

    private void renderFilterUI() {
        // Placeholder for rendering current filter UI
        System.out.println("Filters - Query: " + currentQuery +
                " | Status: " + currentStatusFilter +
                " | Role: " + (currentRoleFilter == null ? "All" : currentRoleFilter));
    }

    private void showErrorDialog(String message) {
        System.err.println("ERROR: " + message);
    }

    private void showInfoDialog(String message) {
        System.out.println("INFO: " + message);
    }

    private boolean showConfirmationDialog(String message) {
        // Simulated confirmation; in real app, show dialog and return result
        System.out.println("CONFIRM: " + message + " [Yes/No] (simulated Yes)");
        return true;
    }

    private void showErrorDialogAndRetry(String message) {
        showErrorDialog(message);
        // Provide retry guidance in real UI
    }

    // Nested types and interfaces for repository, domain, UI, mapping, and resources

    public interface UserRepo {
        List<UserDomain> GetAllUsers() throws Exception;
        void AddUser(UserDomain user) throws Exception;
        void UpdateUser(UserDomain user) throws Exception;
        void DeleteUser(String userId) throws Exception;
    }

    public static class UserDomain {
        public String userId;
        public String userName;
        public String fullName;
        public String email;
        public String roleName;
        public boolean isActive;
        public String password;
        public Date createdDate;
        public Date lastLogin;
    }

    public static class UserUI {
        public String userId;
        public String userName;
        public String fullName;
        public String email;
        public String roleName;
        public boolean isActive;
        public String password;
        public Date createdDate;
        public Date lastLogin;
    }

    public interface FillEntity {
        UserUI mapDomainToUI(UserDomain domain);
        UserDomain mapUIToDomain(UserUI ui);
    }

    public static class FillEntityImpl implements FillEntity {
        @Override
        public UserUI mapDomainToUI(UserDomain domain) {
            if (domain == null) return null;
            UserUI ui = new UserUI();
            ui.userId = domain.userId;
            ui.userName = domain.userName;
            ui.fullName = domain.fullName;
            ui.email = domain.email;
            ui.roleName = domain.roleName;
            ui.isActive = domain.isActive;
            ui.password = null; // Do not expose password
            ui.createdDate = domain.createdDate;
            ui.lastLogin = domain.lastLogin;
            return ui;
        }

        @Override
        public UserDomain mapUIToDomain(UserUI ui) {
            if (ui == null) return null;
            UserDomain d = new UserDomain();
            d.userId = ui.userId;
            d.userName = ui.userName;
            d.fullName = ui.fullName;
            d.email = ui.email;
            d.roleName = ui.roleName;
            d.isActive = ui.isActive;
            if (ui.password != null && !ui.password.isEmpty()) {
                d.password = ui.password;
            }
            d.createdDate = ui.createdDate;
            d.lastLogin = ui.lastLogin;
            return d;
        }
    }

    public enum Mode {
        VIEW, ADD, EDIT
    }

    public enum StatusFilter {
        ALL, ACTIVE, INACTIVE
    }

    // Simple resources placeholder
    public static class Resources {
        public static final String ERROR_INITIALIZATION = "Initialization failed";
        public static final String ERROR_LOAD = "Failed to load users";
        public static final String ERROR_DELETE = "Failed to delete user";
        public static final String ERROR_UPDATE = "Failed to update user";
        public static final String ERROR_PERSIST = "Failed to save user";
        public static final String ERROR_MAPPING = "Data mapping error";
        public static final String ERROR_USERNAME_REQUIRED = "User name is required.";
        public static final String ERROR_USERNAME_EXISTS = "User name already exists.";
        public static final String ERROR_FULLNAME_REQUIRED = "Full name is required.";
        public static final String ERROR_EMAIL_INVALID = "Email is invalid.";
        public static final String ERROR_EMAIL_EXISTS = "Email already exists.";
        public static final String ERROR_ROLE_REQUIRED = "Role is required.";
        public static final String ERROR_PASSWORD_REQUIRED = "Password is required for new users.";

        public static final String CONFIRM_DELETE = "Are you sure you want to delete this user?";
        public static final String NO_SELECTION = "No user selected.";

        public static final String VALIDATION_OK = "All fields are valid.";
        public static final String VALIDATION_ERRORS = "Please fix the following errors:";

        public static final String VALIDATION_OK_PREFIX = "OK";

        public static void log(String message) {
            System.out.println("[LOG] " + message);
        }
    }

    // Example in-memory implementation for demonstration purposes
    public static class InMemoryUserRepo implements UserRepo {
        private final List<UserDomain> store = new ArrayList<>();
        private int idCounter = 1;

        @Override
        public List<UserDomain> GetAllUsers() {
            // Return a deep copy to simulate detached domain objects
            List<UserDomain> copy = new ArrayList<>();
            for (UserDomain d : store) {
                UserDomain c = new UserDomain();
                c.userId = d.userId;
                c.userName = d.userName;
                c.fullName = d.fullName;
                c.email = d.email;
                c.roleName = d.roleName;
                c.isActive = d.isActive;
                c.password = d.password;
                c.createdDate = d.createdDate;
                c.lastLogin = d.lastLogin;
                copy.add(c);
            }
            return copy;
        }

        @Override
        public void AddUser(UserDomain user) {
            UserDomain u = new UserDomain();
            u.userId = String.valueOf(idCounter++);
            u.userName = user.userName;
            u.fullName = user.fullName;
            u.email = user.email;
            u.roleName = user.roleName;
            u.isActive = user.isActive;
            u.password = user.password;
            u.createdDate = new Date();
            u.lastLogin = null;
            store.add(u);
        }

        @Override
        public void UpdateUser(UserDomain user) {
            for (int i = 0; i < store.size(); i++) {
                UserDomain existing = store.get(i);
                if (Objects.equals(existing.userId, user.userId)) {
                    existing.userName = user.userName;
                    existing.fullName = user.fullName;
                    existing.email = user.email;
                    existing.roleName = user.roleName;
                    existing.isActive = user.isActive;
                    if (user.password != null && !user.password.isEmpty()) {
                        existing.password = user.password;
                    }
                    // Do not modify createdDate
                    existing.lastLogin = user.lastLogin;
                    break;
                }
            }
        }

        @Override
        public void DeleteUser(String userId) {
            store.removeIf(u -> Objects.equals(u.userId, userId));
        }
    }

    // Helpers for validation and UI rendering
    private void renderGridWithCurrentFilters() {
        renderGrid();
    }

    private void renderGridWithSelection() {
        renderGrid();
        renderDetailPanel();
    }
}