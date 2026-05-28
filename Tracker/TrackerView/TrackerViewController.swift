import UIKit

class TrackerViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Трекеры"
        label.textColor = UIColor(resource: .black)
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.backgroundImage = UIImage()
        searchBar.placeholder = "Поиск"
        searchBar.isUserInteractionEnabled = false
        searchBar.searchTextField.leftViewMode = .always
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        return searchBar
    }()
    private var addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(resource: .plusIcon), for: .normal)
        button.tintColor = UIColor(resource: .black)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    private var addButtonView: UIView = {
        UIView()
    }()
    private var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        return picker
    }()
    private var collection: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 9
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.allowsMultipleSelection = false
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private var currentCategories: [TrackerCategory] = [] {
        didSet {
            shouldShowCollection()
        }
    }
    private var currentDate = Date()
    
    private let trackerCategoryStore = TrackerCategoryStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor(resource: .white)
        
        setupNavigationController()
        setupTitleLabel()
        setupSearchBar()
        setupEmptyListGroup()
        setupCollection()
        
        trackerCategoryStore.delegate = self
        
        currentDateTrackers(date: currentDate)
        
        collection.reloadData()
    }
    
    private func setupNavigationController() {
        setupAddButton()
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: addButtonView)
        
        setupDatePicker()
        let datePickerBurButItem = UIBarButtonItem(customView: datePicker)
        if #available(iOS 26.0, *) {
            datePickerBurButItem.hidesSharedBackground = true
        }
        navigationItem.rightBarButtonItem = datePickerBurButItem
    }
    
    private func setupAddButton() {
        addButtonView.addSubview(addButton)
        addButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)
        NSLayoutConstraint.activate([
            addButton.centerXAnchor.constraint(equalTo: addButtonView.centerXAnchor),
            addButton.centerYAnchor.constraint(equalTo: addButtonView.centerYAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 42),
            addButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }
    
    @objc
    private func plusButtonTapped() {
        let newTrackerViewController = NewTrackerViewController()
        newTrackerViewController.delegate = self
        present(newTrackerViewController, animated: true)
    }
    
    private func setupDatePicker() {
        datePicker.addTarget(self, action: #selector(datePickerChanged(picker:)), for: .valueChanged)
    }
    
    @objc
    private func datePickerChanged(picker: UIDatePicker) {
        currentDate = picker.date
        
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.currentDateTrackers(date: self.currentDate)
            self.collection.reloadData()
        }
    }
    
    private func shouldShowCollection() {
        collection.isHidden = currentCategories.isEmpty
    }

    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 1),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
        ])
    }
    
    private func setupSearchBar() {
        view.addSubview(searchBar)
        NSLayoutConstraint.activate([
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 7)
        ])
    }
    
    private func setupEmptyListGroup() {
        let image = UIImageView()
        let label = UILabel()
        image.image = UIImage(resource: .emptyListIcon)
        
        label.text = "Что будем отслеживать?"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(resource: .black)
        
        image.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(image)
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            image.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 220),
            image.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupCollection() {
        view.addSubview(collection)
        collection.register(TrackerCollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        
        collection.register(CategoryHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "Header")
        
        collection.delegate = self
        collection.dataSource = self
        NSLayoutConstraint.activate([
            collection.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 24),
            collection.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collection.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collection.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0)
        ])
    }
}

extension TrackerViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 0 // должно быть таким же и в layout.sectionInset
        let spacing: CGFloat = 9 // == layout.minimumInteritemSpacing
        let width = (collectionView.bounds.width - padding * 2 - spacing) / 2
        return CGSize(width: width, height: 148)
    }
}

