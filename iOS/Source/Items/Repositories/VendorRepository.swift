import Foundation

protocol VendorRepository {
    func loadComboVendorName() async throws -> [String]
}

enum VendorRepositoryError: Error {
    case invalidEndpoint
    case httpError(Int)
    case networkError(Error)
    case decodingError(Error)
    case noData
}

class VendorRepositoryImpl: VendorRepository {
    private let useMockData: Bool
    private var apiEndpoint: URL?
    
    init(useMockData: Bool = true, apiEndpoint: String? = nil) {
        self.useMockData = useMockData
        if let endpoint = apiEndpoint {
            self.apiEndpoint = URL(string: endpoint)
        }
    }
    
    func loadComboVendorName() async throws -> [String] {
        let vendorNames: [String]
        if useMockData {
            vendorNames = mockVendorNames()
        } else {
            guard let url = apiEndpoint else { throw VendorRepositoryError.invalidEndpoint }
            vendorNames = try await fetchVendorNamesFromAPI(url: url)
        }
        return ["Not Selected"] + vendorNames
    }
    
    private func mockVendorNames() -> [String] {
        return ["ACME Supplies", "Global Traders", "Brightway Co", "Nova Manufacturing"]
    }
    
    private func fetchVendorNamesFromAPI(url: URL) async throws -> [String] {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw VendorRepositoryError.networkError(NSError(domain: "", code: 0, userInfo: nil))
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw VendorRepositoryError.httpError(httpResponse.statusCode)
        }
        do {
            return try decodeVendorNames(from: data)
        } catch {
            throw VendorRepositoryError.decodingError(error)
        }
    }
    
    private func decodeVendorNames(from data: Data) throws -> [String] {
        let decoder = JSONDecoder()
        // Try array of strings
        if let strings = try? decoder.decode([String].self, from: data), !strings.isEmpty {
            return strings
        }
        // Try array of vendor items
        struct VendorItem: Codable {
            let id: String?
            let name: String?
        }
        if let items = try? decoder.decode([VendorItem].self, from: data) {
            let names = items.compactMap { $0.name }
            if !names.isEmpty { return names }
        }
        // Try dictionaries with vendors key
        if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            if let vendors = json["vendors"] as? [String] {
                if !vendors.isEmpty { return vendors }
            }
            if let vendorsArray = json["vendors"] as? [[String: Any]] {
                let names = vendorsArray.compactMap { $0["name"] as? String }
                if !names.isEmpty { return names }
            }
        }
        throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unable to decode vendor names"])
    }
}