import UIKit

struct MasterCategory {
    let id: String
    let name: String
}

protocol MasterCategoriesRepo {
    func fetchAll() -> [MasterCategory]
    func add(_ category: MasterCategory)
}

final class LocalMasterCategoriesRepo: MasterCategoriesRepo {
    private var storage: [MasterCategory] = []
    
    func fetchAll() -> [MasterCategory] {
        return storage
    }
    
    func add(_ category: MasterCategory) {
        storage.append(category)
    }
}

final class MockMasterCategoriesRepo: MasterCategoriesRepo {
    func fetchAll() -> [MasterCategory] {
        return [MasterCategory(id: "mock1", name: "Mock Category")]
    }
    
    func add(_ category: MasterCategory) {
        // no-op for mock
    }
}

protocol MasterCategoryMapper {
    func toViewModel(_ category: MasterCategory) -> MasterCategoryViewModel
}

struct MasterCategoryViewModel {
    let id: String
    let displayName: String
}

final class MasterCategoryMapperImpl: MasterCategoryMapper {
    func toViewModel(_ category: MasterCategory) -> MasterCategoryViewModel {
        return MasterCategoryViewModel(id: category.id, displayName: category.name)
    }
}

final class MasterCategoryViewController: UIViewController {
    let repo: MasterCategoriesRepo
    let mapper: MasterCategoryMapper
    var coordinator: MasterCategoryCoordinator?
    
    init(repo: MasterCategoriesRepo, mapper: MasterCategoryMapper) {
        self.repo = repo
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
}

protocol MasterCategoryFlow: AnyObject {
    func start()
    func setDelegate(viewController: MasterCategoryViewController)
}

final class CreationFlow: MasterCategoryFlow {
    let repo: MasterCategoriesRepo
    let level: Int
    weak var viewController: MasterCategoryViewController?
    
    init(repo: MasterCategoriesRepo, level: Int) {
        self.repo = repo
        self.level = level
    }
    
    func setDelegate(viewController: MasterCategoryViewController) {
        self.viewController = viewController
    }
    
    func start() {
        // Implementation of flow/navigation logic would go here
    }
}

final class MasterCategoryCoordinator {
    let viewController: MasterCategoryViewController
    let flows: [MasterCategoryFlow]
    
    init(viewController: MasterCategoryViewController, flows: [MasterCategoryFlow]) {
        self.viewController = viewController
        self.flows = flows
        self.flows.forEach { $0.setDelegate(viewController: viewController) }
    }
    
    func startFlow(at index: Int) {
        if flows.indices.contains(index) {
            flows[index].start()
        }
    }
}

final class DependencyContainer {
    let masterCategoriesRepo: MasterCategoriesRepo
    
    init(repo: MasterCategoriesRepo) {
        self.masterCategoriesRepo = repo
    }
    
    func makeMapper() -> MasterCategoryMapper {
        return MasterCategoryMapperImpl()
    }
    
    func makeRootCreationFlow() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 0)
    }
    
    func makeSubCreationFlow1() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 1)
    }
    
    func makeSubCreationFlow2() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 2)
    }
    
    func makeSubCreationFlow3() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 3)
    }
    
    func makeSubCreationFlow4() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 4)
    }
    
    func makeSubCreationFlow5() -> MasterCategoryFlow {
        return CreationFlow(repo: masterCategoriesRepo, level: 5)
    }
    
    func makeLocalMasterCategoriesRepo() -> MasterCategoriesRepo {
        return LocalMasterCategoriesRepo()
    }
    
    func makeMockMasterCategoriesRepo() -> MasterCategoriesRepo {
        return MockMasterCategoriesRepo()
    }
}

func BuildMasterCategoryModule(container: DependencyContainer) -> MasterCategoryViewController {
    let repo = container.masterCategoriesRepo
    let mapper = container.makeMapper()
    let viewController = MasterCategoryViewController(repo: repo, mapper: mapper)
    
    let flows: [MasterCategoryFlow] = [
        container.makeRootCreationFlow(),
        container.makeSubCreationFlow1(),
        container.makeSubCreationFlow2(),
        container.makeSubCreationFlow3(),
        container.makeSubCreationFlow4(),
        container.makeSubCreationFlow5()
    ]
    
    let coordinator = MasterCategoryCoordinator(viewController: viewController, flows: flows)
    viewController.coordinator = coordinator
    return viewController
}