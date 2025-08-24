package com.example.formsetting;

import java.beans.PropertyChangeListener;
import java.beans.PropertyChangeSupport;
import java.util.Map;
import java.util.HashMap;

/**
 * FormSettingViewModel serves as the MVVM mediator between the FormSetting UI and backend services.
 * It exposes observable properties for data binding and orchestrates the backup/restore workflow.
 */
public class FormSettingViewModel {

    // Localization provider
    public interface LocalizationProvider {
        String localize(String key);
    }

    // Async callback pattern
    public interface AsyncCallback<T> {
        void onSuccess(T result);
        void onError(Exception e);
    }

    // Service responsible for backing up/restoring and polling progress
    public interface FormSettingService {
        void backupDatabase(String server, String database, String username, String password, AsyncCallback<String> callback);
        void restoreDatabase(String server, String database, String username, String password, AsyncCallback<String> callback);
        void pollProgress(String operationId, AsyncCallback<ProgressStatus> callback);
    }

    // Progress status model
    public static class ProgressStatus {
        private final boolean done;
        private final boolean success;
        private final int progress;
        private final String statusText;

        public ProgressStatus(boolean done, boolean success, int progress, String statusText) {
            this.done = done;
            this.success = success;
            this.progress = progress;
            this.statusText = statusText;
        }

        public boolean isDone() { return done; }
        public boolean isSuccess() { return success; }
        public int getProgress() { return progress; }
        public String getStatusText() { return statusText; }
    }

    // Internal storage for observable properties
    private String server;
    private String database;
    private String username;
    private String password;

    private String statusText;
    private int progressPercent;
    private boolean busy;
    private String operationId;

    private final FormSettingService formSettingService;
    private final LocalizationProvider localizationProvider;

    private final PropertyChangeSupport pcs = new PropertyChangeSupport(this);

    private java.util.Timer pollTimer;

    // Constructors
    public FormSettingViewModel(FormSettingService formSettingService, LocalizationProvider localizationProvider) {
        this.formSettingService = formSettingService;
        this.localizationProvider = localizationProvider != null ? localizationProvider : key -> key;
        // Initialize with default values
        initialize();
    }

    // Convenience constructor with simple localization (no-ops if not provided)
    public FormSettingViewModel(FormSettingService formSettingService) {
        this(formSettingService, null);
    }

    // Public API: Bindable properties
    public String getServer() {
        return server;
    }

    public void setServer(String server) {
        String old = this.server;
        this.server = server;
        pcs.firePropertyChange("server", old, server);
    }

    public String getDatabase() {
        return database;
    }

    public void setDatabase(String database) {
        String old = this.database;
        this.database = database;
        pcs.firePropertyChange("database", old, database);
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        String old = this.username;
        this.username = username;
        pcs.firePropertyChange("username", old, username);
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        String old = this.password;
        this.password = password;
        pcs.firePropertyChange("password", old, password);
    }

    public String getStatusText() {
        return statusText;
    }

    private void setStatusTextInternal(String statusText) {
        String old = this.statusText;
        this.statusText = statusText;
        pcs.firePropertyChange("statusText", old, statusText);
    }

    public void setStatusText(String statusText) {
        setStatusTextInternal(statusText);
    }

    public int getProgressPercent() {
        return progressPercent;
    }

    private void setProgressPercentInternal(int progressPercent) {
        int old = this.progressPercent;
        this.progressPercent = progressPercent;
        pcs.firePropertyChange("progressPercent", old, progressPercent);
    }

    public void setProgressPercent(int progressPercent) {
        setProgressPercentInternal(progressPercent);
    }

    public boolean isBusy() {
        return busy;
    }

    public void setBusy(boolean busy) {
        boolean old = this.busy;
        this.busy = busy;
        pcs.firePropertyChange("busy", old, busy);
    }

    public String getOperationId() {
        return operationId;
    }

    public void setOperationId(String operationId) {
        String old = this.operationId;
        this.operationId = operationId;
        pcs.firePropertyChange("operationId", old, operationId);
    }

    // Property change listener helpers
    public void addPropertyChangeListener(PropertyChangeListener listener) {
        pcs.addPropertyChangeListener(listener);
    }

    public void removePropertyChangeListener(PropertyChangeListener listener) {
        pcs.removePropertyChangeListener(listener);
    }

    // Initialization: reset UI state and clear credentials
    public void initialize() {
        setServer(null);
        setDatabase(null);
        setUsername(null);
        setPassword(null);
        setBusy(false);
        setProgressPercent(0);
        setStatusText(localize("idle"));
        setOperationId(null);
    }

