import UIKit

protocol EditTrackerDelegate: AnyObject {
    func didTrackerEdit()
}

final class EditTrackerViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = NSLocalizedString("habit_editing", comment: "")
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var daysCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 32)
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var selectNameField: UITextField = {
        let field = UITextField()
        field.placeholder = NSLocalizedString("enter_tracker_name", comment: "")
        field.font = UIFont.systemFont(ofSize: 17)
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()
    private var fieldView: UIView = {
        let view = UIView()
        view.backgroundColor = .background
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    private var newTrackerTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .background
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 0.01))
        tableView.rowHeight = 75
        return tableView
    }()
    private var warningLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17)
        label.text = NSLocalizedString("38_char_limit", comment: "")
        label.textColor = UIColor(resource: .red)
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var emojiLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        label.textColor = UIColor(resource: .black)
        label.text = NSLocalizedString("emoji", comment: "")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var emojiCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 5
        layout.itemSize = CGSize(width: 52, height: 52)
        layout.sectionInset = UIEdgeInsets(top: 24, left: 18, bottom: 24, right: 18)
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private var colorLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        label.textColor = UIColor(resource: .black)
        label.text = NSLocalizedString("color", comment: "")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var colorCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 5
        layout.itemSize = CGSize(width: 52, height: 52)
        layout.sectionInset = UIEdgeInsets(top: 24, left: 18, bottom: 24, right: 18)
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()
    
    private var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("create", comment: ""), for: .normal)
        button.setTitleColor(UIColor(resource: .white), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(resource: .gray)
        button.isEnabled = false
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private var regularNewTrackerTableViewConstraints: [NSLayoutConstraint] = []
    private var compactNewTrackerTableViewConstraints: [NSLayoutConstraint] = []
    
    private let cellNames: [String] = [NSLocalizedString("category", comment: ""), NSLocalizedString("schedule", comment: "")]
    
    weak var delegate: EditTrackerDelegate?
    
    var currentTracker: Tracker?
    var currentCategory: String?
    var currentDaysCount: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setupScrollView()
        setupContentView()
        setupTitleLabel()
        setupDaysCountLabel()
        setupFieldView()
        setupSelectNameField()
        setupWarningLabel()
        setupNewTrackerTableView()
        setupEmojiLabel()
        setupEmojiCollectionView()
        setupColorLabel()
        setupColorCollectionView()
        setupSelectedItems()
        setupCancelButton()
        setupCreateButton()
        checkingForComplianceOfElements()
    }
    
    private func setup() {
        guard let currentCategory = currentCategory else { return }
        guard let currentTracker = currentTracker else { return }
        guard let currentDaysCount = currentDaysCount else { return }
        NewTrackerStorage.currentCategory = currentCategory
        NewTrackerStorage.newTracker = NewTracker(name: currentTracker.name, schedule: currentTracker.schedule, emoji: currentTracker.emoji, color: currentTracker.color)
        selectNameField.text = currentTracker.name
        daysCountLabel.text = currentDaysCount
    }
    private func setupSelectedItems() {
        guard let currentTracker = currentTracker else { return }
        guard let emojiItem = MockData.emojiCellNames.firstIndex(of: currentTracker.emoji) else { return }
        guard let colorItem = MockData.colorCellNames.firstIndex(where: { color in
            color.cgColor.components == currentTracker.color.cgColor.components
        }) else { return }
        emojiCollectionView.selectItem(at: IndexPath(item: emojiItem, section: 0), animated: false, scrollPosition: [])
        colorCollectionView.selectItem(at: IndexPath(item: colorItem, section: 0), animated: false, scrollPosition: [])
    }
    
    private func setupTitleLabel() {
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    private func setupDaysCountLabel() {
        contentView.addSubview(daysCountLabel)
        NSLayoutConstraint.activate([
            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            daysCountLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    private func setupFieldView() {
        self.contentView.addSubview(fieldView)
        NSLayoutConstraint.activate([
            fieldView.topAnchor.constraint(equalTo: daysCountLabel.bottomAnchor, constant: 40),
            fieldView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor, constant: 16),
            fieldView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor, constant: -16),
            fieldView.heightAnchor.constraint(equalToConstant: 75)
        ])
    }
    
    private func setupSelectNameField() {
        selectNameField.returnKeyType = .done
        fieldView.addSubview(selectNameField)
        selectNameField.delegate = self
        NSLayoutConstraint.activate([
            selectNameField.centerYAnchor.constraint(equalTo: fieldView.centerYAnchor),
            selectNameField.leadingAnchor.constraint(equalTo: fieldView.leadingAnchor, constant: 16),
            selectNameField.trailingAnchor.constraint(equalTo: fieldView.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupNewTrackerTableView() {
        contentView.addSubview(newTrackerTableView)
        newTrackerTableView.delegate = self
        newTrackerTableView.dataSource = self
        newTrackerTableView.register(NewTrackerCell.self, forCellReuseIdentifier: NewTrackerCell.identifier)
        newTrackerTableView.register(NewTrackerCellV2.self, forCellReuseIdentifier: NewTrackerCellV2.identifier)
        NSLayoutConstraint.activate([
            
        ])
        regularNewTrackerTableViewConstraints = [
            newTrackerTableView.topAnchor.constraint(equalTo: fieldView.bottomAnchor, constant: 24),
            newTrackerTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            newTrackerTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            newTrackerTableView.heightAnchor.constraint(equalToConstant: 150)
        ]
        compactNewTrackerTableViewConstraints = [
            newTrackerTableView.topAnchor.constraint(equalTo: warningLabel.bottomAnchor, constant: 24),
            newTrackerTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            newTrackerTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            newTrackerTableView.heightAnchor.constraint(equalToConstant: 150)
        ]
        NSLayoutConstraint.activate(regularNewTrackerTableViewConstraints)
    }
    
    private func setupWarningLabel() {
        contentView.addSubview(warningLabel)
        NSLayoutConstraint.activate([
            warningLabel.topAnchor.constraint(equalTo: fieldView.bottomAnchor, constant: 8),
            warningLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    private func setupCancelButton() {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("cancel", comment: ""), for: .normal)
        button.setTitleColor(UIColor(resource: .red), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(resource: .red).cgColor
        button.addTarget(self, action: #selector(cancelAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 60),
            button.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: contentView.centerXAnchor, constant: -4),
            button.bottomAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.bottomAnchor, constant: 0),
            button.topAnchor.constraint(equalTo: colorCollectionView.bottomAnchor, constant: 16)
        ])
    }
    
    @objc
    private func cancelAction() {
        dismiss(animated: true)
        NewTrackerStorage.currentCategory = ""
        NewTrackerStorage.newTracker = NewTracker(name: "", schedule: [], emoji: "", color: .white)
    }
    
    private func setupCreateButton() {
        createButton.addTarget(self, action: #selector(createAction), for: .touchUpInside)
        contentView.addSubview(createButton)
        NSLayoutConstraint.activate([
            createButton.heightAnchor.constraint(equalToConstant: 60),
            createButton.leadingAnchor.constraint(equalTo: contentView.centerXAnchor, constant: 4),
            createButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            createButton.bottomAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.bottomAnchor, constant: 0)
        ])
    }
    
    @objc
    private func createAction() {
        dismiss(animated: true) {
            self.addNewTrackerToTrackers()
            self.delegate?.didTrackerEdit()
            NewTrackerStorage.currentCategory = ""
            NewTrackerStorage.newTracker = NewTracker(name: "", schedule: [], emoji: "", color: .white)
        }
    }
    
    private func addNewTrackerToTrackers() {
        guard let currentTracker = currentTracker else { return }
        let tracker = Tracker(
            id: currentTracker.id,
            name: NewTrackerStorage.newTracker.name,
            color: NewTrackerStorage.newTracker.color,
            emoji: NewTrackerStorage.newTracker.emoji,
            schedule: NewTrackerStorage.newTracker.schedule
        )
        let store = TrackerStore()
        
        try? store.edit(id: currentTracker.id, newTracker: tracker)
    }
    
    private func setupEmojiLabel() {
        contentView.addSubview(emojiLabel)
        NSLayoutConstraint.activate([
            emojiLabel.topAnchor.constraint(equalTo: newTrackerTableView.bottomAnchor, constant: 32),
            emojiLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 28),
            emojiLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -28)
        ])
    }
    
    private func setupEmojiCollectionView() {
        emojiCollectionView.delegate = self
        emojiCollectionView.dataSource = self
        emojiCollectionView.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.identifier)
        contentView.addSubview(emojiCollectionView)
        NSLayoutConstraint.activate([
            emojiCollectionView.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 0),
            emojiCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            emojiCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            emojiCollectionView.heightAnchor.constraint(equalToConstant: 204)
        ])
    }
    
    private func setupColorLabel() {
        contentView.addSubview(colorLabel)
        NSLayoutConstraint.activate([
            colorLabel.topAnchor.constraint(equalTo: emojiCollectionView.bottomAnchor, constant: 16),
            colorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 28),
            colorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -28)
        ])
    }
    
    private func setupColorCollectionView() {
        colorCollectionView.delegate = self
        colorCollectionView.dataSource = self
        colorCollectionView.register(ColorCell.self, forCellWithReuseIdentifier: ColorCell.identifier)
        contentView.addSubview(colorCollectionView)
        NSLayoutConstraint.activate([
            colorCollectionView.topAnchor.constraint(equalTo: colorLabel.bottomAnchor, constant: 0),
            colorCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            colorCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            colorCollectionView.heightAnchor.constraint(equalToConstant: 204)
        ])
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupContentView() {
        scrollView.addSubview(contentView)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func checkingForComplianceOfElements() {
        let isNameSet: Bool = NewTrackerStorage.newTracker.name != ""
        let isCategorySet: Bool = NewTrackerStorage.currentCategory != ""
        let isScheduleSet: Bool = NewTrackerStorage.newTracker.schedule != []
        let isEmojiSet: Bool = NewTrackerStorage.newTracker.emoji != ""
        let isColorSet: Bool = NewTrackerStorage.newTracker.color != .white
        guard isNameSet && isCategorySet && isScheduleSet && isEmojiSet && isColorSet else {
            createButton.backgroundColor = UIColor(resource: .gray)
            createButton.isEnabled = false
            return
        }
        createButton.backgroundColor = UIColor(resource: .black)
        createButton.isEnabled = true
    }
}

extension EditTrackerViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard indexPath.row != 0 || NewTrackerStorage.currentCategory == "" else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: NewTrackerCellV2.identifier, for: indexPath) as? NewTrackerCellV2 else {
                return UITableViewCell()
            }
            cell.titleLabel.text = cellNames[0]
            cell.subLabel.text = NewTrackerStorage.currentCategory
            cell.backgroundColor = .background
            return cell
        }
        guard indexPath.row != 1 || NewTrackerStorage.newTracker.schedule.isEmpty else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: NewTrackerCellV2.identifier, for: indexPath) as? NewTrackerCellV2 else {
                return UITableViewCell()
            }
            cell.titleLabel.text = cellNames[1]
            cell.subLabel.text = correctFormSchedule(numbers: NewTrackerStorage.newTracker.schedule)
            cell.backgroundColor = .background
            return cell
        }
        guard let cell = tableView.dequeueReusableCell(withIdentifier: NewTrackerCell.identifier, for: indexPath) as? NewTrackerCell else {
            return UITableViewCell()
        }
        cell.titleLabel.text = cellNames[indexPath.row]
        cell.backgroundColor = .background
        checkingForComplianceOfElements()
        return cell
    }
    
    private func correctFormSchedule(numbers: [Int]) -> String {
        let weekdayNames: [Int: String] = [
            1: NSLocalizedString("mon", comment: ""),
            2: NSLocalizedString("tue", comment: ""),
            3: NSLocalizedString("wed", comment: ""),
            4: NSLocalizedString("thu", comment: ""),
            5: NSLocalizedString("fri", comment: ""),
            6: NSLocalizedString("sat", comment: ""),
            7: NSLocalizedString("sun", comment: "")
        
        ]
        guard numbers.count != 7 else {
            return NSLocalizedString("every_day", comment: "")
        }
        let mapped = numbers.compactMap { weekdayNames[$0] }
        return mapped.joined(separator: ", ")
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }
}

