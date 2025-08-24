import Foundation

public enum ModuleKey {
    case home
    case profile
    case settings
    case help
}

public protocol ModuleProtocol {
    var moduleKey: ModuleKey { get }
    var displayTitle: String { get }
    func onWillAppear()
    func onWillDisappear()
    func refreshData()
}

public extension ModuleProtocol {
    func onWillAppear() {}
    func onWillDisappear() {}
    func refreshData() {}
}