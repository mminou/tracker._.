import UIKit

final class StatisticsViewController: UIViewController {
    
    private var statisticsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.textColor = UIColor(resource: .black)
        label.text = NSLocalizedString("statistics", comment: "")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var emptyContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var mainContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var bestPeriodView: StatisticsView = {
        let view = StatisticsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var bestPeriodViewGradient: GradientBorderView = {
        let view = GradientBorderView()
        view.colors = [.colorSelection1, .colorSelection9, .colorSelection3]
        view.cornerRadius = 16
        view.borderWidth = 1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var idealDaysView: StatisticsView = {
        let view = StatisticsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var idealDaysViewGradient: GradientBorderView = {
        let view = GradientBorderView()
        view.colors = [.colorSelection1, .colorSelection9, .colorSelection3]
        view.cornerRadius = 16
        view.borderWidth = 1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var trackersCompletedView: StatisticsView = {
        let view = StatisticsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var trackersCompletedViewGradient: GradientBorderView = {
        let view = GradientBorderView()
        view.colors = [.colorSelection1, .colorSelection9, .colorSelection3]
        view.cornerRadius = 16
        view.borderWidth = 1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var avgValueView: StatisticsView = {
        let view = StatisticsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var avgValueViewGradient: GradientBorderView = {
        let view = GradientBorderView()
        view.colors = [.colorSelection1, .colorSelection9, .colorSelection3]
        view.cornerRadius = 16
        view.borderWidth = 1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var viewModel = StatisticsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupStatisticsLabel()
        setupContainers()
        setupBestPeriod()
        setupIdealDays()
        setupTrackersCompleted()
        setupAvgValue()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateAll()
    }
    
    private func setupStatisticsLabel() {
        view.addSubview(statisticsLabel)
        NSLayoutConstraint.activate([
            statisticsLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44),
            statisticsLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statisticsLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupContainers() {
        view.addSubview(emptyContainer)
        view.addSubview(mainContainer)
        setupEmptyGroup()
        NSLayoutConstraint.activate([
            emptyContainer.topAnchor.constraint(equalTo: statisticsLabel.bottomAnchor),
            emptyContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            mainContainer.topAnchor.constraint(equalTo: statisticsLabel.bottomAnchor),
            mainContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mainContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mainContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func setupEmptyGroup() {
        let image = UIImageView()
        image.image = UIImage(resource: .emptyStatisticsIcon)
        image.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(resource: .black)
        label.text = NSLocalizedString("nothing_analyze", comment: "")
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        
        emptyContainer.addSubview(image)
        emptyContainer.addSubview(label)
        
        NSLayoutConstraint.activate([
            image.heightAnchor.constraint(equalToConstant: 80),
            image.widthAnchor.constraint(equalToConstant: 80),
            image.topAnchor.constraint(equalTo: emptyContainer.topAnchor, constant: 246),
            image.centerXAnchor.constraint(equalTo: emptyContainer.centerXAnchor),
            
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: emptyContainer.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: emptyContainer.trailingAnchor, constant: -16),
        ])
    }
    
    private func setupBestPeriod() {
        
        bestPeriodViewGradient.contentView.addSubview(bestPeriodView)
        mainContainer.addSubview(bestPeriodViewGradient)
        
        bestPeriodView.setText(text: NSLocalizedString("best_period", comment: ""))
        
        NSLayoutConstraint.activate([
            bestPeriodViewGradient.heightAnchor.constraint(equalToConstant: 90),
            bestPeriodViewGradient.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor, constant: 16),
            bestPeriodViewGradient.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor, constant: -16),
            bestPeriodViewGradient.topAnchor.constraint(equalTo: statisticsLabel.bottomAnchor, constant: 77)
        ])
        NSLayoutConstraint.activate([
            bestPeriodView.topAnchor.constraint(equalTo: bestPeriodViewGradient.contentView.topAnchor),
            bestPeriodView.leadingAnchor.constraint(equalTo: bestPeriodViewGradient.contentView.leadingAnchor),
            bestPeriodView.trailingAnchor.constraint(equalTo: bestPeriodViewGradient.contentView.trailingAnchor),
            bestPeriodView.bottomAnchor.constraint(equalTo: bestPeriodViewGradient.contentView.bottomAnchor)
        ])
    }
    
    private func setupIdealDays() {
        
        idealDaysViewGradient.contentView.addSubview(idealDaysView)
        mainContainer.addSubview(idealDaysViewGradient)
        
        idealDaysView.setText(text: NSLocalizedString("ideal_days", comment: ""))
        
        NSLayoutConstraint.activate([
            idealDaysViewGradient.heightAnchor.constraint(equalToConstant: 90),
            idealDaysViewGradient.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor, constant: 16),
            idealDaysViewGradient.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor, constant: -16),
            idealDaysViewGradient.topAnchor.constraint(equalTo: bestPeriodViewGradient.bottomAnchor, constant: 12)
        ])
        NSLayoutConstraint.activate([
            idealDaysView.topAnchor.constraint(equalTo: idealDaysViewGradient.contentView.topAnchor),
            idealDaysView.leadingAnchor.constraint(equalTo: idealDaysViewGradient.contentView.leadingAnchor),
            idealDaysView.trailingAnchor.constraint(equalTo: idealDaysViewGradient.contentView.trailingAnchor),
            idealDaysView.bottomAnchor.constraint(equalTo: idealDaysViewGradient.contentView.bottomAnchor)
        ])
    }
    
    private func setupTrackersCompleted() {
        
        trackersCompletedViewGradient.contentView.addSubview(trackersCompletedView)
        mainContainer.addSubview(trackersCompletedViewGradient)
        
        trackersCompletedView.setText(text: NSLocalizedString("trackers_completed", comment: ""))
        
        NSLayoutConstraint.activate([
            trackersCompletedViewGradient.heightAnchor.constraint(equalToConstant: 90),
            trackersCompletedViewGradient.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor, constant: 16),
            trackersCompletedViewGradient.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor, constant: -16),
            trackersCompletedViewGradient.topAnchor.constraint(equalTo: idealDaysViewGradient.bottomAnchor, constant: 12)
        ])
        NSLayoutConstraint.activate([
            trackersCompletedView.topAnchor.constraint(equalTo: trackersCompletedViewGradient.contentView.topAnchor),
            trackersCompletedView.leadingAnchor.constraint(equalTo: trackersCompletedViewGradient.contentView.leadingAnchor),
            trackersCompletedView.trailingAnchor.constraint(equalTo: trackersCompletedViewGradient.contentView.trailingAnchor),
            trackersCompletedView.bottomAnchor.constraint(equalTo: trackersCompletedViewGradient.contentView.bottomAnchor)
        ])
    }
    
    private func setupAvgValue() {
        
        avgValueViewGradient.contentView.addSubview(avgValueView)
        mainContainer.addSubview(avgValueViewGradient)
        
        avgValueView.setText(text: NSLocalizedString("avg_value", comment: ""))
        avgValueView.setNumber(text: "0")
        
        NSLayoutConstraint.activate([
            avgValueViewGradient.heightAnchor.constraint(equalToConstant: 90),
            avgValueViewGradient.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor, constant: 16),
            avgValueViewGradient.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor, constant: -16),
            avgValueViewGradient.topAnchor.constraint(equalTo: trackersCompletedViewGradient.bottomAnchor, constant: 12)
        ])
        NSLayoutConstraint.activate([
            avgValueView.topAnchor.constraint(equalTo: avgValueViewGradient.contentView.topAnchor),
            avgValueView.leadingAnchor.constraint(equalTo: avgValueViewGradient.contentView.leadingAnchor),
            avgValueView.trailingAnchor.constraint(equalTo: avgValueViewGradient.contentView.trailingAnchor),
            avgValueView.bottomAnchor.constraint(equalTo: avgValueViewGradient.contentView.bottomAnchor)
        ])
    }
}

extension StatisticsViewController {
    private func updateAll() {
        viewModel = StatisticsViewModel()
        viewModel.setup()
        shouldHideStatistics()
        updateBestPeriod()
        updatePerfectDays()
        updateTrackersCompleted()
        updateAvgValue()
    }
    
    private func shouldHideStatistics() {
        emptyContainer.isHidden = !viewModel.shouldHide
        mainContainer.isHidden = viewModel.shouldHide
    }
    
    private func updateBestPeriod() {
        bestPeriodView.setNumber(text: "\(viewModel.bestStike)")
    }
    
    private func updatePerfectDays() {
        idealDaysView.setNumber(text: "\(viewModel.perfectDays)")
    }
    
    private func updateTrackersCompleted() {
        trackersCompletedView.setNumber(text: "\(viewModel.trackersCompleted)")
    }
    
    private func updateAvgValue() {
        avgValueView.setNumber(text: "\(viewModel.avgCount)")
    }
}
