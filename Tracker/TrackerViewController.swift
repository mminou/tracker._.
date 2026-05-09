import UIKit

class TrackerViewController: UIViewController {
    
    private var titleLabel: UILabel!
    private var searchBar: UISearchBar!
    private var addButtonView: UIView!
    private var datePicker: UIDatePicker!
    private var collection: UICollectionView!
    
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    private var currentCategories: [TrackerCategory] = []
    private var currentDate = Date()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor(named: "White")
        
        let testCategory: TrackerCategory = TrackerCategory(title: "Домашний уют", trackers: [Tracker(id: 1, name: "Цветочки", color: UIColor.green, emoji: "😪", schedule: [6,7]), Tracker(id: 1, name: "Цветочки", color: UIColor.green, emoji: "😪", schedule: [7])])
        categories.append(testCategory)
        categories.append(testCategory)
        
        setupNavigationController()
        setupTitleLabel()
        setupSearchBar()
        setupEmptyListGroup()
        setupCollection()
        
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
        let view = UIView()
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "PlusIcon"), for: .normal)
        button.tintColor = UIColor(named: "Black")
        button.translatesAutoresizingMaskIntoConstraints = false
        addButtonView = view
        addButtonView.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            button.widthAnchor.constraint(equalToConstant: 42),
            button.heightAnchor.constraint(equalToConstant: 42)
        ])
    }
    
    private func setupDatePicker() {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.addTarget(self, action: #selector(datePickerChanged(picker:)), for: .valueChanged)
        datePicker = picker
    }
    
    @objc
    private func datePickerChanged(picker: UIDatePicker) {
        currentDate = picker.date
        
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.currentDateTrackers(date: self.currentDate)
            self.collection.reloadData()
        }
    }

    private func setupTitleLabel() {
        let label = UILabel()
        label.text = "Трекеры"
        label.textColor = UIColor(named: "Black")
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel = label
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 1),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
        ])
    }
    
    private func setupSearchBar() {
        let searchBar = UISearchBar()
        searchBar.backgroundImage = UIImage()
        searchBar.placeholder = "Поиск"
        searchBar.isUserInteractionEnabled = false
        searchBar.searchTextField.leftViewMode = .always
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        
        self.searchBar = searchBar
        view.addSubview(self.searchBar)
        
        NSLayoutConstraint.activate([
            self.searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            self.searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            self.searchBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 7)
        ])
    }
    
    private func setupEmptyListGroup() {
        let image = UIImageView()
        let label = UILabel()
        
        // Image
        image.image = UIImage(named: "EmptyListIcon")
        
        // Label
        label.text = "Что будем отслеживать?"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(named: "Black")
        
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
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 9
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.allowsMultipleSelection = false
        collection.register(TrackerCollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        
        collection.register(CategoryHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "Header")
        
        collection.delegate = self
        collection.dataSource = self
        collection.translatesAutoresizingMaskIntoConstraints = false
        self.collection = collection
        view.addSubview(self.collection)
        NSLayoutConstraint.activate([
            self.collection.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 24),
            self.collection.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            self.collection.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            self.collection.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0)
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
        cell.countLabel.text = "0 дней"
        
        cell.delegate = self
        
        return cell
    }
    
    // MARK: - Sections
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        currentCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath) as! CategoryHeaderView
        let title = currentCategories[indexPath.section].title
        header.label.text = title
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 50)
    }
}

extension TrackerViewController: TrackerCollectionViewCellDelegate {
    func buttonPressed(id: UInt) {
        let date = Date()
        let trackerRecord = TrackerRecord(id: id, date: date)
        completedTrackers.append(trackerRecord)
        print(completedTrackers)
    }
}

extension TrackerViewController  {
    private func currentDateTrackers(date: Date) {
        let day = Calendar.current.component(.weekday, from: date)
        let adjustedDay = (day + 5) % 7 + 1
        currentCategories = categories.compactMap({ categories in
            let filteredTrackers = categories.trackers.filter { tracker in
                tracker.schedule.contains(adjustedDay)
            }
            return filteredTrackers.isEmpty ? nil : TrackerCategory(title: categories.title, trackers: filteredTrackers)
        })
    }
}
