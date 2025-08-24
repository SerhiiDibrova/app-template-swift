package BrandRepository
import Foundation

protocol BrandRepository {
    func loadComboBrandNames() async -> [String]
}

class BrandRepositoryImpl: BrandRepository {
    private let baseURL: URL?

    init(baseURL: URL? = nil) {
        self.baseURL = baseURL
    }

    func loadComboBrandNames() async -> [String] {
        var result: [String] = ["Not Selected"]
        do {
            if let fetched = try await fetchBrandNamesFromBackend() {
                if !fetched.isEmpty {
                    result.append(contentsOf: fetched)
                    return result
                }
            }
        } catch {
            print("BrandRepositoryImpl: error fetching brands from backend: \(error)")
        }

        let mockBrands = ["BrandA", "BrandB", "BrandC"]
        result.append(contentsOf: mockBrands)
        return result
    }

    private func fetchBrandNamesFromBackend() async throws -> [String]? {
        let url: URL
        if let base = baseURL {
            url = base.appendingPathComponent("api/brands")
        } else {
            guard let defaultURL = URL(string: "https://example.com/api/brands") else { return nil }
            url = defaultURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            print("BrandRepositoryImpl: backend returned status code \(httpResponse.statusCode)")
            return nil
        }

        if let json = try? JSONSerialization.jsonObject(with: data, options: []),
           let array = json as? [String] {
            return array
        }

        return nil
    }
}