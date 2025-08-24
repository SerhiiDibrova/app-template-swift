package com.example.app
import Foundation
import UIKit

protocol ApiClientProtocol {
    func performRequest(endpoint: String, method: String, payload: Data?, completion: @escaping (Result<Data, Error>) -> Void)
}

protocol ProductRepositoryProtocol {
    func fetchProducts(completion: @escaping (Result<[Product], Error>) -> Void)
    func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
}

protocol MasterCategoryRepositoryProtocol {
    func fetchMasterCategories(completion: @escaping (Result<[MasterCategory], Error>) -> Void)
}

protocol ThirdCategoryRepositoryProtocol {
    func fetchThirdCategories(completion: @escaping (Result<[ThirdCategory], Error>) -> Void)
}

protocol VendorRepositoryProtocol {
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void)
}

protocol DataLayerStatisticsProtocol {
    func log(event: String)
}

struct Product: Codable {
    let id: String
    let name: String
}

struct MasterCategory: Codable {
    let id: String
    let name: String
}

struct ThirdCategory: Codable {
    let id: String
    let name: String
}

struct Vendor: Codable {
    let id: String
    let name: String
}

final class ApiClient: ApiClientProtocol {
    private let baseURL: URL
    init(baseURL: URL) {
        self.baseURL = baseURL
    }
    func performRequest(endpoint: String, method: String, payload: Data?, completion: @escaping (Result<Data, Error>) -> Void) {
        guard let url = URL(string: endpoint, relativeTo: baseURL) else {
            completion(.failure(NSError(domain: "InvalidURL", code: -1, userInfo: nil)))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = payload
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -1, userInfo: nil)))
                return
            }
            completion(.success(data))
        }
        task.resume()
    }
}

