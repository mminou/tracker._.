import UIKit

protocol FiltersDelegate: AnyObject {
    func didFilterSet(name: Filters)
}

final class FiltersViewController: UIViewController {
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = NSLocalizedString("filters", comment: "")
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var categoryTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .background
        tableView.layer.cornerRadius = 16
        tableView.layer.masksToBounds = true
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 0.01))
        tableView.rowHeight = 75
        tableView.allowsSelection = true
        tableView.allowsMultipleSelection = false
        return tableView
    }()
    
    private var categoryTableViewNames = [
        IsSelectedCategory(name: NSLocalizedString("all_trackers", comment: ""), isSelect: false),
        IsSelectedCategory(name: NSLocalizedString("today_trackers", comment: ""), isSelect: false),
        IsSelectedCategory(name: NSLocalizedString("completed", comment: ""), isSelect: false),
        IsSelectedCategory(name: NSLocalizedString("uncompleted", comment: ""), isSelect: false)
    ]
    var currentFilter: Filters = .all
    
    weak var delegate: FiltersDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitleLabel()
        setupCategoryTableView()
        updateCellsNames(category: categoryTableViewNames[caseToInt(caseName: currentFilter)].name, onSelectedCategories: &categoryTableViewNames)
    }
    
    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupCategoryTableView() {
        view.addSubview(categoryTableView)
        categoryTableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.identifier)
        categoryTableView.delegate = self
        categoryTableView.dataSource = self
        NSLayoutConstraint.activate([
            categoryTableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            categoryTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoryTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoryTableView.heightAnchor.constraint(equalToConstant: 300)
        ])
    }
}

extension FiltersViewController: UITableViewDelegate {
    
}

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        categoryTableViewNames.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.identifier, for: indexPath) as? CategoryCell else { return UITableViewCell() }
        cell.titleLabel.text = categoryTableViewNames[indexPath.row].name
        cell.image.isHidden = !categoryTableViewNames[indexPath.row].isSelect
        if indexPath.row == 0 || indexPath.row == 1 {
            cell.image.isHidden = true
        }
        cell.backgroundColor = .background
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        updateCellsNames(category: categoryTableViewNames[indexPath.row].name, onSelectedCategories: &categoryTableViewNames)
        whichFilter(name: categoryTableViewNames[indexPath.row].name)
        delegate?.didFilterSet(name: currentFilter)
        tableView.reloadData()
        dismiss(animated: true)
    }
    
    private func whichFilter(name: String) {
        if name == NSLocalizedString("all_trackers", comment: "") {
            currentFilter = .all
        }
        if name == NSLocalizedString("today_trackers", comment: "") {
            currentFilter = .today
        }
        if name == NSLocalizedString("completed", comment: "") {
            currentFilter = .completed
        }
        if name == NSLocalizedString("uncompleted", comment: "") {
            currentFilter = .uncompleted
        }
    }
    
    private func updateCellsNames(category: String, onSelectedCategories: inout [IsSelectedCategory]) {
        for index in onSelectedCategories.indices {
            onSelectedCategories[index].isSelect = onSelectedCategories[index].name == category
        }
    }
    
    private func caseToInt(caseName: Filters) -> Int {
        switch caseName {
        case .all:
            return 0
        case .today:
            return 1
        case .completed:
            return 2
        case .uncompleted:
            return 3
        }
    }
}
