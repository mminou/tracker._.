import UIKit

final class NewTrackerViewController: UIViewController {
    
    private var titleLabel: UILabel!
    private var selectNameField: UITextField!
    private var fieldView: UIView!
    private var newTrackerTableView: UITableView!
    private var warningLabel: UILabel!
    
    private let cellNames: [String] = ["Категория", "Расписание"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitleLabel()
        setupFieldView()
        setupSelectNameField()
        setupWarningLabel()
        setupNewTrackerTableView()
        setupCancelButton()
        setupCreateButton()
    }
    
    private func setupTitleLabel() {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Новая привычка"
        label.textColor = UIColor(named: "Black")
        label.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel = label
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupFieldView() {
        let view = UIView()
        view.backgroundColor = .background
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        
        fieldView = view
        self.view.addSubview(fieldView)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 16),
            view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -16),
            view.heightAnchor.constraint(equalToConstant: 75)
        ])
        
    }
    
    private func setupSelectNameField() {
        let field = UITextField()
        field.placeholder = "Введите название трекера"
        field.font = UIFont.systemFont(ofSize: 17)
        field.delegate = self
        field.translatesAutoresizingMaskIntoConstraints = false
        
        selectNameField = field
        fieldView.addSubview(selectNameField)
        NSLayoutConstraint.activate([
            field.centerYAnchor.constraint(equalTo: fieldView.centerYAnchor),
            field.leadingAnchor.constraint(equalTo: fieldView.leadingAnchor, constant: 16),
            field.trailingAnchor.constraint(equalTo: fieldView.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupNewTrackerTableView() {
        let tableView = UITableView()
        tableView.backgroundColor = .background
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(NewTrackerCell.self, forCellReuseIdentifier: NewTrackerCell.identifier)
        tableView.register(NewTrackerCellV2.self, forCellReuseIdentifier: NewTrackerCellV2.identifier)
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 0.01))
        tableView.rowHeight = 75
        newTrackerTableView = tableView
        view.addSubview(newTrackerTableView)
        
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: warningLabel.bottomAnchor, constant: 24),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: 150)
        ])
    }
    
    private func setupWarningLabel() {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17)
        label.text = "Ограничение 38 символов"
        label.textColor = UIColor(named: "Red")
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        warningLabel = label
        view.addSubview(warningLabel)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: fieldView.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor)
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
            // save data
        }
    }
}

extension NewTrackerViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: NewTrackerCell.identifier, for: indexPath) as! NewTrackerCell
        
        cell.titleLabel.text = cellNames[indexPath.row]
        cell.backgroundColor = .background
        return cell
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
            present(scheduleViewController, animated: true)
        }
    }
}

extension NewTrackerViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        if updatedText.count > 38 {
            warningLabel.isHidden = false
            return false
        } else {
            warningLabel.isHidden = true
            return true
        }
    }
}