extension EditTrackerViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            let scheduleViewController = ScheduleViewController()
            scheduleViewController.delegate = self
            present(scheduleViewController, animated: true)
        }
        if indexPath.row == 0 {
            let categoryViewController = CategoryViewController()
            categoryViewController.delegate = self
            present(categoryViewController, animated: true)
        }
    }
}

extension EditTrackerViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        NewTrackerStorage.newTracker.name = textField.text ?? ""
        checkingForComplianceOfElements()
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        let maxLength = 38
        
        let isHidden: Bool = updatedText.count > maxLength
        if isHidden {
            NSLayoutConstraint.deactivate(regularNewTrackerTableViewConstraints)
            NSLayoutConstraint.activate(compactNewTrackerTableViewConstraints)
        } else {
            NSLayoutConstraint.deactivate(compactNewTrackerTableViewConstraints)
            NSLayoutConstraint.activate(regularNewTrackerTableViewConstraints)
        }
        warningLabel.isHidden = !isHidden
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
        return !isHidden
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension EditTrackerViewController: ScheduleDelegate {
    func didUpdateSchedule() {
        newTrackerTableView.reloadData()
    }
}

extension EditTrackerViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == emojiCollectionView {
            NewTrackerStorage.newTracker.emoji = MockData.emojiCellNames[indexPath.row]
            checkingForComplianceOfElements()
            
        } else {
            NewTrackerStorage.newTracker.color = MockData.colorCellNames[indexPath.row]
            checkingForComplianceOfElements()
        }
    }
}

