import UIKit

protocol CategoryDelegate: AnyObject {
    func didUpdateCategory()
}

final class CategoryViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Категория"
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
    
    private var createButton: UIButton = UIButton()
    
    private var placeholder: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var categoryTableViewHeightConstant: NSLayoutConstraint?
    
    private let viewModel: CategoryViewModel
    private var currentSelectedIndex: Int = 0
    
    weak var delegate: CategoryDelegate?
    
    init(viewModel: CategoryViewModel = CategoryViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) {
        nil
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.setDelegate()
        bind()
        updateCellsNames(category: NewTrackerStorage.currentCategory, onSelectedCategories: &viewModel.categories)
        setupTitleLabel()
        setupDoneButton()
        setupPlaceholder()
        setupCategoryTableView()
        isCategoriesEmpty()
    }
    
    private func bind() {
        viewModel.onCategoryChanged = { [weak self] _ in
            guard let self else { return }
            self.updateCategoryTableViewHeight()
            UIView.transition(with: self.categoryTableView,
                              duration: 0.3,
                              options: .transitionCrossDissolve) {
                self.categoryTableView.reloadData()
            }
            UIView.transition(with: self.placeholder,
                              duration: 0.3,
                              options: .transitionCrossDissolve) {
                self.isCategoriesEmpty()
            }
        }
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
        categoryTableViewHeightConstant = categoryTableView.heightAnchor.constraint(equalToConstant: 0)
        categoryTableViewHeightConstant?.constant = CGFloat(viewModel.categories.count*75)
        NSLayoutConstraint.activate([
            categoryTableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            categoryTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoryTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoryTableViewHeightConstant ?? categoryTableView.heightAnchor.constraint(equalToConstant: 0)
        ])
    }
    
    private func updateCategoryTableViewHeight() {
        categoryTableViewHeightConstant?.constant = CGFloat(viewModel.categories.count*75)
        view.layoutIfNeeded()
    }
    
    private func setupDoneButton() {
        let button = UIButton(type: .system)
        button.setTitle("Добавить категорию", for: .normal)
        button.setTitleColor(UIColor(resource: .white), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(resource: .black)
        button.addTarget(self, action: #selector(doneAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        createButton = button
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
        let createNewCategoryViewController = CreateNewCategoryViewController()
        createNewCategoryViewController.delegate = self
        self.present(createNewCategoryViewController, animated: true)
    }
    
    private func setupPlaceholder() {
        let image = UIImageView()
        image.image = UIImage(resource: .emptyListIcon)
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(named: "Black")
        label.numberOfLines = 2
        label.textAlignment = .center
        label.text = "Привычки и события можно объединить по смыслу"
        image.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        placeholder.addSubview(image)
        placeholder.addSubview(label)
        view.addSubview(placeholder)
        
        NSLayoutConstraint.activate([
            placeholder.topAnchor.constraint(equalTo: titleLabel.bottomAnchor),
            placeholder.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            placeholder.bottomAnchor.constraint(equalTo: createButton.topAnchor),
            placeholder.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            image.heightAnchor.constraint(equalToConstant: 80),
            image.widthAnchor.constraint(equalToConstant: 80),
            image.bottomAnchor.constraint(equalTo: placeholder.centerYAnchor, constant: -4),
            image.centerXAnchor.constraint(equalTo: placeholder.centerXAnchor),
            
            label.leadingAnchor.constraint(equalTo: placeholder.leadingAnchor, constant: 100),
            label.trailingAnchor.constraint(equalTo: placeholder.trailingAnchor, constant: -100),
            label.topAnchor.constraint(equalTo: placeholder.centerYAnchor, constant: 4)
        ])
    }
    
    private func updateCellsNames(category: String, onSelectedCategories: inout [IsSelectedCategory]) {
        for index in onSelectedCategories.indices {
            onSelectedCategories[index].isSelect = onSelectedCategories[index].name == category
        }
    }
    
    private func isCategoriesEmpty() {
        categoryTableView.isHidden = viewModel.categories.isEmpty
        placeholder.isHidden = !viewModel.categories.isEmpty
    }
}

extension CategoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        UIContextMenuConfiguration() { _ in
            self.currentSelectedIndex = indexPath.row
            let editAction = UIAction(title: "Редактировать") { _ in
                let renameCategoryViewController = RenameCategoryViewController()
                renameCategoryViewController.delegate = self
                renameCategoryViewController.oldName = self.viewModel.categories[indexPath.row].name
                self.present(renameCategoryViewController, animated: true)
            }
            let deleteAction = UIAction(title: "Удалить", attributes: .destructive) { _ in
                self.showDeleteConfirmAlert(name: self.viewModel.categories[indexPath.row].name)
            }
            return UIMenu(children: [editAction, deleteAction])
        }
    }
    
    private func showDeleteConfirmAlert(name: String) {
        let alert = UIAlertController(title: "Эта категория точно не нужна?", message: nil, preferredStyle: .alert)
        
        let deleteAction = UIAlertAction(title: "Удалить", style: .destructive) { _ in
            self.viewModel.deleteCategory(name: name)
            //self.viewModel.loadCategories()
            //self.categoryTableView.reloadData()
        }
        let cancelAction = UIAlertAction(title: "Отменить", style: .cancel)
        
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }
}

extension CategoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.categories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.identifier, for: indexPath) as? CategoryCell else {
            return UITableViewCell()
        }
        let currentCell = viewModel.categories[indexPath.row]
        cell.titleLabel.text = currentCell.name
        cell.image.isHidden = !currentCell.isSelect
        cell.backgroundColor = .background
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        updateCellsNames(category: viewModel.categories[indexPath.row].name, onSelectedCategories: &viewModel.categories)
        NewTrackerStorage.currentCategory = viewModel.categories[indexPath.row].name
        delegate?.didUpdateCategory()
        tableView.reloadData()
    }
}

extension CategoryViewController: RenameCategoryDelegate {
    func didRenameCategory(newName: String) {
        viewModel.renameCategory(index: currentSelectedIndex, newName: newName)
        //viewModel.loadCategories()
    }
}

extension CategoryViewController: CreateNewCategoryDelegate {
    func didCreateNewCategory(name: String) {
        viewModel.createNewCategory(name: name)
        //viewModel.loadCategories()
    }
}

struct IsSelectedCategory {
    var name: String
    var isSelect: Bool
}