    // Actions
    public void backupDatabase() {
        if (!validateCredentials()) {
            setStatusText(localize("error.missing_credentials"));
            return;
        }
        setBusy(true);
        setProgressPercent(0);
        setStatusText(localize("backup.starting"));

        formSettingService.backupDatabase(getServer(), getDatabase(), getUsername(), getPassword(), new AsyncCallback<String>() {
            @Override
            public void onSuccess(String opId) {
                setOperationId(opId);
                startPolling(opId);
            }

            @Override
            public void onError(Exception e) {
                setStatusText(localize("error.operation_failed"));
                setBusy(false);
                // Do not log credentials or stack traces here in production
            }
        });
    }

    public void restoreDatabase() {
        if (!validateCredentials()) {
            setStatusText(localize("error.missing_credentials"));
            return;
        }
        setBusy(true);
        setProgressPercent(0);
        setStatusText(localize("restore.starting"));

        formSettingService.restoreDatabase(getServer(), getDatabase(), getUsername(), getPassword(), new AsyncCallback<String>() {
            @Override
            public void onSuccess(String opId) {
                setOperationId(opId);
                startPolling(opId);
            }

            @Override
            public void onError(Exception e) {
                setStatusText(localize("error.operation_failed"));
                setBusy(false);
            }
        });
    }

    // Internal helpers
    private boolean validateCredentials() {
        return isNonBlank(getServer()) && isNonBlank(getDatabase()) && isNonBlank(getUsername()) && isNonBlank(getPassword());
    }

    private boolean isNonBlank(String s) {
        return s != null && !s.trim().isEmpty();
    }

    private String localize(String key) {
        try {
            return localizationProvider != null ? localizationProvider.localize(key) : key;
        } catch (Exception e) {
            // Fallback to key if localization fails
            return key;
        }
    }

    private void startPolling(String operationId) {
        if (pollTimer != null) {
            pollTimer.cancel();
        }
        pollTimer = new java.util.Timer(true);
        pollTimer.scheduleAtFixedRate(new java.util.TimerTask() {
            @Override
            public void run() {
                formSettingService.pollProgress(operationId, new AsyncCallback<ProgressStatus>() {
                    @Override
                    public void onSuccess(ProgressStatus ps) {
                        // Update progress and status text
                        setProgressPercent(ps.getProgress());
                        setStatusText(ps.getStatusText());

                        if (ps.isDone()) {
                            // Stop polling and reset busy state
                            setBusy(false);
                            setOperationId(null);
                            pollTimer.cancel();
                        }
                    }

                    @Override
                    public void onError(Exception e) {
                        // On polling error, surface a friendly message and stop
                        setStatusText(localize("error.polling"));
                        setBusy(false);
                        pollTimer.cancel();
                    }
                });
            }
        }, 0, 1000);
    }

    // Localized strings fallback for IDs that might be missing
    private static final Map<String, String> DEFAULT_FALLBACKS = new HashMap<>();
    static {
        DEFAULT_FALLBACKS.put("idle", "Idle");
        DEFAULT_FALLBACKS.put("backup.starting", "Backup operation started.");
        DEFAULT_FALLBACKS.put("restore.starting", "Restore operation started.");
        DEFAULT_FALLBACKS.put("error.missing_credentials", "Please provide all required credentials.");
        DEFAULT_FALLBACKS.put("error.operation_failed", "Operation failed. Please try again.");
        DEFAULT_FALLBACKS.put("error.polling", "Error while polling operation status.");
    }

    // Simple default localization provider if none is supplied
    public static class SimpleLocalizationProvider implements LocalizationProvider {
        private final Map<String, String> translations;

        public SimpleLocalizationProvider() {
            this(new HashMap<>(DEFAULT_FALLBACKS));
        }

        public SimpleLocalizationProvider(Map<String, String> translations) {
            this.translations = translations != null ? translations : new HashMap<>();
        }

        @Override
        public String localize(String key) {
            return translations.getOrDefault(key, key);
        }

        public void setTranslation(String key, String value) {
            translations.put(key, value);
        }
    }

    // Expose a minimal toString that avoids exposing credentials
    @Override
    public String toString() {
        return "FormSettingViewModel{" +
                "server=" + (server != null ? mask(server) : "null") +
                ", database=" + (database != null ? mask(database) : "null") +
                ", username=" + (username != null ? mask(username) : "null") +
                ", password=****" +
                ", statusText=" + statusText +
                ", progressPercent=" + progressPercent +
                ", busy=" + busy +
                ", operationId=" + operationId +
                '}';
    }

    private String mask(String value) {
        if (value.length() <= 4) {
            return "****";
        }
        int len = value.length();
        int show = Math.max(0, Math.min(2, len - 4));
        String visible = value.substring(0, show);
        return visible + "****";
    }
}