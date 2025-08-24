package com.example.vendors.repositories;

public interface VendorsRepoProtocol {
    class VendorModel {
        private java.util.UUID id;
        private String code;
        private String name;
        private String description;

        public VendorModel() {}

        public VendorModel(java.util.UUID id, String code, String name, String description) {
            this.id = id;
            this.code = code;
            this.name = name;
            this.description = description;
        }

        public java.util.UUID getId() { return id; }
        public void setId(java.util.UUID id) { this.id = id; }

        public String getCode() { return code; }
        public void setCode(String code) { this.code = code; }

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
    }

    class RepoError {
        private final String message;
        private final boolean localized;

        public RepoError(String message) {
            this(message, true);
        }

        public RepoError(String message, boolean localized) {
            this.message = message;
            this.localized = localized;
        }

        public String getMessage() { return message; }
        public boolean isLocalized() { return localized; }
    }

    class Result<T, E> {
        private final boolean success;
        private final T value;
        private final E error;

        private Result(T value, E error, boolean success) {
            this.value = value;
            this.error = error;
            this.success = success;
        }

        public static <T, E> Result<T, E> Success(T value) {
            return new Result<>(value, null, true);
        }

        public static <T, E> Result<T, E> Failure(E error) {
            return new Result<>(null, error, false);
        }

        public boolean isSuccess() { return success; }
        public T getValue() { return value; }
        public E getError() { return error; }
    }

    VendorModel[] GetAll();
    VendorModel GetById(java.util.UUID id);
    Result<VendorModel, RepoError> Create(VendorModel vendor);
    Result<VendorModel, RepoError> Update(VendorModel vendor);
    Result<Void, RepoError> Delete(java.util.UUID id);
}