package
import Foundation

public final class UserRepositoryImpl: UserRepository {

    private let networkService: NetworkService
    private let baseURL: URL

    public init(baseURL: URL, networkService: NetworkService) {
        self.baseURL = baseURL
        self.networkService = networkService
    }

    public func login(email: String, password: String, completion: @escaping (Result<UserModel, APIError>) -> Void) {
        let loginDto = LoginDto(email: email, password: password)
        let endpoint = baseURL.appendingPathComponent("api/auth/login")

        do {
            let payload = try JSONEncoder().encode(loginDto)
            var request = URLRequest(url: endpoint)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.httpBody = payload

            networkService.request(request) { (result: Result<Data, APIError>) in
                switch result {
                case .success(let data):
                    let decoder = JSONDecoder()
                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                    if let user = try? decoder.decode(UserModel.self, from: data) {
                        completion(.success(user))
                    } else if let wrapper = try? decoder.decode(LoginResponseWrapper.self, from: data) {
                        if let token = wrapper.token {
                            NotificationCenter.default.post(name: .didReceiveAuthToken, object: token)
                        }
                        completion(.success(wrapper.user))
                    } else {
                        completion(.failure(.decodingError))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        } catch {
            completion(.failure(.invalidRequest))
        }
    }
}

struct LoginDto: Encodable {
    let email: String
    let password: String
}

struct LoginResponseWrapper: Decodable {
    let user: UserModel
    let token: String?
}

extension Notification.Name {
    static let didReceiveAuthToken = Notification.Name("didReceiveAuthToken")
}