package iOS.Source.Repositories;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

public class VendorsRepoFileStore implements VendorsRepoFileStore.VendorsRepoProtocol {

    public static class VendorModel {
        public String id;
        public String code;
        public String name;

        public VendorModel() {}

        public VendorModel(String id, String code, String name) {
            this.id = id;
            this.code = code;
            this.name = name;
        }
    }

    public interface VendorsRepoProtocol {
        void LoadAll(Callback<List<VendorModel>> callback);
        void SaveAll(List<VendorModel> vendors, Callback<Void> callback);
        void Create(VendorModel vendor, Callback<VendorModel> callback);
        void Update(VendorModel vendor, Callback<VendorModel> callback);
        void Delete(String id, Callback<Void> callback);
    }

    public interface Callback<T> {
        void onSuccess(T value);
        void onFailure(Exception e);
    }

    public interface MainThreadDispatcher {
        void post(Runnable r);
    }

    private final File vendorsFile;
    private final ExecutorService diskExecutor;
    private final MainThreadDispatcher mainThreadDispatcher;

    public VendorsRepoFileStore() {
        this(new File(System.getProperty("user.home"), "Documents"), new MainThreadDispatcher() {
            @Override
            public void post(Runnable r) {
                r.run();
            }
        });
    }

    public VendorsRepoFileStore(File documentsDir, MainThreadDispatcher dispatcher) {
        File dir = (documentsDir != null) ? documentsDir : new File(System.getProperty("user.home"), "Documents");
        if (!dir.exists()) {
            dir.mkdirs();
        }
        this.vendorsFile = new File(dir, "Vendors.json");
        this.diskExecutor = Executors.newSingleThreadExecutor();
        this.mainThreadDispatcher = dispatcher != null ? dispatcher : new MainThreadDispatcher() {
            @Override
            public void post(Runnable r) {
                r.run();
            }
        };
    }