extension TrackerViewController : UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        currentCategories[section].trackers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        let currentTracker = currentCategories[indexPath.section].trackers[indexPath.row]
        cell.id = currentTracker.id
        cell.mainView.backgroundColor = currentTracker.color
        cell.buttonView.backgroundColor = currentTracker.color
        cell.emojiLabel.text = currentTracker.emoji
        cell.textLabel.text = currentTracker.name
        cell.index = indexPath
        
        cell.isDone = false
        let completedTracker = TrackerRecordStore().getTrackerRecords()
        let currentCompletedTrackers = completedTracker.filter { $0.id == currentTracker.id }
        if !currentCompletedTrackers.isEmpty {
            let currentCompletedTracker = currentCompletedTrackers.filter { isSameDate(firstDate: currentDate, secondDate: $0.date)}
            if !currentCompletedTracker.isEmpty {
                cell.isDone = true
            }
        }
        cell.countButton.tintColor = UIColor(resource: .white)
        if cell.isDone ?? false {
            cell.countButton.setImage(UIImage(named: "DoneIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            cell.buttonView.backgroundColor = cell.buttonView.backgroundColor?.withAlphaComponent(0.3)
        } else {
            cell.countButton.setImage(UIImage(named: "PlusIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            cell.buttonView.backgroundColor = cell.buttonView.backgroundColor?.withAlphaComponent(1)
        }
        
        let countDays = currentCompletedTrackers.count
        cell.countDays = countDays
        cell.countLabel.text = correctDayForm(daysCount: countDays)
        
        cell.countButton.isEnabled = !( Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending )
        
        cell.delegate = self
        
        return cell
    }
    
    private func isSameDate(firstDate: Date, secondDate: Date) -> Bool {
        let firstComponents = Calendar.current.dateComponents([.year, .month, .day], from: firstDate)
        let secondComponents = Calendar.current.dateComponents([.year, .month, .day], from: secondDate)
        return firstComponents.year == secondComponents.year && firstComponents.month == secondComponents.month && firstComponents.day == secondComponents.day
    }
    
    private func correctDayForm(daysCount: Int) -> String {
        let remainder10 = daysCount % 10
        let remainder100 = daysCount % 100
        if remainder100 >= 11 && remainder100 <= 14 {
            return "\(daysCount) дней"
        }
        switch remainder10 {
        case 1:
            return "\(daysCount) день"
        case 2,3,4:
            return "\(daysCount) дня"
        default:
            return "\(daysCount) дней"
        }
    }
    
    // MARK: - Sections
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        currentCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        guard let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath) as? CategoryHeaderView else {
            return UICollectionReusableView()
        }
        let title = currentCategories[indexPath.section].title
        header.label.text = title
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 50)
    }
}

extension TrackerViewController: TrackerCollectionViewCellDelegate {
    func buttonPressed(id: UUID, isDone: Bool, index: IndexPath ) {
        let store = TrackerRecordStore()
        if !isDone {
            let trackerRecord = TrackerRecord(id: id, date: currentDate)
            store.addTrackerRecord(record: trackerRecord)
        } else {
            try? store.deleteRecords(id: id, currentDate: currentDate)
        }
        collection.reloadItems(at: [index])
    }
}

extension TrackerViewController  {
    private func currentDateTrackers(date: Date) {
        let day = Calendar.current.component(.weekday, from: date)
        let adjustedDay = (day + 5) % 7 + 1
        let store = TrackerCategoryStore()
        currentCategories = store.trackerCategories.compactMap({ categories in
            let filteredTrackers = categories.trackers.filter { tracker in
                tracker.schedule.contains(adjustedDay)
            }
            return filteredTrackers.isEmpty ? nil : TrackerCategory(title: categories.title, trackers: filteredTrackers)
        })
    }
}

extension TrackerViewController: NewTrackerDelegate {
    func didNewTrackerCreate() {
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.currentDateTrackers(date: self.currentDate)
            self.collection.reloadData()
        }
    }
}

extension TrackerViewController: TrackerCategoryStoreDelegate {
    func didUpdate() {
        currentDateTrackers(date: Date())
        collection.reloadData()
    }
}
