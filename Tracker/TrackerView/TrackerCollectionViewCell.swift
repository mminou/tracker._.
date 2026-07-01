import UIKit

protocol TrackerCollectionViewCellDelegate: AnyObject {
    func buttonPressed(id: UUID, isDone: Bool, index: IndexPath)
}

final class TrackerCollectionViewCell: UICollectionViewCell {
    
    weak var delegate: TrackerCollectionViewCellDelegate?
    
    var mainView: UIView = {
        let mainView = UIView()
        mainView.layer.cornerRadius = 16
        mainView.layer.masksToBounds = true
        mainView.translatesAutoresizingMaskIntoConstraints = false
        return mainView
    }()
    private var emojiView: UIView = {
        let emojiView = UIView()
        emojiView.layer.cornerRadius = 12
        emojiView.layer.masksToBounds = true
        emojiView.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        emojiView.translatesAutoresizingMaskIntoConstraints = false
        return emojiView
    }()
    var emojiLabel: UILabel = {
        let emojiLabel = UILabel()
        emojiLabel.font = UIFont.systemFont(ofSize: 16)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        return emojiLabel
    }()
    var textLabel: UILabel = {
        let textLabel = UILabel()
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.font = UIFont.systemFont(ofSize: 12)
        textLabel.textColor = UIColor(resource: .white).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        return textLabel
    }()
    private var counterView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    var countLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(resource: .black)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    var buttonView: UIView = {
        let buttonView = UIView()
        buttonView.layer.cornerRadius = 17
        buttonView.layer.masksToBounds = true
        buttonView.translatesAutoresizingMaskIntoConstraints = false
        return buttonView
    }()
    var countButton: UIButton = {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    var id: UUID?
    var index: IndexPath?
    var isDone: Bool?
    var countDays: Int?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupTask()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    private func setupTask() {
        setupTaskView()
        setupTaskCounterView()
        contentView.addSubview(mainView)
        contentView.addSubview(counterView)
        NSLayoutConstraint.activate([
            mainView.topAnchor.constraint(equalTo: contentView.topAnchor),
            mainView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            counterView.topAnchor.constraint(equalTo: mainView.bottomAnchor),
            counterView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            counterView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            counterView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            mainView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            mainView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
        ])
    }
    
    private func setupTaskView() {
        NSLayoutConstraint.activate([
            mainView.heightAnchor.constraint(equalToConstant: 90),
        ])
        mainView.addSubview(emojiView)
        NSLayoutConstraint.activate([
            emojiView.heightAnchor.constraint(equalToConstant: 24),
            emojiView.widthAnchor.constraint(equalToConstant: 24),
            emojiView.topAnchor.constraint(equalTo: mainView.topAnchor, constant: 12),
            emojiView.leadingAnchor.constraint(equalTo: mainView.leadingAnchor, constant: 12)
        ])
        
        emojiView.addSubview(emojiLabel)
        emojiLabel.sizeToFit()
        NSLayoutConstraint.activate([
            emojiLabel.centerXAnchor.constraint(equalTo: emojiView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: emojiView.centerYAnchor)
        ])
        
        
        mainView.addSubview(textLabel)
        NSLayoutConstraint.activate([
            textLabel.leadingAnchor.constraint(equalTo: mainView.leadingAnchor, constant: 12),
            textLabel.trailingAnchor.constraint(equalTo: mainView.trailingAnchor, constant: 12),
            textLabel.bottomAnchor.constraint(equalTo: mainView.bottomAnchor, constant: 12),
            textLabel.topAnchor.constraint(equalTo: mainView.topAnchor, constant: 44)
        ])
    }
    
    private func setupTaskCounterView() {
        
        counterView.addSubview(buttonView)
        NSLayoutConstraint.activate([
            buttonView.heightAnchor.constraint(equalToConstant: 34),
            buttonView.widthAnchor.constraint(equalToConstant: 34),
            buttonView.topAnchor.constraint(equalTo: counterView.topAnchor, constant: 8),
            buttonView.trailingAnchor.constraint(equalTo: counterView.trailingAnchor, constant: -12)
        ])
        
        buttonView.addSubview(countButton)
        countButton.addTarget(self, action: #selector(completeTask), for: .touchUpInside)
        NSLayoutConstraint.activate([
            countButton.centerXAnchor.constraint(equalTo: buttonView.centerXAnchor),
            countButton.centerYAnchor.constraint(equalTo: buttonView.centerYAnchor),
            countButton.widthAnchor.constraint(equalToConstant: 25),
            countButton.heightAnchor.constraint(equalToConstant: 25)
        ])
        counterView.addSubview(countLabel)
        NSLayoutConstraint.activate([
            countLabel.centerYAnchor.constraint(equalTo: self.buttonView.centerYAnchor),
            countLabel.leadingAnchor.constraint(equalTo: counterView.leadingAnchor, constant: 12),
            countLabel.trailingAnchor.constraint(equalTo: self.buttonView.leadingAnchor, constant: 8)
        ])
    }
    
    @objc
    private func completeTask() {
        guard let id, let isDone, let index else { return }
        delegate?.buttonPressed(id: id, isDone: isDone, index: index)
    }
}