final class ProductRepository: ProductRepositoryProtocol {
    private let apiClient: ApiClientProtocol
    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }
    func fetchProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        apiClient.performRequest(endpoint: "/products", method: "GET", payload: nil) { result in
            switch result {
            case .success(let data):
                do {
                    let products = try JSONDecoder().decode([Product].self, from: data)
                    completion(.success(products))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    func addProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        do {
            let payload = try JSONEncoder().encode(product)
            apiClient.performRequest(endpoint: "/products", method: "POST", payload: payload) { result in
                switch result {
                case .success(let data):
                    do {
                        let created = try JSONDecoder().decode(Product.self, from: data)
                        completion(.success(created))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
}

final class MasterCategoryRepository: MasterCategoryRepositoryProtocol {
    private let apiClient: ApiClientProtocol
    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }
    func fetchMasterCategories(completion: @escaping (Result<[MasterCategory], Error>) -> Void) {
        apiClient.performRequest(endpoint: "/master-categories", method: "GET", payload: nil) { result in
            switch result {
            case .success(let data):
                do {
                    let categories = try JSONDecoder().decode([MasterCategory].self, from: data)
                    completion(.success(categories))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

final class ThirdCategoryRepository: ThirdCategoryRepositoryProtocol {
    private let apiClient: ApiClientProtocol
    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }
    func fetchThirdCategories(completion: @escaping (Result<[ThirdCategory], Error>) -> Void) {
        apiClient.performRequest(endpoint: "/third-categories", method: "GET", payload: nil) { result in
            switch result {
            case .success(let data):
                do {
                    let categories = try JSONDecoder().decode([ThirdCategory].self, from: data)
                    completion(.success(categories))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

final class VendorRepository: VendorRepositoryProtocol {
    private let apiClient: ApiClientProtocol
    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }
    func fetchVendors(completion: @escaping (Result<[Vendor], Error>) -> Void) {
        apiClient.performRequest(endpoint: "/vendors", method: "GET", payload: nil) { result in
            switch result {
            case .success(let data):
                do {
                    let vendors = try JSONDecoder().decode([Vendor].self, from: data)
                    completion(.success(vendors))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

final class DataLayerStatistics: DataLayerStatisticsProtocol {
    func log(event: String) {
        print("DataLayerStatistics: \(event)")
    }
}

final class FormAddProductViewController: UIViewController {
    var viewModel: FormAddProductViewModel?
    init(viewModel: FormAddProductViewModel? = nil) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}

final class FormAddProductViewModel {
    let productRepository: ProductRepositoryProtocol
    let masterCategoryRepository: MasterCategoryRepositoryProtocol
    let thirdCategoryRepository: ThirdCategoryRepositoryProtocol
    let vendorRepository: VendorRepositoryProtocol
    let apiClient: ApiClientProtocol
    let statistics: DataLayerStatisticsProtocol

    init(productRepository: ProductRepositoryProtocol,
         masterCategoryRepository: MasterCategoryRepositoryProtocol,
         thirdCategoryRepository: ThirdCategoryRepositoryProtocol,
         vendorRepository: VendorRepositoryProtocol,
         apiClient: ApiClientProtocol,
         statistics: DataLayerStatisticsProtocol) {
        self.productRepository = productRepository
        self.masterCategoryRepository = masterCategoryRepository
        self.thirdCategoryRepository = thirdCategoryRepository
        self.vendorRepository = vendorRepository
        self.apiClient = apiClient
        self.statistics = statistics
    }

    func addProduct(name: String, completion: @escaping (Result<Product, Error>) -> Void) {
        let product = Product(id: "", name: name)
        statistics.log(event: "AddProductAttempt")
        productRepository.addProduct(product, completion: completion)
    }
}

final class DependencyContainer {
    var apiClient: ApiClientProtocol
    var productRepository: ProductRepositoryProtocol
    var masterCategoryRepository: MasterCategoryRepositoryProtocol
    var thirdCategoryRepository: ThirdCategoryRepositoryProtocol
    var vendorRepository: VendorRepositoryProtocol
    var dataLayerStatistics: DataLayerStatisticsProtocol

    init(apiClient: ApiClientProtocol? = nil,
         productRepository: ProductRepositoryProtocol? = nil,
         masterCategoryRepository: MasterCategoryRepositoryProtocol? = nil,
         thirdCategoryRepository: ThirdCategoryRepositoryProtocol? = nil,
         vendorRepository: VendorRepositoryProtocol? = nil,
         dataLayerStatistics: DataLayerStatisticsProtocol? = nil) {
        let baseURL = URL(string: "https://api.example.com")!
        self.apiClient = apiClient ?? ApiClient(baseURL: baseURL)
        self.dataLayerStatistics = dataLayerStatistics ?? DataLayerStatistics()
        self.productRepository = productRepository ?? ProductRepository(apiClient: self.apiClient)
        self.masterCategoryRepository = masterCategoryRepository ?? MasterCategoryRepository(apiClient: self.apiClient)
        self.thirdCategoryRepository = thirdCategoryRepository ?? ThirdCategoryRepository(apiClient: self.apiClient)
        self.vendorRepository = vendorRepository ?? VendorRepository(apiClient: self.apiClient)
    }

    func makeFormAddProductViewController() -> FormAddProductViewController {
        let vm = FormAddProductViewModel(
            productRepository: productRepository,
            masterCategoryRepository: masterCategoryRepository,
            thirdCategoryRepository: thirdCategoryRepository,
            vendorRepository: vendorRepository,
            apiClient: apiClient,
            statistics: dataLayerStatistics
        )
        let vc = FormAddProductViewController(viewModel: vm)
        return vc
    }

    func makeFormAddProductViewController(withViewModel vm: FormAddProductViewModel) -> FormAddProductViewController {
        let vc = FormAddProductViewController(viewModel: vm)
        return vc
    }

    func injectDependencies(into viewController: FormAddProductViewController) {
        let vm = FormAddProductViewModel(
            productRepository: productRepository,
            masterCategoryRepository: masterCategoryRepository,
            thirdCategoryRepository: thirdCategoryRepository,
            vendorRepository: vendorRepository,
            apiClient: apiClient,
            statistics: dataLayerStatistics
        )
        viewController.viewModel = vm
    }
}