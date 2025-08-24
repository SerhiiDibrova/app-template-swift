package com.example.expenses.repository;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.logging.Level;
import java.util.logging.Logger;

public class CategoryRepo {

    public static class Category {
        private final String id;
        private final String name;
        private final boolean expenseRelevant;

        public Category(String id, String name, boolean expenseRelevant) {
            this.id = id;
            this.name = name;
            this.expenseRelevant = expenseRelevant;
        }

        public String getId() {
            return id;
        }

        public String getName() {
            return name;
        }

        public boolean isExpenseRelevant() {
            return expenseRelevant;
        }
    }

    public static class FillEntity {
        private final String id;
        private final String displayName;

        public FillEntity(String id, String displayName) {
            this.id = id;
            this.displayName = displayName;
        }

        public String getId() {
            return id;
        }

        public String getDisplayName() {
            return displayName;
        }
    }

    public static class SeedSpec {
        public final String id;
        public final String name;
        public final boolean expenseRelevant;

        public SeedSpec(String id, String name, boolean expenseRelevant) {
            this.id = id;
            this.name = name;
            this.expenseRelevant = expenseRelevant;
        }
    }

    public interface CacheObserver {
        void onCategoriesRefreshed(List<FillEntity> fillEntities);
    }

    private final Object lock = new Object();
    private List<Category> cache = new ArrayList<>();
    private long lastLoaded = 0;
    private final long cacheTTLMs;
    private final List<SeedSpec> seedSpecs;
    private final List<CacheObserver> observers = new CopyOnWriteArrayList<>();
    private static final Logger LOGGER = Logger.getLogger(CategoryRepo.class.getName());

    public CategoryRepo() {
        this(new ArrayList<>(), 5 * 60 * 1000L);
    }

    public CategoryRepo(List<SeedSpec> seedSpecs, long cacheTTLMs) {
        this.seedSpecs = (seedSpecs != null) ? new ArrayList<>(seedSpecs) : new ArrayList<>();
        this.cacheTTLMs = (cacheTTLMs > 0) ? cacheTTLMs : 5 * 60 * 1000L;
    }

    private List<Category> seedCategories() {
        List<Category> seed = new ArrayList<>();
        if (seedSpecs.isEmpty()) {
            seed.add(new Category("cat_housing", "Housing", true));
            seed.add(new Category("cat_food", "Food", true));
            seed.add(new Category("cat_transport", "Transport", true));
            seed.add(new Category("cat_utilities", "Utilities", true));
            seed.add(new Category("cat_healthcare", "Healthcare", true));
            seed.add(new Category("cat_entertainment", "Entertainment", true));
            seed.add(new Category("cat_education", "Education", true));
            seed.add(new Category("cat_clothing", "Clothing", true));
            seed.add(new Category("cat_other", "Other", true));
        } else {
            for (SeedSpec s : seedSpecs) {
                seed.add(new Category(s.id, s.name, s.expenseRelevant));
            }
        }
        return seed;
    }

    public List<Category> getCategoriesForExpense() {
        return getCategoriesForExpense(false);
    }

    public List<Category> getCategoriesForExpense(boolean includeAll) {
        synchronized (lock) {
            long now = System.currentTimeMillis();
            if (cache.isEmpty() || (now - lastLoaded) > cacheTTLMs) {
                cache = seedCategories();
                lastLoaded = now;
                LOGGER.info("Loaded category cache with " + cache.size() + " items.");
            }
            if (includeAll) {
                return new ArrayList<>(cache);
            } else {
                List<Category> filtered = new ArrayList<>();
                for (Category c : cache) {
                    if (c.isExpenseRelevant()) {
                        filtered.add(c);
                    }
                }
                return filtered;
            }
        }
    }

    public List<FillEntity> getFillEntitiesForExpense() {
        List<FillEntity> result = new ArrayList<>();
        for (Category c : getCategoriesForExpense()) {
            result.add(new FillEntity(c.getId(), c.getName()));
        }
        return result;
    }

    public void refreshCategories() {
        synchronized (lock) {
            try {
                cache = seedCategories();
                lastLoaded = System.currentTimeMillis();
                LOGGER.info("Category cache refreshed with " + cache.size() + " items.");
                notifyObservers();
            } catch (Exception e) {
                LOGGER.log(Level.SEVERE, "Error refreshing category cache", e);
            }
        }
    }

    public java.util.Optional<Category> getCategoryById(String id) {
        synchronized (lock) {
            for (Category c : cache) {
                if (c.getId().equals(id)) return java.util.Optional.of(c);
            }
            for (Category c : seedCategories()) {
                if (c.getId().equals(id)) return java.util.Optional.of(c);
            }
            return java.util.Optional.empty();
        }
    }

    private void notifyObservers() {
        List<FillEntity> fill = getFillEntitiesForExpense();
        for (CacheObserver o : observers) {
            try {
                o.onCategoriesRefreshed(new ArrayList<>(fill));
            } catch (Exception ex) {
                LOGGER.log(Level.WARNING, "Observer threw exception", ex);
            }
        }
    }

    public void addObserver(CacheObserver observer) {
        if (observer != null) observers.add(observer);
    }

    public void removeObserver(CacheObserver observer) {
        observers.remove(observer);
    }
}