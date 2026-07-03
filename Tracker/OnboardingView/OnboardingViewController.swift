import UIKit

final class OnboardingViewController: UIPageViewController {
    
    lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        
        pageControl.currentPageIndicatorTintColor = UIColor(named: "Black")
        pageControl.pageIndicatorTintColor = UIColor(named: "Black")?.withAlphaComponent(0.3)
        
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        return pageControl
    }()
    
    private var continueView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.backgroundColor = UIColor(named: "Black")?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(UIColor(named: "White")?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)), for: .normal)
        button.setTitle(NSLocalizedString("this_is_elon_musk", comment: ""), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let firstViewController: UIViewController = UIViewController()
    private let firstVCText: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.textColor = UIColor(named: "Black")?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        label.text = NSLocalizedString("only_what_you_want", comment: "")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private let firstVCImage: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .firstOnboardingBackground)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    private let secondViewController: UIViewController = UIViewController()
    private let secondVCText: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.textColor = UIColor(named: "Black")?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        label.text = NSLocalizedString("water_and_yoga", comment: "")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private let secondVCImage: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .secondOnboardingBackground)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    lazy var pages: [UIViewController] = {
        setupViewControllers()
        return [firstViewController, secondViewController]
    }()
    
    var finished: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        delegate = self
        dataSource = self
        
        if let first = pages.first {
            setViewControllers([first], direction: .forward, animated: true, completion: nil)
        }
        
        setupButton()
        setupPageControl()
    }
    
    private func setupPageControl() {
        view.addSubview(pageControl)
        
        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -24),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupButton() {
        view.addSubview(continueView)
        continueView.addSubview(continueButton)
        continueButton.addTarget(self, action: #selector(toMainScreen), for: .touchUpInside)
        NSLayoutConstraint.activate([
            continueView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            continueView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            continueView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            continueView.heightAnchor.constraint(equalToConstant: 60),
            
            continueButton.topAnchor.constraint(equalTo: continueView.topAnchor, constant: 0),
            continueButton.bottomAnchor.constraint(equalTo: continueView.bottomAnchor, constant: 0),
            continueButton.leadingAnchor.constraint(equalTo: continueView.leadingAnchor, constant: 0),
            continueButton.trailingAnchor.constraint(equalTo: continueView.trailingAnchor, constant: 0)
        ])
    }
    
    @objc
    private func toMainScreen() {
        HasSeenOnboarding.has = true
        finished?()
    }
    
    private func setupViewControllers() {
        
        firstViewController.view.addSubview(firstVCImage)
        secondViewController.view.addSubview(secondVCImage)
        firstViewController.view.addSubview(firstVCText)
        secondViewController.view.addSubview(secondVCText)
        NSLayoutConstraint.activate([
            firstVCImage.topAnchor.constraint(equalTo: firstViewController.view.topAnchor),
            firstVCImage.leadingAnchor.constraint(equalTo: firstViewController.view.leadingAnchor),
            firstVCImage.trailingAnchor.constraint(equalTo: firstViewController.view.trailingAnchor),
            firstVCImage.bottomAnchor.constraint(equalTo: firstViewController.view.bottomAnchor),
            
            secondVCImage.topAnchor.constraint(equalTo: secondViewController.view.topAnchor),
            secondVCImage.leadingAnchor.constraint(equalTo: secondViewController.view.leadingAnchor),
            secondVCImage.trailingAnchor.constraint(equalTo: secondViewController.view.trailingAnchor),
            secondVCImage.bottomAnchor.constraint(equalTo: secondViewController.view.bottomAnchor),
            
            firstVCText.bottomAnchor.constraint(equalTo: firstViewController.view.safeAreaLayoutGuide.bottomAnchor, constant: -270),
            firstVCText.leadingAnchor.constraint(equalTo: firstViewController.view.leadingAnchor, constant: 16),
            firstVCText.trailingAnchor.constraint(equalTo: firstViewController.view.trailingAnchor, constant: -16),
            
            secondVCText.bottomAnchor.constraint(equalTo: secondViewController.view.safeAreaLayoutGuide.bottomAnchor, constant: -270),
            secondVCText.leadingAnchor.constraint(equalTo: secondViewController.view.leadingAnchor, constant: 16),
            secondVCText.trailingAnchor.constraint(equalTo: secondViewController.view.trailingAnchor, constant: -16)
        ])
    }
}

extension OnboardingViewController: UIPageViewControllerDataSource {
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        let previousIndex = viewControllerIndex - 1
        
        guard previousIndex >= 0 else {
            return nil
        }
        return pages[previousIndex]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        
        let nextIndex = viewControllerIndex + 1
        
        guard nextIndex < pages.count else {
            return nil
        }
        
        return pages[nextIndex]
    }
}

extension OnboardingViewController: UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        
        if let currentViewController = pageViewController.viewControllers?.first,
           let currentIndex = pages.firstIndex(of: currentViewController) {
            pageControl.currentPage = currentIndex
        }
    }
}