extension EditTrackerViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView == emojiCollectionView ? MockData.emojiCellNames.count : MockData.colorCellNames.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == emojiCollectionView {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: EmojiCell.identifier, for: indexPath) as? EmojiCell else {
                return UICollectionViewCell()
            }
            cell.emojiLabel.text = MockData.emojiCellNames[indexPath.row]
            return cell
        } else {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ColorCell.identifier, for: indexPath) as? ColorCell else {
                return UICollectionViewCell()
            }
            cell.colorView.backgroundColor = MockData.colorCellNames[indexPath.row]
            cell.borderedView.layer.borderColor = MockData.colorCellNames[indexPath.row].withAlphaComponent(0.3).cgColor
            return cell
        }
    }
}

extension EditTrackerViewController: CategoryDelegate {
    func didUpdateCategory() {
        newTrackerTableView.reloadData()
    }
}

private enum MockData {
    static let emojiCellNames: [String] = ["🙂", "😻", "🌺", "🐶", "❤️", "😱", "😇", "😡", "🥶", "🤔", "🙌", "🍔", "🥦", "🏓", "🥇", "🎸", "🏝", "😪"]
    static let colorCellNames: [UIColor] = [.colorSelection1, .colorSelection2, .colorSelection3, .colorSelection4, .colorSelection5, .colorSelection6, .colorSelection7, .colorSelection8, .colorSelection9, .colorSelection10, .colorSelection11, .colorSelection12, .colorSelection13, .colorSelection14, .colorSelection15, .colorSelection16, .colorSelection17, .colorSelection18]
}
