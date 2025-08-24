import Foundation

final class LocalMasterCategoriesRepo: MasterCategoriesRepo {
    private let backgroundQueue = DispatchQueue(label: "com.organization.app.localmastercategories", qos: .background)
    private let cacheQueue = DispatchQueue(label: "com.organization.app.localmastercategories.cache")
    private var cachedCategories: [MasterCategoryDomain]?
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func fetchMasterCategories(completion: @escaping (Result<[MasterCategoryDomain], Error>) -> Void) {
        var cached: [MasterCategoryDomain]?
        cacheQueue.sync {
            cached = self.cachedCategories
        }
        if let categories = cached {
            DispatchQueue.main.async {
                completion(.success(categories))
            }
            return
        }

        backgroundQueue.async { [weak self] in
            guard let self = self else { return }
            do {
                let categories = try self.loadFromBundle()
                self.cacheQueue.async {
                    self.cachedCategories = categories
                }
                DispatchQueue.main.async {
                    completion(.success(categories))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    private func loadFromBundle() throws -> [MasterCategoryDomain] {
        let resourceName = "master_categories"
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw LocalLoadError.fileNotFound("Resource \(resourceName).json not found in bundle.")
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        do {
            let domains = try decoder.decode([MasterCategoryDomain].self, from: data)
            return domains
        } catch {
            throw LocalLoadError.invalidFormat(error)
        }
    }

    enum LocalLoadError: Error {
        case fileNotFound(String)
        case invalidFormat(Error)
    }
}