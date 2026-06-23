import UIKit

protocol CreateNewCategoryDelegate: AnyObject {
    func didCreateNewCategory(name: String)
}

final class CreateNewCategoryViewController: UIViewController {
    
    private var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = NSLocalizedString("new_category", comment: "")
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var selectNameField: UITextField = {
        let field = UITextField()
        field.placeholder = NSLocalizedString("enter_category_name", comment: "")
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
    private var doneButton: UIButton = UIButton()
    
    private var name: String = ""
    
    weak var delegate: CreateNewCategoryDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitleLabel()
        setupDoneButton()
        setupFieldView()
        setupSelectNameField()
    }
    
    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupDoneButton() {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("done", comment: ""), for: .normal)
        button.setTitleColor(UIColor(resource: .white), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
        button.backgroundColor = UIColor(resource: .gray)
        button.isEnabled = false
        button.addTarget(self, action: #selector(doneAction), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        doneButton = button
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
        delegate?.didCreateNewCategory(name: name)
        dismiss(animated: true)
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
        selectNameField.returnKeyType = .done
        fieldView.addSubview(selectNameField)
        selectNameField.delegate = self
        NSLayoutConstraint.activate([
            selectNameField.centerYAnchor.constraint(equalTo: fieldView.centerYAnchor),
            selectNameField.leadingAnchor.constraint(equalTo: fieldView.leadingAnchor, constant: 16),
            selectNameField.trailingAnchor.constraint(equalTo: fieldView.trailingAnchor, constant: -16)
        ])
    }
}

extension CreateNewCategoryViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        name = textField.text ?? ""
        
        guard textField.text != nil && textField.text != "" else {
            doneButton.backgroundColor = UIColor(resource: .gray)
            doneButton.isEnabled = false
            return
        }
        
        doneButton.backgroundColor = UIColor(resource: .black)
        doneButton.isEnabled = true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

