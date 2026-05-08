import UIKit

class TrackerViewController: UIViewController {
    private var addButton: UIButton!
    private var titleLabel: UILabel!
    private var dateButton: UIButton!
    private var dateLabel: UILabel!
    private var searchBar: UISearchBar!
    
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor(named: "White")
        
        setupAddButton()
        setupTitleLabel()
        setupDateButton()
        setupDateLabel()
        setupSearchBar()
        setupEmptyListGroup()
        
    }
    
    private func setupAddButton() {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "AddTrackerIcon"), for: .normal)
        button.tintColor = UIColor(named: "Black")
        button.translatesAutoresizingMaskIntoConstraints = false
        
        addButton = button
        view.addSubview(addButton)
        
        NSLayoutConstraint.activate([
            addButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 1),
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 6),
            addButton.widthAnchor.constraint(equalToConstant: 42),
            addButton.heightAnchor.constraint(equalToConstant: 42)
        ])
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
            titleLabel.topAnchor.constraint(equalTo: addButton.bottomAnchor, constant: 1),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
        ])
    }
    
    private func setupDateButton() {
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor(named: "LightGray")
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        
        dateButton = button
        view.addSubview(dateButton)
        
        NSLayoutConstraint.activate([
            dateButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 5),
            dateButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            dateButton.widthAnchor.constraint(equalToConstant: 77),
            dateButton.heightAnchor.constraint(equalToConstant: 34)
        ])
        
        
    }
    
    private func setupDateLabel() {
        let label = UILabel()
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.setLocalizedDateFormatFromTemplate("ddMMyy")
        let date = formatter.string(from: Date())
        
        label.text = "\(date)"
        label.textColor = UIColor(named: "Black")
        label.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        dateLabel = label
        view.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            dateLabel.centerXAnchor.constraint(equalTo: dateButton.centerXAnchor),
            dateLabel.centerYAnchor.constraint(equalTo: dateButton.centerYAnchor)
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
    
}

