import Foundation

public struct User {
    public let id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct Article {
    public let id: String
    public var title: String
    public var content: String
    public init(id: String, title: String, content: String) {
        self.id = id
        self.title = title
        self.content = content
    }
}

public struct Category {
    public let id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct UserDTO {
    public let id: String
    public let name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct ArticleDTO {
    public let id: String
    public let title: String
    public let content: String
    public init(id: String, title: String, content: String) {
        self.id = id
        self.title = title
        self.content = content
    }
}

public struct CategoryDTO {
    public let id: String
    public let name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol UserRepository {
    func getAllUsers() -> [User]
    func addUser(_ user: User)
}

public protocol ArticleRepository {
    func getAllArticles() -> [Article]
    func addArticle(_ article: Article)
}

public protocol CategoryRepository {
    func getAllCategories() -> [Category]
    func addCategory(_ category: Category)
}

public protocol RepositoryLifecycle {
    func dispose()
}

public final class FillEntityMapper {
    public func fillUser(from dto: UserDTO) -> User {
        return User(id: dto.id, name: dto.name)
    }
    
    public func fillArticle(from dto: ArticleDTO) -> Article {
        return Article(id: dto.id, title: dto.title, content: dto.content)
    }
    
    public func fillCategory(from dto: CategoryDTO) -> Category {
        return Category(id: dto.id, name: dto.name)
    }
    
    public init() {}
}

final class InMemoryUserRepository: UserRepository, RepositoryLifecycle {
    private var users: [User] = []
    
    func getAllUsers() -> [User] {
        return users
    }
    
    func addUser(_ user: User) {
        users.append(user)
    }
    
    func dispose() {
        clear()
    }
    
    func clear() {
        users.removeAll()
    }
}

final class InMemoryArticleRepository: ArticleRepository, RepositoryLifecycle {
    private var articles: [Article] = []
    
    func getAllArticles() -> [Article] {
        return articles
    }
    
    func addArticle(_ article: Article) {
        articles.append(article)
    }
    
    func dispose() {
        clear()
    }
    
    func clear() {
        articles.removeAll()
    }
}

final class InMemoryCategoryRepository: CategoryRepository, RepositoryLifecycle {
    private var categories: [Category] = []
    
    func getAllCategories() -> [Category] {
        return categories
    }
    
    func addCategory(_ category: Category) {
        categories.append(category)
    }
    
    func dispose() {
        clear()
    }
    
    func clear() {
        categories.removeAll()
    }
}

public struct DashboardDependencies {
    public let userRepository: UserRepository
    public let articleRepository: ArticleRepository
    public let mapper: FillEntityMapper
    public init(userRepository: UserRepository, articleRepository: ArticleRepository, mapper: FillEntityMapper) {
        self.userRepository = userRepository
        self.articleRepository = articleRepository
        self.mapper = mapper
    }
}

public struct MasterDataDependencies {
    public let categoryRepository: CategoryRepository
    public let mapper: FillEntityMapper
    public init(categoryRepository: CategoryRepository, mapper: FillEntityMapper) {
        self.categoryRepository = categoryRepository
        self.mapper = mapper
    }
}

public enum DependencyContainerError: Error {
    case missingRepository(String)
}

public final class DependencyContainer {
    private var mapper: FillEntityMapper
    private var userRepository: UserRepository?
    private var articleRepository: ArticleRepository?
    private var categoryRepository: CategoryRepository?
    
    private var builtDashboardGraph = false
    private var builtMasterDataGraph = false
    
    private let queue = DispatchQueue(label: "com.example.DependencyContainer.queue")
    
    public init() {
        self.mapper = FillEntityMapper()
        self.userRepository = InMemoryUserRepository()
        self.articleRepository = InMemoryArticleRepository()
        self.categoryRepository = InMemoryCategoryRepository()
    }
    
    public func makeDashboardDependencies() throws -> DashboardDependencies {
        var ur: UserRepository?
        var ar: ArticleRepository?
        var shouldBuild = false
        
        queue.sync {
            ur = self.userRepository
            ar = self.articleRepository
            if ur != nil && ar != nil {
                shouldBuild = true
                self.builtDashboardGraph = true
            }
        }
        
        if !shouldBuild {
            if self.userRepository == nil {
                throw DependencyContainerError.missingRepository("UserRepository is nil before building dashboard dependencies")
            }
            if self.articleRepository == nil {
                throw DependencyContainerError.missingRepository("ArticleRepository is nil before building dashboard dependencies")
            }
        }
        
        guard let repoUser = ur, let repoArticle = ar else {
            throw DependencyContainerError.missingRepository("Dashboard dependencies could not be resolved")
        }
        return DashboardDependencies(userRepository: repoUser, articleRepository: repoArticle, mapper: self.mapper)
    }
    
    public func makeMasterDataDependencies() throws -> MasterDataDependencies {
        var rc: CategoryRepository?
        var shouldBuild = false
        
        queue.sync {
            rc = self.categoryRepository
            if rc != nil {
                shouldBuild = true
                self.builtMasterDataGraph = true
            }
        }
        
        if !shouldBuild {
            if self.categoryRepository == nil {
                throw DependencyContainerError.missingRepository("CategoryRepository is nil before building master data dependencies")
            }
        }
        
        guard let repoCategory = rc else {
            throw DependencyContainerError.missingRepository("Master data dependencies could not be resolved")
        }
        return MasterDataDependencies(categoryRepository: repoCategory, mapper: self.mapper)
    }
    
    public func setMapper(_ mapper: FillEntityMapper) {
        // Potentially mutate before any graph is built
        queue.sync {
            self.mapper = mapper
        }
    }
    
    public func setUserRepository(_ repository: UserRepository) {
        queue.sync {
            if self.builtDashboardGraph || self.builtMasterDataGraph {
                fatalError("Cannot mutate dependencies after graphs have been built.")
            }
            self.userRepository = repository
        }
    }
    
    public func setArticleRepository(_ repository: ArticleRepository) {
        queue.sync {
            if self.builtDashboardGraph || self.builtMasterDataGraph {
                fatalError("Cannot mutate dependencies after graphs have been built.")
            }
            self.articleRepository = repository
        }
    }
    
    public func setCategoryRepository(_ repository: CategoryRepository) {
        queue.sync {
            if self.builtDashboardGraph || self.builtMasterDataGraph {
                fatalError("Cannot mutate dependencies after graphs have been built.")
            }
            self.categoryRepository = repository
        }
    }
    
    public func dispose() {
        queue.sync {
            if let repo = self.userRepository as? RepositoryLifecycle {
                repo.dispose()
            }
            if let repo = self.articleRepository as? RepositoryLifecycle {
                repo.dispose()
            }
            if let repo = self.categoryRepository as? RepositoryLifecycle {
                repo.dispose()
            }
            self.userRepository = nil
            self.articleRepository = nil
            self.categoryRepository = nil
            // Mapper can be recreated if needed
            self.mapper = FillEntityMapper()
            self.builtDashboardGraph = false
            self.builtMasterDataGraph = false
        }
    }
}