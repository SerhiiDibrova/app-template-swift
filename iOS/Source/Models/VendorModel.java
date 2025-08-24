package com.vendorapp.models;

import java.io.Serializable;
import java.util.Map;
import java.util.UUID;
import java.util.Objects;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

public class VendorModel implements Serializable {
    private static final long serialVersionUID = 1L;

    private final UUID id;
    private final String code;
    private final String name;
    private final String contactPerson;
    private final String phone;
    private final String email;
    private final String address;
    private final String city;
    private final String state;
    private final String country;
    private final String postalCode;
    private final String taxId;
    private final String website;
    private final String notes;

    public VendorModel() {
        this(UUID.randomUUID(), "", "", "", "", "", "", "", "", "", "", "", "", "");
    }

    public VendorModel(UUID id,
                       String code,
                       String name,
                       String contactPerson,
                       String phone,
                       String email,
                       String address,
                       String city,
                       String state,
                       String country,
                       String postalCode,
                       String taxId,
                       String website,
                       String notes) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.contactPerson = contactPerson;
        this.phone = phone;
        this.email = email;
        this.address = address;
        this.city = city;
        this.state = state;
        this.country = country;
        this.postalCode = postalCode;
        this.taxId = taxId;
        this.website = website;
        this.notes = notes;
    }

    public static VendorModel fromMap(Map<String, Object> map) {
        if (map == null) {
            return new VendorModel();
        }
        UUID id = null;
        Object v = map.get("id");
        if (v != null) {
            if (v instanceof UUID) {
                id = (UUID) v;
            } else {
                try {
                    id = UUID.fromString(v.toString());
                } catch (IllegalArgumentException e) {
                    id = null;
                }
            }
        }

        String code = asString(map.get("code"));
        String name = asString(map.get("name"));
        String contactPerson = asString(map.get("contactPerson"));
        String phone = asString(map.get("phone"));
        String email = asString(map.get("email"));
        String address = asString(map.get("address"));
        String city = asString(map.get("city"));
        String state = asString(map.get("state"));
        String country = asString(map.get("country"));
        String postalCode = asString(map.get("postalCode"));
        String taxId = asString(map.get("taxId"));
        String website = asString(map.get("website"));
        String notes = asString(map.get("notes"));

        return new VendorModel(id, code, name, contactPerson, phone, email, address, city, state, country, postalCode, taxId, website, notes);
    }

    private static String asString(Object o) {
        return o == null ? "" : o.toString();
    }

    public String toJson() {
        try {
            ObjectMapper mapper = new ObjectMapper();
            return mapper.writeValueAsString(this);
        } catch (Exception e) {
            return "{}";
        }
    }

    public static VendorModel fromJson(String json) {
        if (json == null || json.trim().isEmpty()) {
            return new VendorModel();
        }
        try {
            ObjectMapper mapper = new ObjectMapper();
            JsonNode node = mapper.readTree(json);
            UUID id = null;
            JsonNode idNode = node.get("id");
            if (idNode != null && !idNode.isNull()) {
                String idStr = idNode.asText();
                if (idStr != null && !idStr.isEmpty()) {
                    id = UUID.fromString(idStr);
                }
            }

            String code = node.has("code") ? node.get("code").asText() : "";
            String name = node.has("name") ? node.get("name").asText() : "";
            String contactPerson = node.has("contactPerson") ? node.get("contactPerson").asText() : "";
            String phone = node.has("phone") ? node.get("phone").asText() : "";
            String email = node.has("email") ? node.get("email").asText() : "";
            String address = node.has("address") ? node.get("address").asText() : "";
            String city = node.has("city") ? node.get("city").asText() : "";
            String state = node.has("state") ? node.get("state").asText() : "";
            String country = node.has("country") ? node.get("country").asText() : "";
            String postalCode = node.has("postalCode") ? node.get("postalCode").asText() : "";
            String taxId = node.has("taxId") ? node.get("taxId").asText() : "";
            String website = node.has("website") ? node.get("website").asText() : "";
            String notes = node.has("notes") ? node.get("notes").asText() : "";

            return new VendorModel(id, code, name, contactPerson, phone, email, address, city, state, country, postalCode, taxId, website, notes);
        } catch (Exception e) {
            return new VendorModel();
        }
    }

    // Getters
    public UUID getId() { return id; }
    public String getCode() { return code; }
    public String getName() { return name; }
    public String getContactPerson() { return contactPerson; }
    public String getPhone() { return phone; }
    public String getEmail() { return email; }
    public String getAddress() { return address; }
    public String getCity() { return city; }
    public String getState() { return state; }
    public String getCountry() { return country; }
    public String getPostalCode() { return postalCode; }
    public String getTaxId() { return taxId; }
    public String getWebsite() { return website; }
    public String getNotes() { return notes; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;

        VendorModel that = (VendorModel) o;

        if (this.id != null && that.id != null) {
            return this.id.equals(that.id);
        }

        return Objects.equals(id, that.id) &&
                Objects.equals(code, that.code) &&
                Objects.equals(name, that.name) &&
                Objects.equals(contactPerson, that.contactPerson) &&
                Objects.equals(phone, that.phone) &&
                Objects.equals(email, that.email) &&
                Objects.equals(address, that.address) &&
                Objects.equals(city, that.city) &&
                Objects.equals(state, that.state) &&
                Objects.equals(country, that.country) &&
                Objects.equals(postalCode, that.postalCode) &&
                Objects.equals(taxId, that.taxId) &&
                Objects.equals(website, that.website) &&
                Objects.equals(notes, that.notes);
    }

    @Override
    public int hashCode() {
        if (id != null) {
            return id.hashCode();
        }
        return Objects.hash(code, name, contactPerson, phone, email, address, city, state, country, postalCode, taxId, website, notes);
    }

    @Override
    public String toString() {
        return "VendorModel{" +
                "id=" + id +
                ", code='" + code + '\'' +
                ", name='" + name + '\'' +
                ", contactPerson='" + contactPerson + '\'' +
                ", phone='" + phone + '\'' +
                ", email='" + email + '\'' +
                ", address='" + address + '\'' +
                ", city='" + city + '\'' +
                ", state='" + state + '\'' +
                ", country='" + country + '\'' +
                ", postalCode='" + postalCode + '\'' +
                ", taxId='" + taxId + '\'' +
                ", website='" + website + '\'' +
                ", notes='" + notes + '\'' +
                '}';
    }
}