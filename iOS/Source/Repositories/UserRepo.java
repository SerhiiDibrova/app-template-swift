package iOS.Source.Repositories;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

public class UserRepo implements UserRepo.UserRepository {
    private final Map<Integer, UserRepo.UserDomain> users = new ConcurrentHashMap<>();
    private final AtomicInteger idCounter = new AtomicInteger(0);

    public UserRepo() {
        seedInitialData();
    }

    private void seedInitialData() {
        AddUser(new UserRepo.UserDomain(0, "default", "default@example.com"));
    }

    @Override
    public List<UserRepo.UserDomain> GetAllUsers() {
        return new ArrayList<>(users.values());
    }

    @Override
    public void AddUser(UserRepo.UserDomain user) {
        if (user == null) {
            throw new IllegalArgumentException("user cannot be null");
        }
        String username = user.getUserName();
        String email = user.getEmail();
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("username cannot be null or empty");
        }
        if (email == null || email.trim().isEmpty()) {
            throw new IllegalArgumentException("email cannot be null or empty");
        }
        int newId = idCounter.incrementAndGet();
        UserRepo.UserDomain stored = new UserRepo.UserDomain(newId, username, email);
        users.put(newId, stored);
    }

    @Override
    public void UpdateUser(UserRepo.UserDomain user) {
        if (user == null) {
            throw new IllegalArgumentException("user cannot be null");
        }
        int id = user.getId();
        if (id <= 0) {
            throw new IllegalArgumentException("User id must be positive");
        }
        String username = user.getUserName();
        String email = user.getEmail();
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("username cannot be null or empty");
        }
        if (email == null || email.trim().isEmpty()) {
            throw new IllegalArgumentException("email cannot be null or empty");
        }
        while (true) {
            UserRepo.UserDomain current = users.get(id);
            if (current == null) {
                throw new IllegalArgumentException("User with id " + id + " does not exist.");
            }
            UserRepo.UserDomain updated = new UserRepo.UserDomain(id, username, email);
            boolean replaced = users.replace(id, current, updated);
            if (replaced) {
                break;
            }
        }
    }

    @Override
    public void DeleteUser(int userId) {
        if (userId <= 0) {
            return;
        }
        users.remove(userId);
    }

    @Override
    public UserRepo.UserDomain GetById(int userId) {
        if (userId <= 0) {
            return null;
        }
        return users.get(userId);
    }

    public static class UserDomain {
        private final int id;
        private final String userName;
        private final String email;

        public UserDomain(int id, String userName, String email) {
            this.id = id;
            this.userName = userName;
            this.email = email;
        }

        public int getId() {
            return id;
        }

        public String getUserName() {
            return userName;
        }

        public String getEmail() {
            return email;
        }
    }

    public interface UserRepository {
        List<UserRepo.UserDomain> GetAllUsers();
        void AddUser(UserRepo.UserDomain user);
        void UpdateUser(UserRepo.UserDomain user);
        void DeleteUser(int userId);
        UserRepo.UserDomain GetById(int userId);
    }
}