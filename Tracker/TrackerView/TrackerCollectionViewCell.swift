import UIKit

protocol TrackerCollectionViewCellDelegate: AnyObject {
    func buttonPressed(id: UUID, isDone: Bool, index: IndexPath)
}

final class TrackerCollectionViewCell: UICollectionViewCell {
    
    weak var delegate: TrackerCollectionViewCellDelegate?
    
    var id: UUID!
    
    var mainView: UIView!
    private var emojiView: UIView!
    var emojiLabel: UILabel!
    var textLabel: UILabel!
    private var counterView: UIView!
    var countLabel: UILabel!
    var buttonView: UIView!
    var countButton: UIButton!
    var isDone: Bool!
    var countDays: Int!
    var index: IndexPath!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupTask()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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
            self.mainView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            self.mainView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
        ])
    }
    
    private func setupTaskView() {
        let mainView = UIView()
        mainView.layer.cornerRadius = 16
        mainView.layer.masksToBounds = true
        mainView.translatesAutoresizingMaskIntoConstraints = false
        self.mainView = mainView
        NSLayoutConstraint.activate([
            self.mainView.heightAnchor.constraint(equalToConstant: 90),
            //self.mainView.widthAnchor.constraint(equalToConstant: 167)
        ])
        
        let emojiView = UIView()
        emojiView.layer.cornerRadius = 12
        emojiView.layer.masksToBounds = true
        emojiView.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        emojiView.translatesAutoresizingMaskIntoConstraints = false
        self.emojiView = emojiView
        self.mainView.addSubview(self.emojiView)
        NSLayoutConstraint.activate([
            self.emojiView.heightAnchor.constraint(equalToConstant: 24),
            self.emojiView.widthAnchor.constraint(equalToConstant: 24),
            self.emojiView.topAnchor.constraint(equalTo: self.mainView.topAnchor, constant: 12),
            self.emojiView.leadingAnchor.constraint(equalTo: self.mainView.leadingAnchor, constant: 12)
        ])
        
        let emojiLabel = UILabel()
        emojiLabel.font = UIFont.systemFont(ofSize: 16)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        self.emojiLabel = emojiLabel
        self.emojiView.addSubview(self.emojiLabel)
        self.emojiLabel.sizeToFit()
        NSLayoutConstraint.activate([
            self.emojiLabel.centerXAnchor.constraint(equalTo: self.emojiView.centerXAnchor),
            self.emojiLabel.centerYAnchor.constraint(equalTo: self.emojiView.centerYAnchor)
        ])
        
        let textLabel = UILabel()
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.font = UIFont.systemFont(ofSize: 12)
        textLabel.textColor = UIColor(named: "White")
        self.textLabel = textLabel
        self.mainView.addSubview(self.textLabel)
        NSLayoutConstraint.activate([
            self.textLabel.leadingAnchor.constraint(equalTo: self.mainView.leadingAnchor, constant: 12),
            self.textLabel.trailingAnchor.constraint(equalTo: self.mainView.trailingAnchor, constant: 12),
            self.textLabel.bottomAnchor.constraint(equalTo: self.mainView.bottomAnchor, constant: 12),
            self.textLabel.topAnchor.constraint(equalTo: self.mainView.topAnchor, constant: 44)
        ])
    }
    
    private func setupTaskCounterView() {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        counterView = view
//        NSLayoutConstraint.activate([
//            counterView.heightAnchor.constraint(equalToConstant: 58),
//            counterView.widthAnchor.constraint(equalToConstant: 167)
//        ])
        
        let buttonView = UIView()
        buttonView.layer.cornerRadius = 17
        buttonView.layer.masksToBounds = true
        buttonView.translatesAutoresizingMaskIntoConstraints = false
        self.buttonView = buttonView
        counterView.addSubview(self.buttonView)
        NSLayoutConstraint.activate([
            self.buttonView.heightAnchor.constraint(equalToConstant: 34),
            self.buttonView.widthAnchor.constraint(equalToConstant: 34),
            self.buttonView.topAnchor.constraint(equalTo: counterView.topAnchor, constant: 8),
            self.buttonView.trailingAnchor.constraint(equalTo: counterView.trailingAnchor, constant: -12)
        ])
        
        let button = UIButton()
//        button.setImage(UIImage(named: "PlusIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
//        button.tintColor = UIColor(named: "White")
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(completeTask), for: .touchUpInside)
        countButton = button
        self.buttonView.addSubview(countButton)
        NSLayoutConstraint.activate([
            countButton.centerXAnchor.constraint(equalTo: self.buttonView.centerXAnchor),
            countButton.centerYAnchor.constraint(equalTo: self.buttonView.centerYAnchor),
            countButton.widthAnchor.constraint(equalToConstant: 25),
            countButton.heightAnchor.constraint(equalToConstant: 25)
        ])
        
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(named: "Black")
        label.translatesAutoresizingMaskIntoConstraints = false
        countLabel = label
        counterView.addSubview(countLabel)
        NSLayoutConstraint.activate([
            countLabel.centerYAnchor.constraint(equalTo: self.buttonView.centerYAnchor),
            countLabel.leadingAnchor.constraint(equalTo: counterView.leadingAnchor, constant: 12),
            countLabel.trailingAnchor.constraint(equalTo: self.buttonView.leadingAnchor, constant: 8)
        ])
    }
    
    @objc
    private func completeTask() {
        delegate?.buttonPressed(id: id, isDone: isDone, index: index)
    }
}
