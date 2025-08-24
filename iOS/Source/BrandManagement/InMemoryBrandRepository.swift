import Foundation

public final class InMemoryBrandRepository: BrandRepositoryProtocol {
    
    private var brands: [BrandEntity] = []
    private let queue = DispatchQueue(label: "com.brandmanagement.inmemorybrandrepository", attributes: .concurrent)
    
    public init(initialBrands: [BrandEntity] = []) {
        self.brands = initialBrands
    }
    
    public func fetchBrands() -> [BrandEntity] {
        queue.sync { self.brands }
    }
    
    public func createBrand(_ brand: BrandEntity) {
        queue.sync(flags: .barrier) {
            self.brands.append(brand)
        }
    }
    
    public func updateBrand(_ brand: BrandEntity) {
        queue.sync(flags: .barrier) {
            if let index = self.brands.firstIndex(where: { $0.id == brand.id }) {
                self.brands[index] = brand
            }
        }
    }
    
    public func deleteBrand(_ brand: BrandEntity) {
        queue.sync(flags: .barrier) {
            self.brands.removeAll { $0.id == brand.id }
        }
    }
    
    public func searchBrands(_ query: String) -> [BrandEntity] {
        queue.sync {
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                return self.brands
            }
            let lowercasedQuery = trimmed.lowercased()
            return self.brands.filter { $0.name.lowercased().contains(lowercasedQuery) }
        }
    }
}