package com.myapp.util;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.ResourceBundle;
import java.util.UUID;

import com.myapp.model.VendorFormModel;
import com.myapp.model.VendorModel;
import com.myapp.repository.VendorRepository;

public class FillEntity {

    private final VendorRepository repository;

    public FillEntity(VendorRepository repository) {
        this.repository = repository;
    }

    public VendorModel mapFormToVendor(VendorFormModel formModel, VendorModel existingVendor) {
        VendorModel target = existingVendor != null ? existingVendor : new VendorModel();
        if (formModel != null) {
            if (formModel.getCode() != null) target.setCode(formModel.getCode());
            if (formModel.getName() != null) target.setName(formModel.getName());
            if (formModel.getContactPerson() != null) target.setContactPerson(formModel.getContactPerson());
            if (formModel.getPhone() != null) target.setPhone(formModel.getPhone());
            if (formModel.getEmail() != null) target.setEmail(formModel.getEmail());
            if (formModel.getAddress() != null) target.setAddress(formModel.getAddress());
            if (formModel.getCity() != null) target.setCity(formModel.getCity());
            if (formModel.getState() != null) target.setState(formModel.getState());
            if (formModel.getCountry() != null) target.setCountry(formModel.getCountry());
            if (formModel.getPostalCode() != null) target.setPostalCode(formModel.getPostalCode());
            if (formModel.getTaxId() != null) target.setTaxId(formModel.getTaxId());
            if (formModel.getWebsite() != null) target.setWebsite(formModel.getWebsite());
            if (formModel.getNotes() != null) target.setNotes(formModel.getNotes());
        }
        return target;
    }

    public VendorFormModel mapVendorToForm(VendorModel vendor) {
        VendorFormModel form = new VendorFormModel();
        if (vendor != null) {
            form.setCode(vendor.getCode());
            form.setName(vendor.getName());
            form.setContactPerson(vendor.getContactPerson());
            form.setPhone(vendor.getPhone());
            form.setEmail(vendor.getEmail());
            form.setAddress(vendor.getAddress());
            form.setCity(vendor.getCity());
            form.setState(vendor.getState());
            form.setCountry(vendor.getCountry());
            form.setPostalCode(vendor.getPostalCode());
            form.setTaxId(vendor.getTaxId());
            form.setWebsite(vendor.getWebsite());
            form.setNotes(vendor.getNotes());
        }
        return form;
    }

    public List<String> validateVendor(VendorModel vendor) {
        List<String> errors = new ArrayList<>();
        Locale locale = Locale.getDefault();
        if (vendor == null) {
            errors.add(getMessage("vendor.null", locale));
            return errors;
        }

        if (vendor.getCode() == null || vendor.getCode().trim().isEmpty()) {
            errors.add(getMessage("vendor.code.required", locale));
        } else if (vendor.getCode().length() > 50) {
            errors.add(getMessage("vendor.code.invalidLength", locale));
        }

        if (vendor.getName() == null || vendor.getName().trim().isEmpty()) {
            errors.add(getMessage("vendor.name.required", locale));
        } else if (vendor.getName().length() > 100) {
            errors.add(getMessage("vendor.name.invalidLength", locale));
        }

        if (vendor.getEmail() != null && !vendor.getEmail().trim().isEmpty()) {
            if (!isValidEmail(vendor.getEmail())) {
                errors.add(getMessage("vendor.email.invalid", locale));
            }
        }

        if (vendor.getPostalCode() != null && vendor.getPostalCode().length() > 20) {
            errors.add(getMessage("vendor.postalCode.invalid", locale));
        }
        if (vendor.getPhone() != null && vendor.getPhone().length() > 25) {
            errors.add(getMessage("vendor.phone.invalid", locale));
        }
        if (vendor.getWebsite() != null && vendor.getWebsite().length() > 100) {
            errors.add(getMessage("vendor.website.invalid", locale));
        }
        if (vendor.getTaxId() != null && vendor.getTaxId().length() > 50) {
            errors.add(getMessage("vendor.taxId.invalid", locale));
        }
        if (vendor.getAddress() != null && vendor.getAddress().length() > 200) {
            errors.add(getMessage("vendor.address.invalid", locale));
        }
        if (vendor.getCity() != null && vendor.getCity().length() > 50) {
            errors.add(getMessage("vendor.city.invalid", locale));
        }
        if (vendor.getState() != null && vendor.getState().length() > 50) {
            errors.add(getMessage("vendor.state.invalid", locale));
        }
        if (vendor.getCountry() != null && vendor.getCountry().length() > 50) {
            errors.add(getMessage("vendor.country.invalid", locale));
        }
        if (vendor.getNotes() != null && vendor.getNotes().length() > 1000) {
            errors.add(getMessage("vendor.notes.invalid", locale));
        }

        if (vendor.getCode() != null && !vendor.getCode().trim().isEmpty()) {
            UUID excludeId = vendor.getId();
            if (!isUniqueCode(vendor.getCode(), excludeId)) {
                errors.add(getMessage("vendor.code.unique", locale));
            }
        }

        return errors;
    }

    private boolean isUniqueCode(String vendorCode, UUID excludeId) {
        if (repository == null) return true;
        if (vendorCode == null) return true;
        VendorModel existing = repository.findByCode(vendorCode);
        if (existing == null) return true;
        UUID existingId = existing.getId();
        if (excludeId != null && existingId != null && excludeId.equals(existingId)) {
            return true;
        }
        return false;
    }

    private boolean isValidEmail(String email) {
        String regex = "(?:[a-zA-Z0-9!#$%&'*+/=?^_`{|}~-]+(?:\\.[a-zA-Z0-9!#$%&'*+/=?^_`{|}~-]+)*|\"(?:[^\\\\\"]|\\\\.)*\")@(?:(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?\\.)+[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?|\\[(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)(?:\\.(?!$)|$)){4}|[A-Za-z0-9-]*\\.[A-Za-z0-9-]+\\])";
        return email.matches(regex);
    }

    private String getMessage(String key, Locale locale) {
        try {
            ResourceBundle rb = ResourceBundle.getBundle("messages", locale);
            if (rb.containsKey(key)) return rb.getString(key);
        } catch (Exception ignored) {}
        switch (key) {
            case "vendor.null": return "Vendor is null.";
            case "vendor.code.required": return "Code is required.";
            case "vendor.code.invalidLength": return "Code must be at most 50 characters.";
            case "vendor.name.required": return "Name is required.";
            case "vendor.name.invalidLength": return "Name must be at most 100 characters.";
            case "vendor.email.invalid": return "Invalid email address.";
            case "vendor.postalCode.invalid": return "Postal code must be at most 20 characters.";
            case "vendor.phone.invalid": return "Phone must be at most 25 characters.";
            case "vendor.website.invalid": return "Website must be at most 100 characters.";
            case "vendor.taxId.invalid": return "Tax ID must be at most 50 characters.";
            case "vendor.address.invalid": return "Address must be at most 200 characters.";
            case "vendor.city.invalid": return "City must be at most 50 characters.";
            case "vendor.state.invalid": return "State must be at most 50 characters.";
            case "vendor.country.invalid": return "Country must be at most 50 characters.";
            case "vendor.notes.invalid": return "Notes must be at most 1000 characters.";
            case "vendor.code.unique": return "Code must be unique.";
            default: return key;
        }
    }
}