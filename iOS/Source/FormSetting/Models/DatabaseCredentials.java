package com.example.forms.setting.models;

import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

public final class DatabaseCredentials {

    private final String server;
    private final String database;
    private final String username;
    private final String password;

    public DatabaseCredentials(String server, String database, String username, String password) {
        if (isNullOrEmpty(server) || isNullOrEmpty(database) || isNullOrEmpty(username) || isNullOrEmpty(password)) {
            throw new IllegalArgumentException("server, database, username, and password must be non-null and non-empty");
        }
        this.server = server;
        this.database = database;
        this.username = username;
        this.password = password;
    }

    private DatabaseCredentials(String server, String database, String username, String password, boolean skipValidation) {
        this.server = server;
        this.database = database;
        this.username = username;
        this.password = password;
    }

    public static DatabaseCredentials fromDictionary(Map<String, Object> dict) {
        if (dict == null) {
            throw new IllegalArgumentException("dict cannot be null");
        }
        String server = toStringOrNull(dict.get("server"));
        String database = toStringOrNull(dict.get("database"));
        String username = toStringOrNull(dict.get("username"));
        String password = toStringOrNull(dict.get("password"));

        return new DatabaseCredentials(server, database, username, password, true);
    }

    private static String toStringOrNull(Object obj) {
        return obj == null ? null : obj.toString();
    }

    public String getServer() {
        return server;
    }

    public String getDatabase() {
        return database;
    }

    public String getUsername() {
        return username;
    }

    public String getPassword() {
        return password;
    }

    public boolean isComplete() {
        return !isNullOrEmpty(server) && !isNullOrEmpty(database) && !isNullOrEmpty(username) && !isNullOrEmpty(password);
    }

    private static boolean isNullOrEmpty(String s) {
        return s == null || s.isEmpty();
    }

    public Map<String, Object> toDictionary() {
        Map<String, Object> dict = new HashMap<>();
        dict.put("server", server);
        dict.put("database", database);
        dict.put("username", username);
        dict.put("password", password);
        return dict;
    }

    @Override
    public String toString() {
        return "DatabaseCredentials{" +
                "server='" + server + '\'' +
                ", database='" + database + '\'' +
                ", username='" + username + '\'' +
                ", password=******" +
                '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        DatabaseCredentials that = (DatabaseCredentials) o;
        return Objects.equals(server, that.server) &&
                Objects.equals(database, that.database) &&
                Objects.equals(username, that.username) &&
                Objects.equals(password, that.password);
    }

    @Override
    public int hashCode() {
        return Objects.hash(server, database, username, password);
    }
}