    @Override
    public void LoadAll(final Callback<List<VendorModel>> callback) {
        diskExecutor.execute(() -> {
            try {
                if (!vendorsFile.exists()) {
                    List<VendorModel> empty = new ArrayList<>();
                    mainThreadDispatcher.post(() -> callback.onSuccess(empty));
                    return;
                }
                String content = new String(Files.readAllBytes(vendorsFile.toPath()), StandardCharsets.UTF_8);
                content = content == null ? "" : content.trim();
                List<VendorModel> list = new ArrayList<>();
                if (content.isEmpty()) {
                    mainThreadDispatcher.post(() -> callback.onSuccess(list));
                    return;
                }
                JSONArray arr;
                try {
                    arr = new JSONArray(content);
                } catch (JSONException e) {
                    throw e;
                }
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject obj = arr.getJSONObject(i);
                    String id = obj.optString("id", null);
                    String code = obj.optString("code", null);
                    String name = obj.optString("name", null);
                    list.add(new VendorModel(id, code, name));
                }
                mainThreadDispatcher.post(() -> callback.onSuccess(list));
            } catch (Exception e) {
                mainThreadDispatcher.post(() -> callback.onFailure(e));
            }
        });
    }

    @Override
    public void SaveAll(final List<VendorModel> vendors, final Callback<Void> callback) {
        diskExecutor.execute(() -> {
            try {
                ensureParentDirs(vendorsFile);
                JSONArray arr = new JSONArray();
                if (vendors != null) {
                    for (VendorModel v : vendors) {
                        JSONObject o = new JSONObject();
                        o.put("id", v.id);
                        o.put("code", v.code);
                        o.put("name", v.name);
                        arr.put(o);
                    }
                }
                String json = arr.toString();
                try (FileOutputStream fos = new FileOutputStream(vendorsFile)) {
                    fos.write(json.getBytes(StandardCharsets.UTF_8));
                }
                final Void v = null;
                mainThreadDispatcher.post(() -> callback.onSuccess(v));
            } catch (Exception e) {
                mainThreadDispatcher.post(() -> callback.onFailure(e));
            }
        });
    }

    @Override
    public void Create(final VendorModel vendor, final Callback<VendorModel> callback) {
        LoadAll(new Callback<List<VendorModel>>() {
            @Override
            public void onSuccess(List<VendorModel> list) {
                String code = vendor != null ? vendor.code : null;
                if (code == null || code.trim().isEmpty()) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor code must be non-empty.")));
                    return;
                }
                String normCode = normalizeCode(code);
                if (!isCodeUnique(list, normCode, null)) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor code must be unique (case-insensitive).")));
                    return;
                }
                VendorModel newVendor = new VendorModel(UUID.randomUUID().toString(), vendor.code, vendor.name);
                list.add(newVendor);
                SaveAll(list, new Callback<Void>() {
                    @Override
                    public void onSuccess(Void aVoid) {
                        mainThreadDispatcher.post(() -> callback.onSuccess(newVendor));
                    }

                    @Override
                    public void onFailure(Exception e) {
                        mainThreadDispatcher.post(() -> callback.onFailure(e));
                    }
                });
            }

            @Override
            public void onFailure(Exception e) {
                mainThreadDispatcher.post(() -> callback.onFailure(e));
            }
        });
    }

    @Override
    public void Update(final VendorModel vendor, final Callback<VendorModel> callback) {
        if (vendor == null || vendor.id == null) {
            mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor must have an id.")));
            return;
        }
        LoadAll(new Callback<List<VendorModel>>() {
            @Override
            public void onSuccess(List<VendorModel> list) {
                VendorModel existing = null;
                for (VendorModel v : list) {
                    if (v.id != null && v.id.equals(vendor.id)) {
                        existing = v;
                        break;
                    }
                }
                if (existing == null) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor not found.")));
                    return;
                }
                String code = vendor.code;
                if (code == null || code.trim().isEmpty()) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor code must be non-empty.")));
                    return;
                }
                String normCode = normalizeCode(code);
                if (!isCodeUnique(list, normCode, vendor.id)) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor code must be unique (case-insensitive).")));
                    return;
                }
                for (int i = 0; i < list.size(); i++) {
                    if (list.get(i).id.equals(vendor.id)) {
                        list.set(i, new VendorModel(vendor.id, vendor.code, vendor.name));
                        break;
                    }
                }
                SaveAll(list, new Callback<Void>() {
                    @Override
                    public void onSuccess(Void aVoid) {
                        mainThreadDispatcher.post(() -> callback.onSuccess(vendor));
                    }

                    @Override
                    public void onFailure(Exception e) {
                        mainThreadDispatcher.post(() -> callback.onFailure(e));
                    }
                });
            }

            @Override
            public void onFailure(Exception e) {
                mainThreadDispatcher.post(() -> callback.onFailure(e));
            }
        });
    }

    @Override
    public void Delete(final String id, final Callback<Void> callback) {
        LoadAll(new Callback<List<VendorModel>>() {
            @Override
            public void onSuccess(List<VendorModel> list) {
                boolean removed = false;
                for (int i = 0; i < list.size(); i++) {
                    if (list.get(i).id != null && list.get(i).id.equals(id)) {
                        list.remove(i);
                        removed = true;
                        break;
                    }
                }
                if (!removed) {
                    mainThreadDispatcher.post(() -> callback.onFailure(new Exception("Vendor not found.")));
                    return;
                }
                SaveAll(list, new Callback<Void>() {
                    @Override
                    public void onSuccess(Void aVoid) {
                        mainThreadDispatcher.post(() -> callback.onSuccess(null));
                    }

                    @Override
                    public void onFailure(Exception e) {
                        mainThreadDispatcher.post(() -> callback.onFailure(e));
                    }
                });
            }

            @Override
            public void onFailure(Exception e) {
                mainThreadDispatcher.post(() -> callback.onFailure(e));
            }
        });
    }

    private static String normalizeCode(String code) {
        return code == null ? null : code.trim().toUpperCase();
    }

    private boolean isCodeUnique(List<VendorModel> list, String code, String excludeId) {
        String target = normalizeCode(code);
        if (target == null) return true;
        for (VendorModel v : list) {
            if (excludeId != null && excludeId.equals(v.id)) continue;
            String other = normalizeCode(v.code);
            if (target.equals(other)) return false;
        }
        return true;
    }

    private void ensureParentDirs(File f) {
        File parent = f.getParentFile();
        if (parent != null && !parent.exists()) {
            parent.mkdirs();
        }
    }

    // Expose for testing or external access if needed
    public File getVendorsFile() {
        return vendorsFile;
    }
}