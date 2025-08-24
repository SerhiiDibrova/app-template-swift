package com.example.di;

import java.util.*;
import java.util.function.Supplier;

public class DIContainer {

    private final UserRepo userRepo;
    private final FillEntityMapper fillEntityMapper;
    private final ServiceRegistry registry;

    private DIContainer(UserRepo userRepo, FillEntityMapper fillEntityMapper) {
        this.userRepo = userRepo;
        this.fillEntityMapper = fillEntityMapper;
        this.registry = new ServiceRegistry();
        this.registry.register(UserRepo.class, userRepo);
        this.registry.register(FillEntityMapper.class, fillEntityMapper);
    }

    private static class Holder {
        private static final DIContainer INSTANCE = new DIContainer(new InMemoryUserRepo(), new FillEntityMapper());
    }

    public static DIContainer getInstance() {
        return Holder.INSTANCE;
    }

    public UserRepo getUserRepo() {
        return userRepo;
    }

    public FillEntityMapper getFillEntityMapper() {
        return fillEntityMapper;
    }

    public FormUserViewController provideFormUserViewController() {
        return new FormUserViewController(userRepo, fillEntityMapper);
    }

    public <T> T getService(Class<T> cls) {
        @SuppressWarnings("unchecked")
        Supplier<T> supplier = (Supplier<T>) registry.get(cls);
        if (supplier == null) {
            return null;
        }
        return supplier.get();
    }

    public <T> void registerService(Class<T> cls, Supplier<T> supplier) {
        registry.register(cls, supplier);
    }

    static class ServiceRegistry {
        private final Map<Class<?>, Supplier<?>> services = new HashMap<>();

        void register(Class<?> key, Object value) {
            // If value is a Supplier, store it; otherwise wrap it into a Supplier
            if (value instanceof Supplier) {
                services.put(key, value);
            } else {
                services.put(key, () -> value);
            }
        }

        Supplier<?> get(Class<?> key) {
            return services.get(key);
        }
    }
}

interface UserRepo {
    List<User> getAllUsers();
    User getUserById(String id);
    void addUser(User user);
    void updateUser(User user);
    void deleteUser(String id);
}

class User {
    private String id;
    private String name;
    private int age;

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }
}

class FillEntity {
    private String id;
    private String name;
    private int age;

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }
}

class FillEntityMapper {
    public FillEntity toFillEntity(User user) {
        if (user == null) {
            return null;
        }
        FillEntity fe = new FillEntity();
        fe.setId(user.getId());
        fe.setName(user.getName());
        fe.setAge(user.getAge());
        return fe;
    }

    public User fromFillEntity(FillEntity fe) {
        if (fe == null) {
            return null;
        }
        User user = new User();
        user.setId(fe.getId());
        user.setName(fe.getName());
        user.setAge(fe.getAge());
        return user;
    }
}

class InMemoryUserRepo implements UserRepo {
    private final Map<String, User> store = new HashMap<>();

    @Override
    public List<User> getAllUsers() {
        return new ArrayList<>(store.values());
    }

    @Override
    public User getUserById(String id) {
        return store.get(id);
    }

    @Override
    public void addUser(User user) {
        if (user.getId() == null || user.getId().isEmpty()) {
            user.setId(UUID.randomUUID().toString());
        }
        store.put(user.getId(), user);
    }

    @Override
    public void updateUser(User user) {
        if (user != null && user.getId() != null) {
            store.put(user.getId(), user);
        }
    }

    @Override
    public void deleteUser(String id) {
        store.remove(id);
    }
}

class FormUserViewController {
    private final UserRepo userRepo;
    private final FillEntityMapper mapper;

    public FormUserViewController(UserRepo userRepo, FillEntityMapper mapper) {
        this.userRepo = userRepo;
        this.mapper = mapper;
    }

    public List<User> loadUsers() {
        return userRepo.getAllUsers();
    }

    public void submitFillEntity(FillEntity fillEntity) {
        if (fillEntity == null) {
            return;
        }
        User user = mapper.fromFillEntity(fillEntity);
        if (user == null) {
            return;
        }
        if (user.getId() == null || user.getId().isEmpty()) {
            user.setId(UUID.randomUUID().toString());
            userRepo.addUser(user);
        } else {
            userRepo.updateUser(user);
        }
    }

    public FillEntity prepareFillEntityForUser(String userId) {
        if (userId == null) {
            return null;
        }
        User user = userRepo.getUserById(userId);
        return mapper.toFillEntity(user);
    }
}