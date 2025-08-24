package com.vendor.module.tests;

import java.util.*;
import java.util.regex.Pattern;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class VendorModuleTests {

    private VendorsRepo repo;

    @BeforeEach
    void setup() {
        repo = new VendorsRepoFileStore();
        // clear repository state between tests
        for (Vendor v : new ArrayList<>(repo.findAll())) {
            repo.delete(v.getCode());
        }
    }

    @Test
    void testMapFormToVendor_Create_Success() throws ValidationException {
        VendorForm form = new VendorForm("V001", "Vendor One", "vendor1@example.com", null);
        Vendor vendor = FillEntity.mapFormToVendor(form, repo);
        assertEquals("V001", vendor.getCode());
        assertEquals("Vendor One", vendor.getName());
        assertEquals("vendor1@example.com", vendor.getEmail());
    }

    @Test
    void testMapVendorToForm() {
        Vendor vendor = new Vendor("V001", "Vendor One", "vendor1@example.com");
        VendorForm form = FillEntity.mapVendorToForm(vendor);
        assertEquals("V001", form.getCode());
        assertEquals("Vendor One", form.getName());
        assertEquals("vendor1@example.com", form.getEmail());
        assertEquals("V001", form.getOriginalCode());
    }

    @Test
    void testCreateFailsOnDuplicateCode() throws ValidationException {
        repo.save(new Vendor("V001", "Existing", "existing@example.com"));
        VendorForm form = new VendorForm("V001", "New Vendor", "new@example.com", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(form, repo));
    }

    @Test
    void testUpdateAllowsNewCodeIfNotDuplicate() throws ValidationException {
        repo.save(new Vendor("V001", "Existing", "existing@example.com"));
        VendorForm form = new VendorForm("V002", "Existing Updated", "existing_updated@example.com", "V001");
        Vendor vendor = FillEntity.mapFormToVendor(form, repo);
        assertEquals("V002", vendor.getCode());
        assertEquals("Existing Updated", vendor.getName());
        assertEquals("existing_updated@example.com", vendor.getEmail());
    }

    @Test
    void testUpdateFailsOnDuplicateCodeWhenChangingCodeToExisting() throws ValidationException {
        repo.save(new Vendor("V001", "A", "a@example.com"));
        repo.save(new Vendor("V002", "B", "b@example.com"));
        VendorForm form = new VendorForm("V002", "B Updated", "b_updated@example.com", "V001");
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(form, repo));
    }

    @Test
    void testValidationMissingFields() {
        VendorForm f1 = new VendorForm(null, "Name", "name@example.com", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(f1, repo));

        VendorForm f2 = new VendorForm("CODE", null, "name@example.com", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(f2, repo));
    }

    @Test
    void testValidationEmailFormat() {
        VendorForm f = new VendorForm("V003", "Vendor Three", "invalid-email", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(f, repo));
    }

    @Test
    void testValidationLengthConstraints() {
        String longCode = "TOO-LONG-CODE";
        VendorForm f1 = new VendorForm(longCode, "Name", "name@example.com", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(f1, repo));

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 65; i++) sb.append('a');
        VendorForm f2 = new VendorForm("V004", sb.toString(), "name@example.com", null);
        assertThrows(ValidationException.class, () -> FillEntity.mapFormToVendor(f2, repo));
    }

    @Test
    void testRepositoryCRUD() throws ValidationException {
        // Create
        VendorForm formCreate = new VendorForm("V010", "CRUD Vendor", "crud@example.com", null);
        Vendor vCreate = FillEntity.mapFormToVendor(formCreate, repo);
        repo.save(vCreate);
        assertTrue(repo.findAll().stream().anyMatch(v -> "V010".equals(v.getCode())));

        // Read
        Vendor found = repo.findByCode("V010");
        assertNotNull(found);
        assertEquals("CRUD Vendor", found.getName());

        // Update (simulate by deleting old and adding new for this in-memory repo)
        repo.delete("V010");
        VendorForm formUpdate = new VendorForm("V011", "CRUD Vendor Updated", "crud2@example.com", "V010");
        Vendor vUpdate = FillEntity.mapFormToVendor(formUpdate, repo);
        repo.save(vUpdate);
        assertFalse(repo.findAll().stream().anyMatch(v -> "V010".equals(v.getCode())));
        assertTrue(repo.findAll().stream().anyMatch(v -> "V011".equals(v.getCode())));

        // Delete
        repo.delete("V011");
        assertFalse(repo.findAll().stream().anyMatch(v -> "V011".equals(v.getCode())));
    }
}

