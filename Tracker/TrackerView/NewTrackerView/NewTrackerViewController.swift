import UIKit

protocol NewTrackerDelegate: AnyObject {
    func didNewTrackerCreate()
}

final class NewTrackerViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Новая привычка"
        label.textColor = UIColor(named: "Black")
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var selectNameField: UITextField = {
        let field = UITextField()
        field.placeholder = "Введите название трекера"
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
        label.text = "Ограничение 38 символов"
        label.textColor = UIColor(named: "Red")
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var regularNewTrackerTableViewConstraints: [NSLayoutConstraint] = []
    private var compactNewTrackerTableViewConstraints: [NSLayoutConstraint] = []
    
    private let cellNames: [String] = ["Категория", "Расписание"]
    
    weak var delegate: NewTrackerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NewTrackerStorage.currentCategory = "Домашний уют" // MARK: - тестово, пока не добавил реализацию
        setupTitleLabel()
        setupFieldView()
        setupSelectNameField()
        setupWarningLabel()
        setupNewTrackerTableView()
        setupCancelButton()
        setupCreateButton()
    }
    
    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupFieldView() {
        self.view.addSubview(fieldView)
        NSLayoutConstraint.activate([
            fieldView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            fieldView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 16),
            fieldView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -16),
            fieldView.heightAnchor.constraint(equalToConstant: 75)
        ])
        
    }
    
    private func setupSelectNameField() {
        fieldView.addSubview(selectNameField)
        selectNameField.delegate = self
        NSLayoutConstraint.activate([
            selectNameField.centerYAnchor.constraint(equalTo: fieldView.centerYAnchor),
            selectNameField.leadingAnchor.constraint(equalTo: fieldView.leadingAnchor, constant: 16),
            selectNameField.trailingAnchor.constraint(equalTo: fieldView.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupNewTrackerTableView() {
        view.addSubview(newTrackerTableView)
        newTrackerTableView.delegate = self
        newTrackerTableView.dataSource = self
        newTrackerTableView.register(NewTrackerCell.self, forCellReuseIdentifier: NewTrackerCell.identifier)
        newTrackerTableView.register(NewTrackerCellV2.self, forCellReuseIdentifier: NewTrackerCellV2.identifier)
        NSLayoutConstraint.activate([
            
        ])
        regularNewTrackerTableViewConstraints = [
            newTrackerTableView.topAnchor.constraint(equalTo: fieldView.bottomAnchor, constant: 24),
            newTrackerTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            newTrackerTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            newTrackerTableView.heightAnchor.constraint(equalToConstant: 150)
        ]
        compactNewTrackerTableViewConstraints = [
            newTrackerTableView.topAnchor.constraint(equalTo: warningLabel.bottomAnchor, constant: 24),
            newTrackerTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            newTrackerTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            newTrackerTableView.heightAnchor.constraint(equalToConstant: 150)
        ]
        NSLayoutConstraint.activate(regularNewTrackerTableViewConstraints)
    }
    
    private func setupWarningLabel() {
        view.addSubview(warningLabel)
        NSLayoutConstraint.activate([
            warningLabel.topAnchor.constraint(equalTo: fieldView.bottomAnchor, constant: 8),
            warningLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupCancelButton() {
        let button = UIButton(type: .system)
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(UIColor(named: "Red"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(named: "Red")?.cgColor
        button.addTarget(self, action: #selector(cancelAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 60),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.centerXAnchor, constant: -4),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0)
        ])
    }
    
    @objc
    private func cancelAction() {
        dismiss(animated: true)
        NewTrackerStorage.currentCategory = ""
        NewTrackerStorage.newTracker = NewTracker(name: "", schedule: [])
    }
    
    private func setupCreateButton() {
        let button = UIButton(type: .system)
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(UIColor(named: "White"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(named: "Gray")
        button.addTarget(self, action: #selector(createAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 60),
            button.leadingAnchor.constraint(equalTo: view.centerXAnchor, constant: 4),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 0)
        ])
    }
    
    @objc
    private func createAction() {
        
        dismiss(animated: true) {
            self.addNewTrackerToTrackers()
            self.delegate?.didNewTrackerCreate()
            NewTrackerStorage.currentCategory = ""
            NewTrackerStorage.newTracker = NewTracker(name: "", schedule: [])
        }
    }
    
    private func addNewTrackerToTrackers() {
        let tracker = Tracker(
            id: UUID(),
            name: NewTrackerStorage.newTracker.name,
            color: UIColor(named: "Blue") ?? UIColor.white,
            emoji: "😪",
            schedule: NewTrackerStorage.newTracker.schedule
        )
        guard let index = TrackersStorage.categories.firstIndex(where: {$0.title == NewTrackerStorage.currentCategory}) else {
            let newCategory = TrackerCategory(title: NewTrackerStorage.currentCategory, trackers: [tracker])
            TrackersStorage.categories.append(newCategory)
            return
        }
        let category = TrackersStorage.categories[index]
        let updatedCategory = TrackerCategory(title: NewTrackerStorage.currentCategory, trackers: category.trackers + [tracker])
        TrackersStorage.categories[index] = updatedCategory
    }
}

extension NewTrackerViewController: UITableViewDataSource {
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
        return cell
    }
    
    private func correctFormSchedule(numbers: [Int]) -> String {
        let weekdayNames: [Int: String] = [
            1: "Пн",
            2: "Вт",
            3: "Ср",
            4: "Чт",
            5: "Пт",
            6: "Сб",
            7: "Вс"
        
        ]
        guard numbers.count != 7 else {
            return "Каждый день"
        }
        let mapped = numbers.compactMap { weekdayNames[$0] }
        return mapped.joined(separator: ", ")
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }
}

extension NewTrackerViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            let scheduleViewController = ScheduleViewController()
            scheduleViewController.delegate = self
            present(scheduleViewController, animated: true)
        }
    }
}

extension NewTrackerViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        NewTrackerStorage.newTracker.name = textField.text ?? ""
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        let maxLength = 38
        
        let isHidden: Bool = updatedText.count > maxLength
        if isHidden == true {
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
}

extension NewTrackerViewController: ScheduleDelegate {
    func didUpdateSchedule() {
        newTrackerTableView.reloadData()
    }
}
