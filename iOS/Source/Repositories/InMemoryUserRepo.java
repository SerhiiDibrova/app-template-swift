package iOS.Source.Repositories;

import java.util.*;
import java.util.stream.Collectors;
import com.myapp.domain.UserDomain;
import com.myapp.ui.UserUI;
import com.myapp.mapping.FillEntity;

public class InMemoryUserRepo implements com.myapp.repositories.UserRepo {
    private final List<UserDomain> users = new ArrayList<>();
    private final Object lock = new Object();
    private int nextId = 1;

    public InMemoryUserRepo() {
        seedData();
    }

    private void seedData() {
        Date now = new Date();
        Date[] createdDates = new Date[] {
            new Date(now.getTime() - 5L * 86400000L),
            new Date(now.getTime() - 4L * 86400000L),
            new Date(now.getTime() - 3L * 86400000L),
            new Date(now.getTime() - 2L * 86400000L),
            new Date(now.getTime() - 1L * 86400000L)
        };

        String[][] data = new String[][] {
            {"user1", "User 1", "user1@example.com", "Admin"},
            {"user2", "User 2", "user2@example.com", "User"},
            {"user3", "User 3", "user3@example.com", "User"},
            {"user4", "User 4", "user4@example.com", "Admin"},
            {"user5", "User 5", "user5@example.com", "User"}
        };

        boolean[] actives = new boolean[] { true, true, false, true, true };

        for (int i = 0; i < data.length; i++) {
            // Prefer explicit constructor if available
            UserDomain u;
            try {
                // Attempt to create a domain via a comprehensive constructor
                u = new UserDomain(
                    0,
                    data[i][0],
                    data[i][1],
                    data[i][2],
                    data[i][3],
                    actives[i],
                    createdDates[i],
                    now,
                    "hash" + (i + 1)
                );
            } catch (Throwable t) {
                // Fallback: seed using mapping from UI to domain
                UserUI ui = new UserUI();
                ui.setUserName(data[i][0]);
                ui.setFullName(data[i][1]);
                ui.setEmail(data[i][2]);
                ui.setRoleName(data[i][3]);
                ui.setIsActive(actives[i]);
                ui.setCreatedDate(createdDates[i]);
                ui.setLastLogin(now);
                ui.setPasswordHash("hash" + (i + 1));
                u = FillEntity.MapUIToDomain(ui);
                // Attempt to assign an id if possible
                try {
                    java.lang.reflect.Field f = u.getClass().getDeclaredField("UserId");
                    f.setAccessible(true);
                    f.setInt(u, nextId);
                    nextId++;
                } catch (Exception ignored) {
                    // If we cannot set, rely on AddUser to assign an ID
                }
            }
            // Ensure IDs are assigned to seed data
            ensureIdForDomain(u);
            users.add(u);
            nextId = Math.max(nextId, extractUserId(u) + 1);
        }
    }

    private void ensureIdForDomain(UserDomain u) {
        // Try to set UserId if it's not set (best effort)
        try {
            java.lang.reflect.Field f = u.getClass().getDeclaredField("UserId");
            f.setAccessible(true);
            int current = f.getInt(u);
            if (current <= 0) {
                f.setInt(u, nextId);
                nextId++;
            }
        } catch (Exception ignored) {
            // If reflection fails, rely on nextId for future inserts
        }
    }

    private int extractUserId(UserDomain u) {
        try {
            java.lang.reflect.Field f = u.getClass().getDeclaredField("UserId");
            f.setAccessible(true);
            Object val = f.get(u);
            return (val == null) ? 0 : (Integer) val;
        } catch (Exception e) {
            return 0;
        }
    }

    @Override
    public java.util.List<UserUI> GetAllUsers() {
        synchronized (lock) {
            return users.stream()
                        .map(FillEntity::MapDomainToUI)
                        .collect(Collectors.toUnmodifiableList());
        }
    }

    @Override
    public void AddUser(UserUI user) {
        if (user == null) throw new IllegalArgumentException("User cannot be null");
        synchronized (lock) {
            UserDomain domain = FillEntity.MapUIToDomain(user);
            // Assign unique ID
            int id = nextId++;
            try {
                java.lang.reflect.Field f = domain.getClass().getDeclaredField("UserId");
                f.setAccessible(true);
                f.setInt(domain, id);
            } catch (Exception e) {
                throw new RuntimeException("Failed to assign user id", e);
            }
            // Add to storage
            users.add(domain);
        }
    }

    @Override
    public void UpdateUser(UserUI user) {
        if (user == null) throw new IllegalArgumentException("User cannot be null");
        synchronized (lock) {
            UserDomain updated = FillEntity.MapUIToDomain(user);
            int id = extractUserId(updated);
            if (id <= 0) {
                throw new IllegalArgumentException("Invalid user id for update");
            }
            int idx = -1;
            for (int i = 0; i < users.size(); i++) {
                if (extractUserId(users.get(i)) == id) {
                    idx = i;
                    break;
                }
            }
            if (idx == -1) throw new IllegalArgumentException("User not found: " + id);
            // Replace entire object to preserve immutability of IDs after mapping
            users.set(idx, updated);
        }
    }

    @Override
    public void DeleteUser(int userId) {
        if (userId <= 0) throw new IllegalArgumentException("Invalid user id");
        synchronized (lock) {
            int idx = -1;
            for (int i = 0; i < users.size(); i++) {
                if (extractUserId(users.get(i)) == userId) {
                    idx = i;
                    break;
                }
            }
            if (idx == -1) throw new IllegalArgumentException("User not found: " + userId);
            users.remove(idx);
        }
    }

    @Override
    public java.util.Optional<UserUI> GetById(int userId) {
        if (userId <= 0) return java.util.Optional.empty();
        synchronized (lock) {
            for (UserDomain u : users) {
                if (extractUserId(u) == userId) {
                    return java.util.Optional.of(FillEntity.MapDomainToUI(u));
                }
            }
        }
        return java.util.Optional.empty();
    }

    private int extractUserId(UserDomain u) {
        try {
            java.lang.reflect.Field f = u.getClass().getDeclaredField("UserId");
            f.setAccessible(true);
            Object val = f.get(u);
            return (val == null) ? 0 : (Integer) val;
        } catch (Exception e) {
            return 0;
        }
    }
}