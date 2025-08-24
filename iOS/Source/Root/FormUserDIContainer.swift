import UIKit

public class FormUserDIContainer {
    private var fetcher: Fetcher?

    public func setFetcher(_ fetcher: Fetcher) {
        self.fetcher = fetcher
    }

    public func makeFormUserViewController() -> UIViewController {
        let fetcherInstance: Fetcher = self.fetcher ?? MockFetcher()
        let formUserViewController = FormUserViewController()
        formUserViewController.fetcher = fetcherInstance
        return formUserViewController
    }
}