package com.example.expenses;

import java.util.*;

public class VendorRepo {

    private List<Vendor> cache = null;
    private boolean useCache = true;
    private boolean seeded = false;
    private final Object lock = new Object();

    private List<Vendor> persistentStore = new ArrayList<>();

    public VendorRepo() {
        String flag = System.getProperty("vendor.repo.useCache", "true");
        this.useCache = "true".equalsIgnoreCase(flag);
    }

    public List<Vendor> getAllVendors() throws DataAccessException {
        synchronized (lock) {
            if (cache != null && useCache) {
                return new ArrayList<>(cache);
            }
            try {
                List<Vendor> vendors;
                if (persistenceAvailable()) {
                    vendors = loadFromPersistence();
                } else {
                    vendors = new ArrayList<>();
                }
                if (vendors == null || vendors.isEmpty()) {
                    vendors = seedVendors();
                }
                cache = new ArrayList<>(vendors);
                return new ArrayList<>(vendors);
            } catch (Exception ex) {
                throw new DataAccessException("Failed to load vendors", ex);
            }
        }
    }

    public List<FillEntity> getVendorFillEntities() throws DataAccessException {
        List<Vendor> vendors = getAllVendors();
        List<FillEntity> result = new ArrayList<>();
        for (Vendor v : vendors) {
            result.add(toFillEntity(v));
        }
        return result;
    }

    public void seedVendorsIfNeeded() {
        synchronized (lock) {
            if (!persistentStore.isEmpty()) {
                return;
            }
            List<Vendor> seeds = seedVendors();
            if (useCache) {
                cache = new ArrayList<>(seeds);
            }
        }
    }

    private boolean persistenceAvailable() {
        return "true".equalsIgnoreCase(System.getProperty("vendor.repo.persistent", "false"));
    }

    private List<Vendor> loadFromPersistence() {
        return new ArrayList<>(persistentStore);
    }

    private List<Vendor> seedVendors() {
        List<Vendor> seeds = Arrays.asList(
            new Vendor("vendor-001", "Acme Supplies"),
            new Vendor("vendor-002", "Globex Corp"),
            new Vendor("vendor-003", "Initech"),
            new Vendor("vendor-004", "Stark Industries")
        );
        persistentStore.clear();
        persistentStore.addAll(seeds);
        seeded = true;
        return seeds;
    }

    public static FillEntity toFillEntity(Vendor v) {
        if (v == null) return null;
        return new FillEntity(v.getId(), v.getName());
    }

    public static class DataAccessException extends Exception {
        public DataAccessException(String message, Throwable cause) {
            super(message, cause);
        }
        public DataAccessException(String message) {
            super(message);
        }
    }

    public static class Vendor {
        private String id;
        private String name;

        public Vendor() {}

        public Vendor(String id, String name) {
            this.id = id;
            this.name = name;
        }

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
    }

    public static class FillEntity {
        private String id;
        private String label;

        public FillEntity() {}

        public FillEntity(String id, String label) {
            this.id = id;
            this.label = label;
        }

        public String getId() {
            return id;
        }

        public void setId(String id) {
            this.id = id;
        }

        public String getLabel() {
            return label;
        }

        public void setLabel(String label) {
            this.label = label;
        }
    }

    private boolean seededState() { return seeded; }
}