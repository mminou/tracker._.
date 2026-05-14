import UIKit

final class ScheduleViewController: UIViewController {
    
    private var titleLabel: UILabel!
    private var scheduleTableView: UITableView!
    
    private var cellsNames: [dayOfTheWeek] = [
        dayOfTheWeek(day: "Понедельник", isOn: false),
        dayOfTheWeek(day: "Вторник", isOn: false),
        dayOfTheWeek(day: "Среда", isOn: false),
        dayOfTheWeek(day: "Четверг", isOn: false),
        dayOfTheWeek(day: "Пятница", isOn: false),
        dayOfTheWeek(day: "Суббота", isOn: false),
        dayOfTheWeek(day: "Воскресенье", isOn: false)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitleLabel()
        setupScheduleTableView()
        setupDoneButton()
    }
    
    private func setupTitleLabel() {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Расписание"
        label.textColor = UIColor(named: "Black")
        label.translatesAutoresizingMaskIntoConstraints = false
        titleLabel = label
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupScheduleTableView() {
        let tableView = UITableView()
        tableView.backgroundColor = .background
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ScheduleCell.self, forCellReuseIdentifier: ScheduleCell.identifier)
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 0.01))
        tableView.rowHeight = 75
        tableView.allowsSelection = false
        scheduleTableView = tableView
        view.addSubview(scheduleTableView)
        
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: 525)
        ])
    }
    
    private func setupDoneButton() {
        let button = UIButton(type: .system)
        button.setTitle("Готово", for: .normal)
        button.setTitleColor(UIColor(named: "White"), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(named: "Black")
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
        dismiss(animated: true) {
            // save data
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
        let cell = tableView.dequeueReusableCell(withIdentifier: ScheduleCell.identifier, for: indexPath) as! ScheduleCell
        let currentCell = cellsNames[indexPath.row]
        cell.titleLabel.text = currentCell.day
        cell.switcher.isOn = currentCell.isOn
        cell.switchToggled = { [weak self] isOn in
            guard let self else { return }
            self.cellsNames[indexPath.row].isOn = isOn
            print(self.cellsNames)
        }
        cell.backgroundColor = .background
        return cell
    }
}

struct dayOfTheWeek {
    let day: String
    var isOn: Bool
}
