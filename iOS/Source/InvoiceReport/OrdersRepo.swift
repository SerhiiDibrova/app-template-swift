package com.example.invoice
import Foundation

struct InvoiceDto: Codable {
    let id: String
    let date: String?
    let total: Double?
    let status: String?
    let customer: CustomerDto?
    let items: [InvoiceItemDto]?
}

struct InvoiceDetailDto: Codable {
    let id: String
    let date: String?
    let customer: CustomerDto?
    let items: [InvoiceItemDto]?
    let total: Double?
    let status: String?
}

struct CustomerDto: Codable {
    let id: String?
    let name: String?
    let email: String?
}

struct InvoiceItemDto: Codable {
    let id: String?
    let description: String?
    let quantity: Int?
    let unitPrice: Double?
    let amount: Double?
}

enum InvoiceStatus: String, Codable {
    case Paid
    case Unpaid
    case Pending
}

protocol FillEntityMapper {
    func mapInvoices(from data: Data) throws -> [InvoiceDto]
    func mapInvoiceDetail(from data: Data) throws -> InvoiceDetailDto
}

final class DefaultFillEntityMapper: FillEntityMapper {
    func mapInvoices(from data: Data) throws -> [InvoiceDto] {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        if let invoices = try? decoder.decode([InvoiceDto].self, from: data) {
            return invoices
        }

        if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
           let invoicesArray = jsonObject["invoices"] as? [[String: Any]] {
            let encoded = try JSONSerialization.data(withJSONObject: invoicesArray, options: [])
            return try decoder.decode([InvoiceDto].self, from: encoded)
        }

        throw NSError(domain: "FillEntityMapper", code: 0, userInfo: [NSLocalizedDescriptionKey: "Unable to map invoices from response"])
    }

    func mapInvoiceDetail(from data: Data) throws -> InvoiceDetailDto {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        if let detail = try? decoder.decode(InvoiceDetailDto.self, from: data) {
            return detail
        }

        if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
           let invoiceDict = jsonObject["invoice"] as? [String: Any] {
            let encoded = try JSONSerialization.data(withJSONObject: invoiceDict, options: [])
            return try decoder.decode(InvoiceDetailDto.self, from: encoded)
        }

        throw NSError(domain: "FillEntityMapper", code: 0, userInfo: [NSLocalizedDescriptionKey: "Unable to map invoice detail from response"])
    }
}

enum UIError: LocalizedError {
    case invalidURL
    case network(underlying: Error)
    case httpStatus(Int)
    case decoding(underlying: Error)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return NSLocalizedString("Invalid request URL.", comment: "")
        case .network(let err):
            return NSLocalizedString("Network error: \(err.localizedDescription)", comment: "")
        case .httpStatus(let code):
            return NSLocalizedString("Server error: \(code)", comment: "")
        case .decoding(let err):
            return NSLocalizedString("Failed to parse data: \(err.localizedDescription)", comment: "")
        case .noData:
            return NSLocalizedString("No data received from server.", comment: "")
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .invalidURL:
            return NSLocalizedString("Please try again later.", comment: "")
        case .network(_):
            return NSLocalizedString("Check your internet connection and retry.", comment: "")
        case .httpStatus(_):
            return NSLocalizedString("Server error. Please retry in a moment.", comment: "")
        case .decoding(_):
            return NSLocalizedString("Data format error. Retry may help.", comment: "")
        case .noData:
            return NSLocalizedString("No data to display. Please try again.", comment: "")
        }
    }
}

protocol OrdersRepoProtocol {
    func fetchInvoices(from dateFrom: Date, to dateTo: Date, status: InvoiceStatus, search: String, completion: @escaping (Result<[InvoiceDto], Error>) -> Void)
    func fetchInvoiceDetails(invoiceId: String, completion: @escaping (Result<InvoiceDetailDto, Error>) -> Void)
    func cancelAllRequests()
}

