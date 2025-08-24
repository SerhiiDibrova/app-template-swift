package com.example.localization.ios.en;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

public final class FormSettingStrings {
    private static final Map<String, String> EN;

    static {
        Map<String, String> map = new HashMap<>();
        map.put("FormSetting_TitleSetting", "Setting");
        map.put("FormSetting_ButtonBackup", "Backup Database");
        map.put("FormSetting_ButtonRestore", "Restore Database");
        map.put("FormSetting_LabelServer", "Server");
        map.put("FormSetting_LabelDatabase", "Database");
        map.put("FormSetting_LabelUsername", "Username");
        map.put("FormSetting_LabelPassword", "Password");
        map.put("FormSetting_StatusIdle", "Idle");
        map.put("FormSetting_StatusBackingUp", "Backing up...");
        map.put("FormSetting_StatusRestoring", "Restoring...");
        map.put("FormSetting_ErrorRequiredFields", "Please fill in all DB connection details.");
        EN = Collections.unmodifiableMap(map);
    }

    private FormSettingStrings() {
    }

    public static String get(String key) {
        String value = EN.get(key);
        return value != null ? value : key;
    }
}