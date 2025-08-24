package com.example.app.formsetting;

import java.util.Map;
import java.util.HashMap;
import java.lang.reflect.Field;
import java.util.regex.Pattern;
import java.util.regex.Matcher;

import com.example.app.network.ApiClient;
import com.example.app.model.DatabaseCredentials;

public class FormSettingService {

    public static class FormSettingException extends Exception {
        public FormSettingException(String message) { super(message); }
        public FormSettingException(String message, Throwable cause) { super(message, cause); }
    }

    public String backupDatabase(DatabaseCredentials credentials) throws FormSettingException {
        validateCredentials(credentials);
        try {
            String payload = serializeCredentials(credentials);
            Object response = ApiClient.post("/api/db/backup", payload);
            String operationId = extractOperationIdFromResponse(response);
            if (operationId == null || operationId.isEmpty()) {
                throw new FormSettingException("Backend did not return an operationId for backup.");
            }
            return operationId;
        } catch (FormSettingException e) {
            throw e;
        } catch (Exception e) {
            throw new FormSettingException("Failed to backup database: " + e.getMessage(), e);
        }
    }

    public String restoreDatabase(DatabaseCredentials credentials) throws FormSettingException {
        validateCredentials(credentials);
        try {
            String payload = serializeCredentials(credentials);
            Object response = ApiClient.post("/api/db/restore", payload);
            String operationId = extractOperationIdFromResponse(response);
            if (operationId == null || operationId.isEmpty()) {
                throw new FormSettingException("Backend did not return an operationId for restore.");
            }
            return operationId;
        } catch (FormSettingException e) {
            throw e;
        } catch (Exception e) {
            throw new FormSettingException("Failed to restore database: " + e.getMessage(), e);
        }
    }

    private void validateCredentials(DatabaseCredentials credentials) throws FormSettingException {
        if (credentials == null) {
            throw new FormSettingException("Credentials must not be null.");
        }
        Class<?> cls = credentials.getClass();
        while (cls != null) {
            for (Field field : cls.getDeclaredFields()) {
                field.setAccessible(true);
                try {
                    Object value = field.get(credentials);
                    Class<?> fType = field.getType();
                    if (fType == String.class) {
                        String s = (String) value;
                        if (s == null || s.trim().isEmpty()) {
                            throw new FormSettingException("Missing credential: " + field.getName());
                        }
                    } else {
                        if (value == null) {
                            throw new FormSettingException("Missing credential: " + field.getName());
                        }
                    }
                } catch (IllegalAccessException ignored) {
                }
            }
            cls = cls.getSuperclass();
        }
    }

    private String serializeCredentials(DatabaseCredentials credentials) throws FormSettingException {
        Map<String, Object> payload = new HashMap<>();
        Class<?> cls = credentials.getClass();
        while (cls != null) {
            for (Field field : cls.getDeclaredFields()) {
                field.setAccessible(true);
                try {
                    Object value = field.get(credentials);
                    payload.put(field.getName(), value);
                } catch (IllegalAccessException ignored) {
                }
            }
            cls = cls.getSuperclass();
        }
        return mapToJson(payload);
    }

    private String mapToJson(Map<String, Object> map) {
        StringBuilder sb = new StringBuilder();
        sb.append("{");
        boolean first = true;
        for (Map.Entry<String, Object> e : map.entrySet()) {
            if (!first) sb.append(",");
            first = false;
            sb.append("\"").append(escapeJson(e.getKey())).append("\":");
            Object v = e.getValue();
            if (v == null) {
                sb.append("null");
            } else if (v instanceof String) {
                sb.append("\"").append(escapeJson((String) v)).append("\"");
            } else if (v instanceof Number || v instanceof Boolean) {
                sb.append(v.toString());
            } else {
                sb.append("\"").append(escapeJson(v.toString())).append("\"");
            }
        }
        sb.append("}");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\b", "\\b")
                .replace("\f", "\\f")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }

    private String extractOperationIdFromResponse(Object response) {
        if (response == null) return null;
        if (response instanceof Map) {
            Object op = ((Map<?, ?>) response).get("operationId");
            return (op == null) ? null : op.toString();
        }
        if (response instanceof String) {
            return parseOperationIdFromJson((String) response);
        }
        try {
            java.lang.reflect.Method mIsSuccessful = response.getClass().getMethod("isSuccessful");
            Object ok = mIsSuccessful.invoke(response);
            boolean success = (ok instanceof Boolean) ? (Boolean) ok : true;
            if (!success) {
                try {
                    java.lang.reflect.Method mError = response.getClass().getMethod("getErrorMessage");
                    Object err = mError.invoke(response);
                    String message = (err != null) ? err.toString() : "Unknown error";
                    throw new RuntimeException(message);
                } catch (Exception ignored) {
                }
            }
            Object body = null;
            try {
                java.lang.reflect.Method mBody = response.getClass().getMethod("getBody");
                body = mBody.invoke(response);
            } catch (Exception ignored) {
                try {
                    java.lang.reflect.Method mBodyStr = response.getClass().getMethod("getBodyAsString");
                    body = mBodyStr.invoke(response);
                } catch (Exception ignored2) {
                }
            }
            if (body instanceof String) {
                return parseOperationIdFromJson((String) body);
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    private String parseOperationIdFromJson(String json) {
        if (json == null) return null;
        Pattern p = Pattern.compile("\"operationId\"\\s*:\\s*\"([^\"]*)\"");
        Matcher m = p.matcher(json);
        if (m.find()) {
            return m.group(1);
        }
        Pattern p2 = Pattern.compile("\"operationId\"\\s*:\\s*([^,}\\s]+)");
        Matcher m2 = p2.matcher(json);
        if (m2.find()) {
            String val = m2.group(1);
            if (val.startsWith("\"") && val.endsWith("\"") && val.length() >= 2) {
                return val.substring(1, val.length() - 1);
            } else {
                return val;
            }
        }
        return null;
    }
}