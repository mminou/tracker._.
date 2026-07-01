import UIKit

class TrackerViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("trackers", comment: "")
        label.textColor = UIColor(resource: .black)
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.backgroundImage = UIImage()
        searchBar.placeholder = NSLocalizedString("search", comment: "")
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
        collection.backgroundColor = UIColor(resource: .white)
        collection.alwaysBounceVertical = true
        collection.contentInset.bottom = 50
        collection.scrollIndicatorInsets.bottom = 50
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    private var filterButtonView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(resource: .blue)
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    private var filterButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("filters", comment: ""), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17)
        button.tintColor = UIColor(resource: .white)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    private var placeholderImage: UIImageView = UIImageView()
    private var placeholderLabel: UILabel = UILabel()
    
    private var viewModel: TrackerViewModel?
    
    private var currentDate = Date()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        viewModel?.doOpenReport()
        
        view.backgroundColor = UIColor(resource: .white)
        
        setupNavigationController()
        setupTitleLabel()
        setupSearchBar()
        setupEmptyListGroup()
        setupCollection()
        setupFilterButton()
        
        viewModel?.setDelegate()
        viewModel?.currentDateTrackers(date: currentDate)
        
        collection.reloadData()
        
        setupDismissKeyboard()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        viewModel?.doCloseReport()
    }
    
    func initialize(viewModel: TrackerViewModel) {
        self.viewModel = viewModel
        bind()
    }
    
    private func bind() {
        guard let viewModel = viewModel else { return }
        
        
        
        viewModel.onCategoryChanged = { [weak self] _ in
            guard let self else { return }
            UIView.transition(with: self.collection,
                              duration: 0.3,
                              options: .transitionCrossDissolve) {
                self.whichPlaceholderShouldShow()
                self.collection.isHidden = viewModel.shouldShowCollection
                self.filterButtonView.isHidden = viewModel.shouldShowFiltersButton
            }
        }
        
        viewModel.categoryDidUpdate = { [weak self] _ in
            guard let self else { return }
            UIView.transition(with: self.collection,
                              duration: 0.3,
                              options: .transitionCrossDissolve) {
                self.collection.reloadData()
            }
        }
    }
    
    private func setupDismissKeyboard() {
        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        view.addGestureRecognizer(tap)
    }
    
    @objc
    private func dismissKeyboard() {
        view.endEditing(true)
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
        viewModel?.doAddTrackerButtonTappedReport()
    }
    
    private func setupDatePicker() {
        datePicker.addTarget(self, action: #selector(datePickerChanged(picker:)), for: .valueChanged)
    }
    
    @objc
    private func datePickerChanged(picker: UIDatePicker) {
        currentDate = picker.date
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.viewModel?.currentDateTrackers(date: self.currentDate)
            self.whichPlaceholderShouldShow()
            self.whichFilter(name: self.viewModel?.currentFilter ?? .all)
            self.collection.reloadData()
        }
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
        searchBar.delegate = self
        NSLayoutConstraint.activate([
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 7)
        ])
    }
    
    private func setupEmptyListGroup() {
        let image = UIImageView()
        let label = UILabel()
        
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(resource: .black)
        
        image.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(image)
        view.addSubview(label)
        
        placeholderImage = image
        placeholderLabel = label
        
        whichPlaceholderShouldShow()
        
        NSLayoutConstraint.activate([
            image.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 220),
            image.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func whichPlaceholderShouldShow() {
        guard let viewModel = viewModel else { return }
        let image = UIImage(resource: .emptyListIcon)
        let text = NSLocalizedString("what_ll_we_do", comment: "")
        
        switch viewModel.currentFilter {
        case .all:
            placeholderImage.image = image
            placeholderLabel.text = text
        case .today:
            placeholderImage.image = image
            placeholderLabel.text = text
        case .completed:
            placeholderImage.image = UIImage(resource: .emptySearchResult)
            placeholderLabel.text = NSLocalizedString("nothing_found", comment: "")
        case .uncompleted:
            placeholderImage.image = UIImage(resource: .emptySearchResult)
            placeholderLabel.text = NSLocalizedString("nothing_found", comment: "")
        }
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
    
    private func setupDeleteAlert(trackerId: UUID) {
        let alert = UIAlertController(title: NSLocalizedString("you_sure_delete", comment: ""), message: nil, preferredStyle: .alert)
        let delete = UIAlertAction(title: NSLocalizedString("delete", comment: ""), style: .destructive) { _ in
            guard let viewModel = self.viewModel else { return }
            viewModel.deleteTracker(id: trackerId)
        }
        let cancel = UIAlertAction(title: NSLocalizedString("cancel", comment: ""), style: .cancel)
        alert.addAction(delete)
        alert.addAction(cancel)
        present(alert, animated: true)
    }
    
    private func setupFilterButton() {
        filterButton.addTarget(self, action: #selector(filterButtonAction), for: .touchUpInside)
        filterButtonView.addSubview(filterButton)
        view.addSubview(filterButtonView)
        NSLayoutConstraint.activate([
            filterButton.centerXAnchor.constraint(equalTo: filterButtonView.centerXAnchor),
            filterButton.centerYAnchor.constraint(equalTo: filterButtonView.centerYAnchor),
            
            filterButtonView.heightAnchor.constraint(equalToConstant: 50),
            filterButtonView.widthAnchor.constraint(equalToConstant: 114),
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    @objc
    private func filterButtonAction() {
        let vc = FiltersViewController()
        vc.currentFilter = viewModel?.currentFilter ?? .all
        vc.delegate = self
        present(vc, animated: true)
        viewModel?.doFiltersButtonTappedReport()
    }
}

extension TrackerViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 0 // должно быть таким же и в layout.sectionInset
        let spacing: CGFloat = 9 // == layout.minimumInteritemSpacing
        let width = (collectionView.bounds.width - padding * 2 - spacing) / 2
        return CGSize(width: width, height: 148)
    }
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        guard let viewModel = self.viewModel else { return nil }
        return UIContextMenuConfiguration() { _ in
            let currentTracker = viewModel.currentTracker(indexPathSection: indexPaths[0].section, indexPathRow: indexPaths[0].row)
            let edit = UIAction(title: NSLocalizedString("edit", comment: "")) { _ in
                
                let currentCategory = viewModel.currentCategory(indexPathSection: indexPaths[0].section)
                guard let cell = collectionView.cellForItem(at: indexPaths[0]) as? TrackerCollectionViewCell else { return }
                let days = cell.countLabel.text
                
                let vc = EditTrackerViewController()
                vc.delegate = self
                vc.currentTracker = currentTracker
                vc.currentCategory = currentCategory
                vc.currentDaysCount = days
                
                self.present(vc, animated: true)
                viewModel.doEditContextMenuButtonTappedReport()
            }
            let delete = UIAction(title: NSLocalizedString("delete", comment: ""), attributes: .destructive) { _ in
                self.setupDeleteAlert(trackerId: currentTracker.id)
                viewModel.doDeleteContextMenuButtonTappedReport()
            }
            return UIMenu(title: "", children: [edit, delete])
        }
    }
}

extension TrackerViewController : UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel?.numberOfItemsInSection(section: section) ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        guard let viewModel = viewModel else { return UICollectionViewCell() }
        
        let currentTracker = viewModel.currentTracker(indexPathSection: indexPath.section, indexPathRow: indexPath.row)
        cell.id = currentTracker.id
        cell.mainView.backgroundColor = currentTracker.color
        cell.buttonView.backgroundColor = currentTracker.color
        cell.emojiLabel.text = currentTracker.emoji
        cell.textLabel.text = currentTracker.name
        cell.index = indexPath
        
        cell.isDone = viewModel.isDoneCell(currentTrackerId: currentTracker.id, currentDate: currentDate)
        
        cell.countButton.tintColor = UIColor(resource: .white)
        if cell.isDone ?? false {
            cell.countButton.setImage(UIImage(named: "DoneIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            cell.buttonView.backgroundColor = cell.buttonView.backgroundColor?.withAlphaComponent(0.3)
        } else {
            cell.countButton.setImage(UIImage(named: "PlusIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            cell.buttonView.backgroundColor = cell.buttonView.backgroundColor?.withAlphaComponent(1)
        }
        
        let countDays = viewModel.currentCompletedTrackers(currentTrackerId: currentTracker.id).count
        cell.countDays = countDays
        cell.countLabel.text = String.localizedStringWithFormat(NSLocalizedString("correct_day_form", comment: ""), countDays)
        
        cell.countButton.isEnabled = !( Calendar.current.compare(currentDate, to: Date(), toGranularity: .day) == .orderedDescending )
        
        cell.delegate = self
        
        return cell
    }
    
    
    
    // MARK: - Sections
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel?.numberOfSections() ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        guard let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath) as? CategoryHeaderView else {
            return UICollectionReusableView()
        }
        
        guard let viewModel = viewModel else { return UICollectionReusableView() }
        let title = viewModel.headerTitle(indexPathSection: indexPath.section)
        header.label.text = title
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 50)
    }
}

extension TrackerViewController: TrackerCollectionViewCellDelegate {
    func buttonPressed(id: UUID, isDone: Bool, index: IndexPath ) {
        viewModel?.cellButtonPressed(id: id, isDone: isDone, currentDate: currentDate)
        collection.reloadItems(at: [index])
        viewModel?.doTrackerDoneTappedReport()
    }
}

extension TrackerViewController: NewTrackerDelegate {
    func didNewTrackerCreate() {
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.viewModel?.currentDateTrackers(date: self.currentDate)
            self.collection.reloadData()
        }
    }
}

extension TrackerViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel?.searchBarTestDidChange(text: searchText)
        whichPlaceholderShouldShow()
    }
}

extension TrackerViewController: EditTrackerDelegate {
    func didTrackerEdit() {
        UIView.transition(with: collection, duration: 0.3, options: .transitionCrossDissolve) {
            self.viewModel?.currentDateTrackers(date: self.currentDate)
            self.collection.reloadData()
        }
    }
}

extension TrackerViewController: FiltersDelegate {
    func didFilterSet(name: Filters) {
        whichFilter(name: name)
    }
    
    private func whichFilter(name: Filters) {
        switch name {
        case .all:
            viewModel?.currentDateTrackers(date: currentDate)
            viewModel?.currentFilter = .all
        case .today:
            datePicker.date = Date()
            viewModel?.currentDateTrackers(date: Date())
            viewModel?.currentFilter = .all
        case .completed:
            viewModel?.showCompletedTrackers(currentDate: currentDate)
            viewModel?.currentFilter = name
        case .uncompleted:
            viewModel?.showUnfinishedTrackers(currentDate: currentDate)
            viewModel?.currentFilter = name
        }
    }
}