final class OrdersRepo: OrdersRepoProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let mapper: FillEntityMapper
    private let retryPolicy: RetryPolicy

    private var tasks: [UUID: URLSessionTask] = [:]
    private let accessQueue = DispatchQueue(label: "com.example.invoice.OrdersRepo.tasks", qos: .utility)

    struct RetryPolicy {
        let maxRetryAttempts: Int
        let initialDelay: TimeInterval
        let backoffMultiplier: Double
    }

    init(baseURL: URL, session: URLSession = .shared, mapper: FillEntityMapper, retryPolicy: RetryPolicy? = nil) {
        self.baseURL = baseURL
        self.session = session
        self.mapper = mapper
        self.retryPolicy = retryPolicy ?? RetryPolicy(maxRetryAttempts: 3, initialDelay: 0.5, backoffMultiplier: 2.0)
    }

    func fetchInvoices(from dateFrom: Date, to dateTo: Date, status: InvoiceStatus, search: String, completion: @escaping (Result<[InvoiceDto], Error>) -> Void) {
        var components = URLComponents(url: baseURL.appendingPathComponent("api/invoices"), resolvingAgainstBaseURL: false)
        let dateFromStr = Self.formatDate(dateFrom)
        let dateToStr = Self.formatDate(dateTo)

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "dateFrom", value: dateFromStr),
            URLQueryItem(name: "dateTo", value: dateToStr),
            URLQueryItem(name: "status", value: status.rawValue)
        ]
        if !search.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: search))
        }
        components?.queryItems = queryItems

        guard let url = components?.url else {
            DispatchQueue.main.async { completion(.failure(UIError.invalidURL)) }
            return
        }

        let request = URLRequest(url: url)
        performGET(urlRequest: request, retriesRemaining: retryPolicy.maxRetryAttempts) { result in
            switch result {
            case .success(let data):
                do {
                    let invoices = try self.mapper.mapInvoices(from: data)
                    DispatchQueue.main.async { completion(.success(invoices)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(UIError.decoding(underlying: error))) }
                }
            case .failure(let error):
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func fetchInvoiceDetails(invoiceId: String, completion: @escaping (Result<InvoiceDetailDto, Error>) -> Void) {
        let encodedId = invoiceId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? invoiceId
        let url = baseURL
            .appendingPathComponent("api/invoices")
            .appendingPathComponent(encodedId)

        let request = URLRequest(url: url)
        performGET(urlRequest: request, retriesRemaining: retryPolicy.maxRetryAttempts) { result in
            switch result {
            case .success(let data):
                do {
                    let detail = try self.mapper.mapInvoiceDetail(from: data)
                    DispatchQueue.main.async { completion(.success(detail)) }
                } catch {
                    DispatchQueue.main.async { completion(.failure(UIError.decoding(underlying: error))) }
                }
            case .failure(let error):
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func cancelAllRequests() {
        accessQueue.async {
            for t in self.tasks.values {
                t.cancel()
            }
            self.tasks.removeAll()
        }
    }

    private func performGET(urlRequest: URLRequest, retriesRemaining: Int, completion: @escaping (Result<Data, UIError>) -> Void) {
        // Create a token to track this request
        let token = UUID()
        let task = session.dataTask(with: urlRequest) { [weak self] data, response, error in
            guard let self = self else { return }
            // On error
            if let error = error {
                if retriesRemaining > 0 {
                    let delay = self.backoffDelay(attemptsUsed: self.maxRetries - retriesRemaining + 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.performGET(urlRequest: urlRequest, retriesRemaining: retriesRemaining - 1, completion: completion)
                    }
                } else {
                    completion(.failure(UIError.network(underlying: error)))
                }
                self.removeTask(for: token)
                return
            }

            // Validate HTTP response
            guard let httpResp = response as? HTTPURLResponse else {
                if retriesRemaining > 0 {
                    let delay = self.backoffDelay(attemptsUsed: self.maxRetries - retriesRemaining + 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.performGET(urlRequest: urlRequest, retriesRemaining: retriesRemaining - 1, completion: completion)
                    }
                } else {
                    completion(.failure(UIError.network(underlying: NSError(domain: "Network", code: -1, userInfo: nil))))
                }
                self.removeTask(for: token)
                return
            }

            if 200...299 ~= httpResp.statusCode {
                guard let data = data else {
                    if retriesRemaining > 0 {
                        let delay = self.backoffDelay(attemptsUsed: self.maxRetries - retriesRemaining + 1)
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            self.performGET(urlRequest: urlRequest, retriesRemaining: retriesRemaining - 1, completion: completion)
                        }
                    } else {
                        completion(.failure(UIError.noData))
                    }
                    self.removeTask(for: token)
                    return
                }
                completion(.success(data))
                self.removeTask(for: token)
                return
            } else {
                if retriesRemaining > 0 {
                    let delay = self.backoffDelay(attemptsUsed: self.maxRetries - retriesRemaining + 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.performGET(urlRequest: urlRequest, retriesRemaining: retriesRemaining - 1, completion: completion)
                    }
                } else {
                    completion(.failure(UIError.httpStatus(httpResp.statusCode)))
                }
                self.removeTask(for: token)
                return
            }
        }
        self.addTask(task, for: token)
        task.resume()
    }

    private func addTask(_ t: URLSessionTask, for token: UUID) {
        accessQueue.async {
            self.tasks[token] = t
        }
    }

    private func removeTask(for token: UUID) {
        accessQueue.async {
            self.tasks.removeValue(forKey: token)
        }
    }

    private func backoffDelay(attemptsUsed: Int) -> TimeInterval {
        // attemptsUsed starts at 1 for the first retry
        let base = retryPolicy.initialDelay
        let multiplier = retryPolicy.backoffMultiplier
        let delay = base * pow(multiplier, Double(attemptsUsed - 1))
        return min(8.0, delay)
    }

    private static func formatDate(_ date: Date) -> String {
        return Self.dateFormatter.string(from: date)
    }

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone(secondsFromGMT: 0)
        return df
    }()

    private var maxRetries: Int {
        return retryPolicy.maxRetryAttempts
    }
}

// Mock implementation for testing
final class MockOrdersRepo: OrdersRepoProtocol {
    private let invoices: [InvoiceDto]
    private let detail: InvoiceDetailDto
    private let delay: TimeInterval

    init(invoices: [InvoiceDto], detail: InvoiceDetailDto, delay: TimeInterval = 0.0) {
        self.invoices = invoices
        self.detail = detail
        self.delay = delay
    }

    func fetchInvoices(from dateFrom: Date, to dateTo: Date, status: InvoiceStatus, search: String, completion: @escaping (Result<[InvoiceDto], Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            completion(.success(self.invoices))
        }
    }

    func fetchInvoiceDetails(invoiceId: String, completion: @escaping (Result<InvoiceDetailDto, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            completion(.success(self.detail))
        }
    }

    func cancelAllRequests() {
        // No-op for mock
    }
}