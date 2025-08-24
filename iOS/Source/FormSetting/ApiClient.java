package com.example.formsetting.api;

import java.io.IOException;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executor;
import java.util.concurrent.ForkJoinPool;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CancellationException;
import java.util.concurrent.atomic.AtomicBoolean;

public final class ApiClient {

    private HttpClient httpClient;
    private URI baseUri;
    private String authToken;
    private final Executor executor;

    public interface Completion {
        void onComplete(Result<byte[]> result);
    }

    public static final class ApiError extends Exception {
        private final int code;
        private final String responseBody;

        public ApiError(int code, String message) {
            this(code, message, null);
        }

        public ApiError(int code, String message, String responseBody) {
            super(message);
            this.code = code;
            this.responseBody = responseBody;
        }

        public int getCode() {
            return code;
        }

        public String getResponseBody() {
            return responseBody;
        }
    }

    public static final class Result<T> {
        private final T data;
        private final ApiError error;

        private Result(T data, ApiError error) {
            this.data = data;
            this.error = error;
        }

        public static <T> Result<T> success(T data) {
            return new Result<>(data, null);
        }

        public static <T> Result<T> failure(ApiError error) {
            return new Result<>(null, error);
        }

        public boolean isSuccess() {
            return error == null;
        }

        public T getData() {
            return data;
        }

        public ApiError getError() {
            return error;
        }
    }

    public interface ApiCall {
        void cancel();
        boolean isCancelled();
    }

    public ApiClient() {
        String base = System.getenv("API_BASE_URL");
        if (base == null || base.isEmpty()) {
            base = "https://localhost:8443/";
        }
        this.baseUri = URI.create(base);
        String token = System.getenv("API_AUTH_TOKEN");
        this.authToken = token;
        this.executor = ForkJoinPool.commonPool();
        this.httpClient = HttpClient.newBuilder()
                .version(HttpClient.Version.HTTP_2)
                .build();
    }

    public ApiClient(String baseUrl, String authToken, Executor executor) {
        if (baseUrl == null || baseUrl.isEmpty()) {
            throw new IllegalArgumentException("baseUrl must be provided");
        }
        this.baseUri = URI.create(baseUrl);
        this.authToken = authToken;
        this.executor = executor != null ? executor : ForkJoinPool.commonPool();
        this.httpClient = HttpClient.newBuilder()
                .version(HttpClient.Version.HTTP_2)
                .build();
    }

    public ApiClient(HttpClient httpClient, String baseUrl, String authToken, Executor executor) {
        if (httpClient == null) {
            throw new IllegalArgumentException("httpClient must be provided");
        }
        if (baseUrl == null || baseUrl.isEmpty()) {
            throw new IllegalArgumentException("baseUrl must be provided");
        }
        this.httpClient = httpClient;
        this.baseUri = URI.create(baseUrl);
        this.authToken = authToken;
        this.executor = executor != null ? executor : ForkJoinPool.commonPool();
    }

    public void setHttpClient(HttpClient httpClient) {
        if (httpClient == null) throw new IllegalArgumentException("httpClient cannot be null");
        this.httpClient = httpClient;
    }

    public ApiCall get(String endpoint, Completion completion) {
        final AtomicBoolean cancelled = new AtomicBoolean(false);
        try {
            URI fullUri = baseUri.resolve(endpoint);
            HttpRequest.Builder requestBuilder = HttpRequest.newBuilder()
                    .uri(fullUri)
                    .GET()
                    .header("Accept", "application/json")
                    .timeout(Duration.ofSeconds(30));
            if (authToken != null && !authToken.isEmpty()) {
                requestBuilder.header("Authorization", "Bearer " + authToken);
            }
            HttpRequest request = requestBuilder
                    .build();

            CompletableFuture<java.net.http.HttpResponse<byte[]>> future = httpClient.sendAsync(request, BodyHandlers.ofByteArray())
                    .whenCompleteAsync((response, ex) -> {
                        if (cancelled.get()) {
                            return;
                        }
                        if (ex != null) {
                            if (ex instanceof CancellationException) {
                                return;
                            }
                            ApiError error = new ApiError(-1, "Network error: " + ex.getMessage());
                            completion.onComplete(Result.failure(error));
                            return;
                        }
                        int status = response.statusCode();
                        if (status >= 200 && status < 300) {
                            completion.onComplete(Result.success(response.body()));
                        } else {
                            String body = new String(response.body(), StandardCharsets.UTF_8);
                            ApiError error = new ApiError(status, "HTTP error with status code: " + status, body);
                            completion.onComplete(Result.failure(error));
                        }
                    }, executor);

            return new ApiCall() {
                @Override
                public void cancel() {
                    cancelled.set(true);
                    future.cancel(true);
                }

                @Override
                public boolean isCancelled() {
                    return cancelled.get() || future.isCancelled();
                }
            };
        } catch (Exception ex) {
            completion.onComplete(Result.failure(new ApiError(-1, "Request construction error: " + ex.getMessage())));
            return new ApiCall() {
                @Override
                public void cancel() { }
                @Override
                public boolean isCancelled() { return true; }
            };
        }
    }

