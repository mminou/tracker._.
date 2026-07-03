import UIKit

protocol ScheduleDelegate: AnyObject {
    func didUpdateSchedule()
}

final class ScheduleViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = NSLocalizedString("schedule", comment: "")
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private var scheduleTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .background
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 0.01))
        tableView.rowHeight = 75
        tableView.allowsSelection = false
        return tableView
    }()
    
    weak var delegate: ScheduleDelegate?
    
    private var cellsNames: [DayOfTheWeek] = [
        DayOfTheWeek(day: NSLocalizedString("monday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("tuesday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("wednesday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("thursday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("friday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("saturday", comment: ""), isOn: false),
        DayOfTheWeek(day: NSLocalizedString("sunday", comment: ""), isOn: false)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cellsNames = updateCellsNames(schedule: NewTrackerStorage.newTracker.schedule)
        setupTitleLabel()
        setupScheduleTableView()
        setupDoneButton()
    }
    
    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupScheduleTableView() {
        view.addSubview(scheduleTableView)
        scheduleTableView.register(ScheduleCell.self, forCellReuseIdentifier: ScheduleCell.identifier)
        scheduleTableView.delegate = self
        scheduleTableView.dataSource = self
        NSLayoutConstraint.activate([
            scheduleTableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            scheduleTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scheduleTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scheduleTableView.heightAnchor.constraint(equalToConstant: 525)
        ])
    }
    
    private func setupDoneButton() {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("done", comment: ""), for: .normal)
        button.setTitleColor(UIColor(resource: .white), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(resource: .black)
        button.addTarget(self, action: #selector(doneAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)
        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -50),
            button.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc
    private func doneAction() {
        NewTrackerStorage.newTracker.schedule = self.getSchedule(days: self.cellsNames)
        delegate?.didUpdateSchedule()
        dismiss(animated: true)
    }
    
    private func getSchedule(days: [DayOfTheWeek]) -> [Int] {
        let dayNumber: [String: Int] = [
            NSLocalizedString("monday", comment: ""): 1,
            NSLocalizedString("tuesday", comment: ""): 2,
            NSLocalizedString("wednesday", comment: ""): 3,
            NSLocalizedString("thursday", comment: ""): 4,
            NSLocalizedString("friday", comment: ""): 5,
            NSLocalizedString("saturday", comment: ""): 6,
            NSLocalizedString("sunday", comment: ""): 7
        ]
        return days.filter { $0.isOn }.compactMap { dayNumber[$0.day] }
    }
    
    private func updateCellsNames(schedule: [Int]) -> [DayOfTheWeek] {
        let days = [
            DayOfTheWeek(day: NSLocalizedString("monday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("tuesday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("wednesday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("thursday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("friday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("saturday", comment: ""), isOn: false),
            DayOfTheWeek(day: NSLocalizedString("sunday", comment: ""), isOn: false)
        ]
        return days.enumerated().map { index, day in
            let dayNumber = index + 1
            return DayOfTheWeek(day: day.day, isOn: schedule.contains(dayNumber))
        }
    }
}

extension ScheduleViewController: UITableViewDelegate {
    
}

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        7
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ScheduleCell.identifier, for: indexPath) as? ScheduleCell else {
            return UITableViewCell()
        }
        let currentCell = cellsNames[indexPath.row]
        cell.titleLabel.text = currentCell.day
        cell.switcher.isOn = currentCell.isOn
        cell.switchToggled = { [weak self] isOn in
            guard let self else { return }
            self.cellsNames[indexPath.row].isOn = isOn
        }
        cell.backgroundColor = .background
        return cell
    }
}

struct DayOfTheWeek {
    let day: String
    var isOn: Bool
}
