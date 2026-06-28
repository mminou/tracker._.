import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        Analytics.configurate()
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        //HasSeenOnboarding.has = false
        if HasSeenOnboarding.has {
            showMainScreen()
        } else {
            let onboardingController = OnboardingViewController(transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil)
            onboardingController.finished = { [weak self] in
                self?.showMainScreen()
            }
            window?.rootViewController = onboardingController
        }
        
        window?.makeKeyAndVisible()
        
    }
    
    func showMainScreen() {
        
        let trackerViewController = TrackerViewController()
        let viewModel = TrackerViewModel()
        trackerViewController.initialize(viewModel: viewModel)
        let navController = UINavigationController(rootViewController: trackerViewController)
        navController.tabBarItem = UITabBarItem(title: NSLocalizedString("trackers", comment: ""), image: .trackerIcon, tag: 0)
        
        let statisticsViewController = StatisticsViewController()
        statisticsViewController.tabBarItem = UITabBarItem(title: NSLocalizedString("statistics", comment: ""), image: .statisticsIcon, tag: 1)
        
        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [navController, statisticsViewController]
        
        guard let window else { return }
        
        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve
        ) {
            self.window?.rootViewController = tabBarController
        }
    }
}