    public ApiCall post(String endpoint, Map<String, Object> body, Completion completion) {
        final AtomicBoolean cancelled = new AtomicBoolean(false);
        try {
            String json = toJson(body);
            if (json == null) {
                completion.onComplete(Result.failure(new ApiError(-1, "JSON serialization error")));
                return new ApiCall() {
                    @Override
                    public void cancel() { }
                    @Override
                    public boolean isCancelled() { return true; }
                };
            }

            URI fullUri = baseUri.resolve(endpoint);
            HttpRequest.Builder requestBuilder = HttpRequest.newBuilder()
                    .uri(fullUri)
                    .POST(HttpRequest.BodyPublishers.ofString(json))
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .timeout(Duration.ofSeconds(30));
            if (authToken != null && !authToken.isEmpty()) {
                requestBuilder.header("Authorization", "Bearer " + authToken);
            }
            HttpRequest request = requestBuilder.build();

            CompletableFuture<HttpResponse<byte[]>> future = httpClient.sendAsync(request, BodyHandlers.ofByteArray())
                    .whenCompleteAsync((response, ex) -> {
                        if (cancelled.get()) {
                            return;
                        }
                        if (ex != null) {
                            if (ex instanceof CancellationException) {
                                return;
                            }
                            ApiError error = new ApiError(-1, "Network error: " + ex.getMessage());
                            completion.onComplete(Result.failure(error));
                            return;
                        }
                        int status = response.statusCode();
                        if (status >= 200 && status < 300) {
                            completion.onComplete(Result.success(response.body()));
                        } else {
                            String body = new String(response.body(), StandardCharsets.UTF_8);
                            ApiError error = new ApiError(status, "HTTP error with status code: " + status, body);
                            completion.onComplete(Result.failure(error));
                        }
                    }, executor);

            return new ApiCall() {
                @Override
                public void cancel() {
                    cancelled.set(true);
                    future.cancel(true);
                }

                @Override
                public boolean isCancelled() {
                    return cancelled.get() || future.isCancelled();
                }
            };
        } catch (Exception ex) {
            completion.onComplete(Result.failure(new ApiError(-1, "Request construction error: " + ex.getMessage())));
            return new ApiCall() {
                @Override
                public void cancel() { }
                @Override
                public boolean isCancelled() { return true; }
            };
        }
    }

    private String toJson(Object value) {
        if (value == null) {
            return "null";
        } else if (value instanceof String) {
            return "\"" + escapeJson((String) value) + "\"";
        } else if (value instanceof Number || value instanceof Boolean) {
            return value.toString();
        } else if (value instanceof Map) {
            StringBuilder sb = new StringBuilder();
            sb.append("{");
            boolean first = true;
            @SuppressWarnings("unchecked")
            Map<String, Object> map = (Map<String, Object>) value;
            for (Map.Entry<String, Object> e : map.entrySet()) {
                if (!first) sb.append(",");
                first = false;
                sb.append("\"").append(escapeJson(e.getKey())).append("\":");
                sb.append(toJson(e.getValue()));
            }
            sb.append("}");
            return sb.toString();
        } else if (value instanceof List) {
            StringBuilder sb = new StringBuilder();
            sb.append("[");
            boolean first = true;
            @SuppressWarnings("unchecked")
            List<Object> list = (List<Object>) value;
            for (Object item : list) {
                if (!first) sb.append(",");
                first = false;
                sb.append(toJson(item));
            }
            sb.append("]");
            return sb.toString();
        } else {
            return "\"" + escapeJson(value.toString()) + "\"";
        }
    }

    private String escapeJson(String s) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\b':
                    sb.append("\\b");
                    break;
                case '\f':
                    sb.append("\\f");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
                default:
                    if (ch < 0x20) {
                        String hex = Integer.toHexString(ch);
                        sb.append("\\u").append("0000", 0, 4 - hex.length()).append(hex);
                    } else {
                        sb.append(ch);
                    }
            }
        }
        return sb.toString();
    }
}