// Domain object
class Vendor {
    private String code;
    private String name;
    private String email;

    public Vendor(String code, String name, String email) {
        this.code = code;
        this.name = name;
        this.email = email;
    }

    public String getCode() { return code; }
    public String getName() { return name; }
    public String getEmail() { return email; }

    public void setCode(String code) { this.code = code; }
    public void setName(String name) { this.name = name; }
    public void setEmail(String email) { this.email = email; }
}

// Form object
class VendorForm {
    private String code;
    private String name;
    private String email;
    private String originalCode;

    public VendorForm() {}

    public VendorForm(String code, String name, String email, String originalCode) {
        this.code = code;
        this.name = name;
        this.email = email;
        this.originalCode = originalCode;
    }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getOriginalCode() { return originalCode; }
    public void setOriginalCode(String originalCode) { this.originalCode = originalCode; }
}

// Validation exception
class ValidationException extends Exception {
    public ValidationException(String message) {
        super(message);
    }
}

// Mapping helper
class FillEntity {
    private static final int CODE_MAX_LEN = 8;
    private static final int NAME_MAX_LEN = 64;
    private static final Pattern EMAIL_PATTERN =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    public static Vendor mapFormToVendor(VendorForm form, VendorsRepo repo) throws ValidationException {
        if (form.getCode() == null || form.getCode().trim().isEmpty()) {
            throw new ValidationException("Code is required");
        }
        if (form.getName() == null || form.getName().trim().isEmpty()) {
            throw new ValidationException("Name is required");
        }

        String code = form.getCode().trim();
        String name = form.getName().trim();
        String email = form.getEmail() != null ? form.getEmail().trim() : null;

        if (code.length() > CODE_MAX_LEN) {
            throw new ValidationException("Code exceeds maximum length");
        }
        if (name.length() > NAME_MAX_LEN) {
            throw new ValidationException("Name exceeds maximum length");
        }
        if (email != null && !email.isEmpty()) {
            if (!EMAIL_PATTERN.matcher(email).matches()) {
                throw new ValidationException("Invalid email format");
            }
        }

        // Uniqueness checks
        String original = form.getOriginalCode();
        if (original == null) {
            // Create
            if (repo.existsByCode(code)) {
                throw new ValidationException("Code must be unique");
            }
        } else {
            // Update
            if (!code.equals(original) && repo.existsByCode(code)) {
                throw new ValidationException("Code must be unique");
            }
        }

        return new Vendor(code, name, email);
    }

    public static VendorForm mapVendorToForm(Vendor vendor) {
        VendorForm form = new VendorForm();
        form.setCode(vendor.getCode());
        form.setName(vendor.getName());
        form.setEmail(vendor.getEmail());
        form.setOriginalCode(vendor.getCode());
        return form;
    }
}

// Repository interface
interface VendorsRepo {
    boolean existsByCode(String code);
    void save(Vendor vendor);
    void update(Vendor vendor);
    void delete(String code);
    List<Vendor> findAll();
    Vendor findByCode(String code);
}

// In-memory repository implementation (stand-in for VendorsRepoFileStore)
class VendorsRepoFileStore implements VendorsRepo {
    private final Map<String, Vendor> storage = new HashMap<>();

    @Override
    public boolean existsByCode(String code) {
        return storage.containsKey(code);
    }

    @Override
    public void save(Vendor vendor) {
        storage.put(vendor.getCode(), vendor);
    }

    @Override
    public void update(Vendor vendor) {
        // Simple replace by code if exists
        storage.put(vendor.getCode(), vendor);
    }

    @Override
    public void delete(String code) {
        storage.remove(code);
    }

    @Override
    public List<Vendor> findAll() {
        return new ArrayList<>(storage.values());
    }

    @Override
    public Vendor findByCode(String code) {
        return storage.get(code);
    }
}